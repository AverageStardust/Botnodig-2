class_name ItemDialog
extends Resource

@export var before_lines: Array[String]
@export var after_lines: Array[String]
@export var threshold: int
@export var make_visible: Array[PackedScene]

func _init(p_before_lines: Array[String] = [""], p_after_lines: Array[String] = [""], p_threshold = INT32_MAX, p_make_visible: Array[PackedScene] = []):
	before_lines = p_before_lines
	after_lines = p_after_lines
	threshold = p_threshold
	make_visible = p_make_visible