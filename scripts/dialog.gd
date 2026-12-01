extends StaticBody2D
class_name Dialog

const COOLDOWN_TIME = 1.2

# _lines = Array[String](["I was tired of sleeping in that dirty hole.", "Wait a minute... something is wrong.", "Oh silly me, I lost all my bones while climbing out!", "Could you help find me find 5 bones?", "* Woof, bark baark *", "(Sure thing, I love finding bones!)"])
# _alt_lines = Array[String](["Thank you dog! This should be enough bones.", "Just give me a moment..."])

@export var _lines: Dictionary[Player.Items, ItemDialog]
@export var _alt_loads_scene: PackedScene = null
@export var _gives: Array[Player.Items]

var time_since_talking = 0

@onready var _sprite = $Sprite2D
@onready var _dialog_sound = $DialogSound

func _process(delta: float) -> void:
	time_since_talking += delta

func talk_towards(location: Vector2):
	if time_since_talking < COOLDOWN_TIME:
		return []
	
	_dialog_sound.play()

	var bone_count = Player.instance.get_item_count(Player.Items.BONE)
	var slimy_bone_count = Player.instance.get_item_count(Player.Items.SLIMY_BONE)
	var apple_count = Player.instance.get_item_count(Player.Items.APPLE)
	
	if bone_count + slimy_bone_count < _lines[Player.Items.BONE].threshold:
		InterfaceLayer.instance.append_dialog(_lines[Player.Items.BONE].before_lines)
	else:
		InterfaceLayer.instance.append_dialog(_lines[Player.Items.BONE].after_lines)

		if apple_count < _lines[Player.Items.APPLE].threshold:
			InterfaceLayer.instance.append_dialog(_lines[Player.Items.APPLE].before_lines)
		
	InterfaceLayer.instance.done_dialog.connect(_after_dialog)
	
	if location.x > global_position.x + 2:
		_sprite.is_flipped = true
	elif location.x < global_position.x - 2:
		_sprite.is_flipped = false
	
	return _gives

func _after_dialog():
	time_since_talking = 0

	var bone_count = Player.instance.get_item_count(Player.Items.BONE)
	var slimy_bone_count = Player.instance.get_item_count(Player.Items.SLIMY_BONE)
	
	if bone_count + slimy_bone_count >= _lines[Player.Items.BONE].threshold and _alt_loads_scene != null:
		get_tree().change_scene_to_packed(_alt_loads_scene)
		return
	
	for item in _gives:
		InterfaceLayer.instance.show_count(item)
	
	InterfaceLayer.instance.done_dialog.disconnect(_after_dialog)
