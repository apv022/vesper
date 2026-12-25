extends Node3D
## Visual component. Collision, AI, damage and world travel belong to the host.
const KIT := preload("Breakwater.glb")
const WEAPONS := ["TideHook","BeaconSpear"]
const HELMS := ["TideHelm","BeaconHelm"]
const CYCLES := ["Idle","Walk","WalkLeft","WalkRight","WalkBack","Run","RunLeft","RunRight","RunBack","Guard"]

var visual: Node3D
var rig: Skeleton3D
var player: AnimationPlayer
var signature: String


func setup(role: String, helmet := "", weapon := "") -> void:
	assert(role in ["Tide","Beacon"])
	if visual:
		visual.free()
	visual = KIT.instantiate()
	rig = visual.get_node("Skeleton3D")
	player = visual.get_node("AnimationPlayer")
	signature = "HookSweep" if role == "Tide" else "BeaconThrust"
	var keep := [role+"Weave",role+"Plate",helmet if helmet else role+"Helm",
		weapon if weapon else WEAPONS[int(role=="Beacon")]]
	assert(keep[2] in HELMS or keep[2]=="None")
	assert(keep[3] in WEAPONS or keep[3]=="None")
	for child in rig.get_children():
		if String(child.name) not in keep:
			child.free()
	visual.scale = Vector3.ONE * (1.19 if role == "Tide" else 1.23)
	add_child(visual)
	for clip in CYCLES:
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	perform("Idle")


func socket(bone: StringName) -> BoneAttachment3D:
	assert(rig.find_bone(bone)>=0)
	var anchor := BoneAttachment3D.new()
	rig.add_child(anchor)
	anchor.bone_name = bone
	return anchor


func perform(clip: String, speed := 1.0) -> void:
	assert(player.has_animation(clip))
	var gait := player.current_animation.begins_with("Walk") or player.current_animation.begins_with("Run")
	gait = gait and (clip.begins_with("Walk") or clip.begins_with("Run"))
	var phase := player.current_animation_position / player.current_animation_length if gait else 0.0
	var blend := .15
	if clip in ["Attack","Follow","Recovery"]:
		blend = 0
	elif clip in ["Stagger","GuardBreak","Death"]:
		blend = .055
	if player.current_animation == clip:
		player.stop()
	player.play(clip,blend,speed)
	if gait:
		player.seek(phase*player.current_animation_length,true)
