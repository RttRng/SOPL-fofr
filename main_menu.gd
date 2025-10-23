extends Control
var arr

func _ready() -> void:
	if Global.reset:
		get_tree().reload_current_scene()
		Global.reset = false

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main.tscn")
	Global.reset = true

func _on_button_2_pressed() -> void:
	get_tree().quit(0)

@onready var C = $C
@onready var Down = $Down
@onready var Up = $Up
@onready var Left = $Left
@onready var Right = $Right
@onready var Space = $Space
@onready var Shift = $Shift
@onready var Accept = $Accept
@onready var Cancel = $Cancel
@onready var Triangle = $Triangle
@onready var Square = $Square
@onready var Lstick = $Lstick
@onready var RT =$RT
@onready var LT = $LT
@onready var Circle = $Circle
@onready var is_ready = true
	

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		_on_button_pressed()
	if Input.is_action_pressed("ui_cancel"):
		_on_button_2_pressed()
		
	arr = Input.get_connected_joypads()
	if is_ready:
		if arr.is_empty():
			C.show()
			Down.show()
			Up.show()
			Left.show()
			Right.show()
			Space.show()
			Shift.show()
			Accept.hide()
			Cancel.hide()
			Triangle.hide()
			Circle.hide()
			Square.hide()
			Lstick.hide()
			RT.hide()
			LT.hide()
		else:
			C.hide()
			Down.hide()
			Up.hide()
			Left.hide()
			Right.hide()
			Space.hide()
			Shift.hide()
			Accept.show()
			Cancel.show()
			Triangle.show()
			Circle.show()
			Square.show()
			Lstick.show()
			RT.show()
			LT.show()
	
		
