extends Area3D

func _on_area_entered(area: Area3D) -> void:
	if area.is_in_group("van"):
		Global.is_in_park = true
	var wheelnumber := 0
	for wheel in self.get_overlapping_areas():
		if wheel.is_in_group("wheel"):
			wheelnumber += 1
	if wheelnumber == 4:
		Global.is_perfect = true
	else:
		Global.is_perfect = false

func _on_area_exited(area: Area3D) -> void:
	if area.is_in_group("van"):
		Global.is_in_park = false
	var wheelnumber := 0
	for wheel in self.get_overlapping_areas():
		if wheel.is_in_group("wheel"):
			wheelnumber += 1
	if wheelnumber == 4:
		Global.is_perfect = true
	else:
		Global.is_perfect = false
