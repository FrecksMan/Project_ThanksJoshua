class_name Retep extends Resource

static func resize_temp(obj : Node, root : Node):
	var ref = root.root.get_rect_size()
	
	var resizables = {
		"text" : [],
		"icon" : []
	}
	
	for key in resizables:
		resizables[key] = grab_tree(obj, key)

	return resize(Vector2(float(ref[0])/1918, float(ref[1])/1078), resizables, obj)

static func grab_tree(node : Node, prop : String) -> Array:
	var all_nodes = []
	
	for prop2 in node.get_property_list():
		if prop == prop2.name  and node.get_parent().name != "PropContainer" and node.get_parent().name != "EquipContainer":
			all_nodes.append(node)

	if node.get_child_count() != 0:
		for child in node.get_children():
			all_nodes += grab_tree(child, prop)
	
	return all_nodes

static func resize(scaling_factor : Vector2, resizables : Dictionary, obj : Node):
	obj.max_size = Vector2i(int(obj.size[0]*scaling_factor[0]), int(obj.size[1]*scaling_factor[1]))
	var resize_value = (scaling_factor[0]+scaling_factor[1])/2
	for key in resizables:
		for item in resizables[key]:
			if key == "text":
				var theme_font_size = item.get_theme_font_size("font_size")
				item.add_theme_font_size_override("font_size", (item.get_theme_font_size("font_size")*resize_value))
			elif key == "icon":
				if item.icon != null:
					item.expand_icon = true
	return resize_value
