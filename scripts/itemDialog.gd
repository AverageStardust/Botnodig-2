class_name ItemDialog
extends Resource

@export var before_lines: Array[String]
@export var after_lines: Array[String]
@export var threshold: int

func _init(p_before_lines: Array[String] = [""], p_after_lines: Array[String] = [""], p_threshold = INT32_MAX):
	before_lines = p_before_lines
	after_lines = p_after_lines
	threshold = p_threshold
