extends Node2D
## Escena de juego: mapa (Sevilla o el bosque, se pasa por la A-4), la T3, cámara y HUD.
## Lleva los objetivos encadenados (entities/trip.gd): salir -> avería -> Karvans -> spot.

const MENU_SCENE := "res://scenes/menu.tscn"

@onready var _van: Van = $Van
@onready var _camera: Camera2D = $Camera
@onready var _hud: Hud = $Hud
@onready var _map_root: Node2D = $Map

var _van_sound := VanSound.new()
var _soundscape := Soundscape.new()
## Mapa en el que está la furgo (clave de GameConfig.MAPS).
var map_id: StringName
var _map_def: Dictionary
var _map: TiledMap
var _city: CityView
var _street: StreetProps
var _traffic: Traffic
# Salida de la ciudad: cuanto más cerca, más campo suena.
var _exit: Variant
# Zonas que llevan a otro mapa: [{rect: Rect2, link: Dictionary}].
var _exits: Array = []
# Talleres del mapa: [{name, rect: Rect2, exit: Vector2}].
var _workshops: Array = []
var _workshop_entry: WorkshopEntry
var _workshop_menu: WorkshopMenu
## Spot: puzzle de calzos y pantalla final.
var _camp: CampScreen
var _camp_end: CampEnd
# Taller del que se ha salido con "Seguir de largo": no vuelve a preguntar hasta salir del portón.
var _workshop_skipped := ""
var _fade := ColorRect.new()
# Pantalla de paso al campo en curso (el juego está en pausa mientras dura).
var _transition: MapTransition
# Cabeceo de la cámara al cambiar de marcha (px de mundo), decae solo.
var _shift_kick := Vector2.ZERO
## Objetivos de la partida.
var trip := Trip.new()
# Spots de acampada del mapa (zonas Rect2).
var _spots: Array[Rect2] = []
# Panel de historia abierto (avería, grúa, spot): el juego está en pausa.
var _panel: StoryPanel
var _objective_box: ObjectiveBox


func _ready() -> void:
	var tint := CanvasModulate.new()
	tint.color = GameConfig.WORLD_TINT
	add_child(tint)
	_hud.add_gear_lever(_van.gearbox)
	_van.gearbox.shifted.connect(_on_shifted)
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = GameConfig.MAP_FADE_LAYER
	_fade.color = GameConfig.MAP_FADE_COLOR
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	fade_layer.add_child(_fade)
	add_child(fade_layer)

	_apply_upgrades()
	_load_map(GameConfig.MAP_START)
	var start: Variant = _map_def.get("start_tile")
	if start != null:
		_van.global_position = (start as Vector2) * GameConfig.TILE_SIZE
		_van.rotation = deg_to_rad(_map_def.start_rot_deg)
	else:
		var spawn: Variant = _map.find_object(GameConfig.MAP_SPAWN)
		if spawn:
			_van.global_position = Vector2(spawn.x, spawn.y)
	_hud.odometer.set_km(GameConfig.ODOMETER_START_KM + _van.trip_km)
	_camera.zoom = Vector2.ONE * GameConfig.CAMERA_ZOOM_STOPPED
	_snap_camera()

	_soundscape.countryside = _countryside()
	add_child(_soundscape)
	add_child(_van_sound)
	_van_sound.setup(_van)
	_van.stranded_now.connect(_on_stranded)
	trip.stage_changed.connect(_on_stage_changed)
	# Al empezar, qué hay que hacer.
	_show_objective()



