extends SceneTree
## Pantalla de calzos: poner y quitar tocando, burbujas, pista a los 30 s, «Acampar» al nivelar,
## calzos extra del taller y pantalla final con FIN.
## godot --headless --path godot -s res://tests/camp_screen_test.gd

var _fails := 0
var _frame := 0
var _screen: Node
var _end: Node
var _leveled := false
var _finished := false


func _check(cond: bool, what: String) -> void:
	if not cond:
		_fails += 1
		push_error("FALLA: " + what)


func _initialize() -> void:
	_check(CampLeveling.for_calzos("calzos_completo").stock[13] == GameConfig.CAMP_PIECES_PER_SIZE + WorkshopConfig.CALZOS_EXTRA_PER_SIZE,
		"con el juego completo hay un calzo más de cada")
	_screen = load("res://ui/camp_screen.gd").create(CampLeveling.for_calzos("calzos_serie"))
	_screen.leveled.connect(func() -> void: _leveled = true)
	root.add_child(_screen)


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 2:
		_check(_screen._status.text == "", "sin pista al empezar")
		# Tocar el calzo de 7 y luego la rueda delantera izquierda.
		_screen._tap_piece(7)
		_screen._tap_wheel(&"fl")
		_check(_screen.camp.stacks[&"fl"] == [7], "tocar calzo y rueda lo pone")
		_screen._tap_piece(7) # deselecciona
		_screen._tap_wheel(&"fl")
		_check(_screen.camp.stacks[&"fl"].is_empty(), "tocar la rueda sin calzo elegido lo quita")
		_screen._elapsed = CampConfig.HINT_AFTER_S
		_screen._refresh()
		_check(_screen._status.text.begins_with("Pista"), "a los 30 s sale la pista: %s" % _screen._status.text)
		_screen._on_action()
		_check(not _leveled, "«Quitar todo» no acampa sin nivelar")
		for put: Array in [[&"fl", 10], [&"fr", 4], [&"rl", 13], [&"rr", 7]]:
			_check(_screen.put(put[0], put[1]), "pone %d cm en %s" % [put[1], put[0]])
		_check(_screen.camp.is_level(), "un calzo por rueda nivela la furgo")
		_check(absf(_screen.camp.roll()) < 0.01 and absf(_screen.camp.pitch()) < 0.01, "burbujas en el centro")
		_check((_screen._action.get_child(0) as Label).text == CampConfig.CAMP, "el botón pasa a «Acampar»")
		for w: ColorRect in _screen._wheels.values():
			_check(w.size.y >= GameConfig.TAP_MIN_HEIGHT, "rueda con zona de toque grande")
		for t: ColorRect in _screen._tray:
			_check(t.size.y >= GameConfig.TAP_MIN_HEIGHT, "calzo con zona de toque grande")
		_screen._on_action()
		_check(_leveled, "nivelada y «Acampar» avisa")
		_screen.queue_free()
		_end = load("res://ui/camp_end.gd").create("Prueba")
		_end.finished.connect(func() -> void: _finished = true)
		root.add_child(_end)
	if _frame == 4:
		_end._finish()
		_check(not _finished, "no se sale antes de que salga el FIN")
		_end.show_fin()
		_check(_end._back.visible, "con el FIN sale el botón de volver")
		_end._finish()
		_check(_finished, "«Volver al menú» avisa")
		print("camp_screen_test: %d fallos" % _fails)
		quit(1 if _fails > 0 else 0)
	return false
