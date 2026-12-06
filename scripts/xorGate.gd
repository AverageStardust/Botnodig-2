class_name XorGate extends LogicGate

func _on_input(active: bool, index: int):
	_states[index] = active
	
	var outputActive: bool = _states.count(true) == 1
	
	output.emit(outputActive)
