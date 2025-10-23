extends Area3D

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var is_active: bool = false
var is_in_dropzone
var checkpoint_index: int = -1

#signal checkpoint_got
func _ready() -> void:
	$/root/Node3D/Label.text = str("Score: ", Global.score, " Level: ", Global.level)
	await get_tree().process_frame
	CheckpointManager.register_checkpoint(self)
	checkpoint_index = CheckpointManager.checkpoints.find(self)
	disable_checkpoint()
func enable_checkpoint() -> void:
	is_active = true
	mesh_instance.visible = true
func disable_checkpoint() -> void:
	is_active = false
	mesh_instance.visible = false
func _on_area_entered(area: Area3D) -> void:
	if area.is_in_group("van") and is_active:
		is_in_dropzone = true
func _on_area_exited(area: Area3D) -> void:
	if area.is_in_group("van") and is_active:
		is_in_dropzone = false

func _confirm():
	disable_checkpoint()
	CheckpointManager.on_checkpoint_collected()
	var base = 100 + 10 * Global.level
	if Global.checkpoint_counter == 4:
		Global.checkpoint_counter = 0
		Global.level += 1
		Global.hp = Global.max_hp
		$/root/Node3D/CarBase/Body/CameraBase/Camera3D/ProgressBar.value = Global.hp
	if Global.is_in_park:
		base += base * $/root/Node3D/Timer.time_left / $/root/Node3D/Timer._base_duration
	if Global.is_perfect:
		base *= 1.1
	Global.checkpoint_counter += 1
	$/root/Node3D/Timer._reset()
	Global.score += base
	$/root/Node3D/Label.text = str("Score: ", Global.score, " Level: ", Global.level)
	
	if Global.is_perfect:
		$"/root/Node3D/CarBase/Body/Perfect".play()
		$"/root/Node3D/perfect".show()
	elif Global.is_in_park:
		$"/root/Node3D/CarBase/Body/Good".play()	
		$"/root/Node3D/good".show()
	else:
		$"/root/Node3D/CarBase/Body/Bad".play()
		$"/root/Node3D/okay".show()
	
	await get_tree().create_timer(2.0).timeout
	$"/root/Node3D/good".hide()
	$"/root/Node3D/okay".hide()
	$"/root/Node3D/perfect".hide()
func _process(delta: float) -> void:
	if Input.is_action_pressed("handbrake") and is_in_dropzone and is_active and $/root/Node3D/CarBase/Body.linear_velocity.length() < 2.0:
		_confirm()
	
		
		
