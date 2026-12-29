extends SceneTree
## Vista aerea de comprobacion: FOCO=[x,y,z] ALT=metros YAW=grados FILE=ruta.png W=ancho
const Day := preload("res://scripts/world/SantanderDaylight.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var p: Array = JSON.parse_string(OS.get_environment("FOCO"))
	var focus := Vector3(float(p[0]), float(p[1]), float(p[2]))
	var alt := float(OS.get_environment("ALT")) if OS.get_environment("ALT") != "" else 300.0
	var yaw := float(OS.get_environment("YAW")) if OS.get_environment("YAW") != "" else 20.0
	var w := int(OS.get_environment("W")) if OS.get_environment("W") != "" else 540
	var vp := SubViewport.new(); vp.size = Vector2i(w, int(w * 16.0 / 9.0))
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.own_world_3d = true; root.add_child(vp)
	var stage := Node3D.new(); vp.add_child(stage)
	var wm := WorldManager.new(); stage.add_child(wm)
	wm.initialize(WorldDataLoader.resolve_repo_path("data/processed/world"))
	wm._occlusion_enabled = false
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Day.SUN_ROTATION; sun.light_energy = Day.SUN_ENERGY
	sun.shadow_enabled = true; sun.directional_shadow_max_distance = 300.0
	stage.add_child(sun)
	var env := WorldEnvironment.new(); env.environment = Day.make_environment(); stage.add_child(env)
	var cam := Camera3D.new(); cam.far = 9000.0; cam.near = 0.2; cam.fov = 62.0
	stage.add_child(cam); cam.make_current()
	wm.update_streaming(focus, false)
	var settled := 0
	for i in range(int(OS.get_environment("ITER")) if OS.get_environment("ITER") != "" else 40):
		wm.update_streaming(focus, false, Vector3.ZERO, Vector2(0.44, -0.9))
		await process_frame
		OS.delay_msec(8)
		var jobs := wm.get_stream_debug()
		if int(jobs["io_running"]) == 0 and int(jobs["io_ready"]) == 0 and int(jobs["candidates"]) == 0:
			settled += 1
		else:
			settled = 0
		if settled > 3 and i > 12: break
	print("asentado=", settled, " jobs=", wm.get_stream_debug())
	var dir := Vector3(sin(deg_to_rad(yaw)), 0.0, cos(deg_to_rad(yaw)))
	cam.position = focus + Vector3(-alt * 0.32, alt, alt * 0.5) + dir * alt * 0.15
	cam.look_at(focus); cam.force_update_transform()
	for i in range(4):
		await process_frame
		await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	var file := OS.get_environment("FILE")
	var err := img.save_png(file)
	print("guardado ", file, " err=", err, " size=", img.get_size())
	quit()
