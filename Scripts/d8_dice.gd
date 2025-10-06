class_name D8Dice
extends Dice

func _ready() -> void:
	var x = randf_range(0, TAU)  # X
	var y = randf_range(0, TAU)  # Y
	var z = randf_range(0, TAU)   # Z
	self.rotate(Vector3.RIGHT, x)
	self.rotate(Vector3.UP, y)
	self.rotate(Vector3.FORWARD, z)
	self.sides = {
		1: $One.position,
		2: $Two.position,
		3: $Three.position,
		4: $Four.position,
		5: $Five.position,
		6: $Six.position,
		7: $Seven.position,
		8: $Eight.position,
	}
	if DiceSet.dice_color != null:
		$DiceMesh.set_surface_override_material(0, DiceSet.dice_color)
