extends SceneTree
## Sample the actual imported animation tracks without a renderer.

func _initialize() -> void:
	call_deferred("_check")


func _check() -> void:
	var failed := false
	for scene in [preload("Crimson.glb"), preload("Warden.glb")]:
		var actor: Node3D = scene.instantiate()
		root.add_child(actor)
		var player := actor.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var rig := actor.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for clip in ["Idle","Walk","Run","Guard","Attack","Hit","Dodge","Death"]:
			player.play(clip)
			player.advance(0)
			var error := 0.0
			var slide := 0.0
			var motion := 0.0
			var start := rig.get_bone_global_pose(0)
			for i in 101:
				var phase := i / 100.0
				player.seek(phase * player.current_animation_length, true)
				var hips := rig.get_bone_global_pose(0)
				motion = maxf(motion, hips.origin.distance_to(start.origin))
				if clip in ["Walk","Run"]:
					for foot in ["FootL","FootR"]:
						var fraction := fposmod(phase + (0.5 if foot == "FootR" else 0.0), 1.0)
						var contact := .36 if clip == "Run" else .53
						if fraction < contact:
							var ankle := rig.get_bone_global_pose(rig.find_bone(foot)).origin
							error = maxf(error, absf(ankle.y-.08))
							var travel := .346 if clip == "Run" else .247
							var target := travel * (1.0 - 2.0 * fraction / contact)
							slide = maxf(slide, absf(ankle.z - target))
			print(actor.name, " ", clip, " hip excursion ", motion, " stance error ", error, " slide ", slide)
			failed = failed or motion < .001 or error > .01 or slide > .03
		actor.free()
	quit(1 if failed or not _check_blend() else 0)


func _check_blend() -> bool:
	var gallery = load("res://ashcourt/Court.tscn").instantiate()
	root.add_child(gallery)
	gallery.autoplay = false
	gallery._select(1)
	for player in gallery.players:
		player.advance(.31)
	gallery._select(2)
	var ok := true
	for player in gallery.players:
		var phase: float = player.current_animation_position / player.current_animation_length
		ok = ok and player.current_animation == "Run" and absf(phase-.31) < .001
		print("Walk to Run phase ", phase)
		player.advance(.16)
	gallery._select(4)
	for player in gallery.players:
		player.advance(.06)
		ok = ok and player.current_animation == "Attack" and player.is_playing()
	gallery.free()
	return ok
