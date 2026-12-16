extends Node

enum Item {
	BONE,
	APPLE,
	CLAUDE_KEY,
	FANCY_FEAST
}

var _inventory: Array[int]

func _ready():
	_inventory.resize(Item.size())

	_inventory[Item.CLAUDE_KEY] = 1

func increment_item(item: Item, increment: int):
	_inventory[item] += increment
	Singleton.interface_set_value(item, _inventory[item])

func get_item_count(item: Item) -> int:
	return _inventory[item]
