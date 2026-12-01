extends Entity
class_name Player

enum Items {BONE, SLIMY_BONE, APPLE, ROTTING_APPLE}

@export var _items: Dictionary[Items, int] = {
	Items.BONE: 0,
	Items.APPLE: 0,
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
	if item_type == Items.SLIMY_BONE or item_type == Items.BONE:
		_items[Items.BONE] += 1
		InterfaceLayer.instance.set_value(item_type, _items[Items.BONE])
	elif item_type == Items.APPLE or item_type == Items.ROTTING_APPLE:
		_items[Items.APPLE] += 1
		InterfaceLayer.instance.set_value(item_type, _items[Items.APPLE])

func get_item_count(item_type: Items):
	return _items[item_type]

func _on_ran_into(node: Node2D):
	if node is Dialog:
		var items = node.talk_towards(global_position)
		
		if len(items) > 0:
			var item = items.pop_front()

			InterfaceLayer.instance.done_dialog.connect(_collect_after_dialog.bind(item))

func _collect_after_dialog(item):
	collect(item)
	
	InterfaceLayer.instance.done_dialog.disconnect(_collect_after_dialog)
