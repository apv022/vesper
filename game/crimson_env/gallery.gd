extends Node3D

const VIEWS = [
	[Vector3(3.5,2.1,10.1),Vector3(0,2.62,0)],
	[Vector3(-4.47,1.67,7.4),Vector3(-6.7,1.58,3)],
	[Vector3(.45,1.6,5),Vector3(2.06,1.85,.8)],
	[Vector3(12,6,31),Vector3(0,2,0)]
]
var camera = Camera3D.new()
var legacy: Node3D
var gate: Node3D
var index = 0

func place(id:String,x:float,y:float,z:float,yaw:=0.0) -> Node3D:
	var node = load("res://crimson_env/modules/"+id+".scn").instantiate()
	add_child(node)
	node.position = Vector3(x,y,z)
	node.rotation.y = yaw
	return node

func _ready():
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky = ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("254c80")
	sky.sky_curve = .11
	sky.sky_energy_multiplier = .83
	sky.sky_horizon_color = Color("c1c9d0")
	sky.ground_horizon_color = sky.sky_horizon_color
	sky.ground_bottom_color = Color("b08a74")
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9cadd5")
	env.ambient_light_energy = .34
	env.fog_enabled = true
	env.fog_sky_affect = .085
	env.fog_light_color = Color("e8c59e")
	env.fog_density = .005
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	camera.environment = env
	camera.fov = 51
	add_child(camera)
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-32,53,0)
	sun.light_color = Color("ffdda6")
	sun.light_energy = .68
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48
	var floor_mesh = MeshInstance3D.new()
	floor_mesh.mesh = PlaneMesh.new()
	floor_mesh.mesh.size = Vector2(140,140)
	var floor_mat = load("res://crimson_env/tufa.tres").duplicate()
	floor_mat.uv1_scale = Vector3(57,57,1)
	floor_mat.albedo_color = Color("cba77d")
	floor_mesh.material_override = floor_mat
	floor_mesh.position.y = -.02
	add_child(floor_mesh)
	legacy = load("res://city.gd").new()
	add_child(legacy)
	legacy.shapes.box = BoxMesh.new()
	legacy.shapes.prism = PrismMesh.new()
	legacy.paint("wall","c0b2a2","medieval_blocks_05",3.8)
	legacy.paint("cut","716760","medieval_blocks_05",2.3)
	legacy.paint("wine","a82223","rough_plaster_03")
	legacy.paint("gold","bf8642")
	legacy.arch(Vector3.ZERO,0,1.3,4.6)
	legacy.flush()
	legacy.hide()
	gate = place("court_gate",0,0,0)
	for k in [-1,1]:
		for j in 5:
			place("rampart",k*(4.7+j*4),0,0)
		for j in 4:
			place("sun_pier",k*2.25,0,-3-j*3)
		place("sun_pier",k*3.85,0,1.54)
		place("votive",k*1.97,0,1.62)
		place("fan_aloe",k*3.15,0,2.28)
		place("scree",k*3.23,0,2.28)
		for j in 6:
			var tree = place("incense_cypress",k*(3.6+j*2.73),0,-3-j%2,j*1.77)
			tree.scale = Vector3.ONE*(1.47+.33*sin(j*3.6+k))
		for j in 9:
			var rock = place("escarpment",k*(2+j*4),-.4,-17-j%3,j)
			rock.scale = Vector3.ONE*(2.63+sin(j*4+k))
		for j in 5:
			place("dune",k*6,0,2+j*4)
	# Keep the procession route clear. Broken edges catch low light along the verge.
	for p in [Vector3(-3.24,-.23,5.87),Vector3(-2.55,-.29,6.53),Vector3(4.46,-.21,5.34)]:
		var ledge = place("escarpment",p.x,p.y,p.z,p.z*.7)
		ledge.scale = Vector3.ONE*(.22 if p.z > 6 else .32)
		place("scree",p.x,.01,p.z,p.z)
		place("fan_aloe",p.x+.34,.025,p.z-.53,p.z)
	var flank = place("incense_cypress",-9.1,0,4.68)
	flank.scale = Vector3.ONE*1.24
	var fallen = place("sun_pier",-3.48,.43,6.83)
	fallen.rotation = Vector3(-.1,-.21,-1.63)
	place("fan_aloe",-1.07,0,7.01)
	place("scree",-.26,0,7.11)
	place("lime_house",-6.65,0,1.98)
	place("cedar_door",-6.65,0,3.82)
	place("river_steps",6.16,0,4.54)
	place("lime_house",6.15,1,1.91)
	place("rampart",6.15,-3.8,2.65)
	place("cedar_door",6.15,1,3.75)
	for p in [Vector2(-5.2,4.41),Vector2(-5.89,4.58),Vector2(-4.98,3.87),Vector2(3.67,2.77)]:
		place("wine_jar",p.x,.025,p.y)
	place("fan_aloe",-7.72,.06,4.19)
	place("scree",-7.78,.05,4.34)
	view(0)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			await capture(arg.trim_prefix("--capture="))
			get_tree().quit()

func view(i:int):
	index = wrapi(i,0,VIEWS.size())
	camera.position = VIEWS[index][0]
	camera.look_at(VIEWS[index][1])

func compare(old:bool):
	legacy.visible = old
	gate.visible = not old

func _unhandled_key_input(event):
	if event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: compare(gate.visible)
			KEY_RIGHT: view(index+1)
			KEY_LEFT: view(index-1)
			KEY_ESCAPE: get_tree().quit()

func capture(folder:String):
	var names = ["gate","settlement","detail","distance","original"]
	for i in names.size():
		compare(i == 4)
		view(i)
		for frame in 3:
			await RenderingServer.frame_post_draw
		var img = get_viewport().get_texture().get_image()
		var err = img.save_png(folder.path_join(names[i]+".png"))
		print(names[i]," save=",err," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
