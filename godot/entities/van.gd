class_name Van
extends CharacterBody2D
## La T3. Modelo bicicleta portado de src/entities/Van.ts (versión Phaser):
## giran las ruedas delanteras y la trasera sigue la trazada mientras hay agarre.
## Si la curva pide más de lo que aguantan las ruedas (o con el freno de mano),
## la cola se va hacia fuera: motor y tracción traseros.

# Mandos que fija la escena cada frame: volante en [-1, 1] (joystick) y pedales.
var steer_input := 0.0
var gas_input := false
var brake_input := false
var handbrake_input := false

## Carga de la camperización (kg): ver GameConfig.VAN_LOAD_PRESETS_KG.
var load_kg := GameConfig.VAN_DEFAULT_LOAD_KG
## La furgo va de lado (para HUD, humo, sonido...).
var drifting := false
## Superficie bajo la furgo (GameConfig.SURFACES); la pone la escena cada frame.
var surface: Dictionary = GameConfig.SURFACE_ROAD
## Agarre extra fuera del asfalto (neumáticos all-terrain del taller; 0 = de serie).
var offroad_grip_bonus := 0.0

## Volante aplicado este frame en [-1, 1] (teclado o joystick), para el sprite.
var steer := 0.0
## Faros encendidos (L) y daño de la carrocería 0-3 (K, de prueba hasta que haya averías).
var lights_on := false
var damage_level := 0

## Caja de cambios: la potencia depende de la marcha metida.
var gearbox := Gearbox.new()

## Avería actual (clave de GameConfig.BREAKDOWNS; vacía = ninguna). Modo cojo: menos tope,
## tira hacia un lado (pinchazo) o da tirones (motor). Forzarla sube el daño.
var fault: StringName = &""
## Daño al máximo por forzar la avería: la furgo ya no anda (solo queda la grúa).
var stranded := false
## Avisa cuando la furgo se queda parada por forzar la avería.
signal stranded_now

# Segundos forzando la avería (gas a tope en modo cojo) y reloj de los tirones.
var _forced_s := 0.0
var _jerk_clock := 0.0

var _trip_meters := 0.0
# Marcha atrás: solo si se pisa el freno con la furgo parada; dura mientras siga pisado.
var _reversing := false
var _brake_was_down := false
# Velocidad de lado (px/s, + = hacia la izquierda del morro). Solo existe derrapando.
var _slip := 0.0

@onready var _shape: CollisionShape2D = $Shape


func _ready() -> void:
	(_shape.shape as CircleShape2D).radius = GameConfig.VAN_BODY_RADIUS
	load_kg = VehicleConfig.load_kg(VehicleConfig.chosen(self))


## Distancia recorrida en esta partida (km). Fuente única para cuentakilómetros, averías, etc.
var trip_km: float:
	get:
		return _trip_meters / GameConfig.METERS_PER_KM

## Velocidad con signo en el sentido del morro (px/s; negativa = marcha atrás).
var speed: float:
	get:
		return velocity.dot(_heading())

## Acelerador por teclado (W/↑).
var gas_key: bool:
	get:
		return Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)

## Freno por teclado (S/↓).
var brake_key: bool:
	get:
		return Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)

## Freno de mano por teclado (Espacio).
var handbrake_key: bool:
	get:
		return Input.is_physical_key_pressed(KEY_SPACE)

## Más carga, menos alegría: 1 con la carga por defecto.
var weight_factor: float:
	get:
		return (GameConfig.VAN_EMPTY_MASS_KG + GameConfig.VAN_DEFAULT_LOAD_KG) / (GameConfig.VAN_EMPTY_MASS_KG + load_kg)

## Teclado: E sube marcha, Q baja, M alterna automático/manual, L faros, K daño.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.physical_keycode:
		KEY_E:
			gearbox.manual_shift(true)
		KEY_Q:
			gearbox.manual_shift(false)
		KEY_M:
			gearbox.set_automatic(not gearbox.automatic)
		KEY_L:
			toggle_lights()
		KEY_K:
			cycle_damage()


func toggle_lights() -> void:
	lights_on = not lights_on


func cycle_damage() -> void:
	damage_level = (damage_level + 1) % GameConfig.VAN_DAMAGE_LEVELS


## Se avería (clave de GameConfig.BREAKDOWNS).
func break_down(kind: StringName) -> void:
	fault = kind
	_forced_s = 0.0
	_jerk_clock = 0.0


## Taller (o rueda de repuesto): sin avería. `full` también quita el daño (taller).
func repair(full := true) -> void:
	fault = &""
	stranded = false
	_forced_s = 0.0
	if full:
		damage_level = 0


