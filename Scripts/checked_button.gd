extends CheckButton

func _process(delta: float) -> void:
	if self.button_pressed:
		release_focus()
