extends Area2D
class_name Bone

const FLOAT_SPEED = 32
const FADE_SPEED = 1.25

@export var _dialog: Dialog

var _collected = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _pickup_sound: AudioStreamPlayer2D = $PickupSound

func _process(_delta: float) -> void:
	if _collected:
		position.y -= _delta * FLOAT_SPEED
		_sprite.modulate.a -= _delta * FADE_SPEED
		
		if _sprite.modulate.a <= 0:
			queue_free()
	elif monitoring:
		for body in get_overlapping_bodies():
			if body is Player:
				Singleton.interface_set_dialog(_dialog)
				_collected = true
				_pickup_sound.play()
