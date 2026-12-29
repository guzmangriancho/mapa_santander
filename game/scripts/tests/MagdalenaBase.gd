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
	# localizar el palacio
	var pal: Node3D = null
	var st: Array = [w]
	while not st.is_empty():
		var n: Node = st.pop_back()
		for c in n.get_children():
			st.append(c)
		if n is Node3D and "palacio" in String(n.name).to_lower():
			pal = n
			break
	if pal == null:
		print("BASE no encuentro nodo del palacio")
	else:
		print("BASE nodo ", pal.name, " pos ", pal.global_position)
		var mi: MeshInstance3D = null
		var st2: Array = [pal]
		while not st2.is_empty():
			var n2: Node = st2.pop_back()
			for c2 in n2.get_children():
				st2.append(c2)
			if n2 is MeshInstance3D:
				mi = n2
				break
		if mi != null:
			var bb: AABB = mi.get_aabb()
			print("BASE aabb local pos ", bb.position, " size ", bb.size)
			print("BASE aabb global min_y ", (mi.global_transform * bb.position).y, " max_y ", (mi.global_transform * (bb.position + bb.size)).y)
	var space: PhysicsDirectSpaceState3D = w.get_world_3d().direct_space_state
	for p in [Vector3(2830,60,-790), Vector3(2829,60,-788), Vector3(2831,60,-792), Vector3(2827,60,-795), Vector3(2827,60,-763), Vector3(2820,60,-780)]:
		var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 60, p.z), Vector3(p.x, 0, p.z))
		var hit: Dictionary = space.intersect_ray(q)
		if hit:
			print("BASE terreno en (%.0f,%.0f) y=%.2f  %s" % [p.x, p.z, hit.position.y, str(hit.collider.name)])
		else:
			print("BASE sin suelo en (%.0f,%.0f)" % [p.x, p.z])
	quit()
