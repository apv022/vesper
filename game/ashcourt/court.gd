extends Node3D

const CLIPS := ["Idle", "Walk", "Run", "Guard", "Attack", "Hit", "Dodge", "Death"]
const HOLDS := [3.0, 3.0, 2.64, 2.0, 1.35, 0.8, 1.1, 2.0]
const ACTORS := [preload("Crimson.glb"), preload("Warden.glb")]

var players: Array[AnimationPlayer] = []
var models: Array[Node3D] = []
var caption := Label.new()
var camera := Camera3D.new()
var index := 0
var elapsed := 0.0
var autoplay := true
var capture := OS.get_cmdline_user_args().has("--court-test")
var captured := false
var turn := 0.0


func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("191c25")
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c7d5ec")
	env.ambient_light_energy = 0.58
	camera.environment = env
	add_child(camera)
	camera.position = Vector3(0, 1.29, 4.65)
	camera.look_at(Vector3(0, 0.97, 0))
	camera.fov = 32
	_light(Vector3(-42, 32, 0), Color("ffe1bf"), 2.4, true)
	_light(Vector3(-28, -132, 0), Color("a6d5ff"), 3.2, false)
	_disc(25, -0.065, 0.06, Color("090912"))
	for i in 2:
		var x := (i - .5) * 1.88
		_disc(.76, -.03, .056, Color("907455"), x)
		_disc(.75, -.018, .036, Color("272737"), x)
		var actor: Node3D = ACTORS[i].instantiate()
		add_child(actor)
		actor.position.x = x
		actor.rotation.y = .35 if i == 0 else -.39
		models.append(actor)
		var player := actor.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		players.append(player)
		for clip in CLIPS:
			assert(player.has_animation(clip))
			if clip in ["Idle","Run","Walk","Guard"]:
				player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		var skeleton := actor.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
		assert(skeleton.get_bone_count() == 18)
		print(actor.name, " bones ", skeleton.get_bone_count(), " ", player.get_animation_list())
	add_child(caption)
	caption.position = Vector2(32, 24)
	caption.add_theme_font_override("font", preload("res://Book.ttf"))
	caption.add_theme_font_size_override("font_size", 26)
	caption.modulate = Color("f8e2bc")
	_select(0)


func _light(angles: Vector3, color: Color, energy: float, shadows: bool) -> void:
	var lamp := DirectionalLight3D.new()
	lamp.rotation_degrees = angles
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.shadow_enabled = shadows
	lamp.directional_shadow_max_distance = 8
	add_child(lamp)


func _disc(radius: float, y: float, height: float, color: Color, x := 0.0) -> void:
	var stand := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var surface := StandardMaterial3D.new()
	surface.albedo_color = color
	surface.roughness = .89
	surface.metallic_specular = .14 if radius > 1 else .36
	surface.metallic = .8 if height == .056 else .0
	mesh.material = surface
	stand.mesh = mesh
	stand.position = Vector3(x, y-height*.5, 0) if radius > 1 else Vector3(x,y,0)
	add_child(stand)


func _select(next: int) -> void:
	index = wrapi(next, 0, CLIPS.size())
	elapsed = 0
	captured = false
	var clip: String = CLIPS[index]
	caption.text = "ASH COURT   /   %s\n← →   clip     A D   turn     Space   auto %s" % [clip, "on" if autoplay else "off"]
	for player in players:
		var phase := 0.0
		var gait := player.current_animation in ["Walk","Run"] and clip in ["Walk","Run"]
		if gait:
			phase = player.current_animation_position / player.current_animation_length
		if player.current_animation == clip:
			player.stop()
		player.play(clip, .055 if clip in ["Hit","Dodge","Attack"] else .14)
		if gait:
			player.seek(phase * player.current_animation_length, true)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		match event.keycode:
			KEY_SPACE:
				autoplay = not autoplay
				_select(index)
			KEY_LEFT, KEY_RIGHT:
				autoplay = false
				_select(index + (1 if event.keycode == KEY_RIGHT else -1))


func _process(delta: float) -> void:
	elapsed += delta
	turn += (int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))) * delta * 1.6
	for i in models.size():
		var front := .35 if i == 0 else -.39
		var side := 1.23 if i == 0 else -1.36
		var target := side if CLIPS[index] in ["Hit", "Dodge"] else front
		models[i].rotation.y = lerp_angle(models[i].rotation.y, turn + target, 1.0-exp(-6.0*delta))
	if capture and not captured and elapsed >= [1,.35,.33,.7,.43,.16,.31,1.25][index]:
		captured = true
		await RenderingServer.frame_post_draw
		var path := "user://%s.png" % CLIPS[index]
		var result := get_viewport().get_texture().get_image().save_png(path)
		print(ProjectSettings.globalize_path(path), " result ", result, " draw calls ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " fps ", Engine.get_frames_per_second())
	if autoplay and elapsed >= HOLDS[index]:
		if capture and index == CLIPS.size()-1:
			get_tree().quit()
		else:
			_select(index + 1)
