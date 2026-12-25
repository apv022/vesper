extends SceneTree

func _initialize():
	check.call_deferred()

func check():
	var doc = GLTFDocument.new()
	var state = GLTFState.new()
	var file = OS.get_cmdline_user_args()[0]
	assert(doc.append_from_file(file,state) == OK)
	var glb = doc.generate_scene(state)
	var meshes = glb.find_children("*","MeshInstance3D",true,false)
	assert(meshes.size() == 13)
	for ob in meshes:
		var id = ob.name.trim_suffix("_near")
		var scene = load("res://crimson_env/modules/"+id+".scn").instantiate()
		var detail = scene.get_node("Near")
		var far = scene.get_node("Far")
		assert(far.mesh.get_faces().size() < detail.mesh.get_faces().size())
		assert(detail.mesh.get_faces().size() == ob.mesh.get_faces().size())
		for group in ob.mesh.get_surface_count():
			var arrays = ob.mesh.surface_get_arrays(group)
			assert(arrays[Mesh.ARRAY_COLOR] and arrays[Mesh.ARRAY_TEX_UV])
			assert(detail.mesh.surface_get_material(group).normal_texture)
		print(id, " triangles ", detail.mesh.get_faces().size()/3, " / ", far.mesh.get_faces().size()/3)
		if id in ["river_steps","court_gate"]:
			root.add_child(scene)
			scene.position.x = 10 if id == "river_steps" else 0
		else:
			scene.free()
	glb.free()
	for size_and_center in [[Vector3(30,1,10),Vector3(0,-.5,0)],[Vector3(3,1,4),Vector3(10,.5,-3.08)]]:
		var floor_body = StaticBody3D.new()
		var box = CollisionShape3D.new()
		box.shape = BoxShape3D.new()
		box.shape.size = size_and_center[0]
		floor_body.add_child(box)
		floor_body.position = size_and_center[1]
		root.add_child(floor_body)
	var body = CharacterBody3D.new()
	root.add_child(body)
	var shape = CollisionShape3D.new()
	body.add_child(shape)
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = .32
	shape.shape.height = 1.77
	shape.position.y = .9
	for x in [0,2,10]:
		body.position = Vector3(x,.025,1.95)
		var peak = 0.
		body.velocity = Vector3.ZERO
		for frame in 105:
			await physics_frame
			body.velocity = Vector3(0,max(body.velocity.y-.25,-19),move_toward(body.velocity.z,-3,38./60))
			body.move_and_slide()
			peak = max(peak,body.position.y)
		print("Probe ",x," end ",body.position," peak ",peak)
		if x == 0:
			assert(body.position.z < -1.5)
		if x == 2:
			assert(body.position.z > 1)
		if x == 10:
			assert(body.position.y > .95 and body.position.z < -1.5)
	print("PASS")
	quit()
