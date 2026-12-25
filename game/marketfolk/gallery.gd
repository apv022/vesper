extends Node3D

const Citizen = preload("citizen.gd")
const PROGRAM := [
	["The market",3.5,"Talk","Look","Work","Rest","Point","Guard","Idle","Look"],
	["Conversation",2.3,"Point","Talk","Rest","Look","Talk","Idle","Rest","Point"],
	["At work",2.5,"Carry","Talk","Work","Idle","Look","Rest","Carry","Look"],
	["Footwork",2.0,"Walk","WalkBack","WalkLeft","WalkRight"],
	["Steering",2.0,"Walk"],
	["Flight",1.8,"Run","RunBack","RunLeft","RunRight","Flee","Run","Flee","RunBack"],
	["Quarter turn",1.1,"TurnLeft","TurnRight"],
	["Return",1.1,"TurnRight","TurnLeft"],
	["Threat",1.1,"Guard","Dodge","Punch","Flinch","Flinch","Attack","Guard","Attack"],
	["Aftermath",2.6,"Flee","Flinch","Knockdown","Flee","Guard","Death","Flee","Knockdown"]
]
var actors := []
var camera := Camera3D.new()
var label := Label.new()
var index := 0
var elapsed := 0.0
var auto := true
var focus := -1
var test := OS.get_cmdline_user_args().has("--market-test")
var shot := false


func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("151923")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d2d8ed")
	env.ambient_light_energy = .75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	camera.environment = env
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(camera)
	for i in 2:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = Vector3(-34,32 if i==0 else -138,0)
		lamp.light_color = Color("ffd8b5") if i==0 else Color("a3ceff")
		lamp.light_energy = 1.73 if i==0 else 2.23
		lamp.shadow_enabled = i==0
		lamp.directional_shadow_max_distance = 12
		add_child(lamp)
	for i in 8:
		var citizen := Citizen.new()
		add_child(citizen)
		citizen.setup(Citizen.ROLES[i])
		citizen.position = Vector3((i%4-1.5)*1.92,2.43 if i<4 else 0,0)
		citizen.rotation.y = .29 if i%2==0 else -.28
		actors.append(citizen)
		var platform := MeshInstance3D.new()
		var disk := CylinderMesh.new()
		disk.height = .068
		disk.top_radius = .75
		disk.bottom_radius = .78
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("393543")
		mat.metallic_specular = .13
		mat.roughness = .89
		disk.material = mat
		platform.mesh = disk
		platform.position = citizen.position - Vector3.UP*.034
		add_child(platform)
		var nameplate := Label3D.new()
		nameplate.text = citizen.role.to_upper()
		nameplate.font = preload("res://Book.ttf")
		nameplate.font_size = 34
		nameplate.pixel_size = .0041
		nameplate.modulate = Color("e9c28c")
		nameplate.position = citizen.position + Vector3(0,-.158,.77)
		add_child(nameplate)
	add_child(label)
	label.position = Vector2(17,9)
	label.add_theme_font_override("font",preload("res://Book.ttf"))
	label.add_theme_font_size_override("font_size",25)
	label.modulate = Color("f4dbb4")
	_view(-1)
	_play(0)


func _view(which: int) -> void:
	focus = which
	var target := Vector3(0,2.22,0)
	if focus >= 0:
		target = actors[focus].position + Vector3.UP*1.04
	camera.size = 5.4 if focus < 0 else 2.83
	camera.position = target+Vector3(0,.73,8)
	camera.look_at(target)


func _play(which: int) -> void:
	index = wrapi(which,0,PROGRAM.size())
	elapsed = 0
	shot = false
	var row: Array = PROGRAM[index]
	label.text = "MARKETFOLK    /    %s      ·      1–8 portrait     0 all     ← → scene     Space auto %s" % [row[0],"on" if auto else "off"]
	for i in actors.size():
		var actor = actors[i]
		actor.visual.rotation.y = 0
		actor.turn_angle = 0
		if row[0]=="Return":
			actor.turn_angle = PI*.5*(1 if i%2==0 else -1)
			actor.visual.rotation.y = actor.turn_angle
		actor.play_clip(row[2+i%(row.size()-2)])


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		if event.keycode >= KEY_0 and event.keycode <= KEY_8:
			_view(event.keycode-KEY_1)
		elif event.keycode == KEY_SPACE:
			auto = not auto
			_play(index)
		elif event.keycode in [KEY_LEFT,KEY_RIGHT]:
			auto = false
			_play(index+(1 if event.keycode==KEY_RIGHT else -1))


func _process(delta: float) -> void:
	elapsed += delta
	if PROGRAM[index][0] == "Steering":
		for i in actors.size():
			actors[i].steer_walk(Vector2.from_angle(PI*.5+sin(elapsed*PI)*(1 if i%2==0 else -1)))
	if test and not shot and elapsed >= .44:
		shot = true
		await RenderingServer.frame_post_draw
		var path := "user://Market%d.png" % index
		var result := get_viewport().get_texture().get_image().save_png(path)
		print(path," result ",result," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			" primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	if auto and elapsed >= PROGRAM[index][1]:
		if test and index == PROGRAM.size()-1:
			get_tree().quit()
		else:
			_play(index+1)
