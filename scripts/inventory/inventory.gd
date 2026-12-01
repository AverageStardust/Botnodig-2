extends Node
class_name Inventory

static var instance: Inventory

enum Items {
	BONE = 0,
	SLIMY_BONE = 1,
	APPLE = 2,
	ROTTING_APPLE = 3
}

@export var _inventory: Dictionary[Items, InventoryItem]

func _enter_tree() -> void:
	instance = self

func _exit_tree() -> void:
	instance = null

func _find_item(item_type: Items):
	if item_type in _inventory:
		return _inventory[item_type]
	else:
		for item_type_key in _inventory:
			if item_type in _inventory[item_type_key].pickup_message_variants:
				return _inventory[item_type_key]

func _find_actual_item_type(item_type: Items):
	if item_type in _inventory:
		return item_type
	else:
		for item_type_key in _inventory:
			if item_type in _inventory[item_type_key].pickup_message_variants:
				return item_type_key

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
