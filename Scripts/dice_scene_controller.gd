extends Node

var is_visible = false
@onready var dice_roller = %DiceRollerControl

func _ready() -> void:
	self.visible = false
	dice_roller.roller.position = Vector3i(50,121,50)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and is_visible == false:
		self.visible = false

func _on_dice_roller_control_roll_finnished(int: Variant) -> void:
	is_visible = false
