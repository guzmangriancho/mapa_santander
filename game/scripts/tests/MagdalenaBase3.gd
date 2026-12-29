extends SceneTree

func _initialize() -> void:
	call_deferred("_go")

func _go() -> void:
	var w = load("res://scenes/world/WorldRoot.tscn").instantiate()
	root.add_child(w)
	var evt := InputEventKey.new()
	evt.pressed = true
	evt.keycode = KEY_0
	w._unhandled_input(evt)
	for i in range(60):
		await physics_frame
	var centro := Vector3(2830.0, 45.0, -755.0)
	var st: Array = [w]
	var vistos := 0
	while not st.is_empty():
		var n: Node = st.pop_back()
		for c in n.get_children():
			st.append(c)
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			var bb: AABB = mi.global_transform * mi.get_aabb()
			var c2: Vector3 = bb.get_center()
			if c2.distance_to(centro) < 70.0:
				vistos += 1
				if vistos <= 12:
					print("B3 %s  centro (%.0f,%.0f,%.0f) y[%.1f %.1f] sup %d" % [mi.name, c2.x, c2.y, c2.z, bb.position.y, bb.position.y + bb.size.y, mi.mesh.get_surface_count()])
	print("B3 total mallas cerca ", vistos)
	quit()
