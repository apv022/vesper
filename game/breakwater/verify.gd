extends SceneTree

const Champion := preload("champion.gd")
var failed := false


func _initialize() -> void:
	call_deferred("_run")


func check(valid: bool, message: String) -> void:
	if not valid:
		push_error(message)
		failed = true


func _pose(actor, clip: String, phase: float) -> Array:
	var player: AnimationPlayer = actor.player
	if player.current_animation != clip:
		player.play(clip,0)
	player.seek(phase*player.current_animation_length,true)
	var transforms := []
	for i in actor.rig.get_bone_count():
		transforms.append(actor.rig.get_bone_global_pose(i))
	return transforms


func _run() -> void:
	var source := preload("res://marketfolk/Wardrobe.glb").instantiate()
	var template := source.get_node("Skeleton3D") as Skeleton3D
	for role in ["Tide","Beacon"]:
		var actor := Champion.new()
		root.add_child(actor)
		actor.setup(role)
		var rig := actor.rig
		check(rig.get_bone_count()==22 and rig.get_child_count()==4,role+" skeleton")
		for i in 22:
			check(rig.get_bone_name(i)==template.get_bone_name(i) and
				rig.get_bone_parent(i)==template.get_bone_parent(i) and
				rig.get_bone_rest(i).is_equal_approx(template.get_bone_rest(i)),role+" bind "+str(i))
		for part in rig.get_children():
			check(part.skin != null and part.mesh.get_surface_count()==1,part.name)
		for key in ["Head","Sword","GripL"]:
			check(actor.socket(key).bone_idx==rig.find_bone(key),key)
		var player := actor.player
		var blade := rig.find_bone("Sword")
		var tip := Vector3(0,0,.933 if role=="Tide" else 1.365)
		check(player.get_animation_list().size()==19,"library")
		for clip in player.get_animation_list():
			var start: Vector3 = _pose(actor,clip,0)[blade]*tip
			var delta := 0.0
			var reach := 0.0
			var peak := 0.0
			var lane := 0.0
			for i in range(1,101):
				var p: Vector3 = _pose(actor,clip,i*.01)[blade]*tip
				delta = maxf(delta,p.distance_to(start))
				if p.z > reach:
					reach = p.z
					peak = i*.01
				if i>=40 and i<=65:
					lane = maxf(lane,absf(p.x))
			check(delta>.002,role+" static "+clip)
			if clip==actor.signature:
				print(role," local tip extension ",reach," phase ",peak," lateral excursion ",lane)
				check(reach>1.65 and peak>.46 and peak<.69,role+" strike")
				if role=="Beacon":
					check(lane<.1,"thrust alignment")
		var stages := ["Windup","Attack","Follow","Recovery"]
		var seam := 0.0
		for i in 3:
			var a := _pose(actor,stages[i],1)
			var b := _pose(actor,stages[i+1],0)
			for j in 22:
				seam = maxf(seam,a[j].origin.distance_to(b[j].origin))
				check(a[j].basis.get_rotation_quaternion().angle_to(b[j].basis.get_rotation_quaternion())<.003,"split rotation")
		print(role," largest split joint offset ",seam)
		check(seam<.001,"split position")
		actor.perform("WalkLeft")
		player.advance(.31)
		actor.perform("RunRight")
		check(absf(player.current_animation_position/player.current_animation_length-.31)<.001,"phase")
		actor.perform("GuardBreak")
		player.advance(.1)
		check(player.is_playing(),"guard interrupt")
		actor.setup(role,"BeaconHelm","None")
		check(actor.rig.get_child_count()==3 and actor.rig.has_node("BeaconHelm"),"helmet swap")
		actor.free()
	source.free()
	print("Breakwater 2 x 19 ", "FAIL" if failed else "PASS")
	quit(int(failed))
