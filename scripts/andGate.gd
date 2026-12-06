class_name AndGate extends LogicGate

func _on_input(active: bool, index: int):
	_states[index] = active
	
	var outputActive: bool = true 
	for i in range(inputs.size()):
		outputActive = outputActive and _states[i]
	
	output.emit(outputActive)
