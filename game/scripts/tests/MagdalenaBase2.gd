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
	var pal: Node3D = null
	var st: Array = [w]
	while not st.is_empty():
		var n: Node = st.pop_back()
		for c in n.get_children():
			st.append(c)
		if n is Node3D and "palacio_magdalena" in String(n.name).to_lower():
			pal = n
			break
	if pal == null:
		print("B2 sin palacio"); quit(); return
	print("B2 nodo ", pal.name, " global ", pal.global_position, " rot ", pal.global_rotation_degrees, " escala ", pal.global_transform.basis.get_scale())
	var mi: MeshInstance3D = null
	var st2: Array = [pal]
	while not st2.is_empty():
		var n2: Node = st2.pop_back()
		for c2 in n2.get_children():
			st2.append(c2)
		if n2 is MeshInstance3D and mi == null:
			mi = n2
	if mi == null:
		print("B2 sin MeshInstance3D"); quit(); return
	print("B2 mesh ", mi.name, " superficies ", mi.mesh.get_surface_count())
	var gt: Transform3D = mi.global_transform
	for s in range(mi.mesh.get_surface_count()):
		var arr: Array = mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var mn := Vector3(1e9, 1e9, 1e9)
		var mx := Vector3(-1e9, -1e9, -1e9)
		for v in verts:
			var g: Vector3 = gt * v
			mn = mn.min(g); mx = mx.max(g)
		var mat: Material = mi.mesh.surface_get_material(s)
		var mname := mat.resource_name if mat != null else "-"
		print("B2 sup %d mat %s  y[%.2f %.2f]  x[%.1f %.1f] z[%.1f %.1f]" % [s, mname, mn.y, mx.y, mn.x, mx.x, mn.z, mx.z])
	quit()
