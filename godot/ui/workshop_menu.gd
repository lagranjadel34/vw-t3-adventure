class_name WorkshopMenu
extends CanvasLayer
## Menú del taller en 3 columnas: pestañas de categoría (Ruedas, Calzos), piezas por nivel
## (n0 de serie, n1…) y la ficha de la pieza elegida (dibujo, nivel, efecto, furgos) con el
## botón «Montar». Abajo, «Ver en Google Maps» (si el taller tiene ficha) y «Salir a la carretera».
## Todo gratis; una pieza montada por categoría (Settings). Se muestra con el juego en pausa y
## avisa con `closed` al salir. Táctil: todo son zonas de toque de WORKSHOP_MENU_ROW_H.
## Teclado: ←/→ categoría, ↑/↓ pieza, Enter monta, M abre Maps, Esc sale.

signal closed

var _title := ""
var _maps_url := ""
var _repaired := false
var _opened_frame := 0
var _origin := Vector2.ZERO
var _category := 0
var _piece := 0
var _tabs: Array[ColorRect] = []
var _rows: Array[ColorRect] = []
var _list_root: Control
var _card: Control


static func create(title: String, maps_url := "", repaired := false) -> WorkshopMenu:
	var menu := WorkshopMenu.new()
	menu.layer = GameConfig.WORKSHOP_LAYER
	menu.process_mode = Node.PROCESS_MODE_ALWAYS
	menu._title = title
	menu._maps_url = maps_url
	menu._repaired = repaired
	return menu


func _ready() -> void:
	_opened_frame = Engine.get_process_frames()
	var dim := ColorRect.new()
	dim.color = GameConfig.WORKSHOP_DIM
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	# Todo dentro de 320 de ancho, centrado en lo que se ve (en móviles anchos hay más).
	var visible := get_viewport().get_visible_rect().size
	_origin = Vector2(floorf((visible.x - GameConfig.GAME_WIDTH) / 2), 0)
	var cx := visible.x / 2
	add_child(UiKit.label(_title, UiKit.POPPINS_BOLD_ITALIC, GameConfig.WORKSHOP_MENU_TITLE_SIZE, GameConfig.WORKSHOP_ACCENT,
		GameConfig.WORKSHOP_OUTLINE, Vector2(cx, GameConfig.WORKSHOP_MENU_TITLE_Y), Vector2(0.5, 0.5)))
	var note := WorkshopConfig.MENU_REPAIRED if _repaired else WorkshopConfig.MENU_NOTE
	var note_label := UiKit.label(note, UiKit.fredoka(), GameConfig.WORKSHOP_TEXT_SIZE, Color.WHITE,
		GameConfig.WORKSHOP_OUTLINE, Vector2.ZERO)
	note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(note_label)
	note_label.position = Vector2(0, GameConfig.WORKSHOP_MENU_NOTE_Y - GameConfig.WORKSHOP_MENU_FONT)
	note_label.size = Vector2(visible.x, GameConfig.WORKSHOP_MENU_FONT * 2)

	for i in WorkshopConfig.CATEGORIES.size():
		var tab := _button(WorkshopConfig.CATEGORIES[i].name,
			Rect2(GameConfig.WORKSHOP_MENU_TAB_X, _row_top(i), GameConfig.WORKSHOP_MENU_TAB_W, GameConfig.WORKSHOP_MENU_ROW_H),
			_select_category.bind(i))
		_tabs.append(tab)

	_list_root = Control.new()
	_list_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_list_root)
	_card = Control.new()
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)

	# Abajo: Maps (si hay) a la izquierda y Salir a la derecha.
	var bottom := Rect2(GameConfig.WORKSHOP_MENU_TAB_X, GameConfig.WORKSHOP_MENU_BOTTOM_Y,
		GameConfig.WORKSHOP_MENU_TAB_W + GameConfig.WORKSHOP_MENU_LIST_W + GameConfig.WORKSHOP_MENU_TAB_X / 2,
		GameConfig.WORKSHOP_MENU_BOTTOM_H)
	if _maps_url != "":
		_button(WorkshopConfig.MENU_MAPS, bottom, open_maps)
	var leave := Rect2(GameConfig.WORKSHOP_MENU_CARD_X, GameConfig.WORKSHOP_MENU_BOTTOM_Y,
		GameConfig.WORKSHOP_MENU_CARD_W, GameConfig.WORKSHOP_MENU_BOTTOM_H)
	_button(WorkshopConfig.MENU_LEAVE, leave, close, GameConfig.WORKSHOP_ACCENT)
	_select_category(0)


