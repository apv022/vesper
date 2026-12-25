extends SceneTree

func _initialize():
	run.call_deferred()

func press(code,down):
	var key = InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = down
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func run():
	var result = change_scene_to_file("res://breakwater/gallery.tscn")
	assert(result==OK)
	await scene_changed
	await physics_frame
	press(KEY_TAB,true)
	press(KEY_TAB,false)
	await physics_frame
	assert(current_scene.walking)
	press(KEY_W,true)
	for frame in 124:
		await physics_frame
	press(KEY_W,false)
	var p = current_scene.walker.position
	print("Boarding with Tab and W ",p)
	assert(p.y>1.19 and p.x<1.15)
	press(KEY_TAB,true)
	press(KEY_TAB,false)
	press(KEY_RIGHT,true)
	press(KEY_RIGHT,false)
	await physics_frame
	assert(not current_scene.walking and current_scene.index==1)
	print("Gallery controls PASS")
	quit()
