extends Area2D
class_name RoomManager

static var instance: RoomManager

@export var player: Entity
@export var palette_layer: PaletteLayer
@export var camera: Camera

var _preivous_room: Room

func _enter_tree() -> void:
	instance = self
	
func _exit_tree() -> void:
	instance = null

func _process(_delta: float) -> void:
	var room: Room = get_at(player.get_target_grid_position())
	
	if room != null:
		if _preivous_room != room:
			if not room.is_complete:
				room.reset()
				
			_preivous_room = room
		
		palette_layer.set_room(room)
		
		var rect = room.shape.get_rect()
		rect.position += room.position + global_position
		camera.set_rect(rect)

func get_at(pos: Vector2) -> Room:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = pos
	query.collide_with_areas = true
	query.collide_with_bodies = false
	
	for collision in space_state.intersect_point(query):
		if collision.collider is RoomManager:
			var shape = collision.collider.shape_owner_get_owner(collision.shape)
			if shape is Room:
				return shape
	
	return null