func _row_top(i: int) -> float:
	return GameConfig.WORKSHOP_MENU_TOP + i * (GameConfig.WORKSHOP_MENU_ROW_H + GameConfig.WORKSHOP_MENU_ROW_GAP)


## Zona de toque con fondo y texto centrado. `on_tap` se llama al tocar o hacer clic.
func _button(text: String, rect: Rect2, on_tap: Callable, text_color := Color.WHITE, parent: Node = self) -> ColorRect:
	var box := ColorRect.new()
	box.color = GameConfig.WORKSHOP_MENU_PANEL
	box.position = _origin + rect.position
	box.size = rect.size
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.gui_input.connect(func(event: InputEvent) -> void:
		if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
			on_tap.call())
	var label := UiKit.label(text, UiKit.fredoka(true), GameConfig.WORKSHOP_MENU_FONT, text_color, 0, Vector2.ZERO)
	# Ocupa todo el botón y centra el texto (así no se descuadra al cambiar el texto).
	label.pivot_offset = Vector2.ZERO
	label.position = Vector2.ZERO
	# Sin esto el ancho mínimo puede pasar del botón y el texto se descentra.
	label.clip_text = true
	label.size = rect.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(box)
	return box


func _pieces() -> Array:
	return WorkshopConfig.in_category(WorkshopConfig.CATEGORIES[_category].id)


func _select_category(index: int) -> void:
	_category = posmod(index, WorkshopConfig.CATEGORIES.size())
	for i in _tabs.size():
		_tabs[i].color = GameConfig.WORKSHOP_MENU_PANEL_ON if i == _category else GameConfig.WORKSHOP_MENU_PANEL
	# Empieza en la pieza montada.
	var mounted := Settings.mounted(WorkshopConfig.CATEGORIES[_category].id)
	_piece = 0
	var pieces := _pieces()
	for i in pieces.size():
		if pieces[i].id == mounted:
			_piece = i
	_build_list()
	_select_piece(_piece)


func _build_list() -> void:
	for child in _list_root.get_children():
		child.queue_free()
	_rows.clear()
	var pieces := _pieces()
	var mounted := Settings.mounted(WorkshopConfig.CATEGORIES[_category].id)
	for i in pieces.size():
		var p: Dictionary = pieces[i]
		var text := "n%d %s" % [p.level, WorkshopConfig.MENU_STOCK if p.level == 0 else p.name]
		if p.id == mounted:
			text += " ✓"
		var row := _button(text,
			Rect2(GameConfig.WORKSHOP_MENU_LIST_X, _row_top(i), GameConfig.WORKSHOP_MENU_LIST_W, GameConfig.WORKSHOP_MENU_ROW_H),
			_tap_piece.bind(i), Color.WHITE, _list_root)
		# Pasar por encima con el ratón también enseña la ficha.
		row.mouse_entered.connect(_select_piece.bind(i))
		_rows.append(row)


## Tocar una pieza: la primera vez la elige; si ya estaba elegida, la monta.
func _tap_piece(index: int) -> void:
	if index == _piece and _card.get_child_count() > 0:
		mount_selected()
	else:
		_select_piece(index)


func _select_piece(index: int) -> void:
	var pieces := _pieces()
	_piece = posmod(index, pieces.size())
	for i in _rows.size():
		_rows[i].color = GameConfig.WORKSHOP_MENU_PANEL_ON if i == _piece else GameConfig.WORKSHOP_MENU_PANEL
	_build_card(pieces[_piece])


