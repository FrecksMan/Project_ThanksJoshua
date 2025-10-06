extends GridMap

@onready var player = null

var cells_used
var last_mouse_pos = Vector2.ZERO
var select = Vector3i(0,0,-121)

signal move(pos)
signal instant_move(pos)
signal focus_switch(new_focus)

func _ready() -> void:
	get_cells_used()

# get cells in which there are gridmap items
func get_cells_used():
	cells_used = get_used_cells()
	return cells_used

func _process(_delta: float) -> void:
	
	# in case the mouse moves
	if last_mouse_pos != get_viewport().get_mouse_position():
		select_tile()
		last_mouse_pos = get_viewport().get_mouse_position()
	
	# tells the player character to move
	if Input.is_action_just_pressed("left_click") and select != Vector3i(0,0,-121):
		emit_signal("move", select + Vector3i(0,2,0))
	
	# tells the player to teleport
	if Input.is_action_just_pressed("right_click") and select != Vector3i(0,0,-121):
		if "collider" in grab_mouse_3d():
			var obj = grab_mouse_3d().collider
			if obj is CharacterBody3D:
				emit_signal("focus_switch", obj)
				self.disconnect_signals()
				self.player = obj
				self.connect_signals()
			else:
				emit_signal("instant_move", select + Vector3i(0,2,0))

# gets the mouse location
func grab_mouse_3d():
	var spaceState = get_world_3d().direct_space_state
	var mousePos = get_viewport().get_mouse_position()
	var camera = %Camera3D
	var rayOrigin = camera.project_ray_origin(mousePos)
	var rayEnd = rayOrigin + camera.project_ray_normal(mousePos) * 1000
	var query = PhysicsRayQueryParameters3D.create(rayOrigin, rayEnd)
	var ray_result = spaceState.intersect_ray(query)
	return ray_result

# selection effect checker
func select_tile():
	var ray_result = grab_mouse_3d()
	if "position" in ray_result:
		# hit pos is the position of the cell that the mouse is pointing at
		var hit_pos = local_to_map(ray_result.position)
		var hit_object = ray_result.collider
		#if the mouse is on top of a tile, attempts to highlight it
		if hit_object is GridMap and hit_pos in cells_used:
			self.highlight(map_to_local(hit_pos))

# points the decal at the mouse locale
func highlight(hit_pos: Vector3i) -> void:
	select = hit_pos
	%SelectDecal.position = hit_pos

# connect the signals to move to the player node
func connect_signals():
	if player != null:
		self.connect("move", Callable(player, "_on_move"))
		self.connect("instant_move", Callable(player, "_on_instant_move"))

# disconnect the signals from the existing player node
func disconnect_signals():
	if player != null:
		self.disconnect("move", Callable(player, "_on_move"))
		self.disconnect("instant_move", Callable(player, "_on_instant_move"))
