extends CheckButton

@onready var g_button = %general_button

func _process(delta: float) -> void:
	if not is_instance_valid(g_button.window):
		self.queue_free()

	if is_instance_valid(g_button.window) and g_button.window.get_type() == "SpellPopup":
		if Input.is_action_just_pressed("left_click") and g_button.window.visible == true:
			if g_button.window.yes.button_pressed:
				self.button_pressed = true
			if g_button.window.no.button_pressed:
				self.button_pressed = false
