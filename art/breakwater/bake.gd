extends SceneTree

const DIR = "res://breakwater/"
var palette = {}

func save(resource,path):
	var result = ResourceSaver.save(resource,path,ResourceSaver.FLAG_COMPRESS)
	assert(result == OK)

func _initialize():
	for tile in ["drift","slate","flax"]:
		var m = StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.albedo_texture = load(DIR + tile + ".png")
		m.normal_enabled = true
		m.normal_texture = load(DIR + tile + "_n.png")
		m.normal_scale = 0.81
		m.roughness_texture = load(DIR + tile + "_r.png")
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if tile == "flax":
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		save(m,DIR + tile + ".tres")
		palette[tile] = load(DIR + tile + ".tres")
	var doc = GLTFDocument.new()
	var state = GLTFState.new()
	var result = doc.append_from_file(OS.get_cmdline_user_args()[0],state)
	assert(result == OK)
	var glb = doc.generate_scene(state)
	var pieces = {}
	for obj in glb.find_children("*","MeshInstance3D",true,false):
		var id = obj.name.trim_suffix("_near").trim_suffix("_far")
		var near = obj.name.ends_with("_near")
		var flora = id in ["marram","thrift","saltbush"]
		var split = {"sea_stack":26,"strand":16,"reef":18}.get(id,12 if flora else 32)
		if not pieces.has(id):
			pieces[id] = Node3D.new()
			pieces[id].name = id
		var parent = pieces[id]
		var node = MeshInstance3D.new()
		parent.add_child(node)
		node.owner = parent
		node.mesh = obj.mesh
		node.name = "Near" if near else "Far"
		for i in node.mesh.get_surface_count():
			var key = node.mesh.surface_get_material(i).resource_name
			assert(palette.has(key),str(key))
			node.mesh.surface_set_material(i,palette[key])
			var arrays = node.mesh.surface_get_arrays(i)
			assert(arrays[Mesh.ARRAY_COLOR] and arrays[Mesh.ARRAY_TANGENT])
		node.visibility_range_begin = 0 if near else split
		node.visibility_range_end = split if near else (48 if flora else 115)
		if not near or flora or id == "strand":
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	assert(pieces.size()==12)
	for id in pieces:
		var parent = pieces[id]
		print(id," ",parent.get_node("Near").mesh.get_faces().size()/3," / ",parent.get_node("Far").mesh.get_faces().size()/3)
		add_collision(parent,id)
		var packed = PackedScene.new()
		result = packed.pack(parent)
		assert(result==OK)
		save(packed,DIR+"modules/"+id+".scn")
		parent.free()
	glb.free()
	quit()

func box(parent,p,size,rot=Vector3.ZERO):
	var body = parent.get_node_or_null("Solid")
	if not body:
		body = StaticBody3D.new()
		body.name = "Solid"
		parent.add_child(body)
		body.owner = parent
	var collider = CollisionShape3D.new()
	body.add_child(collider,true)
	collider.owner = parent
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	collider.position = p
	collider.rotation = rot

func add_collision(parent,id):
	match id:
		"waist":
			box(parent,Vector3(0,.625,0),Vector3(3.24,1.25,4))
			box(parent,Vector3(-1.86,1.63,0),Vector3(.18,.8,4))
			for side in [-1,1]:
				box(parent,Vector3(1.86,1.63,side*1.66),Vector3(.18,.8,.68))
		"prow","transom":
			var sign_z = -1 if id=="prow" else 1
			for i in 5:
				var z = 2.38+i*.76
				var w = 1.91-1.73*pow((z-2)/3.8,1.64)
				box(parent,Vector3(0,.625,z*sign_z),Vector3(w*2,1.25,.76))
				for s in [-1,1]:
					if s==1 and sign_z==1 and i>=2:
						continue
					box(parent,Vector3(s*w,1.69,z*sign_z),Vector3(.2,.91,.8),Vector3(0,-s*sign_z*(i+.5)*.138,0))
			box(parent,Vector3(0,1.9,5.72*sign_z),Vector3(.52,1.4,.38))
		"gangway":
			box(parent,Vector3(3.68,.54,0),Vector3(4.225,.123,1.46),Vector3(0,0,-atan(1.3/4.02)))
		"shroud":
			box(parent,Vector3(-.13,2.83,.15),Vector3(.39,3.22,.39))
		"ribs":
			box(parent,Vector3(0,.52,3.32),Vector3(2.88,1.04,2.64))
		"sea_stack":
			box(parent,Vector3(-.64,2.53,0),Vector3(4.56,5.45,3.33))
			box(parent,Vector3(2,1.95,.22),Vector3(2.5,4.2,2.57))
			box(parent,Vector3(-1.71,1.21,1.52),Vector3(2.51,2.83,1.74))
		"reef":
			box(parent,Vector3(0,.49,0),Vector3(2.35,1.12,1.61))
		"strand":
			box(parent,Vector3(0,-.38,2.25),Vector3(6,.2,4.536),Vector3(atan(.125),0,0))
