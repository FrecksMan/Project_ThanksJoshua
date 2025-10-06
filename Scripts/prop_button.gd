extends TextureButton

@onready var window = %PropMenu
@onready var click_noise = %ClickNoise

func _pressed() -> void:
	click_noise.play()
	if self.button_pressed:
		window.visible = true
