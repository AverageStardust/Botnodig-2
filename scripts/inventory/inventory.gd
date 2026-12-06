extends Node
class_name Inventory

static var instance: Inventory

enum Items {
	BONE = 0,
	SLIMY_BONE = 1,
	APPLE = 2,
	ROTTING_APPLE = 3 # Maybe?
}

@export var _inventory: Dictionary[Items, InventoryItem]

var _looking_for: Items

func _enter_tree() -> void:
	instance = self

func _exit_tree() -> void:
	instance = null

func _find_in_variants(item_type: Items):
	for item_type_key in _inventory:
		if item_type in _inventory[item_type_key].pickup_message_variants:
			return _inventory[item_type_key]

func _find_item(item_type: Items):
	if item_type in _inventory:
		return _inventory[item_type]
	else:
		return _find_in_variants(item_type)

# find "actual" because this will map SLIMY_BONE -> BONE for example
func _find_actual_item_type(item_type: Items):
	if item_type in _inventory:
		return item_type
	else:
		return _find_in_variants(item_type)

# ok so generally we want to consider BONE and SLIMY_BONE as the same item
# so what this is doing is check if SLIMY_BONE is a variant of BONE and increment only BONE
func increment_item(item_type: Items, increment: int):
	var found_item: InventoryItem = _find_item(item_type)
	found_item.count += increment

	var found_item_type: Items = _find_actual_item_type(item_type)

	var pickup_message: String

	if item_type == found_item_type:
		pickup_message = found_item.pickup_message
	elif item_type in found_item.pickup_message_variants:
		pickup_message = found_item.pickup_message_variants[item_type]

	InterfaceLayer.instance.set_value(found_item_type, pickup_message, found_item.count)

func get_item_count(item: Items):
	return _find_item(item).count

func set_looking_for(item: Items):
	_looking_for = item

func get_looking_for() -> Items:
	return _looking_for