extends Node
## Ajustes del jugador (autoload `Settings`), guardados en AudioConfig.SETTINGS_FILE.
## Sonido (volumen general en pasos y silencio), furgoneta elegida y nombre del jugador.

const SECTION_SOUND := "sonido"
const SECTION_VAN := "furgoneta"
const SECTION_WORKSHOP := "taller"
const SECTION_PLAYER := "jugador"
## Largo máximo del nombre guardado (más largo o con saltos de línea se descarta al cargar).
const PLAYER_NAME_MAX := MenuConfig.NAME_MAX_LENGTH

## Volumen general de 0 a AudioConfig.VOLUME_STEPS.
var volume := AudioConfig.VOLUME_DEFAULT
var muted := false
## Furgoneta elegida (id de VehicleConfig.VEHICLES).
var vehicle_id := VehicleConfig.DEFAULT_ID
## Mejoras instaladas en el taller (ids de WorkshopConfig.UPGRADES).
var upgrades: Array[String] = []
## Nombre que el jugador escribe antes de la intro; se usa en toda la partida.
var player_name := ""


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(AudioConfig.SETTINGS_FILE) == OK:
		var saved_volume: Variant = cfg.get_value(SECTION_SOUND, "volumen", volume)
		if saved_volume is int:
			volume = clampi(saved_volume, 0, AudioConfig.VOLUME_STEPS)
		var saved_muted: Variant = cfg.get_value(SECTION_SOUND, "silencio", muted)
		muted = saved_muted if saved_muted is bool else false
		vehicle_id = VehicleConfig.find(cfg.get_value(SECTION_VAN, "id", vehicle_id)).id
		var saved_upgrades: Variant = cfg.get_value(SECTION_WORKSHOP, "mejoras", [])
		if saved_upgrades is Array:
			for id: Variant in saved_upgrades:
				if id is String and _is_known_upgrade(id):
					mount_upgrade(id, false)
		player_name = _valid_name(cfg.get_value(SECTION_PLAYER, "nombre", player_name))
	apply()


## Nombre guardado válido: texto recortado, de 1 a PLAYER_NAME_MAX letras y sin saltos de
## línea. Si no lo es, se queda el de por defecto.
func _valid_name(value: Variant) -> String:
	if not value is String:
		return player_name
	var text: String = value.strip_edges()
	if text.is_empty() or text.length() > PLAYER_NAME_MAX or text.contains("\n") or text.contains("\r"):
		return player_name
	return text


func _is_known_upgrade(id: String) -> bool:
	return not WorkshopConfig.find(id).is_empty()


func has_upgrade(id: String) -> bool:
	return upgrades.has(id)


## Monta una pieza y quita la que hubiera de su categoría (una por categoría).
## Las de nivel 0 (de serie) no se guardan: montarlas es quitar la otra.
func mount_upgrade(id: String, persist := true) -> void:
	var piece := WorkshopConfig.find(id)
	if piece.is_empty():
		return
	for other: String in upgrades.duplicate():
		if WorkshopConfig.find(other).get("category") == piece.category:
			upgrades.erase(other)
	if piece.level > 0:
		upgrades.append(id)
	if persist:
		save()


## Pieza montada en una categoría: la guardada o, si no hay, la de serie.
func mounted(category: String) -> String:
	for id: String in upgrades:
		if WorkshopConfig.find(id).get("category") == category:
			return id
	var stock: Array = WorkshopConfig.in_category(category)
	return stock[0].id if not stock.is_empty() else ""


func set_volume(value: int) -> void:
	volume = clampi(value, 0, AudioConfig.VOLUME_STEPS)
	apply()
	save()


func set_muted(value: bool) -> void:
	muted = value
	apply()
	save()


func set_player_name(value: String) -> void:
	player_name = value.strip_edges()
	save()


func set_vehicle(id: String) -> void:
	vehicle_id = VehicleConfig.find(id).id
	save()


func vehicle() -> Dictionary:
	return VehicleConfig.find(vehicle_id)


func apply() -> void:
	var master := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master, linear_to_db(float(volume) / AudioConfig.VOLUME_STEPS))
	AudioServer.set_bus_mute(master, muted or volume == 0)


func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION_SOUND, "volumen", volume)
	cfg.set_value(SECTION_SOUND, "silencio", muted)
	cfg.set_value(SECTION_VAN, "id", vehicle_id)
	cfg.set_value(SECTION_WORKSHOP, "mejoras", upgrades)
	cfg.set_value(SECTION_PLAYER, "nombre", player_name)
	cfg.save(AudioConfig.SETTINGS_FILE)
