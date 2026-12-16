extends Entity
class_name ClaudeBoss

const RANDOM_MOVEMENT_CHANCE = 0
const DIRECTION_CHANGE_COOLDOWN = 100 # ms

@onready var _regular_sprite: CharacterSprite = $RegularCharacterSprite
@onready var _dying_sprite: CharacterSprite = $DyingCharacterSprite
@onready var _pathfinding_agent: NavigationAgent2D = $NavigationAgent2D

@export var _death_dialog: Dialog
@export var _flee_events: Dictionary[Node, Vector2]

var _next_move: Vector2
var _stop_moving = true
var _is_pathfinding: bool = false
var _pathfinding_target: Node
var _last_position: Vector2
var _possible_directions = [-1, 1]
var _last_direction_change: int = 0
var _triggers: Dictionary[Node, Callable]

# # Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_regular_sprite.visible = true
	_dying_sprite.visible = false

	_next_move = Vector2(1, 0)

	for node in _flee_events:
		_triggers.set(node, _on_flee_trigger.bind(node))
		node.output.connect(_triggers[node])

	_pathfinding_agent.navigation_finished.connect(_on_pathfinding_complete)

	super._ready()

func _rand_direction(basis: Vector2) -> Vector2:
	if abs(basis) == Vector2(0, 1):
		return Vector2(_possible_directions.pick_random(), 0)
	elif abs(basis) == Vector2(1, 0):
		return Vector2(0, _possible_directions.pick_random())

	return Vector2(0, 0)

func _physics_process(_delta: float) -> void:
	if _stop_moving == false:
		if _is_pathfinding:
			var next_path_position: Vector2 = _pathfinding_agent.get_next_path_position()

			if _last_position == position or _pathfinding_agent.is_target_reached():
				_pathfinding_agent.target_position = position
				_pathfinding_agent.target_position = _flee_events[_pathfinding_target]

			var current_agent_position: Vector2 = global_position
			var direction = round(current_agent_position.direction_to(next_path_position))

			move(direction)
		elif not get_is_moving():
			var move_status = move(_next_move)

			if Time.get_ticks_msec() - _last_direction_change > DIRECTION_CHANGE_COOLDOWN and (not move_status or randf() > (1 - RANDOM_MOVEMENT_CHANCE)):
				_next_move = _rand_direction(_next_move)
				_last_direction_change = Time.get_ticks_msec()

	_last_position = position

	super._process(_delta)

func _claude_die():
	_stop_moving = true
	_regular_sprite.visible = false
	_dying_sprite.visible = true

	Singleton.interface_set_dialog(_death_dialog)
	Singleton.interface_get_dialog_done().connect(_dialog_done)

func _dialog_done():
	queue_free()

func _on_flee_trigger(status: bool, node: Node):
	await get_tree().create_timer(1.0).timeout

	if status:
		_pathfinding_target = node
		_is_pathfinding = true
		_pathfinding_agent.target_position = _flee_events[_pathfinding_target]
	else:
		_is_pathfinding = false
		_pathfinding_agent.target_position = position

func _on_pathfinding_complete():
	_is_pathfinding = false

	if _pathfinding_agent.is_target_reached():
		_pathfinding_target.output.disconnect(_triggers[_pathfinding_target])
		_triggers.erase(_pathfinding_target)

	if len(_triggers) == 0:
		_claude_die()
		
func activate():
	_stop_moving = false
