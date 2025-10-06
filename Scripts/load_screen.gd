extends PopupPanel

@onready var is_focused = false
@onready var root = self.get_parent()

func _ready() -> void:
	var resize_vector = root.re_temp()
	self.size = Vector2(self.size[0] * resize_vector[0], self.size[1] * resize_vector[1])

func _process(delta: float) -> void:
	if self.name != 'ConfirmationScreen' and is_focused != self.visible:
		self.visible = is_focused
