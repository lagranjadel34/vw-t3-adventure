class_name CampScreen
extends CanvasLayer
## Puzzle de calzos del spot: la furgo vista desde arriba con sus 4 ruedas y dos niveles de
## burbuja (de lado y de frente). Se toca un calzo de la bandeja y luego una rueda (o se arrastra);
## tocar una rueda sin calzo elegido quita el de arriba. A los CampConfig.HINT_AFTER_S sale una
## pista. Nivelada → botón «Acampar» y señal `leveled`. Lógica en entities/camp_leveling.gd.
## Teclado: 1-4 elige calzo, Q/E/Z/C rueda (del. izq., del. der., tras. izq., tras. der.),
## Retroceso quita todo, Enter acampa.

signal leveled

const KEY_WHEELS := {KEY_Q: &"fl", KEY_E: &"fr", KEY_Z: &"rl", KEY_C: &"rr"}

var camp: CampLeveling
var _selected := 0 # altura del calzo elegido (0 = ninguno)
var _dragging := false
var _elapsed := 0.0
var _wheels := {} # rueda -> ColorRect
var _wheel_labels := {}
var _tray: Array[ColorRect] = []
var _status: Label
var _action: ColorRect
var _levels: Control
var _origin := Vector2.ZERO


static func create(leveling: CampLeveling) -> CampScreen:
	var s := CampScreen.new()
	s.layer = CampConfig.LAYER
	s.process_mode = Node.PROCESS_MODE_ALWAYS
	s.camp = leveling
	return s


func _ready() -> void:
	var visible := get_viewport().get_visible_rect().size
	_origin = Vector2(floorf((visible.x - GameConfig.GAME_WIDTH) / 2), 0)
	var bg := ColorRect.new()
	bg.color = GameConfig.WORKSHOP_DIM
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	add_child(UiKit.centered(CampConfig.TITLE, UiKit.POPPINS_BOLD_ITALIC, CampConfig.TITLE_SIZE,
		GameConfig.WORKSHOP_ACCENT, GameConfig.WORKSHOP_OUTLINE, CampConfig.TITLE_Y, visible.x))
	add_child(UiKit.centered(CampConfig.HELP, UiKit.fredoka(), CampConfig.TEXT_SIZE, Color.WHITE,
		GameConfig.WORKSHOP_OUTLINE, CampConfig.HELP_Y, visible.x))

	var van := ColorRect.new()
	van.color = CampConfig.VAN_COLOR
	van.position = _origin + CampConfig.VAN_RECT.position + Vector2(CampConfig.WHEEL_SIZE.x / 4, 0)
	van.size = CampConfig.VAN_RECT.size - Vector2(CampConfig.WHEEL_SIZE.x / 2, 0)
	van.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(van)
	var r := CampConfig.VAN_RECT
	var w := CampConfig.WHEEL_SIZE
	var corners := {
		&"fl": r.position,
		&"fr": Vector2(r.end.x - w.x, r.position.y),
		&"rl": Vector2(r.position.x, r.end.y - w.y),
		&"rr": r.end - w,
	}
	for wheel: StringName in CampLeveling.WHEELS:
		var box := UiKit.tap_box(self, "", Rect2(_origin + corners[wheel], w), _tap_wheel.bind(wheel),
			CampConfig.WHEEL_COLOR, Color.WHITE, CampConfig.TEXT_SIZE)
		_wheels[wheel] = box
		_wheel_labels[wheel] = box.get_child(0)

	_levels = Control.new()
	_levels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_levels.position = _origin
	_levels.size = Vector2(GameConfig.GAME_WIDTH, GameConfig.GAME_HEIGHT)
	_levels.draw.connect(_draw_levels)
	add_child(_levels)
	for pair: Array in [[CampConfig.LEVEL_ROLL_RECT, CampConfig.LEVEL_ROLL_LABEL], [CampConfig.LEVEL_PITCH_RECT, CampConfig.LEVEL_PITCH_LABEL]]:
		var rect: Rect2 = pair[0]
		add_child(UiKit.label(pair[1], UiKit.fredoka(true), CampConfig.TEXT_SIZE, Color.WHITE, GameConfig.WORKSHOP_OUTLINE,
			_origin + rect.position - Vector2(0, CampConfig.TEXT_SIZE + 2)))

	_status = UiKit.label("", UiKit.fredoka(true), CampConfig.TEXT_SIZE, Color.WHITE, GameConfig.WORKSHOP_OUTLINE, Vector2.ZERO)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.position = _origin + Vector2(CampConfig.LEVEL_ROLL_RECT.position.x, CampConfig.STATUS_Y - CampConfig.TEXT_SIZE)
	_status.custom_minimum_size = Vector2(CampConfig.LEVEL_ROLL_RECT.size.x, 0)
	_status.size = Vector2(CampConfig.LEVEL_ROLL_RECT.size.x, CampConfig.TEXT_SIZE * 3)
	add_child(_status)

	for i in GameConfig.CAMP_PIECES_CM.size():
		var size: int = GameConfig.CAMP_PIECES_CM[i]
		var pos := Vector2(CampConfig.TRAY_X + i * (CampConfig.TRAY_SLOT.x + CampConfig.TRAY_GAP), CampConfig.TRAY_Y)
		_tray.append(UiKit.tap_box(self, "", Rect2(_origin + pos, CampConfig.TRAY_SLOT), _tap_piece.bind(size),
			CampConfig.BUTTON_COLOR, CampConfig.PIECE_COLOR, CampConfig.TEXT_SIZE + 1))
	_action = UiKit.tap_box(self, CampConfig.RESET, Rect2(_origin + CampConfig.ACTION_RECT.position, CampConfig.ACTION_RECT.size),
		_on_action, CampConfig.BUTTON_COLOR, Color.WHITE, CampConfig.TEXT_SIZE + 1)
	_refresh()


