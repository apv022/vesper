extends Node3D

const Champion := preload("champion.gd")
const SHOW := [
	["Breakwater",2.0,"Idle","Idle"],
	["Approach",1.9,"WalkLeft","WalkRight"],
	["Rush",1.32,"Run","RunBack"],
	["Brace",1.3,"Guard","Guard"],
	["Tide Jack",2.12,"HookSweep","Idle"],
	["Beacon Sentinel",1.97,"Idle","BeaconThrust"],
	["Guard break",.81,"GuardBreak","GuardBreak"],
	["Stagger",1.02,"Stagger","Stagger"],
	["Windup",.60,"Windup","Windup"],
	["Attack",.40,"Attack","Attack"],
	["Follow-through",.40,"Follow","Follow"],
	["Recovery",.40,"Recovery","Recovery"],
	["Last stand",2.6,"Death","Death"]
]
var pair := []
var camera := Camera3D.new()
var caption := Label.new()
var hero := preload("res://ashcourt/Warden.glb").instantiate()
var test := OS.get_cmdline_user_args().has("--breakwater-test")
var index := 0
var time := 0.0
var shot := false
var auto := true


func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("203543")
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b3d6e2")
	env.ambient_light_energy = .65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = false
	env.fog_density = .017
	env.fog_light_color = Color("80a9b7")
	camera.environment = env
	add_child(camera)
	for i in 2:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-31,30 if i==0 else -146,0)
		sun.light_energy = 2.15 if i==0 else 3.15
		sun.light_color = Color("ffd3a9") if i==0 else Color("83dcff")
		sun.shadow_enabled = i==0
		sun.directional_shadow_max_distance = 14
		add_child(sun)
		var actor := Champion.new()
		add_child(actor)
		actor.setup("Tide" if i==0 else "Beacon")
		pair.append(actor)
	add_child(hero)
	hero.rotation.y = PI
	hero.get_node("AnimationPlayer").play("Guard")
	_floor(5,.13,0,Color("192132"))
	_floor(5.04,.07,-.13,Color("c88f58"))
	_floor(50,.2,-.37,Color("0c212a"))
	add_child(caption)
	caption.add_theme_font_override("font",preload("res://Book.ttf"))
	caption.add_theme_font_size_override("font_size",27)
	caption.position = Vector2(28,18)
	caption.add_theme_color_override("font_outline_color",Color("15212a"))
	caption.add_theme_constant_override("outline_size",4)
	caption.modulate = Color("f8daac")
	_play(0)


func _floor(radius: float, height: float, y: float, color: Color) -> void:
	var model := MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = radius
	disk.bottom_radius = radius
	disk.height = height
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = .83
	mat.metallic_specular = .12
	disk.material = mat
	model.mesh = disk
	model.position.y = y-height*.5
	add_child(model)


func _play(next: int) -> void:
	index = wrapi(next,0,SHOW.size())
	var row: Array = SHOW[index]
	time = 0
	shot = false
	var duel := index in [4,5]
	hero.visible = duel
	caption.text = "BREAKWATER    /    %s      ·      ← →   clip     Space   cycle" % row[0]
	for i in 2:
		var actor = pair[i]
		actor.visible = not duel or index-4==i
		actor.position.x = .41 if duel else (i-.5)*2.87
		actor.rotation.y = -.37 if duel else (-.19 if i==0 else .18)
		actor.perform(row[i+2])
	camera.fov = 51 if duel else 35
	camera.position = Vector3(0,1.82,4.02) if duel else Vector3(0,1.81,6.1)
	camera.look_at(Vector3(0,1.39 if duel else 1.21,0))
	if duel:
		hero.position = Vector3(-.83,0,2.48)
		hero.get_node("AnimationPlayer").play("Guard")


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		if event.keycode == KEY_SPACE:
			auto = not auto
			_play(index)
		elif event.keycode in [KEY_LEFT,KEY_RIGHT]:
			auto = false
			_play(index+(1 if event.keycode==KEY_RIGHT else -1))


func _process(delta: float) -> void:
	time += delta
	if test and not shot and time >= (.54 if index in [4,5] else minf(.45,SHOW[index][1]*.5)):
		shot = true
		await RenderingServer.frame_post_draw
		var path := "user://Trial%d.png" % index
		var result := get_viewport().get_texture().get_image().save_png(path)
		print(path," result ",result," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			" primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	if auto and time >= SHOW[index][1]-.00001:
		if test and index==SHOW.size()-1:
			get_tree().quit()
		else:
			_play(index+1)
