extends PopupPanel

var general_node = preload("res://Scenes/character_sheet_test.tscn")
@onready var atk_icon = preload("res://Textures/UI/sword16.png")
@onready var bow_icon = preload("res://Textures/UI/bow.png")
@onready var armor_icon = preload("res://Textures/UI/armor16.png")
@onready var gen_icon = preload("res://Textures/UI/generic_icon.png")

@onready var button_container = %ButtonContainerAttack

@onready var padding = %Padding
@onready var minimize : Node
@onready var delete : Node
@onready var named = %AT
@onready var type = %AttackType
@onready var labels = %AttackLabel
@onready var desc = %AttackDesc
@onready var range = %Range
@onready var type_contain = %TypeContain
@onready var damage = %Damage
@onready var atk_bonus = %AttackBonus

@onready var amount = ""
@onready var cost = ""
@onready var weight = ""
@onready var item_type = ""
@onready var attunement = [false, false]

@onready var prop_button = %PropButton
@onready var prop_list = %PropList
@onready var prop_window = %PropMenu
@onready var prop_menu = %PropContainer
@onready var preloaded_props = {}

@onready var up : Node
@onready var down : Node
@onready var g_button = %general_button
@onready var min_noise : Node
@onready var del_noise : Node
@onready var is_item = false

@onready var is_focused = false
@onready var root = self.get_parent()
@onready var resize_value = 1

@onready var c_rect = self.get_child(1)
@onready var blank = preload("res://Data/Materials/blank.tres")

func _ready() -> void:
	var json_string : String = FileAccess.get_file_as_string("res://properties.json")
	preloaded_props = JSON.parse_string(json_string)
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

	if Input.is_action_just_pressed("left_click"):
		var props_list = prop_menu.get_children()
		if prop_window.visibility_changed:
			prop_window.position = prop_button.get_screen_position() - Vector2(prop_window.size) - Vector2((4*resize_value),-prop_window.size[1]/2)
			for button in props_list:
				if button.button_pressed:
					prop_add(button.name)
	
	if is_instance_valid(g_button):
		if "melee" in type.text.to_lower():
			g_button.icon = atk_icon
	
		elif "ranged" in type.text.to_lower():
			g_button.icon = bow_icon
	
		else:
			g_button.icon = gen_icon

func prop_add(button_name):
	var gen = general_node.instantiate()
	var gen_node = gen.get_button()
	var window = gen.get_node("SmallPopup")
	var titled = window.get_child(0)
	titled = titled.get_child(0)
	titled = titled.get_child(2)
	titled = titled.get_child(0)
	titled = titled.get_child(1)
	window.reparent(self)
	gen_node.reparent(prop_list)
	window.visible = false
	gen_node.window = window
	if button_name in preloaded_props:
		gen_node.window.dict_preset(preloaded_props[button_name])
	else:
		window.preset("", "Property", "")
	gen_node.title = titled
	window.position = self.position
	gen.queue_free()
	return gen_node

func change_type(new_type):
	type.text = new_type

func is_melee():
	range.text = "N/A"

func turn_item():
	var type_n = type.get_parent()
	item_type = type_n.get_child(1).text
	type_n = type_n.get_child(0)
	type_n.text = "Item Type:"
	
	var cost_n = damage.get_parent()
	cost = cost_n.get_child(1).text
	cost_n = cost_n.get_child(0)
	cost_n.text = "Item Cost:"
	
	var weight_n = atk_bonus.get_parent()
	weight = weight_n.get_child(1).text
	weight_n = weight_n.get_child(0)
	weight_n.text = "Item Weight:"
	
	var amount_n = range.get_parent()
	amount = amount_n.get_child(1).text
	amount_n = amount_n.get_child(0)
	amount_n.text = "Item Amount:"
	is_item = true
	
	var attune = type_contain.get_child(0)
	attune.text = "Attunement Required:"
	attune = type_contain.get_child(1)
	attune.text = "Yes"
	attune = type_contain.get_child(3)
	attune.text = "No"
	attunement[0] = type_contain.get_child(2).button_pressed
	attunement[1] = type_contain.get_child(4).button_pressed
	if is_instance_valid(padding):
		padding.queue_free()

func load_item(n_dict : Dictionary):
	damage.text = n_dict["Cost"]
	atk_bonus.text = n_dict["Weight"]
	range.text = n_dict["Amount"]
	type.text = n_dict["ItemType"]
	
	var no_ = 0
	for node_i in range(len(type_contain.get_children())):
		if type_contain.get_child(node_i) is Button:
			type_contain.get_child(node_i).button_pressed = n_dict["Attunement"][no_]
			no_ += 1

func check_item(n_dict : Dictionary):
	if damage.text != n_dict["Cost"]:
		return false
	return true

