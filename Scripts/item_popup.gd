extends PopupPanel

@onready var button_container = %ButtonContainerItem

@onready var minimize : Node
@onready var delete : Node
@onready var type = %IType
@onready var desc = %ItemDesc
@onready var named = %ITitle
@onready var cost = %ICost
@onready var weight = %IWeight
@onready var quant = %IQ
@onready var attune = %Attunement

@onready var up : Node
@onready var down : Node
@onready var g_button = %general_button
@onready var min_noise : Node
@onready var del_noise : Node

@onready var self_icon : CompressedTexture2D

@onready var is_focused = false
@onready var root = self.get_parent()
@onready var resize_value = 1

@onready var c_rect = self.get_child(1)
@onready var blank = preload("res://Data/Materials/blank.tres")

func _ready() -> void:
	minimize = button_container.get_node("Minimize")
	delete = button_container.get_node("Delete")
	up = button_container.get_node("Up")
	down = button_container.get_node("Down")
	min_noise = button_container.get_node("MinusNoise")
	del_noise = button_container.get_node("DelNoise")
	get_root()
	resize_value = Retep.resize_temp(self, root)
	if not root.get_parent().shader_bool:
		c_rect.color.a = 0.0
		c_rect.material = blank

func get_root():
	if "PopupSheet" not in root.name:
		root = root.get_parent()
		get_root()

func _process(_delta: float) -> void:
	if minimize.button_pressed and Input.is_action_just_pressed("left_click"):
		min_noise.play()
		self.visible = false

	if delete.button_pressed and Input.is_action_just_pressed("left_click"):
		del_noise.play()
		await get_tree().create_timer(0.07).timeout
		self.visible = false
		remove_child(self)
		self.queue_free()

	if self.visibility_changed and self.visible == true:
		is_focused = true
	
	if self.visibility_changed and self.visible == false:
		if Input.is_action_just_pressed("left_click") or Input.is_action_just_pressed("escape"):
			is_focused = false

	if self.visible != is_focused:
		self.visible = is_focused

	if up.button_pressed and Input.is_action_just_pressed("left_click"):
		g_button.move(-1)
	
	if down.button_pressed and Input.is_action_just_pressed("left_click"):
		g_button.move(1)

func turn_dict():
	var dict_ver = {
		"Name" : named.text,
		"Type" : type.text,
		"Cost" : cost.text,
		"Weight" : weight.text,
		"Quantity" : quant.text,
		"Attunement" : {
			"Yes" : false,
			"No" : false,
		},
		
		"Desc" : desc.text,
		"TrueType" : "ItemPopup"
	}

	for node in attune.get_children():
		if node.name in dict_ver["Attunement"]:
			dict_ver["Attunement"][node.name] = node.button_pressed
	return dict_ver

func dict_preset(n_dict : Dictionary):
	named.text = n_dict["Name"]
	type.text = n_dict["Type"]
	cost.text = n_dict["Cost"]
	weight.text = n_dict["Weight"]
	quant.text = n_dict["Quantity"]
	desc.text = n_dict["Desc"]
	
	for node in attune.get_children():
		if node.name in n_dict["Attunement"]:
			node.button_pressed = n_dict["Attunement"][node.name]

func get_type():
	return "ItemPopup"

func resize(scaling_factor : Vector2):
	self.max_size = Vector2i(int(self.size[0]*scaling_factor[0]), int(self.size[1]*scaling_factor[1]))
