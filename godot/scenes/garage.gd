extends Node2D
## Elegir camperizador: escaparate de las furgonetas de VehicleConfig, girando sobre sí mismas.
## La elegida se guarda en Settings y es la que conduces.

const MENU_SCENE := "res://scenes/menu.tscn"
const GAME_SCENE := "res://scenes/world.tscn"
enum Row { CHOOSE, BACK }

var _index := 0
var _rows: Array[Label] = []
var _selected := Row.CHOOSE
var _name: Label
var _details: Array[Label] = []
var _prev: Label
var _next: Label
var _preview := Sprite2D.new()
var _turn_t := 0.0
var _frame := 0
var _settle := 0.0 # quieta de perfil hasta que llega a 0
var _platform := Polygon2D.new()
var _rim := Line2D.new()
var _choosing := false
var _icon: Control
var _sheet: Control
var _sheet_close: Label
var _beep := AudioStreamPlayer.new()

@onready var _ui: CanvasLayer = $UI


func _ready() -> void:
	var screen := get_viewport().get_visible_rect().size
	var bg := Sprite2D.new()
	bg.texture = load(MenuConfig.BACKGROUND)
	var bg_size := bg.texture.get_size()
	bg.scale = Vector2.ONE * maxf(screen.x / bg_size.x, screen.y / bg_size.y)
	bg.position = screen / 2
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = MenuConfig.CFG_DIM
	dim.size = screen
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(dim)

	_ui.add_child(UiKit.label(MenuConfig.GARAGE_TITLE, UiKit.POPPINS_BOLD_ITALIC, MenuConfig.TITLE_FONT_SIZE, Color.WHITE,
		MenuConfig.TITLE_OUTLINE, Vector2(MenuConfig.MENU_X, MenuConfig.CFG_TITLE_Y), Vector2(0, 0.5)))
	_name = UiKit.label("", UiKit.fredoka(true), MenuConfig.GARAGE_NAME_FONT_SIZE, MenuConfig.OPTION_SELECTED_COLOR,
		MenuConfig.OPTION_OUTLINE, Vector2(MenuConfig.MENU_X, MenuConfig.GARAGE_NAME_Y), Vector2(0, 0.5))
	_ui.add_child(_name)

	_preview.position = Vector2(screen.x - MenuConfig.GARAGE_PREVIEW_RIGHT, MenuConfig.GARAGE_PREVIEW_Y)
	var ellipse := PackedVector2Array()
	for i in MenuConfig.GARAGE_PLATFORM_SEGMENTS:
		var a := TAU * i / MenuConfig.GARAGE_PLATFORM_SEGMENTS
		ellipse.append(Vector2(cos(a), sin(a)) * MenuConfig.GARAGE_PLATFORM_SIZE / 2)
	_platform.polygon = ellipse
	_platform.color = MenuConfig.GARAGE_PLATFORM_COLOR
	_rim.points = ellipse
	_rim.closed = true
	_rim.width = GameConfig.LINE_WIDTH
	_rim.default_color = MenuConfig.GARAGE_PLATFORM_RIM
	_ui.add_child(_platform)
	_ui.add_child(_rim)
	_ui.add_child(_preview)
	_prev = _option_label(MenuConfig.GARAGE_PREV, Vector2(_preview.position.x - MenuConfig.GARAGE_ARROW_DX, MenuConfig.GARAGE_ARROW_Y))
	_next = _option_label(MenuConfig.GARAGE_NEXT, Vector2(_preview.position.x + MenuConfig.GARAGE_ARROW_DX, MenuConfig.GARAGE_ARROW_Y))
	var several := VehicleConfig.VEHICLES.size() > 1
	_prev.visible = several
	_next.visible = several
	_ui.add_child(_prev)
	_ui.add_child(_next)

	_icon = _make_icon(_icon_center())
	_ui.add_child(_icon)

	for text in [MenuConfig.GARAGE_CHOOSE, MenuConfig.CFG_BACK]:
		var row := _option_label(text, Vector2(MenuConfig.MENU_X, _row_y(_rows.size())))
		_rows.append(row)
		_ui.add_child(row)

	for i in VehicleConfig.VEHICLES.size():
		if VehicleConfig.VEHICLES[i].id == Settings.vehicle_id:
			_index = i
	_beep.stream = Synth.clack(0.0)
	add_child(_beep)
	_show_vehicle()


