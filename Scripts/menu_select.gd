extends PopupPanel

@onready var resume = %Resume
@onready var save = %Save
@onready var charname = %CharName
@onready var sheet1 = %PopupSheet
@onready var sheet2 = %PopupSheet2
@onready var saved_data : Dictionary
@onready var dmg_list = %DamageList
@onready var load = %Load
@onready var loaded = false
@onready var loading = false
@onready var equip_list = %EquipList
@onready var load_screen = %LoadScreen
@onready var tape_noise = $TapeNoise
@onready var open_noise = %BlipSelect
@onready var ultrakill = %Ultrakill
@onready var engage = %InitiateBanger
@onready var ultra_window = %JohnUltrakill
@onready var vine_boom = %VineBoom
@onready var root = self.get_parent()
@onready var shader = %Shaders

@onready var confirm_screen = %ConfirmationScreen
@onready var confirm_yes = %ConfirmYes
@onready var confirm_no = %ConfirmNo

@onready var player_saves : String

func _ready() -> void:
	var resize_vector = root.re_temp()
	self.size = Vector2(self.size[0] * resize_vector[0], self.size[1] * resize_vector[1])
	blank_save()
	var dir = DirAccess.open("user://")
	var path = ProjectSettings.globalize_path("user://")
	print(path)
	var folder_path = path + "PlayerSaves/"
	if not dir.dir_exists(folder_path):
		var result = dir.make_dir_recursive(folder_path)
		if result != OK:
			print("Failed to create directory.")
		else:
			print("Directory created successfully.")
	player_saves = folder_path

func _process(delta: float) -> void:
	if resume.button_pressed and loading == false:
		open_noise.play()
		await get_tree().create_timer(0.15).timeout
		self.visible = false

	if save.button_pressed and loading == false:
		open_noise.play()
		confirm_screen.visible = true
	
	if confirm_yes.button_pressed:
		save_data()
		await get_tree().create_timer(0.15).timeout
		get_tree().quit()

	if confirm_no.button_pressed:
		open_noise.play()
		confirm_screen.visible = false

	if load.button_pressed:
		load_screen.is_focused = true
		load_screen.visible = true
		load_data()
		quality_check()
		await get_tree().create_timer(5.8).timeout
		load_screen.is_focused = false
		load_screen.visible = false
		sheet1.visible = true
		sheet1.is_focused = true

	if engage.button_pressed:
		tape_noise.play()
		await get_tree().create_timer(7).timeout
		ultrakill.play()
		self.visible = false
		await get_tree().create_timer(75).timeout
		vine_boom.play()
		ultra_window.is_focused = true
		await get_tree().create_timer(1.1).timeout
		ultra_window.is_focused = false

	if shader.button_pressed:
		open_noise.play()
		root.shader_l = root.get_shaders(root)
		if root.shader_bool:
			root.disable_shaders()
		else:
			root.enable_shaders()

	if Input.is_action_just_pressed("escape") and self.visible == false:
		self.visible = true
		InputManager.input_locked = true

func load_data():
	tape_noise.play()
	loading = true
	blank_save()
	var json_string : String = FileAccess.get_file_as_string(player_saves + "player_save.json")
	if JSON.parse_string(json_string) != null:
		saved_data = JSON.parse_string(json_string)
		help_load()
	loading = false
	loaded = true

