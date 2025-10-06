extends PopupPanel

@onready var button_container = %ButtonContainerBag

@onready var minimize : Node
@onready var delete : Node
@onready var type = %BagType
@onready var desc = %BagDesc
@onready var named = %BagTitle
@onready var cost = %BagCost
@onready var weight = %BagWeight
@onready var quant = %BagQ
@onready var attune = %BagAttunement

@onready var equip_button = %EquipButton
@onready var equip_list = %EquipList
@onready var equip_menu = %EquipContainer
@onready var equip_window = %EquipMenu

@onready var up : Node
@onready var down : Node
@onready var g_button = %general_button
@onready var min_noise : Node
@onready var del_noise : Node

@onready var self_icon : CompressedTexture2D

@onready var par : Node

@onready var is_focused = false
@onready var root = self.get_parent()
@onready var resize_value = 1

@onready var c_rect = self.get_child(1)
@onready var blank = preload("res://Data/Materials/blank.tres")

func _ready() -> void:
	var par_node = self.get_parent()
	while par_node.name != "CharacterSheet":
		print(par_node.name)
		par_node = par_node.get_parent()
	par = par_node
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

	if Input.is_action_just_pressed("left_click"):
		var equips_list = equip_menu.get_children()
		if equip_window.visibility_changed:
			equip_window.position = equip_button.get_screen_position() - Vector2(equip_window.size) - Vector2((4*resize_value),-equip_window.size[1]/2)
			equips(equips_list)
	if up.button_pressed and Input.is_action_just_pressed("left_click"):
		g_button.move(-1)
	
	if down.button_pressed and Input.is_action_just_pressed("left_click"):
		g_button.move(1)

func equips(equips_list):
	var equip_b : Node
	for button in equips_list:
		if button.button_pressed and button.name == "EArmor":
			equip_b = par.item("Armor", equip_list)
			equip_b.window.reparent(self)
		elif button.button_pressed and button.name == "EOther":
			equip_b = par.item("Item", equip_list)
			equip_b.window.reparent(self)
		elif button.button_pressed:
			if button.name == "EWeapon":
				equip_b = par.item("Attack", equip_list)
			elif button.name == "ERWeapon":
				equip_b = par.item("RAttack", equip_list)
			equip_b.window.reparent(self)
			equip_b.window.window_recenter()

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
		"ItemList" : [],
		"TrueType" : "BagPopup"
	}

	for node in attune.get_children():
		if node.name in dict_ver["Attunement"]:
			dict_ver["Attunement"][node.name] = node.button_pressed
	
	for sub in equip_list.get_children():
		if sub is Button:
			dict_ver["ItemList"].append(sub.window.turn_dict())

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
	
	for node in n_dict["ItemList"]:
		var equip_b : Node
		if node["TrueType"] == "ArmorPopup":
			equip_b = par.item("Armor", equip_list)
			equip_b.window.reparent(self)
		elif node["TrueType"] == "ItemPopup":
			equip_b = par.item("Item", equip_list)
			equip_b.window.reparent(self)
		else:
			equip_b = par.item("Attack", equip_list)
			equip_b.window.reparent(self)
		equip_b.window.dict_preset(node)

func get_type():
	return "BagPopup"
