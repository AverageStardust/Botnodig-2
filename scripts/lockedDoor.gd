extends Door
class_name LockedDoor

@export var key: Inventory.Item
@export var _locked_dialog: Dialog

var _unlocked: bool = false

func _on_input(active: bool):
	if _unlocked or Inventory.get_item_count(Inventory.Item.CLAUDE_KEY) >= 1:
		_unlocked = true
		_is_open = active
	else:
		Singleton.interface_set_dialog(_locked_dialog)
