extends CharacterBody2D
class_name Entity

signal ran_into(node: Node2D)
signal pushed(node: Node2D)

const GRID_SIZE = 8
const MAX_SPEED = 36.0
const ACCELERATION = 12.0

@export var move_sound: AudioStreamPlayer2D
@export var slip_sound: AudioStreamPlayer2D
@export var is_moveable: bool = true
@export var can_leave_room: bool = true
@export var can_push_others: bool = true
@export var advanced_hit_detection: bool = false

var _grid_position: Vector2
var _future_grid_position: Vector2
var _slip_direction: Vector2
var _is_moving_horizontal: bool = false
var _is_moving_vertical: bool = false
var _speed: float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_grid_position = (global_position / GRID_SIZE).round() * GRID_SIZE
	_future_grid_position = _grid_position
	global_position = _grid_position

func _process(delta: float) -> void:
	if _slip_direction != Vector2.ZERO && _future_grid_position == _grid_position:
		if not _move_if_allowed(_slip_direction):
			_slip_direction = Vector2.ZERO
	
	if global_position == _future_grid_position:
		_speed = 0
	else:
		_speed = lerp(_speed, MAX_SPEED, delta * ACCELERATION)
		
	global_position = global_position.move_toward(_future_grid_position, delta * _speed)
	
	if global_position.x == _future_grid_position.x:
		_grid_position.x = _future_grid_position.x
		_is_moving_horizontal = false
		if (_slip_direction.x != 0 && not Singleton.ground_is_slipery(_grid_position)):
			_slip_direction = Vector2.ZERO
	
	if global_position.y == _future_grid_position.y:
		_grid_position.y = _future_grid_position.y
		_is_moving_vertical = false
		if (_slip_direction.y != 0 && not Singleton.ground_is_slipery(_grid_position)):
			_slip_direction = Vector2.ZERO

func move(direction: Vector2) -> bool:
	if not is_moveable or _slip_direction != Vector2.ZERO:
		return false
	
	var success = false
	
	if direction.x != 0 and not _is_moving_horizontal:
		var offset = Vector2(sign(direction.x) * GRID_SIZE, 0)
		
		if _move_if_allowed(offset):
			_is_moving_horizontal = true
			success = true
	
	if _slip_direction != Vector2.ZERO:
		return success
	
	if direction.y != 0 and not _is_moving_vertical:
		var offset = Vector2(0, sign(direction.y) * GRID_SIZE)
		
		if _move_if_allowed(offset):
			_is_moving_vertical = true
			success = true
	
	return success

func _move_if_allowed(offset: Vector2) -> bool:
	if not can_leave_room:
		var current_room = Singleton.rooms_get_at(get_target_grid_position())
		var next_room = Singleton.rooms_get_at(get_target_grid_position() + offset)
		if current_room != next_room:
			return false
	
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.collision_mask = collision_mask
	
	# If moving, check both current and future position.
	if _future_grid_position != _grid_position:
		# Don't move if there is anything in the way.
		query.position = get_current_grid_position() + offset
		if _get_primary_blocking_body(space_state, query) != null:
			return false
		
		# Don't move if there will be anything in the way.
		query.position = get_target_grid_position() + offset
		if _get_primary_blocking_body(space_state, query) != null:
			return false
	else:
		query.position = get_current_grid_position() + offset
		
		# Don't move if there are multible entities, or any non-entities in the way.
		var body = _get_primary_blocking_body(space_state, query)
		if body != null:
			if body is Entity and can_push_others:
				# Try to push one entity if present.
				if body.move(offset):
					body._speed = _speed
					pushed.emit(body)
				else:
					return false
			else:
				ran_into.emit(body)
				return false
	
	_future_grid_position += offset
	
	if (_slip_direction == Vector2.ZERO and Singleton.ground_is_slipery(_future_grid_position)):
		_slip_direction = offset
	
	if _slip_direction != Vector2.ZERO and slip_sound != null:
		slip_sound.play()
	elif move_sound != null:
		move_sound.play()
	
	return true

func _get_primary_blocking_body(space_state, query):
	var blocking_bodies = space_state.intersect_point(query)
	
	for body in blocking_bodies:
		var collider = body.collider

		if collider == self:
			continue
		else:
			return collider

func get_current_grid_position():
	return _grid_position + Vector2(GRID_SIZE, GRID_SIZE) / 2 

func get_target_grid_position():
	return _future_grid_position + Vector2(GRID_SIZE, GRID_SIZE) / 2 

func get_is_moving():
	return _is_moving_horizontal or _is_moving_vertical
