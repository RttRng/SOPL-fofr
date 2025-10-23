extends Node3D

func _ready() -> void:
	if Global.reset:
		Global.reset = false
		get_tree().reload_current_scene()
		return
	$Timer._reset()
	get_tree().paused = false
	$TimerBar.max_value = $Timer._base_duration
	await get_tree().create_timer(1.0).timeout
	set_process(true)
	Global.level = 0
	Global.score = 0
	Global.checkpoint_counter = 0
	$Label.text = ""


func _process(delta: float) -> void:
	$TimerBar.value = $Timer.time_left -0.2
	$TimerBar/Label.text = str($TimerBar.value," s")


func _on_timer_timeout() -> void:
	Global.reset = true
	get_tree().change_scene_to_file("res://over.tscn")
