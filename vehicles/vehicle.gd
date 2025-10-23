extends VehicleBody3D

const STEER_SPEED = 1.4
const STEER_LIMIT = 0.45
const BRAKE_STRENGTH = 2.0

@export var engine_force_value := 80.0
var real_engine_force = engine_force_value * (Global.hp / 100)
var previous_speed := linear_velocity.length()
var _steer_target := 0.0

@onready var engine_pitch: float = $EngineSound.pitch_scale
@onready var engine_vol: float = $EngineSound.volume_linear
@onready var drift_vol: float = $DriftSound.volume_linear
@onready var honkpitch: float = $HonkSound.pitch_scale
const sfx_pitch_rev_bias = 0.75
const sfx_pitch_speed_weight = 0.005
const sfx_pitch_rev_max = 4.0
const sfx_vol_rev_bias = 0.5
const sfx_vol_speed_weight = 0.001
const sfx_vol_rev_max = 1.5
const drift_treshold = 15.0
const drift_treshold_lower = 5.0
var gear = 0
const gear_arr = [5,12,18,23]
const gear_modulate_engage = 0.05
const gear_modulate_down = 0.0
const gear_modulate_up = 0.1
const gear_treshold = 1.5
var note = 0
const note_arr = [1,1,2,1.496,1.414,1.335,1.189,1,1.189,1.335]
const lenght_arr = [1,1,2,3,2,2,2,1,1,1]
var last_note_megalo = 0
var megalo = false

func _ready() -> void:
	Global.hp = Global.max_hp
	real_engine_force = engine_force_value * (Global.hp / 100)
	$CameraBase/Camera3D/ProgressBar.value = Global.hp

func _physics_process(delta: float):
	#print(real_engine_force)
	_steer_target = Input.get_axis(&"ui_right", &"ui_left")
	_steer_target *= STEER_LIMIT

	# Engine sound simulation (not realistic, as this car script has no notion of gear or engine RPM).
	engine_pitch = min(sfx_pitch_rev_max,sfx_pitch_rev_bias + linear_velocity.length() * sfx_pitch_speed_weight) - gear * gear_modulate_engage
	engine_vol = min(sfx_vol_rev_max,sfx_vol_rev_bias + linear_velocity.length() * sfx_vol_speed_weight)

	if linear_velocity.length() > gear_arr[min(3,gear)] + gear_treshold and gear < 4:
		gear += 1
		$EngineSound.pitch_scale -= gear_modulate_up
	if linear_velocity.length() < gear_arr[max(0,gear-1)] - gear_treshold and gear > 0:
		gear -= 1
		$EngineSound.pitch_scale += gear_modulate_down

	# Change pitch smoothly to avoid abrupt change on collision.
	$EngineSound.pitch_scale = lerpf($EngineSound.pitch_scale, engine_pitch, 0.2*abs(engine_pitch-$EngineSound.pitch_scale))
	$EngineSound.volume_linear = lerpf($EngineSound.volume_linear, engine_vol, 0.2)
	$DriftSound.volume_linear = max(0,min(linear_velocity.length(),drift_treshold)-drift_treshold_lower)/(drift_treshold-drift_treshold_lower)/$Wheel2.wheel_friction_slip
	if abs(linear_velocity.length() - previous_speed) > 1.0:
		# Sudden velocity change, likely due to a collision. Play an impact sound to give audible feedback,
		# and vibrate for haptic feedback.
		$ImpactSound.play()
		Input.vibrate_handheld(100)
		
		for joypad in Input.get_connected_joypads():
			Input.start_joy_vibration(joypad, 0.5, 1.0, 0.4)
		Global.hp -= 10
		real_engine_force = engine_force_value * (Global.hp / 100)
		$CameraBase/Camera3D/ProgressBar.value = Global.hp

	# Automatically ui_up when using touch controls (reversing overrides acceleration).
	if DisplayServer.is_touchscreen_available() or Input.is_action_pressed(&"forward"):
		# Increase engine force at low speeds to make the initial acceleration faster.
		var speed := linear_velocity.length()
		if speed < 5.0 and not is_zero_approx(speed):
			engine_force = clampf(real_engine_force * 5.0 / speed, 0.0, 100.0)
		else:
			engine_force = real_engine_force

		if not DisplayServer.is_touchscreen_available():
			# Apply analog throttle factor for more subtle acceleration if not fully holding down the trigger.
			engine_force *= Input.get_action_strength(&"forward")
	else:
		engine_force = 0.0

	if Input.is_action_pressed(&"backwards"):
		# Increase engine force at low speeds to make the initial reversing faster.
		var speed := linear_velocity.length()
		if speed < 5.0 and not is_zero_approx(speed):
			engine_force = -clampf(real_engine_force * BRAKE_STRENGTH * 5.0 / speed, 0.0, 100.0)
		else:
			engine_force = -engine_force_value * BRAKE_STRENGTH

		# Apply analog brake factor for more subtle braking if not fully holding down the trigger.
		engine_force *= Input.get_action_strength(&"backwards")
	if Input.is_action_pressed("handbrake"):
		if linear_velocity.length() < drift_treshold:
			if linear_velocity.length() > drift_treshold_lower:
				$Wheel2.wheel_friction_slip = 5
				$Wheel4.wheel_friction_slip = 5
				brake = 5
			else:
				$Wheel2.wheel_friction_slip = 7
				$Wheel4.wheel_friction_slip = 7
				brake = 10
		else:
			brake = 0
			if not $DriftSound.playing:
				$DriftSound.play()
			$Wheel2.wheel_friction_slip = 0.9
			$Wheel4.wheel_friction_slip = 0.9
	if Input.is_action_just_released("handbrake"):
		$Wheel2.wheel_friction_slip = 2.0
		$Wheel4.wheel_friction_slip = 2.0
		brake = 0
		
	if Input.is_action_just_pressed("special"):
		if randi_range(0,10) == 0:
			megalo = true
		else: 
			megalo = false
			last_note_megalo = 0
			note = 0
			$HonkSound.pitch_scale = 1
	if Input.is_action_pressed("special"):
		if note == 10:
			$HonkSound.stop()
		else:	
			$HonkSound.play()
			if megalo:
				last_note_megalo += delta*10
				$HonkSound.pitch_scale = note_arr[note]
				if lenght_arr[note] < last_note_megalo:
					last_note_megalo -= lenght_arr[note]
					note += 1
					$HonkSound.stop()
	if Input.is_action_just_released("special"):
		$HonkSound.stop()
	
		
	steering = move_toward(steering, _steer_target, STEER_SPEED * delta)
	previous_speed = linear_velocity.length()
