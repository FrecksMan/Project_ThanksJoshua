extends CharacterBody3D

@onready var is_valid = true
@onready var nav : NavigationAgent3D = $NavigationAgent3D
const speed = 6
const accel = 10
 
@export var player_id := 1:
	set(id):
		player_id = id

@rpc("authority","reliable")
func sync_position(pos: Vector3):
	global_position = pos

func _ready() -> void:
	# make the nav agent 100% accurate
	nav.target_desired_distance = 0.0
	
func _apply_movement_from_input(delta : float) -> void:
	# basic nav agent stuff
	var direction = nav.get_next_path_position() - global_position
	direction = direction.normalized()
	velocity = velocity.lerp(direction * speed, accel * delta)
	
	# make sure falling works properly
	if not is_on_floor():
		velocity.y += -2
		move_and_slide()
		
	var distance = global_position.distance_to(nav.get_next_path_position())
	if distance < speed * delta:
		global_position = nav.get_next_path_position()
	
	# putting move_and_slide in an else statement just breaks it but hey at least pathing works
	else:
		move_and_slide()
	
	rpc("sync_position", global_position)

func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		_apply_movement_from_input(delta)
	else:
		pass

@rpc("any_peer", "reliable")
func _on_move(pos):
	# nav mesh movement
	if is_valid and not InputManager.input_locked:
		if is_multiplayer_authority():
			nav.set_target_position(pos)
		else:
			_on_move.rpc_id(1, pos)

@rpc("any_peer", "reliable")
func _on_instant_move(pos):
	# teleportation
	if is_valid and not InputManager.input_locked:
		if is_multiplayer_authority():
			self.position = pos
			nav.set_target_position(pos)
		else:
			_on_instant_move.rpc_id(1, pos)

func _on_stand():
	InputManager.input_locked = true

func name_change(new_name : String) -> void:
	$MeshInstance3D.mesh = $MeshInstance3D.mesh.duplicate()
	$MeshInstance3D.mesh.text = new_name
