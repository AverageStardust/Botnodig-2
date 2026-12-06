extends Area2D
class_name OrchardTree

const SHAKE_SPEED = 32 # TODO: Shake the tree when it is interacted with

var _collected = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _pickup_sound: AudioStreamPlayer2D = $PickupSound

func _process(_delta: float) -> void:
	if !_collected:
		for body in get_overlapping_bodies():
			if body is Player:
				body.collect(Inventory.Items.APPLE)
				_collected = true
				
				_pickup_sound.play()