func _process(delta: float) -> void:
	var before := _elapsed < CampConfig.HINT_AFTER_S
	_elapsed += delta
	if before and _elapsed >= CampConfig.HINT_AFTER_S:
		_refresh()


func _tap_piece(size: int) -> void:
	_selected = 0 if _selected == size else size
	_dragging = _selected != 0
	_refresh()


func _tap_wheel(wheel: StringName) -> void:
	if _selected > 0:
		put(wheel, _selected)
	else:
		take(wheel)


## Pone un calzo bajo la rueda (falso si no quedan de esa altura).
func put(wheel: StringName, size: int) -> bool:
	var ok := camp.put(wheel, size)
	if camp.stock.get(size, 0) <= 0:
		_selected = 0
	_refresh()
	return ok


func take(wheel: StringName) -> bool:
	var ok := camp.take(wheel)
	_refresh()
	return ok


func _on_action() -> void:
	if camp.is_level():
		leveled.emit()
		return
	for wheel: StringName in CampLeveling.WHEELS:
		while camp.take(wheel):
			pass
	_selected = 0
	_refresh()


## Pista: la rueda que más se aparta de la media (más baja = más calzo; más alta = menos).
func hint_text() -> String:
	var mean := 0.0
	for wheel: StringName in CampLeveling.WHEELS:
		mean += camp.height(wheel)
	mean /= CampLeveling.WHEELS.size()
	var worst: StringName = CampLeveling.WHEELS[0]
	for wheel: StringName in CampLeveling.WHEELS:
		if absf(camp.height(wheel) - mean) > absf(camp.height(worst) - mean):
			worst = wheel
	var fmt := CampConfig.HINT_LOW if camp.height(worst) < mean else CampConfig.HINT_HIGH
	return fmt % CampConfig.WHEEL_NAMES[worst]


