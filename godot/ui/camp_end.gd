class_name CampEnd
extends CanvasLayer
## Pantalla final de la acampada (distinta de la portada del menú): fondo de noche, hueco de la
## viñeta final hasta tener arte, una frase y, tras CampConfig.END_FIN_DELAY_S, «FIN» y el botón
## para volver al menú. Avisa con `finished` (toque, Enter o Esc cuando ya se ve el FIN).

signal finished

var who := ""
var _fin: Control
var _hole_text: Control
var _back: ColorRect
var _shown := false


static func create(player_name := "") -> CampEnd:
	var e := CampEnd.new()
	e.layer = CampConfig.LAYER
	e.process_mode = Node.PROCESS_MODE_ALWAYS
	e.who = player_name
	return e


func _ready() -> void:
	var visible := get_viewport().get_visible_rect().size
	var origin := Vector2(floorf((visible.x - GameConfig.GAME_WIDTH) / 2), 0)
	var bg := ColorRect.new()
	bg.color = CampConfig.END_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var hole := ColorRect.new()
	hole.color = CampConfig.END_IMAGE_COLOR
	hole.position = origin + CampConfig.END_IMAGE_RECT.position
	hole.size = CampConfig.END_IMAGE_RECT.size
	hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hole)
	var hl := UiKit.centered(CampConfig.END_IMAGE_TEXT, UiKit.fredoka(true), CampConfig.TEXT_SIZE + 1, Color.WHITE, 0,
		hole.size.y / 2, hole.size.x)
	hole.add_child(hl)
	_hole_text = hl
	var text := CampConfig.END_TEXT_NAMED % who if who != "" else CampConfig.END_TEXT
	add_child(UiKit.centered(text, UiKit.fredoka(), CampConfig.TEXT_SIZE + 1, Color.WHITE, GameConfig.WORKSHOP_OUTLINE,
		CampConfig.END_TEXT_Y, visible.x))
	_fin = UiKit.centered(CampConfig.END_FIN, UiKit.POPPINS_BOLD_ITALIC, CampConfig.END_FIN_SIZE, GameConfig.WORKSHOP_ACCENT,
		GameConfig.WORKSHOP_OUTLINE, CampConfig.END_IMAGE_RECT.get_center().y, visible.x)
	_fin.modulate.a = 0.0
	add_child(_fin)
	_back = UiKit.tap_box(self, CampConfig.END_BACK, Rect2(origin + CampConfig.END_BACK_RECT.position, CampConfig.END_BACK_RECT.size),
		_finish, GameConfig.WORKSHOP_MENU_PANEL, MenuConfig.OPTION_SELECTED_COLOR, CampConfig.TEXT_SIZE + 1)
	_back.visible = false
	var t := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_interval(CampConfig.END_FIN_DELAY_S)
	t.tween_callback(show_fin)


## Saca el FIN y el botón (lo llama el temporizador; las pruebas lo pueden llamar antes).
func show_fin() -> void:
	if _shown:
		return
	_shown = true
	_back.visible = true
	_hole_text.visible = false
	create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(_fin, "modulate:a", 1.0, CampConfig.END_FADE_S)


func _finish() -> void:
	if _shown:
		finished.emit()


func _unhandled_input(event: InputEvent) -> void:
	if _shown and event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
		_finish()
