class_name WorkshopConfig
## Taller Karvans: textos y piezas. No hay dinero: todo se monta gratis. Una pieza montada por
## categoría; la de serie (nivel 0) es la que lleva la furgo si no se monta otra. Se guarda en Settings.

const ENTRY_QUESTION := "¿Entrar en el taller?"
const ENTRY_PHOTO := "Foto del taller (pendiente)"
const ENTRY_ENTER := "Entrar"
const ENTRY_SKIP := "Seguir de largo"

const MENU_NOTE := "Todo gratis: elige y monta."
const MENU_REPAIRED := "Tu furgo ya está arreglada."
const MENU_LEAVE := "Salir a la carretera"
const MENU_MAPS := "Ver en Google Maps"
const MENU_MOUNT := "Montar"
const MENU_MOUNTED := "Montada ✓"
const MENU_STOCK := "De serie"
const MENU_LEVEL := "Nivel n%d"
const MENU_FITS := "Furgos: %s"
const MENU_NO_IMAGE := "Dibujo\npendiente"

## Agarre extra de las all-terrain fuera del asfalto (0.25 = +25 %). Lo aplica entities/van.gd.
const ALL_TERRAIN_OFFROAD_GRIP := 0.25
## Piezas extra de cada tamaño con el juego de calzos completo (entities/camp_leveling.gd).
const CALZOS_EXTRA_PER_SIZE := 1

## Categorías, en el orden de las pestañas.
const CATEGORIES := [
	{"id": "ruedas", "name": "Ruedas"},
	{"id": "calzos", "name": "Calzos"},
]

## Piezas. id: se guarda en Settings (las de nivel 0 no: son lo que hay si no se monta otra).
## image: ficha recortada en assets/fichas/ ("" = hueco gris hasta tener un dibujo sin marcas).
## effect: el efecto real, con su número (constantes de arriba). furgos: dónde se monta.
const UPGRADES := [
	{
		"id": "llantas_serie", "category": "ruedas", "level": 0,
		"name": "Llantas de serie", "image": "res://assets/fichas/llantas_n0.png",
		"effect": "Agarre: normal", "furgos": "todas",
	},
	{
		"id": "neumaticos_all_terrain", "category": "ruedas", "level": 1,
		"name": "All-terrain", "image": "res://assets/fichas/llantas_n1.png",
		"effect": "Tierra: +%d %% agarre" % roundi(ALL_TERRAIN_OFFROAD_GRIP * 100), "furgos": "todas",
	},
	{
		"id": "calzos_serie", "category": "calzos", "level": 0,
		"name": "Calzos de serie", "image": "",
		"effect": "%d de cada altura" % GameConfig.CAMP_PIECES_PER_SIZE, "furgos": "todas",
	},
	{
		"id": "calzos_completo", "category": "calzos", "level": 1,
		"name": "Juego completo", "image": "",
		"effect": "+%d de cada altura" % CALZOS_EXTRA_PER_SIZE, "furgos": "todas",
	},
]


## Pieza por id (vacío si no existe).
static func find(id: String) -> Dictionary:
	for u: Dictionary in UPGRADES:
		if u.id == id:
			return u
	return {}


## Piezas de una categoría, de menor a mayor nivel.
static func in_category(category: String) -> Array:
	var list: Array = []
	for u: Dictionary in UPGRADES:
		if u.category == category:
			list.append(u)
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.level < b.level)
	return list