## Cambia el mapa cargado (suelo, edificios/árboles, sombras, rótulos, salidas).
func _load_map(id: StringName) -> void:
	map_id = id
	_map_def = GameConfig.MAPS[id]
	for child in _map_root.get_children():
		child.queue_free()
	for node: Node in [_city, _street, _traffic]:
		if node:
			node.queue_free()
	_map = TiledMap.load_json(
		_map_def.json,
		load(_map_def.tileset),
		GameConfig.MAP_GROUND_LAYER,
		GameConfig.MAP_OBJECTS_LAYER,
		GameConfig.MAP_COLLIDES_PROPERTY,
	)
	_map_root.add_child(_map.ground)
	_map_root.add_child(RoadMarkings.create(_map))
	# Edificios y árboles con perspectiva de cámara cenital (estilo GTA 1).
	_city = CityView.create(_map)
	_city.z_index = GameConfig.CITY_Z
	add_child(_city)
	# Sombras sobre el suelo y bajo la furgo.
	_map_root.add_child(_city.shadows)
	# Vida en la calle: peatones (bajo la furgo), semáforos y farolas (altos) y tráfico.
	_street = StreetProps.create(_map)
	_street.z_index = GameConfig.STREET_Z
	add_child(_street)
	_map_root.add_child(Pedestrians.create(_map, _van, _street))
	_traffic = Traffic.create(_map, _van, _street)
	add_child(_traffic)
	for o: Dictionary in _map.objects:
		if o.type == GameConfig.MAP_LABEL_TYPE:
			_map_root.add_child(_make_label(o.name, Vector2(o.x, o.y)))

	_exit = _map.find_object(_map_def.ambient_exit) if _map_def.ambient_exit != "" else null
	_exits.clear()
	for exit_name: String in _map_def.exits:
		var o: Variant = _map.find_object(exit_name)
		if o:
			_exits.append({"rect": Rect2(o.x, o.y, o.width, o.height), "link": _map_def.exits[exit_name]})

	_workshops.clear()
	for o: Dictionary in _map.objects:
		if o.type == GameConfig.MAP_WORKSHOP_TYPE:
			var out: Variant = _map.find_object(o.name + GameConfig.MAP_WORKSHOP_EXIT_SUFFIX)
			_workshops.append({"name": o.name, "rect": Rect2(o.x, o.y, o.width, o.height), "exit": Vector2(out.x, out.y) if out else Vector2(o.x, o.y)})

	_spots.clear()
	for o: Dictionary in _map.objects:
		if o.type == GameConfig.MAP_SPOT_TYPE:
			_spots.append(Rect2(o.x, o.y, o.width, o.height))

	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = int(_map.size_px.x)
	_camera.limit_bottom = int(_map.size_px.y)


## La furgo llega al portón: juego en pausa y popup "¿Entrar?".
func _check_workshops() -> void:
	if _workshop_entry or _workshop_menu:
		return
	for w: Dictionary in _workshops:
		var inside := (w.rect as Rect2).has_point(_van.global_position)
		if w.name == _workshop_skipped:
			if not inside:
				_workshop_skipped = ""
			continue
		if inside:
			_ask_workshop(w)
			return


func _ask_workshop(w: Dictionary) -> void:
	_van.velocity = Vector2.ZERO
	get_tree().paused = true
	_workshop_entry = WorkshopEntry.create(GameConfig.WORKSHOP_NAMES.get(w.name, w.name))
	_workshop_entry.confirmed.connect(_on_workshop_entry_confirmed.bind(w))
	_workshop_entry.declined.connect(_on_workshop_entry_declined.bind(w))
	add_child(_workshop_entry)


func _on_workshop_entry_confirmed(w: Dictionary) -> void:
	_workshop_entry = null
	# Karvans lo arregla todo: avería y chapa.
	var was_broken := _van.fault != &"" or _van.damage_level > 0
	_van.repair()
	_workshop_menu = WorkshopMenu.create(GameConfig.WORKSHOP_NAMES.get(w.name, w.name),
		GameConfig.WORKSHOP_MAPS_URLS.get(w.name, ""), was_broken)
	_workshop_menu.closed.connect(_leave_workshop.bind(w))
	add_child(_workshop_menu)


## Lo montado en el taller (Settings) se nota en la furgo.
func _apply_upgrades() -> void:
	var all_terrain := Settings.mounted("ruedas") == "neumaticos_all_terrain"
	_van.offroad_grip_bonus = WorkshopConfig.ALL_TERRAIN_OFFROAD_GRIP if all_terrain else 0.0


func _on_workshop_entry_declined(w: Dictionary) -> void:
	_workshop_entry = null
	_workshop_skipped = w.name
	get_tree().paused = false


## Al salir del taller la furgo espera en el carril, parada y mirando a la calle.
func _leave_workshop(w: Dictionary) -> void:
	get_tree().paused = false
	_workshop_menu = null
	_apply_upgrades()
	_van.global_position = w.exit
	_van.rotation = deg_to_rad(GameConfig.WORKSHOP_EXIT_ROT_DEG)
	_van.velocity = Vector2.ZERO
	_snap_camera()
	# Si venía averiada, sale arreglada: toca buscar el spot.
	trip.repaired()


## Al entrar en una salida, la furgo aparece en el otro mapa con la misma velocidad.
## De la ciudad al campo, antes pasa la pantalla de la furgo alejándose por la carretera.
func _travel(link: Dictionary) -> void:
	if link.get("transition", false):
		get_tree().paused = true
		_transition = MapTransition.create()
		_transition.covered.connect(_arrive.bind(link, _van.speed))
		_transition.finished.connect(_on_transition_finished)
		add_child(_transition)
		return
	_arrive(link, _van.speed)
	_fade_in()


func _on_transition_finished() -> void:
	_transition = null
	get_tree().paused = false


