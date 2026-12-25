class_name MarketCitizen
extends Node3D
## Visual component only. The controller owns translation and collision.

const KIT = preload("Wardrobe.glb")
const ROLES := ["Merchant","Noble","Mason","Scholar","Priest","Guard","Traveler","Bandit"]
const SCALE := [.963,1.013,1.043,.935,.99,1.067,.917,.975]
const CYCLES := ["Idle","Look","Rest","Talk","Carry","Work","Guard","Walk","WalkBack",
	"WalkLeft","WalkRight","Run","RunBack","RunLeft","RunRight","Flee"]
var rig: Skeleton3D
var player: AnimationPlayer
var role: String
var visual: Node3D
var turn_sign := 0
var turn_base := 0.0
var turn_angle := 0.0


func setup(job: String, face := "", gear := "", height_scale := 0.0) -> void:
	assert(job in ROLES and (face.is_empty() or face in ROLES))
	assert(gear.is_empty() or gear == "None" or gear in ROLES)
	if visual:
		visual.free()
	turn_sign = 0
	turn_angle = 0
	role = job
	visual = KIT.instantiate()
	rig = visual.get_node("Skeleton3D")
	player = visual.get_node("AnimationPlayer")
	var selected := ["Face"+(job if face.is_empty() else face), "Suit"+job,
		"Gear"+(job if gear.is_empty() else gear),"Crate"]
	for part in rig.get_children():
		if String(part.name) not in selected:
			part.free()
	rig.get_node("Crate").visible = false
	visual.scale = Vector3.ONE * (SCALE[ROLES.find(job)] if height_scale <= 0 else height_scale)
	add_child(visual)
	for clip in CYCLES:
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	play_clip("Idle")


func socket(bone: StringName) -> BoneAttachment3D:
	assert(rig.find_bone(bone) >= 0)
	var attachment := BoneAttachment3D.new()
	rig.add_child(attachment)
	attachment.bone_name = bone
	return attachment


func play_clip(clip: String, rate := 1.0) -> void:
	assert(player.has_animation(clip))
	var tree := visual.get_node_or_null("Steering") as AnimationTree
	if tree:
		tree.active = false
	var match_phase := _gait(player.current_animation) and _gait(clip)
	var phase := player.current_animation_position/player.current_animation_length if match_phase else 0.0
	turn_sign = 1 if clip == "TurnLeft" else (-1 if clip == "TurnRight" else 0)
	turn_base = turn_angle
	rig.get_node("Crate").visible = clip == "Carry"
	var blend := .065 if clip in ["Attack","Punch","Flinch","Dodge","Knockdown"] else .16
	if player.current_animation == clip:
		player.stop()
	player.play(clip,blend,rate)
	if match_phase:
		player.seek(phase*player.current_animation_length,true)


func _gait(clip: String) -> bool:
	return clip.begins_with("Walk") or clip.begins_with("Run") or clip == "Flee"


func _process(_delta: float) -> void:
	if turn_sign:
		var phase := 1.0
		if player.is_playing():
			phase = player.current_animation_position/player.current_animation_length
		turn_angle = turn_base + turn_sign * PI * .5 * smoothstep(0,1,phase)
		visual.rotation.y = turn_angle
		if phase >= 1.0:
			turn_sign = 0


## Positive X is anatomical left. Positive Y is forward.
## Values on the unit diamond blend adjacent clips without reducing stride.
func steer_walk(direction: Vector2) -> void:
	var tree := visual.get_node_or_null("Steering") as AnimationTree
	if not tree:
		tree = AnimationTree.new()
		tree.name = "Steering"
		var space := AnimationNodeBlendSpace2D.new()
		space.sync = true
		var compass := {"Walk":Vector2.DOWN,"WalkLeft":Vector2.RIGHT,
			"WalkBack":Vector2.UP,"WalkRight":Vector2.LEFT}
		for clip in compass:
			var node := AnimationNodeAnimation.new()
			node.animation = clip
			space.add_blend_point(node,compass[clip],-1,clip)
		tree.tree_root = space
		visual.add_child(tree)
		tree.anim_player = NodePath("../AnimationPlayer")
	if not tree.active:
		player.stop()
		turn_sign = 0
		rig.get_node("Crate").visible = false
		tree.active = true
	var length1 := absf(direction.x)+absf(direction.y)
	tree.set("parameters/blend_position",direction/length1 if length1>.001 else Vector2.DOWN)
