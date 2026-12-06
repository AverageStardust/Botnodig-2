extends Node
class_name LogicGate

@warning_ignore("unused_signal")
signal output(active: bool)

@export var inputs: Array[Node]

var _states: Array[bool]

func _ready() -> void:
	_states.resize(inputs.size())
	
	for i in range(inputs.size()):
		inputs[i].output.connect(_on_input.bind(i))
		_states[i] = false

@warning_ignore("unused_parameter")
func _on_input(active: bool, index: int):
	pass # virtual method
