extends Node3D

@onready var sigma = $CharacterSheet

@onready var player_scene = preload("res://Scenes/player.tscn")
@onready var button_area : Rect2
@onready var window = []

@onready var cur = null

var entity_dict = {}
var used_ids = {}

func _ready() -> void:
	
	# dont worry about this
	button_area = Rect2(Vector2(sigma.get_child(0).get_child(0).get_theme_constant("margin_left"),sigma.get_child(0).get_child(0).get_theme_constant("margin_top")),
	sigma.get_child(0).get_child(0).size - Vector2(sigma.get_child(0).get_child(0).get_theme_constant("margin_left"),sigma.get_child(0).get_child(0).get_theme_constant("margin_top")))
	
	# just making sure that the player character doesnt move when ui is visible
	for i in sigma.get_children():
		if i is not AudioStreamPlayer and not i.visible:
			window.append(i)
	
	$CanvasLayer.SceneManager = self

@rpc("any_peer", "reliable")
func change_scene(scene_path : String) -> void:
	if not FileAccess.file_exists(scene_path):
		$CanvasLayer._log("Failed to load scene")
		return

	# remove current scene if there is one
	if cur != null:
		cur.queue_free()
		
	# make a new scene with the given path
	var new_scene_packed = load(scene_path)
	cur = new_scene_packed.instantiate()
	
	# all the prereqs for a controllable player character
	cur.button_area = button_area
	cur.window = window
	cur.connect_to_map()
	$DiceRoller.connect("roll_finnished", Callable(cur, "dice_finish"))
	
	# actually make it visible
	self.add_child(cur)
	
	cur.connect_signals()
	
	if is_multiplayer_authority():
		rpc("change_scene", scene_path)

# generate a random id
func generate_unique_id() -> int:
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	var new_id = rng.randi()
	while new_id in used_ids:
		new_id = rng.randi()
	
	used_ids[new_id] = 1
	return new_id

@rpc("any_peer", "reliable")
func spawn(name : String) -> void:
	if cur == null:
		return
	var mob = player_scene.instantiate()
	mob.name_change(name)
	var id = generate_unique_id()
	mob.name = name + str(id)
	entity_dict[mob.name] = mob
	cur.entities.add_child(mob)
	rpc("spawn_client", name, id)
	$CanvasLayer._log("Created " + mob.name)

@rpc("any_peer", "reliable")
func spawn_client(name : String, id : int) -> void:
	var mob = player_scene.instantiate()
	mob.name_change(name)
	mob.name = name + str(id)
	entity_dict[mob.name] = mob
	cur.entities.add_child(mob)

func roll(list_str : Array, quick : bool) -> void:
	if list_str[1] not in ["100", "20", "12", "10", "8", "6", "4"]:
		$CanvasLayer._log("Dice not found")
		print(list_str)
		return
	if cur != null and cur.dice_focused != true:
		$DiceRoller.get_child(0).get_node("OverCamera").make_current()
	var dice_set: Array[DiceDef] = []
	$DiceRoller.dice_set = dice_set
	for child in $DiceRoller.get_children():
		if child is not RollerBox:
			remove_child(child)
			child.queue_free()
	if cur != null:
		cur.dice_focused = true
	$DiceRoller.clear_dices()
	$DiceRoller.add_dice(list_str)
	$DiceRoller.reload_dices()
	if not quick:
		$DiceRoller.roll()
	else:
		$DiceRoller.quick_roll()
	
	for dice in $DiceRoller.dices:
		if dice.name in "yellowred":
			remove_child(dice)
			dice.queue_free()
		else:
			dice_set.append(dice)
	$DiceRoller.dices = dice_set

@rpc("any_peer", "reliable")
func _on_dice_roller_logged_result(result_str: String) -> void:
	$CanvasLayer._log(result_str)
	$CanvasLayer._log.rpc(result_str)