func _process(delta: float) -> void:
	if _choosing:
		return
	if _settle > 0.0:
		_settle -= delta
		return
	var v: Dictionary = VehicleConfig.VEHICLES[_index]
	var step: float = v.get("giro_turn_s", MenuConfig.GARAGE_TURN_S)
	_turn_t += delta
	if _turn_t >= step:
		_turn_t -= step
		_frame = (_frame + 1) % _preview.hframes
		_preview.frame = _frame


func _notification(what: int) -> void:
	# Botón "atrás" de Android.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _sheet:
			_close_sheet()
		else:
			_back()


func _unhandled_input(event: InputEvent) -> void:
	if _sheet:
		# Solo el botón Cerrar (o una tecla) cierra la ficha; el resto de toques no hace nada.
		var key: bool = event is InputEventKey and event.pressed and not event.echo
		var tap: bool = event is InputEventScreenTouch and event.pressed \
			and _sheet_close.get_global_rect().grow(MenuConfig.TAP_PADDING_X).has_point(event.position)
		if key or tap:
			_close_sheet()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_UP, KEY_W:
				_select(posmod(_selected - 1, _rows.size()))
			KEY_DOWN, KEY_S:
				_select(posmod(_selected + 1, _rows.size()))
			KEY_LEFT, KEY_A:
				_cycle(-1)
			KEY_RIGHT, KEY_D:
				_cycle(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_activate(_selected)
			KEY_F, KEY_I:
				_open_sheet()
			KEY_ESCAPE, KEY_BACKSPACE:
				_back()
	elif event is InputEventScreenTouch and event.pressed:
		if _icon_rect().has_point(event.position):
			_open_sheet()
		elif _prev.visible and _hit_rect(_prev).has_point(event.position):
			_cycle(-1)
		elif _next.visible and _hit_rect(_next).has_point(event.position):
			_cycle(1)
		else:
			for i in _rows.size():
				if _row_rect(i).has_point(event.position):
					_select(i)
					_activate(i)


func _activate(row: int) -> void:
	match row:
		Row.CHOOSE:
			if _choosing:
				return
			_choosing = true
			Settings.set_vehicle(VehicleConfig.VEHICLES[_index].id)
			_beep.play()
			# Salto y destello de la furgo elegida; luego, a jugar.
			var base := _preview.position
			var t := create_tween()
			t.tween_property(_preview, "position:y", base.y - MenuConfig.GARAGE_JUMP_PX, MenuConfig.GARAGE_JUMP_S / 2) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(_preview, "modulate", MenuConfig.GARAGE_FLASH, MenuConfig.GARAGE_JUMP_S / 2)
			t.tween_property(_preview, "position:y", base.y, MenuConfig.GARAGE_JUMP_S / 2) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(_preview, "modulate", Color.WHITE, MenuConfig.GARAGE_JUMP_S / 2)
			t.tween_callback(func() -> void: get_tree().change_scene_to_file(GAME_SCENE))
		Row.BACK:
			_back()


func _cycle(delta: int) -> void:
	if VehicleConfig.VEHICLES.size() < 2:
		return
	_index = posmod(_index + delta, VehicleConfig.VEHICLES.size())
	_beep.play()
	_show_vehicle()


func _show_vehicle() -> void:
	var v: Dictionary = VehicleConfig.VEHICLES[_index]
	_name.text = "%s (%d)" % [v.nombre, v.anio] if v.has("anio") else v.nombre
	_name.size = _name.get_minimum_size()
	for d in _details:
		d.queue_free()
	_details.clear()
	for i in v.detalle.size():
		var line := UiKit.label(v.detalle[i], UiKit.fredoka(false), MenuConfig.GARAGE_DETAIL_FONT_SIZE, MenuConfig.CFG_SECTION_COLOR,
			MenuConfig.OPTION_OUTLINE, Vector2(MenuConfig.MENU_X, MenuConfig.GARAGE_DETAIL_Y + i * MenuConfig.GARAGE_DETAIL_LINE),
			Vector2(0, 0.5))
		_details.append(line)
		_ui.add_child(line)
	_preview.texture = load(v.giro)
	_preview.hframes = v.get("giro_frames", MenuConfig.GARAGE_GIRO_COLS)
	_preview.vframes = v.get("giro_rows", MenuConfig.GARAGE_GIRO_ROWS)
	# Llega quieta de perfil y después empieza a girar.
	_frame = v.get("giro_lateral", 0)
	_preview.frame = _frame
	_turn_t = 0.0
	_settle = MenuConfig.GARAGE_SETTLE_S
	var frame_h := _preview.texture.get_height() / float(_preview.vframes)
	var ground_y: float = _preview.position.y - frame_h / 2 + v.get("giro_ground", frame_h)
	_platform.position = Vector2(_preview.position.x, ground_y)
	_rim.position = _platform.position
	var chosen: bool = v.id == Settings.vehicle_id
	_rows[Row.CHOOSE].text = MenuConfig.GARAGE_CHOSEN if chosen else MenuConfig.GARAGE_CHOOSE
	_rows[Row.CHOOSE].size = _rows[Row.CHOOSE].get_minimum_size()
	_refresh()


## Icono de ficha: cuadrado con "i" y el texto "Ficha" debajo; `center` = centro del cuadrado.
func _make_icon(center: Vector2) -> Control:
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var size := Vector2.ONE * MenuConfig.SHEET_ICON_SIZE
	var box := ColorRect.new()
	box.color = MenuConfig.SHEET_ICON_COLOR
	box.size = size
	box.position = center - size / 2
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(box)
	root.add_child(UiKit.label(MenuConfig.SHEET_ICON_TEXT, UiKit.fredoka(true), MenuConfig.GARAGE_NAME_FONT_SIZE,
		MenuConfig.SHEET_TEXT_COLOR, 0, center, Vector2(0.5, 0.5)))
	root.add_child(UiKit.label(MenuConfig.SHEET_ICON_LABEL, UiKit.fredoka(false), MenuConfig.GARAGE_DETAIL_FONT_SIZE,
		Color.WHITE, MenuConfig.OPTION_OUTLINE, center + Vector2(0, MenuConfig.SHEET_ICON_SIZE), Vector2(0.5, 0.5)))
	return root


func _icon_center() -> Vector2:
	var screen := get_viewport().get_visible_rect().size
	return Vector2(screen.x - MenuConfig.SHEET_ICON_POS.x, MenuConfig.SHEET_ICON_POS.y)


func _icon_rect() -> Rect2:
	var center := _icon_center()
	var side := float(GameConfig.TAP_MIN_HEIGHT)
	return Rect2(center - Vector2(side, side) / 2, Vector2(side, side * 1.5))


func _open_sheet() -> void:
	var v: Dictionary = VehicleConfig.VEHICLES[_index]
	var screen := get_viewport().get_visible_rect().size
	var m := MenuConfig.SHEET_CARD_MARGIN
	_sheet = ColorRect.new()
	(_sheet as ColorRect).color = MenuConfig.CFG_DIM
	# Sin esto, el velo se come los toques y la ficha no se cierra con el dedo.
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.size = screen
	_ui.add_child(_sheet)
	var card := ColorRect.new()
	# Sin esto, la tarjeta se come los toques y solo cerraba el velo.
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.color = MenuConfig.SHEET_CARD_COLOR
	card.size = Vector2(minf(screen.x, GameConfig.GAME_WIDTH) - m * 2, screen.y - m * 2)
	card.position = Vector2((screen.x - card.size.x) / 2, m)
	_sheet.add_child(card)
	card.add_child(UiKit.label(v.nombre, UiKit.fredoka(true), MenuConfig.SHEET_TITLE_FONT_SIZE,
		MenuConfig.SHEET_TEXT_COLOR, 0, Vector2(card.size.x / 2, MenuConfig.SHEET_TITLE_Y - m), Vector2(0.5, 0.5)))
	var views: Array = v.laterales
	var view_scale := 1.0 if views.size() == 1 else MenuConfig.SHEET_IMAGE_PAIR_SCALE
	var pos := MenuConfig.SHEET_IMAGE_POS - Vector2(0, m)
	for path: String in views:
		var image := Sprite2D.new()
		image.texture = load(path)
		image.centered = false
		image.scale = Vector2.ONE * view_scale
		image.position = pos
		card.add_child(image)
		pos.y += image.texture.get_height() * view_scale + MenuConfig.SHEET_IMAGE_GAP
	var rows := VehicleConfig.sheet_rows(v)
	for i in rows.size():
		var y := MenuConfig.SHEET_ROWS_Y - m + i * MenuConfig.SHEET_ROW_H
		card.add_child(UiKit.label(rows[i][0], UiKit.fredoka(false), MenuConfig.SHEET_FONT_SIZE, MenuConfig.SHEET_LABEL_COLOR,
			0, Vector2(MenuConfig.SHEET_ROWS_X, y), Vector2(0, 0.5)))
		card.add_child(UiKit.label(rows[i][1], UiKit.fredoka(true), MenuConfig.SHEET_FONT_SIZE, MenuConfig.SHEET_TEXT_COLOR,
			0, Vector2(MenuConfig.SHEET_VALUES_X, y), Vector2(0, 0.5)))
	_sheet_close = UiKit.label(MenuConfig.SHEET_CLOSE, UiKit.fredoka(true), MenuConfig.OPTION_FONT_SIZE,
		MenuConfig.OPTION_SELECTED_COLOR, MenuConfig.OPTION_OUTLINE,
		Vector2(card.size.x / 2, card.size.y - MenuConfig.SHEET_CLOSE_BOTTOM + m), Vector2(0.5, 0.5))
	card.add_child(_sheet_close)
	_beep.play()


func _close_sheet() -> void:
	_sheet.queue_free()
	_sheet = null
	_sheet_close = null


func _back() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)