func help_load():
	var node_n = sheet1.get_child(0)
	var node_list = grab_tree(node_n)
	node_n = sheet2.get_child(0)
	node_list += grab_tree(node_n)
	
	var root = self.get_parent()
	var group_1 = ["Stats","SavingThrows","Skills","DeathSaves", "SpellSlots", "Attunement"]
	var group_2 = {
		"Conditions" : [Vector2i(130,0), "Condition"], "ClassList" : [Vector2i(900,0), "Class Feature"], "FeatList" : [Vector2i(900,200), "Feat"], "RacialList" : [Vector2i(85,200), "Racial Feature"]
		}
	var group_3 = ["DamageList", "EquipList", "SpellList"]

	for node in node_list:

		if node is TextEdit or node is LineEdit:
			node.text = saved_data[node.name]

		elif node.get_child_count() != 0 or node.name in group_2 or node.name in group_3:

			if saved_data[node.name] is Dictionary:
				var good_nodes = []
				for sub_name in saved_data[node.name]:
					good_nodes.append(sub_name)
				var node_list2 = get_node_tree(node, good_nodes)
				
				if node.name in group_1:
					for stat in node_list2:
						if stat is StringName:
							var stat_i = node_list2.find(stat)+1
							var pos_i = 0
							while stat_i < len(node_list2) and node_list2[stat_i] is not String and pos_i < len(saved_data[node.name][str(stat)]):

								if node_list2[stat_i] is LineEdit:
									node_list2[stat_i].text = saved_data[node.name][str(stat)][pos_i]
									
								elif node_list2[stat_i] is CheckButton:
									node_list2[stat_i].button_pressed = saved_data[node.name][str(stat)][pos_i]

								stat_i += 1
								pos_i += 1

			if saved_data[node.name] is Array:
				var node_list2 = []
				load_array(node_list2, node)
	
	if "Shaders" in saved_data:
		root.shader_l = root.get_shaders(root)
		root.shader_bool = saved_data["Shaders"]
		if not root.shader_bool:
			root.disable_shaders()
		else:
			root.enable_shaders()


func load_array(node_list2 : Array, node):
	
	var group_2 = {
		"Conditions" : "Condition", "ClassList" : "Class Feature", "FeatList" : "Feat", "RacialList" :  "Racial Feature"}
	var root = self.get_parent()

	if node.name in group_2:
		for value in saved_data[node.name]:
						#gen_add("Racial Feature", racial_list, Vector2i(85,200), pop_up1)
						var gen_value = root.gen_add(group_2[node.name], node, sheet1)
						gen_value.window.dict_preset(value)
				
	elif str(node.name) == "DamageList":
					var dmg_value : Array
					for value in saved_data["DamageList"]:
						if value["TrueType"] == "AttackPopup":
							if "melee" in value["Type"]:
								dmg_value = root.damage("melee")
							elif "ranged" in value["Type"]:
								dmg_value = root.damage("ranged")
						else:
							dmg_value = root.damage("cantrip")
						dmg_value[0].window.dict_preset(value)
						dmg_value[1].window.dict_preset(value)

						if dmg_value[1].window.get_type() != "SpellPopup":
							dmg_value[1].window.load_item(value)
				
	elif str(node.name) == "SpellList":
					for value in saved_data["SpellList"]:
						var spell_value = root.spell_add(node, sheet2)
						spell_value.window.dict_preset(value)
				

	elif node.name == "EquipList":
					for value in saved_data[node.name]:
						if value["TrueType"] == "AttackPopup" and "ranged" in value["Type"].to_lower():
							var equip_value = root.item("RAttack", equip_list)
							equip_value.window.dict_preset(value)
						elif value["TrueType"] == "AttackPopup":
							var equip_value = root.item("Attack", equip_list)
							equip_value.window.dict_preset(value)
						elif value["TrueType"] == "ArmorPopup":
							var equip_value = root.item("Armor", equip_list)
							equip_value.window.dict_preset(value)
						elif value["TrueType"] == "BagPopup" :
							var equip_value = root.item("Bag", equip_list)
							equip_value.window.dict_preset(value)
						else:
							var equip_value = root.item("Item", equip_list)
							equip_value.window.dict_preset(value)
			
	else:
					var i = 0
					for node2 in node.get_children():
						if node2 is LineEdit:
							node2.text = saved_data[node.name][i]
							i += 1

func quality_check():
	var root = self.get_parent()
	var linked_norm = []
	var linked_ref = []
	var dmg_weapon = []
	var rerun = false

	for v in root.link_list:
		if v[0].window.get_type() == "AttackPopup":
			linked_norm.append(v[1])
			linked_ref.append(v[0])
	
	for item in saved_data["DamageList"]:
		if item["TrueType"] == "AttackPopup":
			dmg_weapon.append(item)
	
	for node_i in range(len(linked_norm)):
		var node = linked_norm[node_i]
		if not node.window.check_item(dmg_weapon[node_i]):
			linked_ref[node_i].window.dict_preset(dmg_weapon[node_i])
			node.window.dict_preset(dmg_weapon[node_i])
			node.window.load_item()
			rerun = true
	if rerun == true:
		quality_check()

