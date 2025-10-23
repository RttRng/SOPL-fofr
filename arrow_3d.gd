extends Node3D

@export var target: Node3D
@export var distance_from_camera: float = 2.0
@export var height_offset: float = 0.0

func _process(_delta):
	if not target:
		visible = false
		return
	else:
		visible = true

	var camera = get_viewport().get_camera_3d()
	if not camera:
		return

	var target_pos = target.global_position
	var camera_pos = camera.global_position
	var direction = (target_pos - camera_pos).normalized()

	global_position = camera_pos + camera.global_transform.basis.z * -distance_from_camera + Vector3.UP * height_offset
	look_at(target_pos, Vector3.UP)