## El escape echa humo negro (avería de motor).
var black_smoke: bool:
	get:
		return _fault_data().get("black_smoke", false)


## Datos de la avería actual (vacío si no hay).
func _fault_data() -> Dictionary:
	return GameConfig.BREAKDOWNS.get(fault, {})


## El motor corta en este momento (tirón de la avería de motor).
func _jerking() -> bool:
	var data := _fault_data()
	var every: float = data.get("jerk_every_s", 0.0)
	if every <= 0.0:
		return false
	var cut: float = data.jerk_cut_s
	return fmod(_jerk_clock, every) < cut


## Gas a fondo cerca del tope del modo cojo: si dura, el daño sube; al máximo, se para.
func _update_forcing(spd: float, delta: float) -> void:
	if fault == &"" or stranded:
		return
	if gas_input and spd >= _limp_speed() * surface.speed * GameConfig.BREAKDOWN_FORCE_RATIO:
		_forced_s += delta
	else:
		_forced_s = maxf(_forced_s - delta, 0.0)
	if _forced_s < GameConfig.BREAKDOWN_FORCE_S:
		return
	_forced_s = 0.0
	damage_level = mini(damage_level + 1, GameConfig.VAN_DAMAGE_LEVELS - 1)
	if damage_level == GameConfig.VAN_DAMAGE_LEVELS - 1:
		stranded = true
		stranded_now.emit()


## Eje delantero en coordenadas de mundo (la cámara mira hacia donde va el morro).
var front: Vector2:
	get:
		return global_position + Vector2(0, -_length() * GameConfig.VAN_FRONT_AXLE_RATIO).rotated(rotation)


func _physics_process(delta: float) -> void:
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	# Teclado manda; si no hay teclas pulsadas, se usa el joystick.
	steer = -1.0 if left else (1.0 if right else steer_input)

	var spd := maxf(speed, -GameConfig.VAN_MAX_REVERSE_SPEED)
	var handbrake := handbrake_input or handbrake_key
	var weight := weight_factor

	# Modelo bicicleta: parada no gira; marcha atrás invierte el giro.
	var wheelbase := _length() * (GameConfig.VAN_FRONT_AXLE_RATIO + GameConfig.VAN_REAR_AXLE_RATIO)
	# Pinchazo: la rueda pinchada mete volante sola (el sprite sigue mostrando el del jugador).
	var pull: float = _fault_data().get("pull", 0.0)
	var wheel := clampf(steer + pull, -1.0, 1.0)
	var yaw_rate := (spd / wheelbase) * tan(deg_to_rad(GameConfig.VAN_MAX_STEER_DEG) * wheel)
	_jerk_clock += delta
	# Tirón del motor: ese rato es como soltar el gas.
	var gas := gas_input and not _jerking()

	# Pedales: sin acelerador no hay potencia (solo rueda por inercia).
	# Freno: con la furgo parada, pisarlo mete marcha atrás (mientras siga pisado);
	# en marcha (adelante o atrás) frena hasta parar.
	var stopped := absf(spd) <= GameConfig.VAN_STOP_SPEED
	# Empuje que llega a las ruedas traseras este frame (px/s²), para el agarre.
	var drive := 0.0
	var brake_pressed := brake_input and not _brake_was_down
	_brake_was_down = brake_input
	if not brake_input:
		_reversing = false
	elif brake_pressed and stopped:
		_reversing = true

	if _reversing:
		spd -= GameConfig.VAN_REVERSE_ACCELERATION * weight * delta
	elif brake_input:
		spd = _toward_zero(spd, GameConfig.VAN_BRAKE_DECELERATION * weight * delta)
	elif handbrake:
		spd = _toward_zero(spd, GameConfig.VAN_HANDBRAKE_DECELERATION * weight * delta)
	elif gearbox.shifting and gas:
		# Embrague pisado: sin empuje y rodando, la furgo pierde algo de velocidad.
		spd = _toward_zero(spd, GameConfig.GEAR_SHIFT_DRAG * delta)
	elif gas and spd < _top_speed():
		drive = gearbox.acceleration(spd)
		spd = minf(spd + drive * weight * delta, _top_speed())
	elif not gas:
		spd = _toward_zero(spd, GameConfig.VAN_DRAG * surface.drag * Gearbox.coast_drag_ratio(gearbox.gear) * delta)
	# Pasado de vueltas (tras reducir): el motor retiene hasta el tope de la marcha.
	if not _reversing and spd > _top_speed():
		spd = move_toward(spd, _top_speed(), GameConfig.GEAR_ENGINE_BRAKE * delta)
	gearbox.update(spd, delta)
	_update_forcing(spd, delta)
	spd = clampf(spd, -GameConfig.VAN_MAX_REVERSE_SPEED, GameConfig.VAN_MAX_SPEED)

	# Agarre: más carga, antes se suelta la cola. Tracción trasera: acelerando en curva
	# las ruedas de atrás tienen menos agarre lateral (más empuje, antes se va).
	var lateral_accel := absf(spd * yaw_rate)
	var moving := absf(spd) > GameConfig.VAN_STOP_SPEED
	var drive_share := drive / GameConfig.VAN_ACCELERATION
	var grip_limit: float = GameConfig.VAN_GRIP_LIMIT * _grip() * weight * (1.0 - GameConfig.VAN_REAR_DRIVE_GRIP_LOSS * drive_share)
	var over_limit: bool = lateral_accel > grip_limit
	if moving and (handbrake or over_limit):
		drifting = true
	if drifting:
		_slip = _side_speed()
		var grip: float = (GameConfig.VAN_HANDBRAKE_GRIP if handbrake else GameConfig.VAN_DRIFT_GRIP) * _grip()
		if gas and not handbrake:
			grip *= GameConfig.VAN_DRIFT_GAS_GRIP_RATIO
		_slip *= exp(-grip * delta)
		# El peso del motor trasero sigue empujando la cola hacia fuera (hay que contravolantear).
		yaw_rate += clampf(_slip * GameConfig.VAN_DRIFT_TAIL_YAW, -GameConfig.VAN_DRIFT_MAX_TAIL_YAW, GameConfig.VAN_DRIFT_MAX_TAIL_YAW)
		# Se recupera el agarre cuando la curva ya no pide más y casi no queda velocidad de lado.
		var settled: bool = not over_limit and absf(_slip) < GameConfig.VAN_DRIFT_END_SLIP
		if not handbrake and (settled or not moving):
			drifting = false
	if not drifting:
		# Con agarre la velocidad sigue siempre el morro (la parte que va de lado se pierde).
		_slip = 0.0

	var prev_position := global_position
	var prev_rotation := rotation
	velocity = _heading() * spd + _side() * _slip
	rotation += yaw_rate * delta
	move_and_slide()
	# Contra un muro solo queda la velocidad que de verdad se ha movido.
	velocity = get_real_velocity()
	# Derrapando la furgo gira sobre su centro: la trasera ya no va pegada a la trazada.
	if not drifting:
		_pivot_on_rear_axle(prev_rotation)

	# Distancia real recorrida (no la velocidad), así choques y paradas no suman.
	_trip_meters += global_position.distance_to(prev_position) * GameConfig.METERS_PER_PIXEL


