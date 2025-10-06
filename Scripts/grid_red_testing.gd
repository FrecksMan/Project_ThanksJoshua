extends Node3D

@onready var entities = $Entities
@onready var dice_roller = $DiceRoller
@onready var grid_map = $HellMap

@onready var player : CharacterBody3D
@onready var button_area : Rect2

var window = []
var spawn_window = Vector3i(0,10,0)
var dice_focused = false

func _ready() -> void:
	%SelectDecal.position = Vector3(0,0,-121)
	self.connect_to_map()
	%Camera3D.make_current()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if not dice_focused and not %Camera3D.current:
			%Camera3D.make_current()
		if button_area.has_point(get_viewport().get_mouse_position()) and not InputManager.input_locked:
				InputManager.input_locked = true
# connects the player entity to the rest of the map
func connect_to_map() -> void:
	%HellMap.player = player
	%HellMap.connect_signals()

# sets the player entity
func set_player(new : CharacterBody3D):
	if player == null:
		player = new
	new.position = spawn_window
	while new.velocity.y > 0:
		new.position.y -= 1
	while new.position.y < 0 :
		new.position.y += 1
	new.nav.set_target_position(new.position)
	spawn_window += Vector3i(2,2,2)

func _on_focus_switch(new : CharacterBody3D):
	player = new

func dice_finish(value: int) -> void:
	dice_focused = false

func connect_signals() -> void:
	self.get_parent().sigma.connect("char_vis", Callable(player, "_on_stand"))
