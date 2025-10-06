extends TextureButton

@onready var window = %ConditionsMenu
@onready var click_noise = %ClickNoise

func _pressed() -> void:
	if self.button_pressed:
		click_noise.play()
		window.visible = true
