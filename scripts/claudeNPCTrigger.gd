extends NPC
class_name ClaudeTrigger

@export var _real_claude: ClaudeBoss
@export var _parent_room: Room

var _awaiting: bool = false

func _ready() -> void:
	Singleton.interface_get_dialog_done().connect(_on_dialog_done)

func talk_towards(location: Vector2):
	super.talk_towards(location)

	_awaiting = true

func _on_dialog_done():
	if _awaiting:
		_real_claude.activate()

		_parent_room.backgroundColor = Color(0.1, 0, 0, 1)

		queue_free()