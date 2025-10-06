extends HBoxContainer
 
@onready var par : Node
@onready var move_noise = %MoveNoise

func _ready() -> void:
	par = self.get_parent()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("left_click"):
		if not is_instance_valid(self.get_child(1)):
			self.queue_free()
	
func move(direction : int):
	move_noise.play()
	
	var i = 0
	var par_list = []
	
	for node_i in range(len(par.get_children())):
		if par.get_child(node_i) != self:
			par_list.append(par.get_child(node_i))
		else:
			i = node_i

	if i + direction >= 0 and i + direction < len(par_list)+1:
		par_list.insert(i + direction,self)
	
	if self in par_list:
		for node in par.get_children():
			par.remove_child(node)
		
		for node in par_list:
			par.add_child(node)
