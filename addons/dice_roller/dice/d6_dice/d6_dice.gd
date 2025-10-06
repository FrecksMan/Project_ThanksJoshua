@icon("./d6_dice.svg")
class_name D6Dice
extends Dice

func _init():
	sides = {
		1: Vector3.LEFT,
		2: Vector3.FORWARD,
		3: Vector3.DOWN,
		4: Vector3.UP,
		5: Vector3.BACK,
		6: Vector3.RIGHT,
	}
	highlight_orientation = {
		1: Vector3.UP,
		2: Vector3.LEFT,
		3: Vector3.FORWARD,
		4: Vector3.RIGHT,
		5: Vector3.DOWN,
		6: Vector3.BACK,
	}
	super()

func _ready():
	#$DiceMesh.mesh.size = dice_size * Vector3.ONE
	#collider.shape.size = dice_size * Vector3.ONE
	var x = randf_range(0, TAU)  # X
	var y = randf_range(0, TAU)  # Y
	var z = randf_range(0, TAU)   # Z
	self.rotate(Vector3.RIGHT, x)
	self.rotate(Vector3.UP, y)
	self.rotate(Vector3.FORWARD, z)
	if DiceSet.dice_color != null:
		$TrueMesh.set_surface_override_material(0, DiceSet.dice_color)
	super()