func return_range():
	var range1 = range.get_child(1)
	var range2 = range.get_child(3)
	return [range1, range2]

func return_checks():
	var martial = type_contain.get_child(1)
	var simple = type_contain.get_child(3)
	var other = type_contain.get_child(5)
	return [martial, simple, other]

func get_prop_names():
	var new_list = []
	for prop in prop_list.get_children():
		if is_instance_valid(prop.window) and prop.window.named.text not in new_list:
			new_list.append(prop.window.named.text)
	return new_list

func window_recenter():
	prop_window.position = self.position
	prop_window.position += Vector2i(340,75)

func name_name():
	return named

func turn_dict():
	var dict_ver = {
		"Name" : named.text,
		"Type" : type.text,
		"Damage" : damage.text,
		"AttackBonus" : atk_bonus.text,
		"Range" : range.text,
		
		"TypeContain" : {
			"Martial" : false,
			"Simple" : false
		},
		
		"PropList" : [],
		"Desc" : desc.text,
		"TrueType" : self.get_type(),
		"Weight" : weight,
		"Cost" : cost,
		"Amount" : amount,
		"Attunement" : attunement,
		"ItemType" : item_type
	}
	
	for node in type_contain.get_children():
		if node.name in dict_ver["TypeContain"]:
			dict_ver["TypeContain"][node.name] = node.button_pressed
	
	for prop in prop_list.get_children():
		if prop is Button and is_instance_valid(prop.window):
			dict_ver["PropList"].append(prop.window.turn_dict())
			
	if is_item:
		dict_ver["Cost"] = damage.text
		dict_ver["Weight"] = atk_bonus.text
		dict_ver["Amount"] = range.text
		dict_ver["ItemType"] = type.text
		
		var no_ = 0
		for node_i in range(len(type_contain.get_children())):
			if type_contain.get_child(node_i) is Button:
				dict_ver["Attunement"][no_] = type_contain.get_child(node_i).button_pressed
				no_ += 1

	return dict_ver
	
func dict_preset(n_dict : Dictionary):
	named.text = n_dict["Name"]
	type.text = n_dict["Type"]
	damage.text = n_dict["Damage"]
	atk_bonus.text = n_dict["AttackBonus"]
	desc.text = n_dict["Desc"]
	range.text = n_dict["Range"]
	
	cost = n_dict["Cost"]
	weight= n_dict["Weight"]
	amount = n_dict["Amount"]
	item_type = n_dict["ItemType"]
		
	for i in range(len(attunement)):
		attunement[i] = n_dict["Attunement"][i]
	
	for node in type_contain.get_children():
		if node.name in n_dict["TypeContain"]:
			node.button_pressed = n_dict["TypeContain"][node.name]
	
	var prop_list_real = prop_list.get_children()
	var prop_list_fake = []
	for prop in prop_list_real:
		prop_list_fake.append(prop.window.turn_dict())
	
	for prop in n_dict["PropList"]:
		if prop not in prop_list_fake:
			var prop_inst = prop_add(prop["Name"])
			prop_inst.window.dict_preset(prop)

func half_preset(n_dict : Dictionary):
	named.text = n_dict["Name"]
	desc.text = n_dict["Desc"]
	
	if is_item == true and type.text == "":
		type.text = "Weapon (" + n_dict["Type"] + ")"
	
	var prop_list_real = prop_list.get_children()
	var prop_list_fake = []
	for prop in prop_list_real:
		prop_list_fake.append(prop.window.turn_dict())
	
	for prop in n_dict["PropList"]:
		if prop not in prop_list_fake:
			var prop_inst = prop_add(prop["Name"])
			prop_inst.window.dict_preset(prop)
	
	for prop in prop_list_fake:
		if prop not in n_dict["PropList"]:
			for sub_prop in prop_list_real:
				if sub_prop.window.turn_dict() == prop:
					sub_prop.window.queue_free()
					sub_prop.queue_free()
	
	if is_item:
		damage.text = n_dict["Cost"]
		atk_bonus.text = n_dict["Weight"]
		range.text = n_dict["Amount"]
		if n_dict["ItemType"] != "":
			type.text = n_dict["ItemType"]
		
		var no_ = 0
		for node_i in range(len(type_contain.get_children())):
			if type_contain.get_child(node_i) is Button:
				type_contain.get_child(node_i).button_pressed = n_dict["Attunement"][no_]
				no_ += 1
	
	elif not is_item:

		cost = n_dict["Cost"]
		weight= n_dict["Weight"]
		amount = n_dict["Amount"]
		item_type = n_dict["ItemType"]
		
		for i in range(len(attunement)):
			attunement[i] = n_dict["Attunement"][i]

func get_type():
	return "AttackPopup"