func _refresh() -> void:
	for wheel: StringName in CampLeveling.WHEELS:
		var stack: Array = camp.stacks[wheel]
		var pieces := "—" if stack.is_empty() else "+".join(stack.map(func(p: int) -> String: return str(p)))
		_wheel_labels[wheel].text = "%s\n%s\n%s" % [CampConfig.WHEEL_SHORT[wheel], pieces,
			CampConfig.GROUND_TEXT % roundi(GameConfig.CAMP_GROUND_CM[wheel])]
		_wheels[wheel].color = CampConfig.WHEEL_SELECTED if not stack.is_empty() else CampConfig.WHEEL_COLOR
	for i in _tray.size():
		var size: int = GameConfig.CAMP_PIECES_CM[i]
		(_tray[i].get_child(0) as Label).text = CampConfig.PIECE_TEXT % [size, camp.stock.get(size, 0)]
		_tray[i].color = CampConfig.BUTTON_ON if size == _selected else CampConfig.BUTTON_COLOR
	var level := camp.is_level()
	(_action.get_child(0) as Label).text = CampConfig.CAMP if level else CampConfig.RESET
	_action.color = CampConfig.LEVEL_OK_COLOR.darkened(0.4) if level else CampConfig.BUTTON_COLOR
	if level:
		_status.text = CampConfig.LEVEL_OK
		_status.add_theme_color_override("font_color", CampConfig.LEVEL_OK_COLOR)
	else:
		_status.text = hint_text() if _elapsed >= CampConfig.HINT_AFTER_S else ""
		_status.add_theme_color_override("font_color", Color.WHITE)
	_levels.queue_redraw()


## Dos tubos con su burbuja: la burbuja se va hacia el lado alto, como en uno de verdad.
func _draw_levels() -> void:
	var ok := camp.is_level()
	# De lado: + = cae a la derecha → la burbuja va a la izquierda.
	_draw_tube(CampConfig.LEVEL_ROLL_RECT, -camp.roll(), ok)
	# De frente (izquierda = delante): + = morro abajo → la burbuja va atrás (derecha).
	_draw_tube(CampConfig.LEVEL_PITCH_RECT, camp.pitch(), ok)


func _draw_tube(rect: Rect2, cm: float, ok: bool) -> void:
	_levels.draw_rect(rect, CampConfig.LEVEL_OK_COLOR if ok else CampConfig.LEVEL_TUBE)
	var c := rect.get_center()
	var half := rect.size.x / 2 - CampConfig.BUBBLE_RADIUS - 1
	var mark := CampConfig.BUBBLE_RADIUS + 1
	_levels.draw_line(c + Vector2(-mark, -rect.size.y / 2), c + Vector2(-mark, rect.size.y / 2), CampConfig.LEVEL_MARK, 1.0)
	_levels.draw_line(c + Vector2(mark, -rect.size.y / 2), c + Vector2(mark, rect.size.y / 2), CampConfig.LEVEL_MARK, 1.0)
	var x := clampf(cm / CampConfig.BUBBLE_CM_FULL, -1.0, 1.0) * half
	_levels.draw_circle(c + Vector2(x, 0), CampConfig.BUBBLE_RADIUS, CampConfig.LEVEL_BUBBLE)


func _input(event: InputEvent) -> void:
	# Arrastrar: soltar el calzo encima de una rueda lo pone.
	if _dragging and event is InputEventMouseButton and not event.pressed:
		_dragging = false
		for wheel: StringName in CampLeveling.WHEELS:
			var box: ColorRect = _wheels[wheel]
			if box.get_global_rect().has_point(box.get_global_mouse_position()):
				put(wheel, _selected)
				get_viewport().set_input_as_handled()
				return


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var key: int = event.physical_keycode
	if key >= KEY_1 and key < KEY_1 + GameConfig.CAMP_PIECES_CM.size():
		_tap_piece(GameConfig.CAMP_PIECES_CM[key - KEY_1])
	elif KEY_WHEELS.has(key):
		_tap_wheel(KEY_WHEELS[key])
	elif key == KEY_BACKSPACE and not camp.is_level():
		_on_action()
	elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and camp.is_level():
		_on_action()
