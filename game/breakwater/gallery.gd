extends Node3D

const VIEWS = [
	["lighter",Vector3(10.9,2.05,-8.8),Vector3(0,2.94,0)],
	["boarding",Vector3(6.45,1.73,-1.07),Vector3(.17,1.86,.24)],
	["foredeck",Vector3(.78,2.91,.79),Vector3(-.47,1.72,-4.11)],
	["husk",Vector3(-4.58,1.71,4.92),Vector3(-10,1.13,.23)],
	["shore",Vector3(23.3,1.71,2.5),Vector3(13.7,1.83,8.9)],
	["tide",Vector3(4.12,1.61,5.84),Vector3(-1.91,-.1,9.22)],
	["heath",Vector3(7.72,1.31,1.98),Vector3(9.34,.54,4.42)],
	["distance",Vector3(29,7,-26),Vector3(-2,2,.6)]
]
var camera = Camera3D.new()
var index = 0
var walker = CharacterBody3D.new()
var walking = false

func place(id,x,y,z,yaw=0.0,size=1.0):
	var path = id + ".tscn" if id in ["lighter","husk"] else "modules/"+id+".scn"
	var ob = load("res://breakwater/"+path).instantiate()
	add_child(ob)
	ob.position = Vector3(x,y,z)
	ob.rotation.y = yaw
	ob.scale = Vector3.ONE*size

func _ready():
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky = ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("365673")
	sky.sky_horizon_color = Color("efdec6")
	sky.sky_curve = .14
	sky.ground_horizon_color = sky.sky_horizon_color
	sky.ground_bottom_color = Color("a18674")
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("adbfdc")
	env.ambient_light_energy = .48
	env.fog_enabled = true
	env.fog_light_color = Color("bcd0d7")
	env.fog_density = .007
	env.fog_sky_affect = .12
	camera.environment = env
	camera.fov = 55
	add_child(camera)
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-34,127,0)
	sun.light_color = Color("ffdfbb")
	sun.light_energy = .79
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45
	var floor_mesh = MeshInstance3D.new()
	floor_mesh.mesh = PlaneMesh.new()
	floor_mesh.mesh.size = Vector2(144,72)
	var sand = load("res://breakwater/slate.tres").duplicate()
	sand.uv1_scale = Vector3(24,12,1)
	sand.albedo_color = Color("b9a78f")
	floor_mesh.material_override = sand
	floor_mesh.position = Vector3(0,-.015,-30)
	add_child(floor_mesh)
	var water = MeshInstance3D.new()
	water.mesh = PlaneMesh.new()
	water.mesh.size = Vector2(230,172)
	water.mesh.subdivide_width = 52
	water.mesh.subdivide_depth = 70
	water.material_override = ShaderMaterial.new()
	water.material_override.shader = preload("res://breakwater/swash.gdshader")
	water.position = Vector3(0,-.31,86)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	place("lighter",0,0,0)
	place("husk",-10,0,0,.18)
	for i in range(-9,10):
		place("strand",i*6,0,6)
	for i in range(8):
		place("sea_stack",-18,0,6*i-22,i*.93,1.14+.39*cos(i*4.3))
		place("sea_stack",16+i*3,-.63,7+i*3,i*.85,.97+.51*sin(i*1.9))
	for i in range(5):
		place("sea_stack",-23+i*12,-2.51,54+i*4,i,1.1+.85*sin(i*4))
	var rng = RandomNumberGenerator.new()
	rng.seed = 441
	for p in [Vector2(2.07,-4.76),Vector2(3.16,4.18),Vector2(-6.69,-3.28),Vector2(-12.6,4.38),Vector2(9.48,4.23),Vector2(12.4,4.77),Vector2(-2.81,1.13),Vector2(6.21,-5.76)]:
		place("reef",p.x,-.21,p.y,p.x,rng.randf_range(.42,.86))
		for j in 7:
			var a = j*2.4
			place(["marram","saltbush","thrift","marram","thrift"][j%5],p.x+1.06*cos(a),-.025,p.y+.92*sin(a),a,rng.randf_range(.66,1.27))
	for i in 15:
		place("reef",rng.randf_range(-13,17),-.69,rng.randf_range(9,18),i,rng.randf_range(.59,1.69))
	var ground = StaticBody3D.new()
	add_child(ground)
	var slab = CollisionShape3D.new()
	ground.add_child(slab)
	slab.shape = BoxShape3D.new()
	slab.shape.size = Vector3(144,1,72)
	slab.position = Vector3(0,-.515,-30)
	add_child(walker)
	var hit = CollisionShape3D.new()
	walker.add_child(hit)
	hit.shape = CapsuleShape3D.new()
	hit.shape.radius = .32
	hit.shape.height = 1.77
	hit.position.y = .9
	view(0)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			await capture(arg.trim_prefix("--capture="))
			get_tree().quit()

func view(i:int):
	walking = false
	walker.position = Vector3(6.4,.04,0)
	walker.velocity = Vector3.ZERO
	index = wrapi(i,0,VIEWS.size())
	camera.position = VIEWS[index][1]
	camera.look_at(VIEWS[index][2])

func _unhandled_key_input(event):
	if event.pressed and not event.echo:
		match event.keycode:
			KEY_TAB:
				if walking:
					view(index)
				else:
					walking = true
					camera.rotation = Vector3(0,PI*.5,0)
			KEY_RIGHT: view(index+1)
			KEY_LEFT: view(index-1)
			KEY_ESCAPE: get_tree().quit()

func capture(folder:String):
	for i in VIEWS.size():
		view(i)
		for frame in 3:
			await RenderingServer.frame_post_draw
		var img = get_viewport().get_texture().get_image()
		var err = img.save_png(folder.path_join(VIEWS[i][0]+".png"))
		print(VIEWS[i][0]," save=",err," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func _input(event):
	if walking and event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera.rotation.y -= event.relative.x*.004
		camera.rotation.x = clampf(camera.rotation.x-event.relative.y*.004,-1.35,1.35)

func _physics_process(dt):
	if not walking:
		return
	camera.rotation.y += (float(Input.is_key_pressed(KEY_Q))-float(Input.is_key_pressed(KEY_E)))*dt*1.9
	var lateral = float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A))
	var axis = float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))
	var move = Vector3(lateral,0,axis).normalized().rotated(Vector3.UP,camera.rotation.y)*3
	walker.velocity.x = move_toward(walker.velocity.x,move.x,38*dt)
	walker.velocity.z = move_toward(walker.velocity.z,move.z,38*dt)
	walker.velocity.y = maxf(walker.velocity.y-15*dt,-19)
	walker.move_and_slide()
	camera.position = walker.position+Vector3.UP*1.61
	if walker.position.y < -3:
		view(index)