func _select(row: int) -> void:
	_selected = row as Row
	_refresh()


func _refresh() -> void:
	for i in _rows.size():
		var on := i == _selected
		_rows[i].add_theme_color_override("font_color", MenuConfig.OPTION_SELECTED_COLOR if on else MenuConfig.OPTION_COLOR)


func _row_y(i: int) -> float:
	return MenuConfig.GARAGE_ROWS_Y + i * GameConfig.TAP_MIN_HEIGHT


func _option_label(text: String, pos: Vector2) -> Label:
	return UiKit.label(text, UiKit.fredoka(true), MenuConfig.OPTION_FONT_SIZE, MenuConfig.OPTION_COLOR,
		MenuConfig.OPTION_OUTLINE, pos, Vector2(0, 0.5))


## Fila entera hasta el escaparate: para tocar Elegir o Volver.
func _row_rect(i: int) -> Rect2:
	return Rect2(0, _row_y(i) - GameConfig.TAP_MIN_HEIGHT / 2.0, _prev.position.x, GameConfig.TAP_MIN_HEIGHT)


func _hit_rect(l: Label) -> Rect2:
	var center := l.position + l.size / 2
	var side := maxf(GameConfig.TAP_MIN_HEIGHT, l.size.x + MenuConfig.TAP_PADDING_X * 2)
	return Rect2(center - Vector2(side, GameConfig.TAP_MIN_HEIGHT) / 2, Vector2(side, GameConfig.TAP_MIN_HEIGHT))
