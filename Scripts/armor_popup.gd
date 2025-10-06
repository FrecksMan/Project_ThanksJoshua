extends PopupPanel

@onready var button_container = %ButtonContainerArmor

@onready var minimize : Node
@onready var delete : Node
@onready var type = %ArmorType
@onready var desc = %ArmorDesc
@onready var named = %ArmorTitle
@onready var armor_type = %ArmorType
@onready var ac = %AC
@onready var cost = %Cost
@onready var min_strength = %Strength
@onready var stealth_dis = %StealthDis
@onready var weight = %Weight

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
		"ArmorType" : armor_type.text,
		"AC" : ac.text,
		"Cost" : cost.text,
		"MinStrength" : min_strength.text,
		"Weight" : weight.text,
		"StealthDis" : {
			"Yes" : false,
			"No" : false,
		},
		
		"Desc" : desc.text,
		"TrueType" : "ArmorPopup"
	}

	for node in stealth_dis.get_children():
		if node.name in dict_ver["StealthDis"]:
			dict_ver["StealthDis"][node.name] = node.button_pressed
	return dict_ver

func dict_preset(n_dict : Dictionary):
	named.text = n_dict["Name"]
	type.text = n_dict["Type"]
	armor_type.text = n_dict["ArmorType"]
	ac.text = n_dict["AC"]
	cost.text = n_dict["Cost"]
	min_strength.text = n_dict["MinStrength"]
	weight.text = n_dict["Weight"]
	desc.text = n_dict["Desc"]
	
	for node in stealth_dis.get_children():
		if node.name in n_dict["StealthDis"]:
			node.button_pressed = n_dict["StealthDis"][node.name]

func get_type():
	return "ArmorPopup"
