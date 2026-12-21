extends SceneTree
## Averías en la conducción (entities/van.gd), en la recta de salida de Sevilla:
## 1) pinchazo: con el volante recto la furgo se desvía y no pasa del tope del modo cojo;
## 2) forzarla (gas a fondo en el tope) sube el daño hasta dejarla parada (stranded_now):
##    el juego se pausa con el panel que solo ofrece la grúa;
## 3) el taller (repair) lo quita todo.
## godot --headless --path godot -s res://tests/breakdown_drive_test.gd

var world: Node
var van: Van
var frame := 0
var spawn: Vector2
var stranded_at := -1
var max_speed := 0.0


func _initialize() -> void:
	world = load("res://scenes/world.tscn").instantiate()
	root.add_child(world)
	van = world.get_node("Van")
	world.ready.connect(_place)


func _place() -> void:
	# El mando de la escena lo lleva la prueba (y así no salta la avería del viaje).
	world.set_physics_process(false)
	# Sin tráfico: al recolocar la furgo cada frame, un coche encima la empujaría.
	world._traffic.queue_free()
	spawn = van.global_position
	van.rotation = 0.0
	van.velocity = Vector2.ZERO
	van.break_down(&"pinchazo")
	van.stranded_now.connect(func() -> void: stranded_at = frame)


func _physics_process(_delta: float) -> bool:
	frame += 1
	van.gas_input = true
	van.steer_input = 0.0
	var limp: float = GameConfig.VAN_MAX_SPEED * GameConfig.BREAKDOWNS[&"pinchazo"].speed_ratio
	if not paused:
		max_speed = maxf(max_speed, van.speed)
	if frame == 120:
		if absf(wrapf(van.rotation, -PI, PI)) < deg_to_rad(5.0):
			push_error("Con pinchazo y volante recto la furgo no tira hacia un lado (rumbo %.1f°)" % rad_to_deg(van.rotation))
		print("Pinchazo: rumbo %.1f° tras 2 s con el volante recto" % rad_to_deg(van.rotation))
		# Vuelta a la recta para medir el resto sin chocar.
		van.global_position = spawn
		van.rotation = 0.0
	if frame > 120:
		# Sin choques: se recoloca en la recta cada frame (solo cuenta la velocidad).
		van.global_position = spawn
		van.rotation = 0.0
	if max_speed > limp * van.surface.speed + 1.0:
		push_error("En modo cojo pasa del tope: %.1f > %.1f" % [max_speed, limp])
		return true
	var limit_frames := int(GameConfig.BREAKDOWN_FORCE_S * 60.0 * (GameConfig.VAN_DAMAGE_LEVELS + 2)) + 600
	if stranded_at > 0 and frame == stranded_at + 2:
		if van.damage_level != GameConfig.VAN_DAMAGE_LEVELS - 1:
			push_error("Parada sin el daño al máximo: %d" % van.damage_level)
		if not paused or world._panel == null:
			push_error("Parada por forzar, pero no sale el panel de la grúa")
		if van._top_speed() != 0.0:
			push_error("Parada por forzar, pero aún puede andar")
		print("Forzando la avería se queda parada en el frame %d (daño %d)" % [stranded_at, van.damage_level])
		van.repair()
		if van.fault != &"" or van.stranded or van.damage_level != 0:
			push_error("El taller no lo ha arreglado todo")
		print("Taller: arreglada")
		return true
	if frame > limit_frames:
		push_error("Forzando la avería no se queda parada (daño %d)" % van.damage_level)
		return true
	return false
