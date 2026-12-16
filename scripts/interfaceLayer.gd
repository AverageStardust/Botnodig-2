extends CanvasLayer
class_name InterfaceLayer

const FADE_SPEED = 3.5
const TEXT_SPEED = 36.0
const BONES_DISPLAY_TIME = 4.0
const APPLES_DISPLAY_TIME = 4.0

static var instance: InterfaceLayer

signal dialog_done

@export var _item_rects: Dictionary[Inventory.Item, CountRect]

var _dialog: Dialog = null
var _dialog_sprite: CharacterSprite = null
var _dialog_collider: CollisionShape2D = null
var _finishing_dialog = false

@onready var _dialog_rect: NinePatchRect = $DialogRect
@onready var _dialog_text: Label = $DialogRect/Text

func _enter_tree() -> void:
	instance = self
	
func _exit_tree() -> void:
	instance = null

func _process(delta: float) -> void:
	
	if has_dialog():
		_dialog_rect.modulate.a = move_toward(_dialog_rect.modulate.a, 1, delta * FADE_SPEED)
		_dialog_text.visible_ratio = move_toward(_dialog_text.visible_ratio, 1, delta * TEXT_SPEED / _dialog_text.text.length())
		
		var anything_just_pressed = Input.is_action_just_pressed("advance_dialog") or Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down")
		if anything_just_pressed:
			if _dialog_text.visible_ratio == 1:
				_advance_dialog()
			elif _dialog_text.visible_ratio > 0.1:
				_dialog_text.visible_ratio = 1
	else:
		_dialog_rect.modulate.a = move_toward(_dialog_rect.modulate.a, 0, delta * FADE_SPEED)

func set_dialog(dialog: Dialog, sprite: CharacterSprite = null, collider: CollisionShape2D = null):
	_dialog = dialog
	_dialog_sprite = sprite
	_dialog_collider = collider
	_finishing_dialog = false
	_advance_dialog()

func has_dialog():
	return _dialog != null

func set_value(item: Inventory.Item, value: int):
	_item_rects[item].set_value(value)
	_show_item(item)

func _show_item(item: Inventory.Item):
	_item_rects[item].display()

func _advance_dialog():
	if _dialog.program_counter >= _dialog.lines.size():
		_finishing_dialog = true
		_dialog.program_counter = 0
	
	if _finishing_dialog:
		_dialog = null
		dialog_done.emit()
		return
	
	var line = _dialog.lines[_dialog.program_counter]
	
	var parts: PackedStringArray = line.split("#")
	var text: String = parts[0].strip_edges()
	
	for i in range(1, parts.size()):
		var command: String = parts[i].strip_edges()
		if not process_command(command):
			break
	
	_dialog.program_counter += 1
	
	if text.length() > 0:
		_display_line(text)
	else:
		_advance_dialog()

# process command, returning false if following commands on line should be ignored
func process_command(command: String) -> bool:
	var tokens: PackedStringArray = command.split(" ")
	
	match tokens[0]:
		"if":
			if not process_condition(tokens.slice(1, 4)):
				return false
		"give":
			var item = process_item(tokens[2])
			if item != -1:
				Inventory.increment_item(item, int(tokens[1]))
		"check":
			var item = process_item(tokens[1])
			if item != -1:
				_show_item(item)
		"sprite":
			_dialog_collider.position = Vector2(int(tokens[1]), int(tokens[2]))
			_dialog_collider.shape.size = Vector2(int(tokens[3]), int(tokens[4]))
			_dialog_sprite.hframes = int(tokens[5])
			_dialog_sprite.texture = load(tokens[6])
		"goto":
			_dialog.program_counter = int(tokens[1]) - 1
		"done":
			_finishing_dialog = true
		"ending":
			get_tree().change_scene_to_file("res://scenes/end.tscn")
		_:
			printerr("Dialog Error: Unknown command", tokens[0])
	
	return true

func process_condition(tokens: PackedStringArray) -> bool:
	var item = process_item(tokens[0])
	if item == -1:
		return false
	
	var item_count = Inventory.get_item_count(item)
	var number = int(tokens[2])
	
	match tokens[1]:
		">":
			return item_count > number
		">=":
			return item_count >= number
		"==":
			return item_count == number
		"<=":
			return item_count <= number
		"<":
			return item_count < number
		"!=":
			return item_count != number
		_:
			printerr("Dialog Error: Unknown comparator", tokens[1])
			return false

func process_item(token: String) -> Inventory.Item:
	var item = Inventory.Item.get(token, -1)
	if item == -1:
		printerr("Dialog Error: Unknown item", token)
	
	return item

func _display_line(text: String):
	_dialog_text.text = text
	_dialog_text.visible_ratio = 0