func get_node_tree(node: Node, name_list : Array):
	var all_nodes = []
	
	if node.name in name_list:
		all_nodes.append(node.name)
	
	elif node is LineEdit or node is CheckButton:
		all_nodes.append(node)
	
	if node.get_child_count() != 0:
		for child in node.get_children():
			all_nodes += get_node_tree(child, name_list)

	return all_nodes
	
func save_data():
	
	make_blank()
	var node = sheet1.get_child(0)
	var return_list = grab_tree(node)
	node = sheet2.get_child(0)
	return_list += grab_tree(node)
	
	read_node_list(return_list)
	saved_data["Shaders"] = root.shader_bool

	var json_string = JSON.stringify(saved_data)
	var json = JSON.new()
	var error = json.parse(json_string)
	if error == OK:
		var file = FileAccess.open(player_saves + "player_save.json", FileAccess.WRITE)
		if file:
			file.store_string(json_string)
			file.close()

func grab_tree(node : Node) -> Array:
	var all_nodes = []
	
	if node.name in saved_data:
		all_nodes.append(node)

	if node.get_child_count() != 0:
		for child in node.get_children():
			all_nodes += grab_tree(child)
	
	return all_nodes

func get_tree_list(node: Node, name_list : Array):
	var all_nodes = []
	
	if node.name in name_list:
		all_nodes.append(node)
	
	elif node is LineEdit:
		all_nodes.append(node.text)

	elif node is CheckButton:
		all_nodes.append(node.button_pressed)
	
	if node.get_child_count() != 0:
		for child in node.get_children():
			all_nodes += get_tree_list(child, name_list)

	return all_nodes

func read_node_list(node_list):
	
	var group_1 = ["Stats","SavingThrows","Skills","DeathSaves", "SpellSlots", "Attunement"]
	var group_2 = ["Conditions", "DamageList", "ClassList", "FeatList", "RacialList", "SpellList", "EquipList"]
	var linked_norm = []

	for v in self.get_parent().link_list:
		linked_norm.append(v[1])

	for node in node_list:

		if node is LineEdit or node is TextEdit:
			saved_data[node.name] = node.text

		elif node.get_child_count() != 0:
		
			if saved_data[node.name] is Dictionary:
				var good_nodes = [node.name]
				for sub_name in saved_data[node.name]:
					good_nodes.append(sub_name)
				var node_list2 = get_tree_list(node, good_nodes)
				
				if node.name in group_1:
					for key in saved_data[node.name]:
						for stat in node_list2:
							var stat_k : String
							
							if stat is Node:
								stat_k = stat.name
							elif stat is String:
								stat_k = stat
							
							if key == stat_k:
								var stat_i = node_list2.find(stat)+1
								var pos_i = 0
								while stat_i < len(node_list2) and node_list2[stat_i] is not Node:
									saved_data[node.name][key][pos_i] = node_list2[stat_i]
									stat_i += 1
									pos_i += 1

			if saved_data[node.name] is Array:
				var node_list2 = []

				if node.name in group_2:
					for sub in node.get_children():
						if sub is Button and sub not in linked_norm:
							node_list2.append(sub.window.turn_dict())
							saved_data[node.name] = node_list2
						elif HBoxContainer:
							if sub.get_node("general_button") != null and sub.get_node("general_button") not in linked_norm:
								node_list2.append(sub.get_node("general_button").window.turn_dict())
								saved_data[node.name] = node_list2
				else:
					for node2 in node.get_children():
						if node2 is LineEdit:
							node_list2.append(node2.text)
					for i in range(len(node_list2)):
						saved_data[node.name][i] = node_list2[i]

