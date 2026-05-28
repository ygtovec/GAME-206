extends VehicleBody3D

@export var wheel_rl : VehicleWheel3D
@export var wheel_rr : VehicleWheel3D

@onready var pivot : Node3D      = $CameraPivot
@onready var arm   : SpringArm3D = $CameraPivot/SpringArm3D

var _steer   : float = 0.0
var _cam_yaw : float = 0.0

func _ready() -> void:
	add_to_group("player")
	freeze    = false
	can_sleep = false
	sleeping  = false
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass      = Vector3(0, -0.5, 0)
	pivot.top_level   = true
	pivot.global_position = global_position
	arm.spring_length = 7.0
	arm.position.y    = 2.5
	apply_central_impulse(Vector3(0, 0.1, 0))


func _physics_process(delta: float) -> void:
	var is_drifting := Input.is_key_pressed(KEY_SPACE)

	# ── MOTOR ──
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		engine_force = -200.0
		brake = 0.0
		apply_central_force(global_transform.basis.z * 800.0)
	elif Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		engine_force = 200.0
		brake = 0.0
		apply_central_force(-global_transform.basis.z * 400.0)
	else:
		engine_force = 0.0
		brake = 2.0

	# ── EL FRENİ / DRİFT ──
	if is_drifting:
		brake = 10.0
		engine_force = 0.0
		if wheel_rl: wheel_rl.wheel_friction_slip = 0.3
		if wheel_rr: wheel_rr.wheel_friction_slip = 0.3
	else:
		if wheel_rl: wheel_rl.wheel_friction_slip = 3.0
		if wheel_rr: wheel_rr.wheel_friction_slip = 3.0

	# ── YAN KAYMA DİRENCİ — drift değilse yan momentumu fren ──
	if not is_drifting:
		var lateral_vel : float = global_transform.basis.x.dot(linear_velocity)
		apply_central_force(-global_transform.basis.x * lateral_vel * mass * 15.0)

	# ── DİREKSİYON ──
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		_steer = move_toward(_steer,  0.4, 3.0 * delta)
	elif Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		_steer = move_toward(_steer, -0.4, 3.0 * delta)
	else:
		_steer = move_toward(_steer, 0.0, 5.0 * delta)
	steering = _steer

	# ── KAMERA ──
	pivot.global_position = pivot.global_position.lerp(global_position, 0.15)
	var yaw := atan2(-global_transform.basis.z.x, -global_transform.basis.z.z)
	_cam_yaw = lerp_angle(_cam_yaw, yaw, 0.1)
	pivot.rotation.y = _cam_yaw
