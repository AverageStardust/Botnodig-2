extends Entity
class_name ClaudeBoss

const RANDOM_MOVEMENT_CHANCE = 0
const DIRECTION_CHANGE_COOLDOWN = 100 # ms

@onready var _regular_sprite: CharacterSprite = $RegularCharacterSprite
@onready var _dying_sprite: CharacterSprite = $DyingCharacterSprite
@onready var _pathfinding_agent: NavigationAgent2D = $NavigationAgent2D

@export var _death_dialog: Dialog
@export var _flee_events: Dictionary[Node, Vector2]
@export var _path_area: Rect2i
@export var _cell_size: Vector2
@export var _avoidance_zones: Array[Rect2i]

var _next_move: Vector2
var _stop_moving = true
# var _pathfinding_path: Vector2i
var _is_pathfinding: bool = false
var _possible_directions = [-1, 1]
var _last_direction_change: int = 0
var _astar_grid: AStarGrid2D


# # Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_regular_sprite.visible = true
	_dying_sprite.visible = false

	_next_move = Vector2(1, 0)

	_astar_grid = AStarGrid2D.new()
	_astar_grid.region = _path_area
	_astar_grid.cell_size = _cell_size
	_astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES

	for zone in _avoidance_zones:
		_astar_grid.fill_solid_region(zone)

	_astar_grid.update()

	for node in _flee_events:
		node.output.connect(_on_flee_trigger.bind(node))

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
			var current_agent_position: Vector2 = global_position
			var next_path_position: Vector2 = _pathfinding_agent.get_next_path_position()

			var direction = current_agent_position.direction_to(next_path_position)

			print("s ", move(round(direction)), " ", round(direction), direction, " ", next_path_position, global_position)
		else:
			var move_status = move(_next_move)

			# _stop_moving = true

			if Time.get_ticks_msec() - _last_direction_change > DIRECTION_CHANGE_COOLDOWN and (not move_status or randf() > (1 - RANDOM_MOVEMENT_CHANCE)):
				_next_move = _rand_direction(_next_move)
				_last_direction_change = Time.get_ticks_msec()

	# _pathfinding_agent.

	super._process(_delta)

func _on_ran_into(node: Node2D):
	if node is HumanSlop:
		_regular_sprite.visible = false
		_dying_sprite.visible = true

		Singleton.interface_set_dialog(_death_dialog)
		Singleton.interface_get_dialog_done().connect(_dialog_done)

func _dialog_done():
	queue_free()

func _on_flee_trigger(status: bool, node: Node):
	_is_pathfinding = true
	_pathfinding_agent.target_position = _flee_events[node]
	# _pathfinding_path = _astar_grid.get_point_path(position, _flee_events[node])


func _on_pathfinding_complete():
	_is_pathfinding = false
		
func activate():
	_stop_moving = false