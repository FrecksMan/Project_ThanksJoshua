extends Control

@onready var general_node = preload("res://Scenes/character_sheet_test.tscn")
@onready var atk_icon = preload("res://Textures/UI/sword16.png")
@onready var bow_icon = preload("res://Textures/UI/bow.png")
@onready var armor_icon = preload("res://Textures/UI/armor16.png")
@onready var bag_icon = preload("res://Textures/UI/bag_icon.png")

@onready var pop_up1 = %PopupSheet
@onready var pop_up2 = %PopupSheet2

@onready var condition_button = %ConditionButton
@onready var condition_list = %Conditions
@onready var conditions_menu = %ConditionsContainer
@onready var conditions_window = %ConditionsMenu
@onready var preloaded_conditions = {}

@onready var damage_button = %DamageButton
@onready var damage_list = %DamageList
@onready var damage_menu = %DamageContainer
@onready var damage_window = %DamageMenu
@onready var dbutton = %Melee
@onready var drbutton = %Ranged

@onready var equip_button = %EquipButton
@onready var equip_list = %EquipList
@onready var equip_menu = %EquipContainer
@onready var equip_window = %EquipMenu

@onready var class_button = %ClassButton
@onready var class_list = %ClassList

@onready var feat_button = %FeatButton
@onready var feat_list = %FeatList

@onready var racial_button = %RacialButton
@onready var racial_list = %RacialList

@onready var spell_button = %SpellButton
@onready var spell_list = %SpellList

@onready var skills = %Skills
@onready var saves = %SavingThrows
@onready var stats = %Stats

@onready var shader_l = self.get_shaders(self)
@onready var b_shader = preload("res://Data/Shaders/ShaderMaterials/base_shader.tres")
@onready var blank = preload("res://Data/Materials/blank.tres")
@onready var shader_bool = true

@onready var skill_dict = {}
@onready var link_list = []
@onready var link_window = []
@onready var prof_bonus = %ProfBonusTrue
@onready var button_list = []
@onready var resolution = self.get_rect_size()
@onready var resize_value = ((float(resolution[0])/1918) + (float(resolution[1])/1078))/2
@onready var resize_vector = Vector2((float(resolution[0])/1918), (float(resolution[1])/1078))

signal char_vis

func _ready() -> void:
	startup()

func startup() -> void:
	pop_up1.flicker()
	pop_up2.flicker()
	stat_grab()
	
	var resizables = {
		"text" : [],
		"icon" : []
	}
	
	for key in resizables:
		resizables[key] = grab_tree(self, key)
	
	resize(resizables)
	
	for key in skill_dict:
		for sub_b in skill_dict[key][1]:
			sub_b.get_child(0).action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
			button_list.append(sub_b.get_child(0))
			sub_b.get_child(1).action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
			button_list.append(sub_b.get_child(1))
	
	var json_string : String = FileAccess.get_file_as_string("res://conditions.json")
	preloaded_conditions = JSON.parse_string(json_string)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("left_click"):
		
		#add to conditions
		var conditions_list = conditions_menu.get_children()
		if conditions_window.visibility_changed:
			conditions_window.position = condition_button.get_screen_position() - Vector2(conditions_window.size) - Vector2((4*resize_value),-conditions_window.size[1]/2)
			for button in conditions_list:
				if button.button_pressed:
					var c_button = gen_add("Condition", condition_list, pop_up1)
					if button.name in preloaded_conditions:
						c_button.window.dict_preset(preloaded_conditions[button.name])
					else:
						c_button.window.preset("", "Condition", "")
		#add to attacks/dmg cantrip list
		var attack_list = damage_menu.get_children()
		if damage_window.visibility_changed:
			damage_window.position = damage_button.get_screen_position() - Vector2(damage_window.size) - Vector2((4*resize_value),-damage_window.size[1]/2)
			for button in attack_list:
				if button.button_pressed:
					damage(button.name)
		
		var equips_list = equip_menu.get_children()
		if equip_window.visibility_changed:
			equip_window.position = equip_button.get_screen_position() - Vector2(equip_window.size) - Vector2((4*resize_value),-equip_window.size[1]/2)
			equips(equips_list)

		#add to class features list
		if class_button.button_pressed:
			gen_add("Class Feature", class_list, pop_up1)
			
		if feat_button.button_pressed:
			gen_add("Feat", feat_list, pop_up1)

		if racial_button.button_pressed:
			gen_add("Racial Feature", racial_list, pop_up1)
		
		if spell_button.button_pressed:
			spell_add(spell_list, pop_up2)
			
		for i in link_list:
			for button in i:
				if is_instance_valid(button) and button.button_pressed:
					if button == i[0]:
						link_window = [i[0].window, i[1].window]
					else:
						link_window = [i[1].window, i[0].window]
					break
		
		for button in button_list:
			if button.has_focus():
				stat_check()
		
		for key in skill_dict:
			var stat_number = skill_dict[key][0].get_child(0)
			stat_number = stat_number.get_child(1)
			if stat_number.has_focus():
				stat_check()
		
	if prof_bonus.has_focus():
		stat_check()

	if link_window != [] and not is_instance_valid(link_window[0]) and is_instance_valid(link_window[1]):
		link_window[1].queue_free()
		link_list.pop_at(link_list.find(link_window))
		link_window = []
	
	elif link_window != [] and is_instance_valid(link_window[0]) and link_window[0].visible == true:
		if link_window[0].get_type() == "AttackPopup":
			link_window[1].half_preset(link_window[0].turn_dict())
		else:
			link_window[1].dict_preset(link_window[0].turn_dict())

