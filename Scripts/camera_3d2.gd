extends Camera3D

var zoom_minimum = 0.1
var zoom_maximum = 15

var tween

func _ready() -> void:
	fov = 5

func _input(event: InputEvent) -> void:
	#literally the most basic ass camera controls ever, please improve
	if event is InputEventMouseButton and not InputManager.input_locked:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and fov > zoom_minimum:
			self.fov -= 0.1
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and fov < zoom_maximum:
			self.fov += 0.1
	if event is InputEventKey and not InputManager.input_locked:
		if event.keycode == KEY_D:
			position.x += .5
		if event.keycode == KEY_A:
			position.x -= .5
		if event.keycode == KEY_S:
			position.z += .5
		if event.keycode == KEY_W:
			position.z -= .5
