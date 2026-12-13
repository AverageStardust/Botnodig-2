extends Entity
class_name Player

@onready var _sprite: CharacterSprite = $CharacterSprite

func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	
	Inventory.increment_item(Inventory.Item.CLAUDE_KEY, 1)

func _process(_delta: float) -> void:	
	if not Singleton.interface_has_dialog():
		# We need seperate dead zones in the x and y axies.
		# Otherwise it will be immposible to walk straight on joystick.
		var x_direction = Input.get_axis("move_left", "move_right")
		var y_direction = Input.get_axis("move_up", "move_down")
		
		move(Vector2(x_direction, y_direction))
		
		if x_direction:
			_sprite.is_flipped = x_direction < 0
	
	super._process(_delta)

func _on_ran_into(node: Node2D):
	if node is NPC:
		node.talk_towards(global_position)
	elif node is LockedDoor:
		node._on_input(true)