func blank_save():
	make_blank()
	
	var node_n = sheet1.get_child(0)
	var node_list = grab_tree(node_n)
	node_n = sheet2.get_child(0)
	node_list += grab_tree(node_n)
	
	var root = self.get_parent()
	var group_1 = ["Stats","SavingThrows","Skills","DeathSaves", "SpellSlots", "Attunement"]
	var group_2 = ["Conditions", "ClassList", "FeatList", "RacialList", "Racial Feature","DamageList", "EquipList", "SpellList"]
	root.link_list = []
	
	for node in node_list:

		if node is TextEdit or node is LineEdit:
			node.text = ""

		elif node.get_child_count() != 0 or node.name in group_2:

			if saved_data[node.name] is Dictionary:
				var good_nodes = []
				for sub_name in saved_data[node.name]:
					good_nodes.append(sub_name)
				var node_list2 = get_node_tree(node, good_nodes)
				
				if node.name in group_1:
					for stat in node_list2:
						if stat is StringName:
							var stat_i = node_list2.find(stat)+1
							var pos_i = 0
							while stat_i < len(node_list2) and node_list2[stat_i] is not String and pos_i < len(saved_data[node.name][str(stat)]):

								if node_list2[stat_i] is LineEdit:
									node_list2[stat_i].text = ""
									
								elif node_list2[stat_i] is CheckButton:
									node_list2[stat_i].button_pressed = false
								
								stat_i += 1
								pos_i += 1

			if saved_data[node.name] is Array:
				var node_list2 = []

				if node.name in group_2:
					for sub_node in node.get_children():
						if sub_node is Button:
							sub_node.window.queue_free()
						else:
							for values in sub_node.get_children():
								if values is Button:
									values.window.queue_free()
						sub_node.queue_free()
			
				else:
					var i = 0
					for node2 in node.get_children():
						if node2 is LineEdit:
							node2.text = ""
							i += 1

func make_blank():
	saved_data = {
		"CharName": charname.text,
		"Background": "",
		"ClassLevel": "",
		"Subclass": "",
		"Alignment": "",
		"ProfBonusTrue": "",
		"Race": "",
		"Experience": ["", ""],
		"Stats": {
			"Strength": ["", ""],
			"Dexterity": ["", ""],
			"Constitution": ["", ""],
			"Intelligence": ["", ""],
			"Wisdom" : ["", ""],
			"Charisma" : ["", ""]
		},
		
		"SavingThrows": {
			"Strength": [false, false, ""],
			"Dexterity": [false, false, ""],
			"Constitution": [false, false, ""],
			"Intelligence": [false, false, ""],
			"Wisdom" : [false, false, ""],
			"Charisma" : [false, false, ""]
		},
		
		"Skills": {
			"Acrobatics": [false, false, ""],
			"AnimalHandling": [false, false, ""],
			"Arcana": [false, false, ""],
			"Athletics": [false, false, ""],
			"Deception" : [false, false, ""],
			"History" : [false, false, ""],
			"Insight": [false, false, ""],
			"Intimidation": [false, false, ""],
			"Investigation": [false, false, ""],
			"Medicine": [false, false, ""],
			"Nature" : [false, false, ""],
			"Perception" : [false, false, ""],
			"Performance" : [false, false, ""],
			"Persuasion": [false, false, ""],
			"Religion": [false, false, ""],
			"SleightOfHand": [false, false, ""],
			"Stealth": [false, false, ""],
			"Survival" : [false, false, ""],
		},
	
		"ArmorClass": "",
		"Initiative": "",
		"Speed": "",
		"PassivePerception": "",
		"Inspiration": "",
		"Hp": ["", ""],
		"TempHp": "",
		"HitDice": ["", ""],
		"DeathSaves": {
			"Successes": [false, false, false],
			"Failures": [false, false, false]
		},
		
		"Conditions" : [],
		"DamageList" : [],
		"ClassList" : [],
		"ProfDesc" : "",
		"FeatList" : [],
		"RacialList" : [],
		
		"SpellAbility" : "",
		"SpellMod" : "",
		"SpellSave" : "",
		"SpellAttack" : "",

		"SpellSlots": {
			"Level1" : ["", false, false, false, false],
			"Level2" : ["", false, false, false],
			"Level3" : ["", false, false, false],
			"Level4" : ["", false, false, false],
			"Level5" : ["", false, false, false],
			"Level6" : ["", false, false],
			"Level7" : ["", false, false],
			"Level8" : ["", false],
			"Level9" : ["", false]
		},
		
		"SpellList" : [],
		"EquipList" : [],
		"Attunement" : {
			"Item1" : [false, ""],
			"Item2" : [false, ""],
			"Item3" : [false, ""]
		},
		
		"AppDesc" : "",
		"BackDesc" : "",
		"Copper" : "",
		"Silver" : "",
		"Electrum" : "",
		"Gold" : "",
		"Platinum" : "",
		"Shaders" : true
	}
