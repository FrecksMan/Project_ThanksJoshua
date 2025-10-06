extends PanelContainer

func _ready() -> void:
	resize()

func resize():
	self.size = get_window().size