func equips(equips_list):
		for button in equips_list:
			if button.button_pressed and button.name == "EArmor":
				item("Armor", equip_list)
			elif button.button_pressed and button.name == "EOther":
				item("Item", equip_list)
			elif button.button_pressed and button.name == "EBag":
				item("Bag", equip_list)
			elif button.button_pressed and button.name == "EWeapon":
				item("Attack", equip_list)
			elif button.button_pressed and button.name == "ERWeapon":
				item("RAttack", equip_list)

func item(typeadd : String, loc : Node):
	var special : String
	if typeadd == "RAttack":
		special = typeadd[0]
		typeadd = "Attack"
	var gen = general_node.instantiate()
	var gen_node = gen.get_button()
	var window = gen.get_node(typeadd + "Popup")
	var contain = window.get_node("MarginContainer")
	contain = contain.get_node("VBoxContainer")
	var title = contain.get_node("MarginContainer6")
	title = title.get_node(typeadd + "Title")
	window.reparent(pop_up2)
	gen_node.reparent(loc)
	window.visible = false
	gen_node.window = window
	gen_node.title = title
	
	if special == "R":
		window.turn_item()
		window.window_recenter()
		window.type.text = "Weapon (Ranged)"
		gen_node.icon = atk_icon

	elif typeadd == "Attack":
		window.turn_item()
		window.window_recenter()
		window.type.text = "Weapon (Melee)"
		gen_node.icon = atk_icon
	
	elif typeadd == "Armor":
		gen_node.icon = armor_icon
	
	elif typeadd == "Bag":
		gen_node.icon = bag_icon
	
	gen.queue_free()
	return gen_node

func damage(button_name : String):
	var gen = general_node.instantiate()
	var gen_node = gen.get_button()
	var window = gen.get_node("AttackPopup")
	if button_name.to_lower() == "cantrip":
		window = gen.get_node("SpellPopup")
	window.reparent(pop_up1)
	gen_node.reparent(damage_list)
	gen_node.window = window
	window.visible = false
	window.change_type(button_name.to_lower())
	
	gen.queue_free()

	var no2 : Node
	if button_name.to_lower() == "melee":
		window.is_melee()
		gen_node.icon = atk_icon
		no2 = item("Attack", equip_list)
		link_list.append([gen_node, no2])
		window.window_recenter()
	
	elif button_name.to_lower() == "cantrip":
		window.change_name("")
		window.change_type("")
		no2 = spell_add(spell_list, pop_up2)
		link_list.append([gen_node, no2])
	
	elif button_name.to_lower() == "ranged":
		gen_node.icon = bow_icon
		no2 = item("RAttack", equip_list)
		link_list.append([gen_node, no2])
		window.window_recenter()

	return [gen_node, no2]

