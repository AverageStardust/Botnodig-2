extends Door
class_name LockedDoor

@export var key: Inventory.Item
@export var _locked_dialog: Dialog

signal output(active: bool)

var _unlocked: bool = false

func _on_input(active: bool):
	if _progress > 0 and _progress < 4:
		return

	if _unlocked or Inventory.get_item_count(Inventory.Item.CLAUDE_KEY) >= 1:
		_unlocked = true
		_is_open = active
		output.emit(_is_open)
		Inventory.increment_item(Inventory.Item.CLAUDE_KEY, -1)
	else:
		Singleton.interface_set_dialog(_locked_dialog)
