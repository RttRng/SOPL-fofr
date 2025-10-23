extends TextureRect

@export var target: Node3D
@export var player: Node3D

func _process(_delta):
	if not target or not player:
		return

	var player_pos = player.global_position
	var target_pos = target.global_position
	var dir = (target_pos - player_pos)
	dir.y = 0
	dir = dir.normalized()

	# Get player’s forward direction
	var forward = -player.global_transform.basis.z
	forward.y = 0
	forward = forward.normalized()

	# Compute angle between forward and target
	var angle = atan2(dir.x, dir.z) - atan2(forward.x, forward.z)
	rotation = angle
