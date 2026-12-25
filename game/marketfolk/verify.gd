extends SceneTree

const Citizen = preload("citizen.gd")
var failed := false


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func _run() -> void:
	for role in Citizen.ROLES:
		var actor := Citizen.new()
		root.add_child(actor)
		actor.setup(role)
		var rig := actor.rig
		var player := actor.player
		check(rig.get_bone_count()==22 and rig.get_child_count()==4,role+" rig")
		check(player.get_animation_list().size()==25,role+" library")
		for module in rig.get_children():
			check(module.skin != null and module.mesh.get_surface_count()==1,module.name)
		var hand := actor.socket("GripL")
		check(hand.bone_idx == rig.find_bone("GripL"),role+" socket")
		for clip in player.get_animation_list():
			player.stop()
			player.play(clip,0)
			player.advance(0)
			var initial := rig.get_bone_global_pose(rig.find_bone("Body"))
			var change := 0.0
			for f in range(1,21):
				player.seek(player.current_animation_length*f/21.0,true)
				var pose := rig.get_bone_global_pose(rig.find_bone("Body"))
				change = maxf(change, initial.origin.distance_to(pose.origin)+initial.basis.x.distance_to(pose.basis.x))
			check(change > .001,role+" static "+clip)
		if role == "Merchant":
			for clip in ["Walk","WalkLeft","WalkRight","WalkBack","Run","RunLeft","RunRight","RunBack","Flee"]:
				_contacts(actor,clip)
			actor.setup("Merchant","Traveler","None")
			check(actor.rig.has_node("FaceTraveler") and actor.rig.get_child_count()==3,"custom loadout")
		actor.steer_walk(Vector2(.5,.5))
		var tree := actor.visual.get_node("Steering") as AnimationTree
		tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		tree.advance(.01)
		var foot := actor.rig.get_bone_global_pose(actor.rig.find_bone("FootL")).origin
		check(foot.x>.14 and foot.z>.055,role+" diagonal step "+str(foot))
		actor.play_clip("WalkLeft")
		actor.player.advance(.31)
		actor.play_clip("RunLeft")
		var phase := actor.player.current_animation_position / actor.player.current_animation_length
		check(absf(phase-.31)<.001,role+" lost phase")
		actor.player.advance(.18)
		actor.play_clip("Flinch")
		actor.player.advance(.09)
		check(actor.player.current_animation=="Flinch",role+" reaction")
		actor.play_clip("TurnLeft")
		actor.player.advance(.9)
		actor._process(0)
		check(absf(actor.visual.rotation.y-PI/2)<.001,role+" turn")
		actor.free()
	print("8 roles x 25 clips, gait transitions, sockets and turn ", "FAIL" if failed else "PASS")
	quit(int(failed))


func _contacts(actor,clip: String) -> void:
	var player: AnimationPlayer = actor.player
	var rig: Skeleton3D = actor.rig
	player.play(clip,0)
	player.advance(0)
	var vertical := 0.0
	var slide := 0.0
	var run := not clip.begins_with("Walk")
	var stance := (1.0/3 if clip=="Flee" else .35) if run else .53
	var direction := Vector3.BACK
	if clip.ends_with("Back"):
		direction = Vector3.FORWARD
	if clip.ends_with("Left"):
		direction = Vector3.RIGHT*.56
	if clip.ends_with("Right"):
		direction = Vector3.LEFT*.56
	for i in 101:
		var phase := i*.01
		player.seek(phase*player.current_animation_length,true)
		for side in ["L","R"]:
			var u := fposmod(phase+(.5 if side=="R" else 0.0),1)
			if u >= stance:
				continue
			var foot := rig.get_bone_global_pose(rig.find_bone("Foot"+side)).origin
			var target := Vector3(.11 if side=="L" else -.11,.08,0)+direction*(.346 if run else .247)*(1-2*u/stance)
			vertical = maxf(vertical,absf(foot.y-target.y))
			slide = maxf(slide,Vector2(foot.x-target.x,foot.z-target.z).length())
	print(clip," stance (m) ",vertical," drift (m) ",slide)
	check(vertical < .008 and slide < .008,clip+" contacts")
