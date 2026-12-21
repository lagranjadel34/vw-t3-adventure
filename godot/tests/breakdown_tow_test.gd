extends SceneTree
## Cadena completa en el mapa (scenes/world.gd): ya fuera de la ciudad, a los km de la
## avería sale el panel (juego en pausa); «Llamar a la grúa» lleva la furgo a Karvans (en
## Sevilla) con el taller abierto y arreglada; al salir, el objetivo es el spot y al llegar
## al spot sale el panel del final.
## godot --headless --path godot -s res://tests/breakdown_tow_test.gd

var world: Node
var van: Van
var frame := 0
var step := 0
var step_frame := 0


func _initialize() -> void:
	world = load("res://scenes/world.tscn").instantiate()
	root.add_child(world)
	van = world.get_node("Van")
	world.ready.connect(_place)


func _place() -> void:
	# Como si ya hubiera salido de la ciudad hace los km de la avería.
	world.trip.forced_fault = &"pinchazo"
	world.trip.entered_map(&"bosque", van.trip_km - GameConfig.BREAKDOWN_AFTER_KM)


func _next() -> void:
	step += 1
	step_frame = frame


func _process(_delta: float) -> bool:
	frame += 1
	match step:
		0:
			if world._panel:
				if not paused:
					push_error("El panel de la avería no pausa el juego")
				if van.fault != &"pinchazo":
					push_error("La furgo no está pinchada: %s" % van.fault)
				if world.trip.stage != Trip.Stage.WORKSHOP:
					push_error("Averiada, el objetivo no es el taller")
				print("Avería en el frame %d" % frame)
				# Opciones del pinchazo: [rueda, grua] -> grúa.
				world._panel.choose(GameConfig.BREAKDOWNS[&"pinchazo"].options.find(&"grua"))
				_next()
		1:
			if frame == step_frame + 2:
				if world.map_id != GameConfig.TOW_MAP:
					push_error("La grúa no ha llevado la furgo a %s (está en %s)" % [GameConfig.TOW_MAP, world.map_id])
				if world._workshop_menu == null:
					push_error("La grúa no abre el taller")
				if van.fault != &"":
					push_error("En Karvans no han arreglado la avería")
				print("Grúa: en %s, taller abierto" % world.map_id)
				world._workshop_menu.close()
				_next()
		2:
			if frame == step_frame + 2:
				if paused:
					push_error("Al salir del taller el juego sigue en pausa")
				if world.trip.stage != Trip.Stage.SPOT:
					push_error("Al salir arreglada el objetivo no es el spot")
				# Directos al spot del bosque.
				world._load_map(&"bosque")
				var spot: Dictionary = world._map.find_object("spot_acampada")
				van.global_position = Vector2(spot.x + spot.width / 2.0, spot.y + spot.height / 2.0)
				van.velocity = Vector2.ZERO
				_next()
		3:
			if world._panel:
				if world.trip.stage != Trip.Stage.DONE:
					push_error("En el spot la partida no termina")
				print("Spot encontrado en el frame %d" % frame)
				# Como tocar «Poner calzos».
				world._panel.choose(0)
				if world._camp == null:
					push_error("Al elegir «Poner calzos» no sale el puzzle")
					return true
				# Solución de un calzo por rueda con el terreno de GameConfig.
				for put: Array in [[&"fl", 10], [&"fr", 4], [&"rl", 13], [&"rr", 7]]:
					world._camp.put(put[0], put[1])
				if not world._camp.camp.is_level():
					push_error("La solución no nivela la furgo")
				world._camp._on_action()
				if world._camp_end == null:
					push_error("Nivelada y «Acampar»: no sale la pantalla final")
					return true
				world._camp_end.show_fin()
				print("Calzos puestos y pantalla final con FIN en el frame %d" % frame)
				return true
			if frame > step_frame + 120:
				push_error("En el spot no sale el panel del final")
				return true
	if frame > 900:
		push_error("La cadena se ha quedado en el paso %d" % step)
		return true
	return false
