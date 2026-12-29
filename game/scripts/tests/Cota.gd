extends SceneTree
## Cota del terreno en una lista de puntos: PUNTOS="x,z;x,z;..."
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var wm := WorldManager.new(); root.add_child(wm)
	wm.initialize(WorldDataLoader.resolve_repo_path("data/processed/world"))
	var pts := OS.get_environment("PUNTOS").split(";")
	for s in pts:
		var a := s.split(",")
		var x := float(a[0]); var z := float(a[1])
		var y = wm._sample_world_y(x, z, null)
		print("PUNTO ", x, " ", z, " -> ", y)
	quit()
