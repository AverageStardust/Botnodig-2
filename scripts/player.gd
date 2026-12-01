extends Entity
class_name Player

enum Items {BONE, SLIMY_BONE, APPLE}

@export var _items: Dictionary[Items, Dictionary] = {
	Items.BONE: {
		"count": 0,
		"pickup_dialog": "[You found an old bone]"
	},
	Items.SLIMY_BONE: {
		"count": 0,
		"pickup_dialog": "[You found a slimy bone]"
	},
	Items.APPLE: {
		"count": 0,
		"pickup_dialog": "[You found a rotting apple]"
	}
}

@onready var _sprite: CharacterSprite = $CharacterSprite

static var instance: Player

func _enter_tree() -> void:
	instance = self

func _exit_tree() -> void:
	instance = null

func _process(_delta: float) -> void:	
	if not InterfaceLayer.instance.has_dialog():
		# We need seperate dead zones in the x and y axies.
		# Otherwise it will be immposible to walk straight on joystick.
		var x_direction = Input.get_axis("move_left", "move_right")
		var y_direction = Input.get_axis("move_up", "move_down")
		
		move(Vector2(x_direction, y_direction))
		
		if x_direction:
			_sprite.is_flipped = x_direction < 0
	
	super._process(_delta)

func collect(item_type: Items):
	_items[item_type]["count"] += 1
	InterfaceLayer.instance.set_value(Player.Items.BONE, _items[item_type]["count"])
	InterfaceLayer.instance.append_dialog([_items[item_type]["pickup_dialog"]])

func get_item_count(item_type: Items):
	return _items[item_type]["count"]

func _on_ran_into(node: Node2D):
	if node is Dialog:
		var items = node.talk_towards(global_position)
		
		if len(items) > 0:
			InterfaceLayer.instance.done_dialog.connect(_collect_after_dialog.bind([items]))

func _collect_after_dialog(items):
	for item in items:
		collect(item)
	
	InterfaceLayer.instance.done_dialog.disconnect(_collect_after_dialog)
