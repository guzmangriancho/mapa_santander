extends SceneTree
## Vista de comprobacion del mapa en un punto, para localizar el anden y la via.
const Day := preload("res://scripts/world/SantanderDaylight.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var focus := Vector3(-620.0, 4.0, 300.0)
	if OS.get_environment("FOCO") != "":
		var p: Array = JSON.parse_string(OS.get_environment("FOCO"))
		focus = Vector3(float(p[0]), float(p[1]), float(p[2]))
	var vp := SubViewport.new(); vp.size = Vector2i(640, 640)
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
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
	var cam := Camera3D.new(); cam.far = 8000.0; cam.near = 0.2; cam.fov = 60.0
	stage.add_child(cam); cam.make_current()
	wm.update_streaming(focus, false)
	var settled := 0
	for i in range(60):
		wm.update_streaming(focus, false, Vector3.ZERO, Vector2(0.44, -0.9))
		await process_frame
		var jobs := wm.get_stream_debug()
		if int(jobs["io_running"]) == 0 and int(jobs["io_ready"]) == 0 and int(jobs["candidates"]) == 0:
			settled += 1
		else:
			settled = 0
		if settled > 6 and i > 10:
			break
	var alt := float(OS.get_environment("ALT")) if OS.get_environment("ALT") != "" else 120.0
	var yaw := float(OS.get_environment("YAW")) if OS.get_environment("YAW") != "" else 0.0
	var dir := Vector3(sin(deg_to_rad(yaw)), 0.0, cos(deg_to_rad(yaw)))
	var views := {
		"alto": [focus + Vector3(-alt * 0.32, alt, alt * 0.5), focus, 62.0],
		"calle": [focus + dir * 16.0 + Vector3(0.0, 1.7, 0.0), focus + Vector3(0.0, 1.3, 0.0), 62.0],
	}
	var out := OS.get_environment("OUT")
	for name in views.keys():
		var v: Array = views[name]
		cam.position = v[0]; cam.look_at(v[1]); cam.fov = v[2]
		cam.force_update_transform()
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		await process_frame
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		vp.get_texture().get_image().save_png(out + "/" + name + ".png")
		print("vista ", name)
	quit()
