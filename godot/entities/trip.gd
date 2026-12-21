class_name Trip
extends RefCounted
## Objetivos encadenados de la partida: salir de la ciudad -> a los pocos km, avería ->
## llegar al taller Karvans -> buscar el spot. Solo lleva la cuenta: la escena (world.gd)
## le avisa de lo que pasa y muestra el objetivo nuevo con `stage_changed`.

enum Stage { LEAVE_CITY, ROAD, WORKSHOP, SPOT, DONE }

signal stage_changed(stage: Stage)

var stage := Stage.LEAVE_CITY
## Km del viaje (Van.trip_km) al salir de la ciudad; -1 mientras no se ha salido.
var left_city_km := -1.0
## Avería que toca (clave de GameConfig.BREAKDOWNS). Vacía = al azar (las pruebas la fijan).
var forced_fault: StringName = &""

var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


## La furgo ha llegado a otro mapa: salir de la ciudad de inicio cumple el primer objetivo.
func entered_map(id: StringName, km: float) -> void:
	if stage == Stage.LEAVE_CITY and id != GameConfig.MAP_START:
		left_city_km = km
		_set_stage(Stage.ROAD)


## ¿Ya toca averiarse? A los BREAKDOWN_AFTER_KM de salir de la ciudad.
func breakdown_due(km: float) -> bool:
	return stage == Stage.ROAD and km - left_city_km >= GameConfig.BREAKDOWN_AFTER_KM


## Elige la avería (al azar entre GameConfig.BREAKDOWNS, salvo que esté fijada).
func pick_fault() -> StringName:
	if forced_fault != &"":
		return forced_fault
	var kinds: Array = GameConfig.BREAKDOWNS.keys()
	return kinds[_rng.randi_range(0, kinds.size() - 1)]


## Se ha averiado: el objetivo pasa a ser el taller.
func broke_down() -> void:
	if stage == Stage.ROAD:
		_set_stage(Stage.WORKSHOP)


## Sale del taller con la furgo arreglada: toca buscar el spot.
func repaired() -> void:
	if stage == Stage.WORKSHOP:
		_set_stage(Stage.SPOT)


## La furgo ha entrado en el spot. Devuelve true si con eso se acaba la partida.
func reached_spot() -> bool:
	if stage != Stage.SPOT:
		return false
	_set_stage(Stage.DONE)
	return true


## Texto del objetivo de la etapa actual (`who` = nombre del jugador, puede ir vacío).
func objective_text(who := "") -> String:
	match stage:
		Stage.LEAVE_CITY:
			return GameConfig.OBJECTIVE_TEXT_NAMED % who if who != "" else GameConfig.OBJECTIVE_TEXT
		Stage.ROAD:
			return GameConfig.OBJECTIVE_ROAD
		Stage.WORKSHOP:
			return GameConfig.OBJECTIVE_WORKSHOP
		Stage.SPOT:
			return GameConfig.OBJECTIVE_SPOT
	return ""


func _set_stage(s: Stage) -> void:
	stage = s
	stage_changed.emit(s)
