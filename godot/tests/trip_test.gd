extends SceneTree
## Objetivos encadenados (entities/trip.gd), sin mapa: salir de la ciudad -> avería a los
## BREAKDOWN_AFTER_KM -> taller -> spot. Cada paso avisa con stage_changed.
## godot --headless --path godot -s res://tests/trip_test.gd


func _initialize() -> void:
	var trip := Trip.new()
	var seen: Array = []
	trip.stage_changed.connect(func(s: Trip.Stage) -> void: seen.append(s))

	_check(trip.stage == Trip.Stage.LEAVE_CITY, "Empieza con «sal de la ciudad»")
	_check(trip.objective_text("Tester").begins_with("Tester"), "El primer objetivo saluda con el nombre")
	_check(not trip.reached_spot(), "El spot no cuenta antes de tiempo")
	_check(not trip.breakdown_due(100.0), "Sin salir de la ciudad no hay avería")

	# Moverse por Sevilla no cumple nada; llegar al bosque sí.
	trip.entered_map(GameConfig.MAP_START, 1.0)
	_check(trip.stage == Trip.Stage.LEAVE_CITY, "Seguir en la ciudad no cumple el objetivo")
	trip.entered_map(&"bosque", 2.0)
	_check(trip.stage == Trip.Stage.ROAD, "Al salir de la ciudad sigue la carretera")
	_check(is_equal_approx(trip.left_city_km, 2.0), "Apunta los km al salir")

	# La avería salta justo a los BREAKDOWN_AFTER_KM.
	_check(not trip.breakdown_due(2.0 + GameConfig.BREAKDOWN_AFTER_KM * 0.9), "Antes de tiempo no hay avería")
	_check(trip.breakdown_due(2.0 + GameConfig.BREAKDOWN_AFTER_KM + 0.001), "A los km previstos toca avería")

	trip.forced_fault = &"motor"
	_check(trip.pick_fault() == &"motor", "Se puede fijar la avería")
	trip.forced_fault = &""
	_check(GameConfig.BREAKDOWNS.has(trip.pick_fault()), "Al azar sale una avería que existe")

	trip.repaired()
	_check(trip.stage == Trip.Stage.ROAD, "Sin avería, pasar por el taller no cambia el objetivo")
	trip.broke_down()
	_check(trip.stage == Trip.Stage.WORKSHOP, "Averiada: busca el taller")
	_check(trip.objective_text() == GameConfig.OBJECTIVE_WORKSHOP, "Texto del objetivo del taller")
	_check(not trip.breakdown_due(1000.0), "Solo una avería por partida")
	_check(not trip.reached_spot(), "Averiada, el spot no acaba la partida")

	trip.repaired()
	_check(trip.stage == Trip.Stage.SPOT, "Arreglada: busca el spot")
	_check(trip.reached_spot(), "Llegar al spot acaba la partida")
	_check(trip.stage == Trip.Stage.DONE, "Partida terminada")
	_check(seen == [Trip.Stage.ROAD, Trip.Stage.WORKSHOP, Trip.Stage.SPOT, Trip.Stage.DONE], "Avisa de cada etapa una vez: %s" % [seen])
	print("Objetivos encadenados: OK")
	quit()


func _check(ok: bool, what: String) -> void:
	if not ok:
		push_error("Falla: " + what)
