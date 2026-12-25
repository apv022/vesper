extends SceneTree
## Capture matching player viewpoints with an isolated save on the full campaign.
func _initialize() -> void:
	var dir := OS.get_environment("XDG_DATA_HOME")
	if not OS.get_user_data_dir().contains("/vesper-test-") or not dir:
		quit(2)
		return
	var before := OS.get_cmdline_user_args().has("--baseline")
	change_scene_to_file("res://Vesper.tscn" if before else "res://siltroad/World.tscn")
	await process_frame
	await process_frame
	var game = current_scene
	game.time = 12
	var shots := [["rose",.25,20.3,0.],["bridge",17,18,-1.57],["archive",-120,114,PI],
		["sun",-25,-99,0.],["ford",-300,96,PI],["salt",-348,246,0.]]
	if OS.get_cmdline_user_args().has("--full"):
		game.low = false
		game.quality()
		shots = [["rose",.25,20.3,0.],["dyer",-4.25,18.54,.68],["seal",26,18,-1.57],
			["daro",47.18,16.88,1.01],["night",.25,20.3,0.],["storm",-348,246,0.]]
	for a in shots:
		var y = game.kingdom.height_at(a[1],a[2]) if a[1]<0 else 0.
		game.climate.set_conditions(21.25 if a[0]=="night" else 15.3,1 if a[0]=="storm" else 0)
		game.screen("")
		game.story.shift(Vector3(a[1],y+.04,a[2]),a[3])
		for i in 5:
			await process_frame
		if not before and a[0] in ["dyer","daro","seal"]:
			var key := InputEventKey.new()
			key.pressed = true
			key.keycode = KEY_C
			root.push_input(key,true)
			for i in 12:
				await process_frame
		await RenderingServer.frame_post_draw
		print(a[0]," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			" primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		root.get_texture().get_image().save_png(dir+"/"+a[0]+".png")
	quit()
