extends Button

func _process(_delta: float) -> void:
	if self.button_pressed:
		self.release_focus()
