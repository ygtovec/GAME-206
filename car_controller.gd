extends VehicleBody3D
 
# ════════════════════════════════════════════════
#  TEKERLEK REFERANSLARI — Inspector'dan ata
# ════════════════════════════════════════════════
@export_group("Wheels")
@export var wheel_fl : VehicleWheel3D
@export var wheel_fr : VehicleWheel3D
@export var wheel_rl : VehicleWheel3D
@export var wheel_rr : VehicleWheel3D
 
# ════════════════════════════════════════════════
#  MOTOR
# ════════════════════════════════════════════════
@export_group("Engine")
@export var engine_force_max  : float = 150.0
@export var brake_force_max   : float = 30.0
@export var handbrake_force   : float = 4.0
 
# ════════════════════════════════════════════════
#  DİREKSİYON
# ════════════════════════════════════════════════
@export_group("Steering")
@export var steer_max         : float = 0.9
@export var steer_smooth      : float = 18.0
 
# ════════════════════════════════════════════════
#  SÜSPANSİYON
# ════════════════════════════════════════════════
@export_group("Suspension")
@export var wheel_rad         : float = 0.35
@export var rest_length       : float = 0.05   # düşük = yere yakın
@export var sus_stiffness     : float = 80.0
@export var sus_max_force     : float = 400.0
@export var sus_travel        : float = 0.15
@export var damp_compress     : float = 0.83
@export var damp_relax        : float = 0.88
 
# ════════════════════════════════════════════════
#  DRİFT
# ════════════════════════════════════════════════
@export_group("Drift")
@export var front_grip        : float = 2.5    # ön tutuş (yüksek = iyi dönüş)
@export var rear_grip_normal  : float = 1.0    # arka normal tutuş
@export var rear_grip_drift   : float = 0.3    # arka drift tutuşu
 
# ════════════════════════════════════════════════
#  KAMERA
# ════════════════════════════════════════════════
@export_group("Camera")
@export var cam_distance      : float = 7.0
@export var cam_height        : float = 2.5
@export var cam_lag           : float = 0.15
@export var cam_rot_lag       : float = 0.1
 
@onready var pivot : Node3D      = $CameraPivot
@onready var arm   : SpringArm3D = $CameraPivot/SpringArm3D
 
# ════════════════════════════════════════════════
#  PRIVATE STATE
# ════════════════════════════════════════════════
var _steer   : float = 0.0
var _cam_yaw : float = 0.0
 
 
# ════════════════════════════════════════════════
#  READY
# ════════════════════════════════════════════════
func _ready() -> void:
	add_to_group("player")
	freeze    = false
	can_sleep = false
 
	# Kütle merkezini aşağı çek — devrilme ve seki önler
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass      = Vector3(0.0, -0.5, 0.0)
 
	# Tekerlekleri ayarla
	for w : VehicleWheel3D in [wheel_fl, wheel_fr, wheel_rl, wheel_rr]:
		_init_wheel(w)
 
	# Kamera başlangıç
	pivot.top_level   = true
	pivot.global_position = global_position
	arm.spring_length = cam_distance
	arm.position.y    = cam_height
 
 
func _init_wheel(w: VehicleWheel3D) -> void:
	if w == null:
		return
	var is_front : bool = (w == wheel_fl or w == wheel_fr)
	w.wheel_radius         = wheel_rad
	w.wheel_rest_length    = rest_length
	w.wheel_roll_influence = 0.0          # devrilme direnci KRİTİK
	w.suspension_stiffness = sus_stiffness
	w.suspension_max_force = sus_max_force
	w.suspension_travel    = sus_travel
	w.damping_compression  = damp_compress
	w.damping_relaxation   = damp_relax
	w.wheel_friction_slip  = front_grip if is_front else rear_grip_normal
 
 
# ════════════════════════════════════════════════
#  PHYSICS PROCESS
# ════════════════════════════════════════════════
func _physics_process(delta: float) -> void:
	_handle_engine()
	_handle_steering(delta)
	_handle_camera(delta)
 
 
func _handle_engine() -> void:
	var handbrake : bool = Input.is_key_pressed(KEY_SPACE)
	var fwd       : bool = Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	var rev       : bool = Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
 
	var throttle  : float = engine_force_max if fwd else (-engine_force_max * 0.5 if rev else 0.0)
	var brake_val : float = brake_force_max  if rev else 0.0
 
	if handbrake:
		throttle  = 0.0
		brake_val = handbrake_force
 
	# Motor kuvveti — arka tekerleklere
	var rear_grip : float = rear_grip_drift if handbrake else rear_grip_normal
	for w : VehicleWheel3D in [wheel_rl, wheel_rr]:
		if w == null: continue
		w.engine_force        = throttle
		w.brake               = brake_val
		w.wheel_friction_slip = rear_grip
 
	# Ön tekerlek — sadece fren
	for w : VehicleWheel3D in [wheel_fl, wheel_fr]:
		if w == null: continue
		w.engine_force = 0.0
		w.brake        = brake_val
 
 
func _handle_steering(delta: float) -> void:
	var left  : bool = Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
	var right : bool = Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
 
	var target : float = 0.0
	if left  : target =  steer_max
	if right : target = -steer_max
 
	_steer   = lerp(_steer, target, steer_smooth * delta)
	steering = _steer
 
 
func _handle_camera(delta: float) -> void:
	# Pozisyon takibi
	pivot.global_position = pivot.global_position.lerp(
		global_position, cam_lag * delta * 60.0
	)
	# Yön takibi
	var target_yaw : float = atan2(
		-global_transform.basis.z.x,
		-global_transform.basis.z.z
	)
	_cam_yaw         = lerp_angle(_cam_yaw, target_yaw, cam_rot_lag * delta * 60.0)
	pivot.rotation.y = _cam_yaw
