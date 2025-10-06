extends TextureButton

@onready var window : PopupPanel = %PopupSheet
@onready var tween : Tween
@onready var panel : PanelContainer
@onready var open_noise = %OpenNoise

func _ready() -> void:
	panel = window.get_child(0)
	
func _pressed() -> void:
	if Input.is_action_just_released("left_click") and self.button_pressed and not window.visible:
		open_noise.play()
		self.release_focus()
		tween = create_tween()
		open_window()
	elif self.button_pressed:
		self.release_focus()

func open_window():
	var og = window.size
	window.max_size = Vector2i(og[0],0)
	window.is_focused = true
	window.visible = true
	window.move_to_center()
	window.position -= Vector2i(0, og[1]/2)
	tween.tween_property(window, "max_size", og, 0.13).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(0.13).timeout
