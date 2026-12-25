extends SceneTree
## Run using a disposable XDG_DATA_HOME ending in /vesper-test-evidence.
## Pass -- --touch to exercise touch input including the campaign's own touch layer.
var failed := false


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("/vesper-test-"):
		quit(2)
		return
	call_deferred("_test")


func _check(condition: bool, note: String) -> void:
	if not condition:
		push_error(note)
		failed = true


func _press(evidence, mobile: bool, canceled := false) -> void:
	if mobile:
		for down in [true,false]:
			var tap := InputEventScreenTouch.new()
			tap.position = evidence.card.get_global_rect().get_center()
			tap.index = 2
			tap.pressed = down
			tap.canceled = canceled and not down
			root.push_input(tap,true)
	else:
		var key := InputEventKey.new()
		key.pressed = true
		key.keycode = KEY_C
		root.push_input(key,true)


func _test() -> void:
	change_scene_to_file("res://siltroad/World.tscn")
	await process_frame
	await process_frame
	var game := current_scene
	var layer := game.get_node("SiltRoad")
	var evidence = layer.get_child(-1)
	_check(layer.emitted > 60,"missing scenery")
	game.screen("")
	game.story.combat_near = false
	var snapshot: Dictionary = game.state.duplicate(true)
	for id in [2,0,1]:
		game.you.body.position = evidence.SITES[id]+Vector3(.7,0,.4)
		evidence._process(0)
		_check(evidence.card.visible,"clue out of reach")
		var previous: int = evidence.seen
		if game.mobile:
			_press(evidence,true,true)
			_check(evidence.seen==previous,"canceled touch read clue")
		_press(evidence,game.mobile)
		_check(evidence.reading and evidence.flags[id].visible,"missing inspection")
		_press(evidence,game.mobile)
		_check(not evidence.reading,"reread failed")
		game.screen("Trial")
		evidence._process(0)
		_check(not evidence.card.visible,"overlaps dialogue")
		game.screen("")
	_check(evidence.seen==7,"incomplete trail")
	for flag in evidence.flags:
		_check(flag.material_override.albedo_texture==evidence.SUN,"missing sun")
	_check(game.state==snapshot,"campaign changed")
	game.story.combat_near = true
	evidence._process(0)
	_check(not evidence.card.visible,"combat prompt")
	print("Silk trail ", "touch" if game.mobile else "keyboard", " FAIL" if failed else " PASS")
	quit(int(failed))
