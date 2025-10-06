extends TextureButton

@onready var open_noise = %PlusNoise

func _process(_delta: float) -> void:
	if Input.is_action_just_released("left_click") and self.has_focus():
		open_noise.play()
		self.button_pressed = true
		self.release_focus()
