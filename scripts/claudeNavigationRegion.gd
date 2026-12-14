extends NavigationRegion2D


func _on_player_pushed_something(node: Node2D) -> void:
	if not is_baking():
		bake_navigation_polygon()