func gen_add(type : String, location : VBoxContainer, popup):
	var gen = general_node.instantiate()
	var gen_node = gen.get_button()
	var window = gen.get_node("GeneralPopup")
	window.reparent(popup)
	gen_node.reparent(location)
	window.visible = false
	gen_node.window = window
	window.preset("", type, "")
	gen.queue_free()
	return gen_node

func spell_add(location : VBoxContainer, popup):
	var gen = general_node.instantiate()
	var row = gen.get_button().get_parent()
	var gen_node = gen.get_button()
	var window = gen.get_node("SpellPopup")
	window.reparent(popup)
	row.reparent(location)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var title = window.named
	window.visible = false
	gen_node.window = window
	gen_node.title = title
	window.change_name("")
	gen.queue_free()
	return gen_node


func stat_check():
	for stat in skill_dict:
		var stat_number = skill_dict[stat][0].get_child(0)
		stat_number = stat_number.get_child(1)
		var stat_value = skill_dict[stat][0].get_child(1)
		stat_value = stat_value.get_child(1)
		var i = 0
		while i + 2 <= int(stat_number.text):
			i += 2
		if (i/2 - 5) < 0:
			stat_value.text = str("-") + str( -1 * (i/2 -5))
		else:
			stat_value.text = str("+") + str(i/2 - 5)
		for item in skill_dict[stat][1]:
			var skill_value = item.get_child(2)
			var value = str(int(stat_value.text)+int(prof_bonus.text)*
			(int(item.get_child(1).button_pressed) + int(item.get_child(0).button_pressed)))
			if int(value) >= 0:
				skill_value.text = "+" + value
			else:
				skill_value.text = value

func stat_grab():
	skill_dict = {'str':[0,[]], 'dex':[0,[]], 'con':[0,[]], 'int':[0,[]], 'wis':[0,[]],'cha':[0,[]]}
	for item in skills.get_children():
		if item.name != "MarginContainer":
			var title = item.get_child(3)
			for type in skill_dict.keys():
				if type in title.text.to_lower() and title.text.to_lower() != "intimidation":
					skill_dict[type][1].append(item)

	for item in saves.get_children():
		if item.name != "MarginContainer":
			var title = item.get_child(3)
			for type in skill_dict.keys():
				if type in title.text.to_lower():
					skill_dict[type][1].append(item)
				
	for item in stats.get_children():
		var title = item.get_child(2)
		title = title.get_child(0)
		for type in skill_dict.keys():
			if type in title.text.to_lower():
				skill_dict[type][0] = item

func get_rect_size():
	return get_window().size

func grab_tree(node : Node, prop : String) -> Array:
	var all_nodes = []
	
	for prop2 in node.get_property_list():
		if prop == prop2.name and node.get_parent().name != "ConditionsContainer" and node.get_parent().name != "DamageContainer" \
		and node.get_parent().name != "EquipContainer":
			all_nodes.append(node)
	
	if node.get_child_count() != 0:
		for child in node.get_children():
			all_nodes += grab_tree(child, prop)
	
	return all_nodes

func resize(resizables : Dictionary):
	for key in resizables:
		for item in resizables[key]:
			if key == "text":
				var theme_font_size = item.get_theme_font_size("font_size")
				item.add_theme_font_size_override("font_size", (item.get_theme_font_size("font_size")*resize_value))
			elif key == "icon":
				if item.icon != null and item.name != "general_button":
					item.expand_icon = true

func re_temp():
	resolution = self.get_rect_size()
	return Vector2((float(resolution[0])/1918), (float(resolution[1])/1078))
	
func get_shaders(node : Node):
	var all_nodes = []
	
	if node is ColorRect and node.name != "Untouchable":
		all_nodes.append(node)
	
	if node.get_child_count() != 0:
		for child in node.get_children():
			all_nodes += get_shaders(child)
	
	return all_nodes

func disable_shaders():
	shader_bool = false
	for item in shader_l:
		item.color.a = 0.0
		item.material = blank

func enable_shaders():
	shader_bool = true
	for item in shader_l:
		item.color.a = 1.0
		item.material = b_shader


func _on_char_button_pressed() -> void:
	InputManager.input_locked = true

func _on_popup_sheet_visibility_changed() -> void:
	if not $PopupSheet.is_focused and not $PopupSheet2.is_focused and not $MenuSelect.visible and not $LoadScreen.is_focused:
		InputManager.input_locked = false
