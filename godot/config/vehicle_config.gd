class_name VehicleConfig
## Furgonetas elegibles en "Elegir camperizador". La primera es la de por defecto.
## Cada una trae su vista superior en HD por estado (ver tools/sprites/top_hd.py)
## y su camperización (clave de GameConfig.VAN_LOAD_PRESETS_KG, que da la carga en kg).
## Ficha técnica: vistas laterales recortadas de la ficha dibujada por la dirección y datos.

const VEHICLES: Array[Dictionary] = [
	{
		"id": "t3_dehler_profi",
		"nombre": "Furgoneta azul",
		"anio": 1985,
		"detalle": ["Motor 1.9 gasolina · 90 CV", "Techo alto de fibra", "Caja de 4 marchas"],
		"motor": "1.9 gasolina, 90 CV",
		"sprites": "res://assets/sprites/dehler/top_d%d%s.png",
		# Escaparate: 8 vistas recortadas de la ficha de la dirección (tools/sprites/giro_ficha.py).
		"giro": "res://assets/vehicles/furgoneta_azul_giro/giro.png",
		"giro_frames": 8, "giro_rows": 1, "giro_turn_s": 0.22,
		"giro_ground": 53, # px desde arriba del frame hasta la línea de suelo
		"giro_lateral": 2, # frame de perfil (quieta al llegar a ella)
		"laterales": ["res://assets/vehicles/dehler_lateral.png", "res://assets/vehicles/dehler_derecha.png"],
		"carga": "camper",
		"techo": "Fibra, con escotilla",
		"medidas_m": {"largo": 4.57, "ancho": 1.84, "alto": 2.34, "batalla": 2.46},
	},
	{
		"id": "t3_carthago",
		"nombre": "Furgoneta marrón",
		"anio": 1983,
		"detalle": ["Motor 1.6 diésel · 78 CV", "Techo alto blanco", "Faros antiniebla"],
		"motor": "1.6 diésel, 78 CV",
		"sprites": "res://assets/sprites/carthago/top_d%d%s.png",
		"giro": "res://assets/sprites/carthago/garage.png",
		"giro_ground": 43,
		"giro_lateral": 0,
		"laterales": ["res://assets/vehicles/carthago_lateral.png", "res://assets/vehicles/carthago_derecha.png"],
		"carga": "camper",
		"techo": "Blanco, redondeado",
		"medidas_m": {"largo": 4.57, "ancho": 1.84, "alto": 2.34, "batalla": 2.46},
	},
]
const DEFAULT_ID := "t3_dehler_profi"


static func find(id: String) -> Dictionary:
	for v in VEHICLES:
		if v.id == id:
			return v
	return VEHICLES[0]


static func load_kg(vehicle: Dictionary) -> float:
	return GameConfig.VAN_LOAD_PRESETS_KG[vehicle.carga]


## Filas de la ficha técnica: [etiqueta, valor].
static func sheet_rows(vehicle: Dictionary) -> Array:
	var m: Dictionary = vehicle.medidas_m
	return [
		["Año", str(vehicle.anio)],
		["Largo × ancho", "%.2f × %.2f m" % [m.largo, m.ancho]],
		["Alto", "%.2f m" % m.alto],
		["Batalla", "%.2f m" % m.batalla],
		["Techo", vehicle.techo],
		["Motor", vehicle.motor],
		["Caja", "%d marchas" % GameConfig.GEAR_GATE.size()],
		["Peso", "%d kg" % roundi(GameConfig.VAN_EMPTY_MASS_KG + load_kg(vehicle))],
		["Velocidad máx.", "%d km/h" % roundi(GameConfig.VAN_TOP_SPEED_KMH)],
	]


## Furgoneta elegida en Settings. Sin el autoload (pruebas con -s), la de por defecto.
static func chosen(node: Node) -> Dictionary:
	var settings := node.get_node_or_null("/root/Settings")
	return find(settings.vehicle_id if settings else DEFAULT_ID)
