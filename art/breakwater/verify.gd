extends SceneTree

var player = CharacterBody3D.new()
var failures = 0

func _initialize():
	check.call_deferred()

func check():
	var floor_body = StaticBody3D.new()
	var box = CollisionShape3D.new()
	box.shape = BoxShape3D.new()
	box.shape.size = Vector3(50,1,20)
	floor_body.add_child(box)
	floor_body.position = Vector3(0,-.5,-4)
	root.add_child(floor_body)
	var strand = load("res://breakwater/modules/strand.scn").instantiate()
	root.add_child(strand)
	strand.position = Vector3(9,0,6)
	for id in ["lighter","husk"]:
		var ob = load("res://breakwater/"+id+".tscn").instantiate()
		root.add_child(ob)
		ob.position.x = -12 if id=="husk" else 0
	for id in ["sea_stack","reef","thrift","marram","saltbush"]:
		var ob = load("res://breakwater/modules/"+id+".scn").instantiate()
		root.add_child(ob)
		ob.position.x = 17
	for ob in root.find_children("*","MeshInstance3D",true,false):
		if ob.name != "Near":
			continue
		var far = ob.get_node("../Far")
		assert(far.mesh.get_faces().size() < ob.mesh.get_faces().size())
		assert(far.visibility_range_begin == ob.visibility_range_end)
		for i in ob.mesh.get_surface_count():
			var m = ob.mesh.surface_get_material(i)
			assert(m.normal_texture and m.albedo_texture and m.roughness_texture)
	root.add_child(player)
	var collider = CollisionShape3D.new()
	player.add_child(collider)
	collider.shape = CapsuleShape3D.new()
	collider.shape.radius = .32
	collider.shape.height = 1.77
	collider.position.y = .9
	for offset in [0,-12]:
		player.position = Vector3(offset+6.35,.03,-.13)
		player.velocity = Vector3.ZERO
		await walk(Vector3.LEFT,124)
		test("board",player.position.y>1.19 and player.position.x<offset+1.14)
		await walk(Vector3.FORWARD,71)
		test("foredeck",player.position.z< -3.1 and player.position.y>1.19)
		await walk(Vector3.BACK,69)
		await walk(Vector3.RIGHT,125)
		test("disembark",player.position.x>offset+5.74 and abs(player.position.y)<.06)
	player.position = Vector3(9,.03,5.41)
	player.velocity = Vector3.ZERO
	await walk(Vector3.BACK,81)
	test("shore",player.position.z>9 and player.position.y<-.32)
	await walk(Vector3.FORWARD,96)
	test("shore return",player.position.z<5.81 and abs(player.position.y)<.05)
	player.position = Vector3(0,1.27,-1.62)
	player.velocity = Vector3.ZERO
	await walk(Vector3.BACK,48)
	test("mast",player.position.z<-.27 and player.position.z>-.73)
	print("Traversal failures ",failures)
	quit(failures)

func walk(direction,frames):
	for i in frames:
		await physics_frame
		var v = player.velocity
		v.x = move_toward(v.x,direction.x*3,38./60)
		v.z = move_toward(v.z,direction.z*3,38./60)
		v.y = max(v.y-.25,-19)
		player.velocity = v
		player.move_and_slide()

func test(label,success):
	print(label," ",player.position," ",success)
	if not success:
		failures += 1
