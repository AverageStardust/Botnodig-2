extends Entity

var next_move: Vector2
var stop_moving = false
var _possible_directions = [-1, 1]

# # Called when the node enters the scene tree for the first time.
func _ready() -> void:
	next_move = Vector2(1, 0)	

	super._ready()

func rand_direction(basis: Vector2) -> Vector2:
	if basis == Vector2(0, 1) or basis == Vector2(0, -1):
		return Vector2(_possible_directions.pick_random(), 0)
	elif basis == Vector2(1, 0) or basis == Vector2(-1, 0):
		return Vector2(0, _possible_directions.pick_random())

	return Vector2(0, 0)

func _physics_process(_delta: float) -> void:
	if stop_moving == false:
		var move_status = _move_if_allowed(next_move)

		if not move_status:
			next_move = rand_direction(next_move)

	super._process(_delta)