## El cuerpo gira sobre su centro; aquí se desplaza para que el eje trasero
## no se mueva de lado: el morro marca la curva y la trasera la sigue.
func _pivot_on_rear_axle(prev_rotation: float) -> void:
	if rotation == prev_rotation:
		return
	# La trasera queda "abajo" del sprite: offset local (0, +r).
	var rear := Vector2(0, _length() * GameConfig.VAN_REAR_AXLE_RATIO)
	move_and_collide(rear.rotated(prev_rotation) - rear.rotated(rotation))


## Hacia dónde mira el morro.
var heading: Vector2:
	get:
		return _heading()


func _heading() -> Vector2:
	return Vector2.from_angle(rotation - PI / 2)


## Tope de velocidad de la marcha actual en esta superficie (px/s).
## Con avería, el modo cojo la recorta; parada del todo (stranded), no anda.
## Agarre de la superficie; fuera del asfalto, con el extra de los neumáticos (nunca más que el asfalto).
func _grip() -> float:
	var base: float = surface.grip
	if base >= GameConfig.SURFACE_ROAD.grip:
		return base
	return minf(base * (1.0 + offroad_grip_bonus), GameConfig.SURFACE_ROAD.grip)


func _top_speed() -> float:
	if stranded:
		return 0.0
	return minf(Gearbox.max_speed(gearbox.gear), _limp_speed()) * surface.speed


## Tope absoluto del modo cojo (px/s): con avería, una fracción de la punta de la furgo.
## No depende de la marcha, así el automático sigue cambiando con normalidad.
func _limp_speed() -> float:
	var ratio: float = _fault_data().get("speed_ratio", 1.0)
	return GameConfig.VAN_MAX_SPEED * ratio


## Izquierda del morro.
func _side() -> Vector2:
	return _heading().orthogonal()


func _side_speed() -> float:
	return velocity.dot(_side())


func _length() -> float:
	return GameConfig.VAN_LENGTH_PX


static func _toward_zero(value: float, amount: float) -> float:
	return 0.0 if absf(value) <= amount else value - signf(value) * amount