## Ficha: dibujo (o hueco gris), nombre, nivel, efecto, furgos y «Montar».
func _build_card(p: Dictionary) -> void:
	for child in _card.get_children():
		child.queue_free()
	var x := GameConfig.WORKSHOP_MENU_CARD_X
	var w := GameConfig.WORKSHOP_MENU_CARD_W
	var top := GameConfig.WORKSHOP_MENU_TOP
	var bg := ColorRect.new()
	bg.color = GameConfig.WORKSHOP_MENU_CARD_BG
	bg.position = _origin + Vector2(x, top)
	bg.size = Vector2(w, GameConfig.WORKSHOP_MENU_CARD_H)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(bg)
	var side := GameConfig.WORKSHOP_MENU_IMAGE
	var pad := (GameConfig.WORKSHOP_MENU_CARD_H - GameConfig.WORKSHOP_MENU_MOUNT_H - side) / 3
	var image_pos := Vector2(pad, pad)
	if p.image != "":
		var tex := TextureRect.new()
		tex.texture = load(p.image)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex.position = image_pos
		tex.size = Vector2(side, side)
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg.add_child(tex)
	else:
		var hole := ColorRect.new()
		hole.color = GameConfig.WORKSHOP_MENU_HOLE
		hole.position = image_pos
		hole.size = Vector2(side, side)
		hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg.add_child(hole)
		var hl := UiKit.label(WorkshopConfig.MENU_NO_IMAGE, UiKit.fredoka(), GameConfig.WORKSHOP_MENU_CARD_FONT,
			Color.WHITE, 0, Vector2.ZERO)
		hl.clip_text = true
		hl.size = hole.size
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hole.add_child(hl)
		hl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tx := image_pos.x + side + pad
	var lines := [
		[p.name, true],
		[WorkshopConfig.MENU_LEVEL % p.level, false],
		[p.effect, false],
		[WorkshopConfig.MENU_FITS % p.furgos, false],
	]
	var text_w := w - tx - pad
	for i in lines.size():
		var l := UiKit.label(lines[i][0], UiKit.fredoka(lines[i][1]), GameConfig.WORKSHOP_MENU_CARD_FONT,
			GameConfig.WORKSHOP_MENU_CARD_TEXT, 0, Vector2(tx, pad + i * side / lines.size()))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		l.custom_minimum_size = Vector2(text_w, 0)
		l.size = Vector2(text_w, side / lines.size())
		bg.add_child(l)
	var is_mounted: bool = Settings.mounted(p.category) == p.id
	var mount_rect := Rect2(x + pad, top + GameConfig.WORKSHOP_MENU_CARD_H - GameConfig.WORKSHOP_MENU_MOUNT_H - pad,
		w - pad * 2, GameConfig.WORKSHOP_MENU_MOUNT_H)
	var label := WorkshopConfig.MENU_MOUNTED if is_mounted else WorkshopConfig.MENU_MOUNT
	var color := GameConfig.WORKSHOP_DISABLED if is_mounted else MenuConfig.OPTION_SELECTED_COLOR
	_button(label, mount_rect, mount_selected, color, _card)


func mount_selected() -> void:
	var p: Dictionary = _pieces()[_piece]
	if Settings.mounted(p.category) == p.id:
		return
	Settings.mount_upgrade(p.id)
	_build_list()
	_select_piece(_piece)


func open_maps() -> void:
	if _maps_url != "":
		OS.shell_open(_maps_url)


func _unhandled_input(event: InputEvent) -> void:
	# La misma pulsación que abrió el menú no debe contar aquí.
	if Engine.get_process_frames() == _opened_frame:
		return
	if event.is_action_pressed("ui_cancel"):
		close()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_LEFT, KEY_A:
				_select_category(_category - 1)
			KEY_RIGHT, KEY_D:
				_select_category(_category + 1)
			KEY_UP, KEY_W:
				_select_piece(_piece - 1)
			KEY_DOWN, KEY_S:
				_select_piece(_piece + 1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				mount_selected()
			KEY_M:
				open_maps()
			KEY_ESCAPE, KEY_BACKSPACE:
				close()


func close() -> void:
	if is_queued_for_deletion():
		return
	closed.emit()
	queue_free()
