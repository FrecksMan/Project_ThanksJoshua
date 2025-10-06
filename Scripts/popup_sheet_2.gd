extends PopupPanel

@onready var min = %Sheet2Min
@onready var next = %Sheet2Next
@onready var sheet2 = %PopupSheet
@onready var tween : Tween
@onready var is_focused = false
@onready var minus_noise = %MinusNoise
@onready var move_noise = %MoveNoise
@onready var real_size : MarginContainer = self.get_child(0).get_node("RealSize")
@onready var root = self.get_parent()

func _ready() -> void:
	var ref = root.get_rect_size()
	resize(Vector2(float(ref[0])/1918, float(ref[1])/1078))

func _process(delta: float) -> void:
	
	if self.visibility_changed and self.visible == true:
		is_focused = true
	
	if self.visibility_changed and self.visible == false:
		if Input.is_action_just_pressed("left_click") or Input.is_action_just_pressed("escape"):
			is_focused = false

	if self.visible != is_focused:
		self.visible = is_focused

	if min.button_pressed:
		minus_noise.play()
		await get_tree().create_timer(0.03).timeout
		is_focused = false
		self.visible = false

	elif next.button_pressed and Input.is_action_just_pressed("left_click"):
		tween = create_tween()
		if sheet2.visible == true:
			sheet2.visible = false
		else:
			move_noise.play()
			open_window()

func open_window():
	var og = sheet2.size
	sheet2.max_size = Vector2i(og[0],0)
	sheet2.is_focused = true
	sheet2.visible = true
	sheet2.move_to_center()
	sheet2.position -= Vector2i(0, og[1]/2)
	tween.tween_property(sheet2, "max_size", og, 0.13).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(0.13).timeout
	self.is_focused = false
	self.visible = false

func get_type():
	return "PopupSheet"

func flicker():
	self.is_focused = true
	self.visible = true
	self.is_focused = false
	self.visible = false

func resize(scaling_factor : Vector2):
	self.max_size = self.min_size - Vector2i(1,1)
	self.size = Vector2i(int(self.size[0]*scaling_factor[0]), int(self.size[1]*scaling_factor[1]))
	real_size.add_theme_constant_override("margin_left", size[0])
	real_size.add_theme_constant_override("margin_bottom", size[1])
