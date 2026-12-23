extends SceneTree
## Taller: una pieza por categoría, se guarda, la ficha sale al elegir y cada pieza tiene efecto
## (all-terrain = más agarre en tierra; calzos completos = más piezas en el puzzle).
## Deja los ajustes del jugador como estaban.
## godot --headless --path godot -s res://tests/workshop_upgrades_test.gd

var _fails := 0
var _saved: Array[String] = []
var _frame := 0
var _menu: Node


func _check(cond: bool, what: String) -> void:
	if not cond:
		_fails += 1
		push_error("FALLA: " + what)


func _initialize() -> void:
	var settings: Node = root.get_node("Settings")
	_saved = settings.upgrades.duplicate()
	settings.upgrades.clear()
	_check(settings.mounted("ruedas") == "llantas_serie", "sin nada montado lleva las de serie")
	_check(settings.mounted("calzos") == "calzos_serie", "sin nada montado lleva los calzos de serie")
	settings.mount_upgrade("neumaticos_all_terrain")
	_check(settings.mounted("ruedas") == "neumaticos_all_terrain", "monta las all-terrain")
	var cfg := ConfigFile.new()
	cfg.load(AudioConfig.SETTINGS_FILE)
	_check((cfg.get_value(settings.SECTION_WORKSHOP, "mejoras", []) as Array).has("neumaticos_all_terrain"), "se guarda en el archivo")
	settings.mount_upgrade("llantas_serie")
	_check(settings.mounted("ruedas") == "llantas_serie" and settings.upgrades.is_empty(), "volver a las de serie quita la otra")
	settings.mount_upgrade("calzos_completo")
	settings.mount_upgrade("neumaticos_all_terrain")
	_check(settings.upgrades.size() == 2, "una pieza por categoría, dos categorías")

	# Efectos reales.
	var camp := CampLeveling.for_calzos(settings.mounted("calzos"))
	_check(camp.stock[4] == GameConfig.CAMP_PIECES_PER_SIZE + WorkshopConfig.CALZOS_EXTRA_PER_SIZE, "calzos completos: una pieza más de cada")
	_check(CampLeveling.new().stock[4] == GameConfig.CAMP_PIECES_PER_SIZE, "calzos de serie: las de siempre")
	var van: Van = load("res://entities/van.tscn").instantiate() if ResourceLoader.exists("res://entities/van.tscn") else null
	if van:
		van.surface = GameConfig.SURFACES.tierra
		var base: float = van._grip()
		van.offroad_grip_bonus = WorkshopConfig.ALL_TERRAIN_OFFROAD_GRIP
		_check(is_equal_approx(van._grip(), base * (1.0 + WorkshopConfig.ALL_TERRAIN_OFFROAD_GRIP)), "all-terrain: +25 %% de agarre en tierra (%.2f → %.2f)" % [base, van._grip()])
		van.surface = GameConfig.SURFACE_ROAD
		_check(is_equal_approx(van._grip(), GameConfig.SURFACE_ROAD.grip), "en asfalto no cambia")
		print("agarre en tierra: de serie %.2f, all-terrain %.2f" % [base, base * 1.25])
		van.free()
	else:
		_check(false, "no encuentro la escena de la furgo")

	_menu = load("res://ui/workshop_menu.gd").create("Taller Karvans", "https://example.invalid", true)
	root.add_child(_menu)


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 2:
		var settings: Node = root.get_node("Settings")
		_check(_menu._tabs.size() == WorkshopConfig.CATEGORIES.size(), "una pestaña por categoría")
		_check(_menu._rows.size() == 2, "dos piezas en ruedas")
		_check(_menu._piece == 1, "empieza en la pieza montada (all-terrain)")
		for r in _menu._rows + _menu._tabs:
			_check(r.size.y >= GameConfig.TAP_MIN_HEIGHT, "zona de toque grande")
		_menu._select_piece(0)
		_menu.mount_selected()
		_check(settings.mounted("ruedas") == "llantas_serie", "Montar desde el menú cambia la pieza")
		_menu._select_category(1)
		_check(_menu._piece == 1, "en calzos empieza en el juego completo montado")
	if _frame == 4:
		_menu.close()
		var settings: Node = root.get_node("Settings")
		settings.upgrades.assign(_saved)
		settings.save()
		print("workshop_upgrades_test: %d fallos" % _fails)
		quit(1 if _fails > 0 else 0)
	return false
