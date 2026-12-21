class_name StoryPanel
extends CanvasLayer
## Panel de historia con el juego en pausa: título, hueco de la viñeta (hasta que haya arte),
## un texto corto y opciones. Lo usan la avería, la grúa y el spot. Avisa con `picked`.

signal picked(index: int)

var _title := ""
var _text := ""
var _options: Array = []
var _rows := OptionRows.new()
var _done := false
var _opened_frame := 0


static func create(title: String, text: String, options: Array) -> StoryPanel:
	var panel := StoryPanel.new()
	panel.layer = GameConfig.STORY_PANEL_LAYER
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	panel._title = title
	panel._text = text
	panel._options = options
	return panel


func _ready() -> void:
	_opened_frame = Engine.get_process_frames()
	var dim := ColorRect.new()
	dim.color = GameConfig.WORKSHOP_DIM
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	# Centrado en lo que se ve (en móviles anchos la pantalla mide más de 320).
	var cx := get_viewport().get_visible_rect().size.x / 2
	add_child(UiKit.label(_title, UiKit.POPPINS_BOLD_ITALIC, GameConfig.WORKSHOP_TITLE_SIZE, GameConfig.WORKSHOP_ACCENT,
		GameConfig.WORKSHOP_OUTLINE, Vector2(cx, GameConfig.WORKSHOP_TITLE_Y), Vector2(0.5, 0.5)))

	# Hueco de la viñeta: se cambia por la imagen cuando llegue el arte.
	var frame := ColorRect.new()
	frame.color = GameConfig.WORKSHOP_PHOTO_COLOR
	frame.size = GameConfig.WORKSHOP_PHOTO_SIZE
	frame.position = Vector2(cx - frame.size.x / 2, GameConfig.WORKSHOP_PHOTO_TOP)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	add_child(UiKit.label(GameConfig.STORY_PANEL_PLACEHOLDER, UiKit.fredoka(), GameConfig.WORKSHOP_TEXT_SIZE, Color.WHITE,
		GameConfig.WORKSHOP_OUTLINE, Vector2(cx, GameConfig.WORKSHOP_PHOTO_TOP + frame.size.y / 2), Vector2(0.5, 0.5)))

	var text := UiKit.label(_text, UiKit.fredoka(true), GameConfig.WORKSHOP_TEXT_SIZE, Color.WHITE,
		GameConfig.WORKSHOP_OUTLINE, Vector2(cx, GameConfig.WORKSHOP_QUESTION_Y), Vector2(0.5, 0.5))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(text)

	for i in _options.size():
		_rows.add(self, _options[i], Vector2(cx, GameConfig.WORKSHOP_ENTRY_ROW_Y + i * GameConfig.WORKSHOP_ROW_SPACING))
	_rows.picked.connect(choose)


## Elige una opción (teclado, toque o prueba). Solo cuenta la primera.
func choose(index: int) -> void:
	if _done:
		return
	_done = true
	picked.emit(index)
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	# La misma pulsación que abrió el panel no debe contar aquí.
	if Engine.get_process_frames() == _opened_frame:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_UP, KEY_W:
				_rows.move(-1)
			KEY_DOWN, KEY_S:
				_rows.move(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_rows.activate()
