extends SceneTree

const DIR = "res://crimson_env/"
var palette = []

func _initialize():
	for tile in ["tufa","cedar"]:
		var m = StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.albedo_texture = load(DIR + tile + ".png")
		m.normal_enabled = true
		m.normal_texture = load(DIR + tile + "_n.png")
		m.normal_scale = 0.83
		m.roughness_texture = load(DIR + tile + "_r.png")
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		save(m,DIR + tile + ".tres")
		palette.append(load(DIR + tile + ".tres"))
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(DIR+"build.json"))
	for id in manifest:
		var item = manifest[id]
		var base = Node3D.new()
		base.name = id
		var small = id in ["scree","fan_aloe","wine_jar","votive"]
		var split = 13 if small else 29
		for level in ["near","far"]:
			var mesh = ArrayMesh.new()
			for group in 2:
				if item[level][group] == 0:
					continue
				var path = DIR+"%s_%s%d.bin" % [id,level,group]
				var a = FileAccess.get_file_as_bytes(path).to_float32_array()
				var st = SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				st.set_material(palette[group])
				for i in range(0,a.size(),11):
					st.set_normal(Vector3(a[i+3],a[i+4],a[i+5]))
					st.set_uv(Vector2(a[i+6],a[i+7]))
					st.set_color(Color(a[i+8],a[i+9],a[i+10]))
					st.add_vertex(Vector3(a[i],a[i+1],a[i+2]))
				st.generate_tangents()
				st.index()
				st.optimize_indices_for_cache()
				st.commit(mesh)
			var ob = MeshInstance3D.new()
			ob.mesh = mesh
			ob.name = level.capitalize()
			base.add_child(ob)
			ob.owner = base
			ob.visibility_range_end = split if level == "near" else (55 if small else 115)
			if level == "far":
				ob.visibility_range_begin = split
				ob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if id == "fan_aloe":
				ob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if item.collision.size():
			var body = StaticBody3D.new()
			body.name = "Solid"
			base.add_child(body)
			body.owner = base
			for c in item.collision:
				var ob = CollisionShape3D.new()
				body.add_child(ob,true)
				ob.owner = base
				ob.shape = BoxShape3D.new()
				ob.shape.size = Vector3(c[3],c[4],c[5])
				ob.position = Vector3(c[0],c[1],c[2])
				ob.rotation.x = c[6]
		var scene = PackedScene.new()
		var result = scene.pack(base)
		assert(result == OK)
		save(scene,DIR+"modules/"+id+".scn")
		base.free()
	quit()

func save(resource,path):
	var result = ResourceSaver.save(resource,path,ResourceSaver.FLAG_COMPRESS)
	assert(result == OK)
