extends Timer

## base duration of the timer
@export var _base_duration: float = 60.0
## difference for each level increase
@export var difference: float = 2.0

func _reset():
	stop()
	start(_base_duration - (difference * Global.level))
