extends Button

@onready var select_font : Theme = preload("res://Data/Themes/select_theme_2.tres")
@onready var norm_font : Theme = preload("res://Data/Themes/unselect_theme_2.tres")
@onready var press_font : Theme = preload("res://Data/Themes/unselect_theme_3.tres")

@onready var is_valid = true
@onready var root = %MenuSelect

func _process(delta: float) -> void:
	
	if self.button_pressed:
		self.disabled = true
		self.release_focus()
		is_valid = false
		self.theme = press_font
		while root.loaded == false:
			continue
		await get_tree().create_timer(0.2).timeout
		is_valid = true
		root.loaded = false
		self.disabled = false

	elif self.is_hovered() and is_valid == true:
		self.theme = select_font
	else:
		self.theme = norm_font
