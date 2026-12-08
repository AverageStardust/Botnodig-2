extends Entity

@onready var _sprite: CharacterSprite = $CharacterSprite

var _step_cooldown = 0

func _physics_process(_delta: float) -> void:
	if randf() > 0.98:
		var x_direction = round(randf_range(-1, 1))
		var y_direction = round(randf_range(-1, 1))
		
		move(Vector2(x_direction, y_direction))
		
		if x_direction:
			_sprite.is_flipped = x_direction < 0
	
	super._process(_delta)