func _arrive(link: Dictionary, spd: float) -> void:
	_load_map(link.to)
	var at: Variant = _map.find_object(link.at)
	var pos := Vector2(at.x + at.width / 2.0, at.y + at.height / 2.0) if at else _map.size_px / 2
	_van.global_position = pos + (link.offset_tiles as Vector2) * GameConfig.TILE_SIZE
	_van.rotation = deg_to_rad(link.rot_deg)
	_van.velocity = Vector2.from_angle(_van.rotation - PI / 2) * spd
	_snap_camera()
	trip.entered_map(map_id, _van.trip_km)


func _fade_in() -> void:
	_fade.modulate.a = 1.0
	# Sigue aunque el juego esté en pausa (la grúa abre el taller nada más llegar).
	create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(_fade, "modulate:a", 0.0, GameConfig.MAP_FADE_S)


func _snap_camera() -> void:
	_camera.global_position = _van.front
	_camera.reset_smoothing()


func _notification(what: int) -> void:
	# Botón "atrás" de Android: vuelve al menú.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().paused = false
		get_tree().change_scene_to_file(MENU_SCENE)


## Cada cambio da un cabeceo a la cámara y una vibración corta en el móvil.
func _on_shifted(from_gear: int, to_gear: int) -> void:
	var dir := -1.0 if to_gear > from_gear else 1.0
	_shift_kick = _van.heading * dir * GameConfig.GEAR_KICK_PX
	Input.vibrate_handheld(GameConfig.GEAR_VIBRATE_MS)


func _physics_process(_delta: float) -> void:
	_check_workshops()
	_check_trip()
	_van.surface = GameConfig.SURFACES.get(_map.type_at(_van.global_position), GameConfig.SURFACE_ROAD)
	# Joystick = volante; la potencia sale solo de los pedales (pantalla o W/S).
	_hud.update_pedals(_van.gas_key, _van.brake_key)
	_van.steer_input = _hud.steer
	_van.gas_input = _hud.gas.pressed
	_van.brake_input = _hud.brake.pressed


func _process(delta: float) -> void:
	_shift_kick = _shift_kick.lerp(Vector2.ZERO, 1.0 - exp(-GameConfig.GEAR_KICK_DECAY * delta))
	_camera.offset = _shift_kick
	# La cámara sigue al eje delantero, así en pantalla se ve el giro sobre el morro.
	_camera.global_position = _van.front
	_hud.odometer.set_km(GameConfig.ODOMETER_START_KM + _van.trip_km)
	_hud.compass.aspect = _map.size_px.x / _map.size_px.y
	_hud.compass.set_van(_van.global_position / _map.size_px)

	# Más velocidad, más visión: la cámara se aleja suavemente.
	var t := minf(absf(_van.speed) / GameConfig.VAN_MAX_SPEED, 1.0)
	var target := lerpf(GameConfig.CAMERA_ZOOM_STOPPED, GameConfig.CAMERA_ZOOM_MIN, t)
	var weight := 1.0 - pow(1.0 - GameConfig.CAMERA_ZOOM_LERP, delta * GameConfig.CAMERA_ZOOM_LERP_FPS)
	_camera.zoom = Vector2.ONE * lerpf(_camera.zoom.x, target, weight)
	_soundscape.countryside = _countryside()

	for e: Dictionary in _exits:
		if (e.rect as Rect2).has_point(_van.global_position):
			_travel(e.link)
			break


## 0 en plena ciudad, 1 al llegar a la salida (el ruido se va quedando atrás).
func _countryside() -> float:
	if _map_def.campo != null:
		return _map_def.campo
	if _exit == null:
		return 0.0
	var center := Vector2(_exit.x + _exit.width / 2.0, _exit.y + _exit.height / 2.0)
	return 1.0 - clampf(_van.global_position.distance_to(center) / AudioConfig.COUNTRY_FADE_PX, 0.0, 1.0)


func _make_label(text: String, pos: Vector2) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", UiKit.fredoka())
	label.add_theme_font_size_override("font_size", GameConfig.MAP_LABEL_FONT_SIZE)
	label.add_theme_color_override("font_color", GameConfig.MAP_LABEL_COLOR)
	label.add_theme_color_override("font_outline_color", GameConfig.MAP_LABEL_OUTLINE_COLOR)
	label.add_theme_constant_override("outline_size", GameConfig.MAP_LABEL_OUTLINE_SIZE)
	label.modulate.a = GameConfig.MAP_LABEL_ALPHA
	label.z_index = GameConfig.MAP_LABEL_Z
	label.size = label.get_minimum_size()
	label.position = pos - label.size / 2
	return label


# --- Objetivos encadenados, averías, grúa y spot ---

