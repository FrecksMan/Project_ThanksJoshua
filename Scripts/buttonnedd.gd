extends Button

@onready var ooga = %VBoxContainer

func _ready():
	self.custom_minimum_size = Vector2(100,100)
	self.expand_icon = true
	self.size_flags_horizontal = Control.SIZE_SHRINK_END
	self.size_flags_vertical = Control.SIZE_SHRINK_END
