extends PopupPanel

@onready var minimize : Node
@onready var delete : Node
@onready var named = %Title
@onready var type = %Type
@onready var desc = %Desc

@onready var button_container = %ButtonContainerG
@onready var up : Node
@onready var down : Node

@onready var g_button = %general_button

@onready var self_icon : CompressedTexture2D
@onready var min_noise : Node
@onready var del_noise : Node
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

func preset(new_name, new_type, new_desc):
	named.text = new_name
	type.text = new_type
	desc.text = new_desc

func dict_preset(n_dict : Dictionary):
	named.text = n_dict["Name"]
	type.text = n_dict["Type"]
	desc.text = n_dict["Desc"]

func get_type():
	return "GeneralPopup"

func turn_dict():
	var dict_ver = {
		"Name" : named.text,
		"Type" : type.text,
		"Desc" : desc.text,
		"TrueType" : "GeneralPopup"
	}
	return dict_ver
