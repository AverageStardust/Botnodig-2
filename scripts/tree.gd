extends Area2D
class_name OrchardTree

const SHAKE_SPEED = 2.5
const SHAKE_SLOWDOWN_RATE = 0.04

@export var _has_apple: bool
@export var _dialog: Dialog

var _rotation_speed = 0
var _had_player_overlapping = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _pickup_sound: AudioStreamPlayer2D

func _ready():
	if _has_apple:
		_pickup_sound = $PickupSound

func _process(delta: float) -> void:
	var overlapping_player = null
	for body in get_overlapping_bodies():
		if body is Player:
			overlapping_player = body
	
	if not _had_player_overlapping and overlapping_player != null:
		_rotation_speed = SHAKE_SPEED
		if _has_apple:
			Singleton.interface_set_dialog(_dialog)
			_sprite.frame = 1
			_has_apple = false
			_pickup_sound.play()
	
	_had_player_overlapping = overlapping_player != null
	
	rotation += _rotation_speed * delta
	_rotation_speed -= rotation
	_rotation_speed *= 1 - SHAKE_SLOWDOWN_RATE
