extends Node

# provides a safe interface to singletons

func ground_is_slipery(location: Vector2) -> bool:
	if Ground.instance != null:
		return Ground.instance.is_slipery(location)
	
	return false

func interface_set_dialog(dialog: Dialog, sprite: CharacterSprite = null, collider: CollisionShape2D = null):
	if InterfaceLayer.instance != null:
		InterfaceLayer.instance.set_dialog(dialog, sprite, collider)

func interface_has_dialog() -> bool:
	if InterfaceLayer.instance != null:
		return InterfaceLayer.instance.has_dialog()
	
	return false

func interface_set_value(item: Inventory.Item, value: int):
	if InterfaceLayer.instance != null:
		InterfaceLayer.instance.set_value(item, value)

func interface_get_dialog_done() -> Signal:
	return InterfaceLayer.instance.dialog_done

func rooms_get_at(position: Vector2) -> Room:
	if RoomManager.instance != null:
		return RoomManager.instance.get_at(position)
	
	return null
