extends TextureRect

func _ready():
	self.size = DisplayServer.screen_get_size(0)
