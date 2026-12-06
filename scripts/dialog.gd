extends StaticBody2D
class_name Dialog

const COOLDOWN_TIME = 1.2

@export var _lines: Dictionary[Inventory.Items, ItemDialog]
@export var _finishing_scene: PackedScene
@export var _gives: Array[Inventory.Items]

var time_since_talking = 0

@onready var _sprite = $Sprite2D
@onready var _dialog_sound = $DialogSound

func _process(delta: float) -> void:
	time_since_talking += delta

func talk_towards(location: Vector2):
	if time_since_talking < COOLDOWN_TIME:
		return []
	
	_dialog_sound.play()

	if !Inventory.instance.get_looking_for():
		Inventory.instance.set_looking_for(Inventory.Items.BONE)

	var looking_for: Inventory.Items = Inventory.instance.get_looking_for()
	var desired_item_count: int = Inventory.instance.get_item_count(looking_for)

	if desired_item_count < _lines[looking_for].threshold or len(_lines[looking_for].after_lines) == 0:
		InterfaceLayer.instance.append_dialog(_lines[looking_for].before_lines)
	else:
		InterfaceLayer.instance.append_dialog(_lines[looking_for].after_lines)

	InterfaceLayer.instance.done_dialog.connect(_after_dialog)
	
	if location.x > global_position.x + 2:
		_sprite.is_flipped = true
	elif location.x < global_position.x - 2:
		_sprite.is_flipped = false
	
	return _gives

func _after_dialog():
	time_since_talking = 0

	var looking_for: Inventory.Items = Inventory.instance.get_looking_for()
	var desired_item_count: int = Inventory.instance.get_item_count(looking_for)

	if desired_item_count >= _lines[looking_for].threshold:
		if _lines[looking_for].new_character_sprite:
			_sprite.texture = _lines[looking_for].new_character_sprite

		# Convoluted way to derive what the next item is that the skeleton is asking for

		var next_index: int = _lines.keys().find(looking_for) + 1

		if next_index + 1 <= len(_lines):
			var next: Inventory.Items = _lines.keys()[next_index]

			Inventory.instance.set_looking_for(next)
		elif _finishing_scene != null:
			get_tree().change_scene_to_packed(_finishing_scene)
			return
	
	for item in _gives:
		InterfaceLayer.instance.show_count(item)
	
	InterfaceLayer.instance.done_dialog.disconnect(_after_dialog)
