extends Control

func _ready() -> void:
	if Global.reset:
		get_tree().reload_current_scene()
		Global.reset = false
	$Score.text = str("Skóre: ",Global.score)


func _on_button_pressed() -> void:
	Global.reset = true
	get_tree().current_scene.queue_free()
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		_on_button_pressed()
