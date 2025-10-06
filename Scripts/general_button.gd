extends Button

@onready var norm_font : Theme = preload("res://Data/Themes/unselect_theme_small.tres")
@onready var press_font : Theme = preload("res://Data/Themes/select_theme_small.tres")

@onready var click_noise = $ClickNoise
@onready var bag_noise = $BagNoise
@onready var move_noise = %MoveNoise

@onready var spell_window = %SpellPopup
@onready var window = %SpellPopup
@onready var title = %Title
@onready var preview = false
@onready var par : Node
@onready var is_selected = false
@onready var is_bag = false

func _ready() -> void:
	window.position = self.get_global_transform().get_origin() + Vector2(self.size[0], -self.size[1])
	window.visible = false
	par = self.get_parent()
	
func _process(_delta: float) -> void:
	var mouse_pos = get_global_mouse_position()
	
	if not is_instance_valid(window) and not is_instance_valid(title):
		remove_child(self)
		self.queue_free()
		
	elif is_instance_valid(window) and not is_instance_valid(title):
		title_change(window.named)
	
	if is_instance_valid(title) and title.text != "":
		self.text = title.text
	
	if is_selected == true:
		self.theme = press_font
	
	if self.theme == press_font and is_selected == false:
		self.theme = norm_font

	if is_selected == true and Input.is_action_just_pressed("left_click"):
		var par_list = par.get_children()
		for child in par_list:
			if child is Button and child.button_pressed and child.window.get_type() == "BagPopup":
				bag_noise.play()
				self.reparent(child.window.equip_list)
				self.window.reparent(child.window)
				if self.window.get_type() == "AttackPopup":
					self.window.window_recenter()
				par = self.get_parent()
	
	if self.button_pressed and Input.is_action_pressed("shift") and self.window.get_type() != "BagPopup":
		if self.window.get_parent().get_type() != "BagPopup":
			is_selected = true
		else:
			bag_noise.play()
			self.reparent(self.window.get_parent().g_button.get_parent())
			self.window.reparent(self.window.get_parent().get_parent())
			if self.window.get_type() == "AttackPopup":
					self.window.window_recenter()
			par = self.get_parent()
	
	if Input.is_action_just_released("shift") and is_selected:
		is_selected = false
		self.release_focus()
	
	if self.button_pressed and Input.is_action_just_pressed('left_click') and not is_selected and not self.window.get_type() == "BagPopup":
		click_noise.play()
		window.position = self.get_screen_position() - Vector2(window.size[0]+(4*window.resize_value),(4*window.resize_value))
		var dif =window.root.root.get_viewport().size[1] - (window.position[1] + window.size[1]) + (4*window.resize_value)
		if dif < 0:
			window.position[1] += dif - (10*window.resize_value)
			if window.get_parent().name == "BagPopup":
				window.position[1] -= (50*window.resize_value)
		if window.position[0] < 0:
			window.position[0] = self.get_screen_position()[0] + self.size[0] + 4*window.resize_value
		window.visible = true
		self.release_focus()
	
	elif self.button_pressed and Input.is_action_just_pressed('left_click') and self.window.get_type() == "BagPopup":
		var par_list = par.get_children()
		for child in par_list:
			if child.is_selected == true:
				return
			else:
				continue
		if not Input.is_action_pressed("shift"):
			click_noise.play()
			window.position = self.get_screen_position() - Vector2(window.size[0]+(5*window.resize_value),(5*window.resize_value))
			var dif =window.root.root.get_viewport().size[1] - (window.position[1] + window.size[1])
			if dif < 0:
				window.position[1] += dif - (200*window.resize_value)
			window.visible = true
		self.release_focus()
	
	if is_instance_valid(self.window) and self.window.get_type() == "BagPopup" and self.has_focus():
		self.release_focus()
	
func move(direction : int):
	var i = 0
	var par_list = []
	
	move_noise.play()
	
	for node_i in range(len(par.get_children())):
		if par.get_child(node_i) != self:
			par_list.append(par.get_child(node_i))
		else:
			i = node_i

	if i + direction >= 0 and i + direction < len(par_list)+1:
		par_list.insert(i + direction,self)
	
	if self in par_list:
		for node in par.get_children():
			par.remove_child(node)
		
		for node in par_list:
			par.add_child(node)

func title_change(new):
	title = new