## Recuadro con el objetivo actual (cierra el anterior si seguía a la vista).
func _show_objective() -> void:
	if is_instance_valid(_objective_box):
		_objective_box.close()
	var who := Settings.player_name if trip.stage == Trip.Stage.LEAVE_CITY else ""
	_objective_box = ObjectiveBox.create(trip.objective_text(who))
	add_child(_objective_box)


func _on_stage_changed(stage: Trip.Stage) -> void:
	if stage != Trip.Stage.DONE:
		_show_objective()


## Cada frame: ¿toca averiarse? ¿ha llegado al spot?
func _check_trip() -> void:
	if _panel or _workshop_entry or _workshop_menu or get_tree().paused:
		return
	if trip.breakdown_due(_van.trip_km):
		_break_down(trip.pick_fault())
		return
	for spot in _spots:
		if spot.has_point(_van.global_position) and trip.reached_spot():
			_open_spot_end()
			return


## Avería: la furgo para en el arcén y sale el panel con las opciones de esa avería.
func _break_down(kind: StringName) -> void:
	_van.break_down(kind)
	trip.broke_down()
	var data: Dictionary = GameConfig.BREAKDOWNS[kind]
	_open_panel(data.title, data.text, data.options)


## Forzando la avería, la furgo se ha quedado parada: solo queda la grúa.
func _on_stranded() -> void:
	_open_panel(GameConfig.STRANDED_TITLE, GameConfig.STRANDED_TEXT, [&"grua"])


## Panel en pausa con acciones de GameConfig.BREAKDOWN_ACTIONS.
func _open_panel(title: String, text: String, actions: Array) -> void:
	if _panel:
		return
	_van.velocity = Vector2.ZERO
	get_tree().paused = true
	var labels: Array = []
	for a: StringName in actions:
		labels.append(GameConfig.BREAKDOWN_ACTIONS[a])
	_panel = StoryPanel.create(title, text, labels)
	_panel.picked.connect(func(i: int) -> void: _on_action(actions[i]))
	add_child(_panel)


func _on_action(action: StringName) -> void:
	_panel = null
	match action:
		&"rueda":
			# Puzzle de cambio de rueda pendiente: de momento se cambia directamente.
			# Con la de repuesto ya no tira ni va coja, pero el objetivo sigue siendo Karvans.
			_van.repair(false)
			_panel = StoryPanel.create(GameConfig.SPARE_TITLE, GameConfig.SPARE_TEXT, [GameConfig.SPARE_OK])
			_panel.picked.connect(func(_i: int) -> void: _close_panel())
			add_child(_panel)
		&"grua":
			_tow_to_workshop()
		_:
			_close_panel()


func _close_panel() -> void:
	_panel = null
	get_tree().paused = false


## La grúa deja la furgo en la puerta de Karvans (en el otro mapa si hace falta) y entra.
func _tow_to_workshop() -> void:
	get_tree().paused = true
	if map_id != GameConfig.TOW_MAP:
		_load_map(GameConfig.TOW_MAP)
	var w := _find_workshop(GameConfig.TOW_WORKSHOP)
	if w.is_empty():
		push_error("No está el taller de la grúa: %s" % GameConfig.TOW_WORKSHOP)
		get_tree().paused = false
		return
	_van.global_position = w.exit
	_van.rotation = deg_to_rad(GameConfig.WORKSHOP_EXIT_ROT_DEG)
	_van.velocity = Vector2.ZERO
	_snap_camera()
	_fade_in()
	_on_workshop_entry_confirmed(w)


func _find_workshop(workshop_name: String) -> Dictionary:
	for w: Dictionary in _workshops:
		if w.name == workshop_name:
			return w
	return {}


## Spot encontrado: de momento un panel (los calzos y la pantalla final están pendientes).
func _open_spot_end() -> void:
	_van.velocity = Vector2.ZERO
	get_tree().paused = true
	_panel = StoryPanel.create(GameConfig.SPOT_TITLE, GameConfig.SPOT_TEXT, [GameConfig.SPOT_LEVEL])
	# El panel se cierra solo al elegir.
	_panel.picked.connect(func(_i: int) -> void:
		_panel = null
		_open_camp())
	add_child(_panel)


## Puzzle de calzos con los calzos montados en el taller; nivelada → pantalla final.
func _open_camp() -> void:
	_camp = CampScreen.create(CampLeveling.for_calzos(Settings.mounted("calzos")))
	_camp.leveled.connect(_open_camp_end)
	add_child(_camp)


func _open_camp_end() -> void:
	_camp.queue_free()
	_camp = null
	_camp_end = CampEnd.create(Settings.player_name)
	_camp_end.finished.connect(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file(MENU_SCENE))
	add_child(_camp_end)