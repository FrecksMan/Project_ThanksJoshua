extends Button

@onready var select_font : Theme = preload("res://Data/Themes/select_theme_2.tres")
@onready var norm_font : Theme = preload("res://Data/Themes/unselect_theme_2.tres")
@onready var press_font : Theme = preload("res://Data/Themes/unselect_theme_3.tres")

@onready var is_valid = true
@onready var root = %MenuSelect

func _process(delta: float) -> void:
	
	if self.button_pressed:
		is_valid = false
		self.release_focus()
		self.theme = press_font
		await get_tree().create_timer(0.1).timeout
		is_valid = true

	elif self.is_hovered() and is_valid == true:
		self.theme = select_font
		if self.name in "HostJoin":
			self.add_theme_font_size_override("font_size", 120)
	else:
		self.theme = norm_font
		if self.name in "HostJoin":
			self.add_theme_font_size_override("font_size", 100)

func click_noise():
	%ClickNoise.play()
