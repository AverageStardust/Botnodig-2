extends Entity
class_name ClaudeBoss

const RANDOM_MOVEMENT_CHANCE = 0.02

@onready var _regular_sprite: CharacterSprite = $RegularCharacterSprite
@onready var _dying_sprite: CharacterSprite = $DyingCharacterSprite

var _next_move: Vector2
var _stop_moving = true
var _possible_directions = [-1, 1]

# # Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_regular_sprite.visible = true
	_dying_sprite.visible = false

	_next_move = Vector2(1, 0)

	super._ready()

func _rand_direction(basis: Vector2) -> Vector2:
	if abs(basis) == Vector2(0, 1):
		return Vector2(_possible_directions.pick_random(), 0)
	elif abs(basis) == Vector2(1, 0):
		return Vector2(0, _possible_directions.pick_random())

	return Vector2(0, 0)

func _physics_process(_delta: float) -> void:
	if _stop_moving == false:
		var move_status = _move_if_allowed(_next_move)

		if not move_status or randf() > (1 - RANDOM_MOVEMENT_CHANCE):
			_next_move = _rand_direction(_next_move)

	super._process(_delta)

func _on_ran_into(node: Node2D):
	if node is HumanSlop:
		_regular_sprite.visible = false
		_dying_sprite.visible = true

		# TODO: implement a timer that leads to claude death
		
func activate():
	_stop_moving = false