extends Button

@onready var engage = %PlusNoise

func _process(delta: float) -> void:
	if self.button_pressed:
		engage.play()
