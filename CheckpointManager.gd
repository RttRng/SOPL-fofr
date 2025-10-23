extends Node

var checkpoints: Array[Area3D] = []
var current_checkpoint_index: int = -1
var total_checkpoints: int = 7 
var registered_count: int = 0
var pending_collection: bool = false

var arrow: Node3D = null

func get_arrow() -> Node3D:
	if arrow == null or not is_instance_valid(arrow):
		arrow = get_node_or_null("/root/Node3D/CarBase/Body/CameraBase/Camera3D/Arrow3D")
	return arrow

func register_checkpoint(checkpoint: Area3D) -> void:
	if not checkpoint in checkpoints:
		checkpoints.append(checkpoint)
		registered_count += 1
	if registered_count >= total_checkpoints:
		await get_tree().process_frame
		enable_random_checkpoint()

func schedule_checkpoint_collection() -> void:
	if not pending_collection:
		pending_collection = true
		await get_tree().process_frame
		on_checkpoint_collected()
		pending_collection = false

func enable_random_checkpoint() -> void:
	if checkpoints.is_empty():
		return

	await get_tree().create_timer(0.01).timeout

	var available_indices = range(checkpoints.size())
	if current_checkpoint_index != -1 and available_indices.size() > 1:
		available_indices.erase(current_checkpoint_index)

	if available_indices.size() > 0:
		var random_index = available_indices[randi() % available_indices.size()]
		var next_checkpoint = checkpoints[random_index]

		if next_checkpoint and next_checkpoint.has_method("enable_checkpoint"):
			next_checkpoint.enable_checkpoint()
			current_checkpoint_index = random_index

			# 🧭 Update arrow dynamically (fetches it safely)
			var arrow_ref = get_arrow()
			
			arrow_ref.target = next_checkpoint
			
func on_checkpoint_collected() -> void:
	enable_random_checkpoint()
