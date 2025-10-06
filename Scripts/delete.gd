extends TextureButton

@onready var del_noise = $DelNoise

func _process(delta: float) -> void:
	if self.button_pressed:
		del_noise.play()
