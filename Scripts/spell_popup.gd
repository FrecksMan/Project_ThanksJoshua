extends PopupPanel

@onready var spell_icon = preload("res://Textures/UI/spell1.png")
@onready var spell_icon_1 = preload("res://Textures/UI/one.png")
@onready var spell_icon_2 = preload("res://Textures/UI/two.png")
@onready var spell_icon_3 = preload("res://Textures/UI/three.png")
@onready var spell_icon_4 = preload("res://Textures/UI/four.png")
@onready var spell_icon_5 = preload("res://Textures/UI/five.png")
@onready var spell_icon_6 = preload("res://Textures/UI/six.png")
@onready var spell_icon_7 = preload("res://Textures/UI/seven.png")
@onready var spell_icon_8 = preload("res://Textures/UI/eight.png")
@onready var spell_icon_9 = preload("res://Textures/UI/nine.png")

@onready var button_container = %ButtonContainerSpell

@onready var minimize : Node
@onready var delete : Node
@onready var type = %SpellType
@onready var desc = %SpellDesc
@onready var named = %SpellTitle
@onready var comp = %Components
@onready var cast = %CastTime
@onready var range = %SRange
@onready var dur = %Duration
@onready var high = %HigherDesc
@onready var yes = %Yes
@onready var no = %No
@onready var con_contain = %ConContain
@onready var castable = %Castable

@onready var up : Node
@onready var down : Node
@onready var g_button = %general_button
@onready var row = %FullPackage
@onready var prep_button = %PreparedButton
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
		self.visible = false
		if is_instance_valid(row):
			del_noise.play()
			await get_tree().create_timer(0.13).timeout
			is_focused = false
			remove_child(row)
			row.queue_free()
			remove_child(self)
			self.queue_free()
		else:
			del_noise.play()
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
		if is_instance_valid(row):
			row.move(-1)
		else:
			g_button.move(-1)
	
	if down.button_pressed and Input.is_action_just_pressed("left_click"):
		if is_instance_valid(row):
			row.move(1)
		else:
			g_button.move(1)
	
	if type.has_focus():
		icon_check()

func get_type():
	return "SpellPopup"

func change_type(new_type):
	type.text = new_type

func change_name(new_name):
	named.text = new_name

func turn_dict():
	var prep_state = false
	if is_instance_valid(prep_button):
		prep_state = prep_button.button_pressed

	var dict_ver = {
		"Name" : named.text,
		"Type" : type.text,
		"Components" : comp.text,
		"CastTime" : cast.text,
		"Range" : range.text,
		"Duration" : dur.text,
		
		"PrepContain" : {
			"Yes" : false,
			"No" : false,
		},
		
		"ConContain" : {
			"Yes" : false,
			"No" : false,
		},
		
		
		"Desc" : desc.text,
		"High" : high.text,
		"Castable" : castable.text,
		"PreparedButton" : prep_state,
		"TrueType" : self.get_type()
	}
	
	for node in con_contain.get_children():
		if node.name in dict_ver["ConContain"]:
			dict_ver["ConContain"][node.name] = node.button_pressed
	return dict_ver

func dict_preset(n_dict : Dictionary):
	named.text = n_dict["Name"]
	type.text = n_dict["Type"]
	comp.text = n_dict["Components"]
	cast.text = n_dict["CastTime"]
	dur.text = n_dict["Duration"]
	high.text = n_dict["High"]
	desc.text = n_dict["Desc"]
	range.text = n_dict["Range"]
	castable.text = n_dict["Castable"]
	
	for node in con_contain.get_children():
		if node.name in n_dict["ConContain"]:
			node.button_pressed = n_dict["ConContain"][node.name]
		
	if is_instance_valid(prep_button):
		prep_button.button_pressed = n_dict["PreparedButton"]

	icon_check()

func icon_check():
	if "1" in self.type.text:
		g_button.icon = spell_icon_1
	elif "2" in self.type.text:
		g_button.icon = spell_icon_2
	elif "3" in self.type.text:
		g_button.icon = spell_icon_3
	elif "4" in self.type.text:
		g_button.icon = spell_icon_4
	elif "5" in self.type.text:
		g_button.icon = spell_icon_5
	elif "6" in self.type.text:
		g_button.icon = spell_icon_6
	elif "7" in self.type.text:
		g_button.icon = spell_icon_7
	elif "8" in self.type.text:
		g_button.icon = spell_icon_8
	elif "9" in self.type.text:
		g_button.icon = spell_icon_9
	elif "cantrip" in self.type.text.to_lower():
		g_button.icon = spell_icon
		if is_instance_valid(prep_button):
			prep_button.button_pressed = true
