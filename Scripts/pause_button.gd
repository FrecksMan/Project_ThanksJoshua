extends TextureButton

@onready var menu : PopupPanel = %MenuSelect
@onready var open_noise = %BlipSelect

func _process(delta: float) -> void:
	if self.button_pressed:
		open_noise.play()
		await get_tree().create_timer(0.2).timeout
		menu.visible = true
		self.release_focus()
