extends NinePatchRect
class_name CountRect

@export var _display_time: float = 4.0
@export var _fade_speed: float = 3.5
var _current_display_time: float = 0

@onready var _count: Label = $Count

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if _current_display_time > 0:
		_current_display_time -= delta
		self.modulate.a = move_toward(self.modulate.a, 1, delta * _fade_speed)
		# print("fade 1")
	else:
		self.modulate.a = move_toward(self.modulate.a, 0, delta * _fade_speed)

		# print("fade 0")

func display():
	print("SHOWING")
	self._current_display_time = _display_time

func set_value(new_value: int):
	_count.text = str(new_value)
	display()