extends StaticBody2D
class_name NPC

const COOLDOWN_TIME = 1.2

@export var _dialog: Dialog

var _time_since_talking = 0

@onready var _sprite = $Sprite2D
@onready var _collider = $CollisionShape2D
@onready var _dialog_sound = $DialogSound

func _process(delta: float) -> void:
	_time_since_talking += delta
	
	if Singleton.interface_has_dialog():
		_time_since_talking = 0

func talk_towards(location: Vector2):
	if _time_since_talking < COOLDOWN_TIME:
		return
	
	_dialog_sound.play()
	
	if location.x > global_position.x + 2:
		_sprite.is_flipped = true
	elif location.x < global_position.x - 2:
		_sprite.is_flipped = false

	Singleton.interface_set_dialog(_dialog, _sprite, _collider)
