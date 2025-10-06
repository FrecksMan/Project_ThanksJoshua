extends Control

@onready var pkg = $"%general_button"

func get_button():
	pkg = %general_button
	return pkg

func get_tree_list(node: Node, name_n : String):
	var all_nodes : Node
	
	if node.name == name_n:
		return node
	
	if node.get_child_count() != 0:
		for child in node.get_children():
			return get_tree_list(child, name_n)
