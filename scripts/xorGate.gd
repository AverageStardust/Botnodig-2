class_name XorGate extends LogicGate

# A XOR B (though it can accept any number of values, in that case just check if only one of those is true)

func _on_input(active: bool, index: int):
	_states[index] = active
	
	var outputActive: bool = _states.count(true) == 1
	
	output.emit(outputActive)
