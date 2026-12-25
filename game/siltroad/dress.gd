extends Node3D
## Install once under the populated journey root. No campaign data is saved here.
const Kit = preload("models/kit.gd")
var West
var South
var kit := Kit.new()
var templates := {}
var materials := {}
var groups := {}
var palm_mesh: Mesh
var game
var cloth: Mesh
var fabrics := {}
var emitted := 0


func _ready() -> void:
	game = get_parent()
	if not game.is_node_ready():
		await game.ready
	# The mobile HUD consumes all touches. Offer this small inspection card first.
	game.move_child.call_deferred(self,-1)
	palm_mesh = preload("palm.gd").new().build()
	cloth = _folds()
	_rose()
	_road()
	_halls()
	if ResourceLoader.exists("res://marches.gd"):
		West = load("res://marches.gd")
		_west()
	if ResourceLoader.exists("res://saltreach.gd"):
		South = load("res://saltreach.gd")
		_coast()
	if ResourceLoader.exists("res://underworks.gd"):
		_aftercourt()
	_flush()
	add_child(preload("evidence.gd").new())


func _material(key: String) -> StandardMaterial3D:
	if not materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = load("res://siltroad/surfaces/"+key+".png")
		mat.normal_enabled = true
		mat.normal_texture = load("res://siltroad/surfaces/"+key+"_n.png")
		mat.normal_scale = .62
		mat.roughness = .86
		mat.metallic_specular = .21
		mat.metallic = .39 if key in ["brass","stamp"] else .0
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		materials[key] = mat
	return materials[key]


func _emit(key: String, mesh: Mesh, form: Transform3D, surface := "", distance := 46.0) -> void:
	var p := form.origin
	var id := "%s_%s_%s_%s" % [key,surface,roundi(p.x/32),roundi(p.z/32)]
	if not groups.has(id):
		groups[id] = [mesh,surface,distance,[]]
	groups[id][3].append(form)
	emitted += 1


func _flush() -> void:
	for id in groups:
		var group: Array = groups[id]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = group[0]
		batch.instance_count = group[3].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,group[3][i])
		var node := MultiMeshInstance3D.new()
		node.multimesh = batch
		node.name = id
		if id.begins_with("cloth_"):
			var key: String = group[1]
			if not fabrics.has(key):
				var weave := ShaderMaterial.new()
				weave.shader = preload("breeze.gdshader")
				weave.set_shader_parameter("textile",_material(key).albedo_texture)
				weave.set_shader_parameter("fibre",_material(key).normal_texture)
				fabrics[key] = weave
			node.material_override = fabrics[key]
		elif group[1]:
			node.material_override = _material(group[1])
		if id.begins_with("contact_"):
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end = group[2]*(.76 if game.low else 1.)
		node.visibility_range_end_margin = 3.
		if game.low or group[1] in ["brass","stamp"]:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	groups.clear()


func _contact(p: Vector3, width: float, depth: float, angle: float) -> void:
	if not templates.has("shade"):
		var plane := PlaneMesh.new()
		plane.size = Vector2.ONE
		var shade := ShaderMaterial.new()
		shade.shader = preload("shade.gdshader")
		plane.material = shade
		templates.shade = plane
	_emit("contact",templates.shade,Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3(width,1,depth)),p+Vector3.UP*.045),"",28.)


func _piece(key: String, p: Vector3, yaw := 0.0, size := 1.0) -> void:
	if not templates.has(key):
		var model: Node3D = kit.make(key)
		var items := []
		var queue := [[model,Transform3D.IDENTITY]]
		while not queue.is_empty():
			var pair: Array = queue.pop_back()
			var part: Node3D = pair[0]
			var relative: Transform3D = pair[1]*part.transform
			if part is MeshInstance3D:
				items.append([part.mesh,relative])
			for child in part.get_children():
				if child is Node3D:
					queue.append([child,relative])
		model.free()
		templates[key] = items
	if key=="stall":
		_contact(p,4.53,2.83,yaw)
	else:
		_contact(p,1.73*size,1.44*size,yaw)
	var root := Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*size),p)
	for i in templates[key].size():
		var part: Array = templates[key][i]
		_emit(key+str(i),part[0],root*part[1],"",39.)


func _block(surface: String, p: Vector3, size: Vector3, yaw := 0.0) -> void:
	if not templates.has("box"):
		templates.box = BoxMesh.new()
	_emit("box",templates.box,Transform3D(Basis(Vector3.UP,yaw).scaled_local(size),p),surface)


func _palm(p: Vector3, size: float, yaw: float) -> void:
	_contact(p,2.14,1.99,yaw)
	_emit("palm",palm_mesh,Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*size),p),"",71.)


func _folds() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 19:
		for j in 5:
			for d in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
				var u: float = (i+d.x)/19.
				var v: float = (j+d.y)/5.
				st.set_uv(Vector2(u,v))
				st.add_vertex(Vector3(u-.5,-v-.074*sin(PI*u),.065*sin(8*PI*u+v*.87)*(.5+v)+.095*v*v))
	st.generate_normals()
	st.generate_tangents()
	st.index()
	return st.commit()


func _banner(p: Vector3, width: float, length: float, yaw: float, surface: String) -> void:
	_emit("cloth",cloth,Transform3D(Basis(Vector3.UP,yaw).scaled_local(Vector3(width,length,1)),p),surface)
	_block("wood",p+Vector3.UP*.027,Vector3(width+.33,.087,.084),yaw)


func _standard(p: Vector3, yaw: float, style: String, height := 4.7) -> void:
	var right := Basis(Vector3.UP,yaw).x
	_block("wood",p+Vector3.UP*height*.5,Vector3(.142,height,.142),yaw)
	for h in [.41,height-.36,height-.07]:
		_block("brass",p+Vector3.UP*h,Vector3(.182,.126,.182),yaw)
	_banner(p+Vector3.UP*(height-.29)+right*.69,1.15,2.12,yaw,style)


func _rose() -> void:
	# The centre remains open between Vey and Sela. The dye trade leads east.
	_piece("stall",Vector3(-5.67,0,16.31),1.08)
	_piece("reeds",Vector3(-4.52,0,17.94),.38,.81)
	_piece("hoist",Vector3(5.35,0,16.8),-.74)
	_piece("reeds",Vector3(5.86,0,17.32),1.21,.91)
	_palm(Vector3(7.32,0,15.28),.87,.32)
	_palm(Vector3(-7.28,0,12.27),1.05,2.39)
	for s in [-1,1]:
		_standard(Vector3(4.08*s,0,14.46),0 if s==1 else PI,"indigo",5.19)
		_block("stripe",Vector3(s*2.26,.022,19.56),Vector3(1.36,.018,3.06),s*.09)
		for z in [-11.,-4.5,5.7,12.]:
			_banner(Vector3(s*5.25,2.28,z+2.035),2.87,.95,0,"stripe" if z<0 else "indigo")
		_banner(Vector3(s*4.5,6.08,-15.47),1.29,3.9,0,"indigo")
	_block("wood",Vector3(0,4.92,14.45),Vector3(10.96,.17,.18))
	for i in 4:
		_banner(Vector3(-4.05+2.7*i,4.92,14.67),2.65,.92 if i in [0,3] else .57,0,"stripe")
	# A freight crane by the mooring, and paired stitched seals on the bridge.
	_piece("hoist",Vector3(16.69,0,14.49),PI*.5,.92)
	for side in [-1,1]:
		var angle: float = PI*.5*side
		for offset in [-1,1]:
			_banner(Vector3(26+1.44*side,4.67,18+3.84*offset),1.24,2.43,angle,"indigo")
		_block("stamp",Vector3(26+1.60*side,5.51,18),Vector3(1.15,1.15,.15),angle)
		for x in [18,34]:
			_piece("reeds",Vector3(x,.01,18+2.15*side),side*.71,.66)
	_piece("stall",Vector3(45,0,15.54),1.31)
	_banner(Vector3(46.98,2.34,12),2.83,1.08,PI*.5,"indigo")
	_palm(Vector3(40,0,15),.84,.75)
	_palm(Vector3(59,0,16.3),1.07,2.1)


func _road() -> void:
	for v in [Vector3(-10,0,105),Vector3(-120,0,120),Vector3(120,0,18)]:
		var archive: bool = v.x< -50
		var orchard: bool = v.x>0
		var style := "indigo" if archive else "stripe"
		_standard(v+Vector3(-3.82,0,5.9),PI,style)
		_piece("reeds" if not orchard else "sun",v+Vector3(3.61,0,7.87),PI,.93)
		_piece("reeds",v+Vector3(4.42,0,7.84),2.24,.66)
		_banner(v+Vector3(0,4.58,9.35),3.72,1.13,PI,style)
		if archive or orchard:
			_palm(v+Vector3(5.44,0,4.45),.84,1.13)
			_palm(v+Vector3(-6.48,0,-4.93),.72,2.5)
	for pos in [Vector3(-95,0,118),Vector3(-96,0,122),Vector3(-44,0,117)]:
		_piece("reeds",pos,.82,1.05)
	_piece("hoist",Vector3(-95,0,121.55),1.35)
	for s in [-1,1]:
		_piece("sun",Vector3(-155+3.52*s,0,4),0,1.31)
		_piece("sun",Vector3(-25+4.85*s,.06,-101.47),-.28*s,1.37)
		_banner(Vector3(-25+5.95*s,6.31,-104.43),1.59,3.62,0,"indigo")
		_block("sun",Vector3(-25+5.95*s,2.18,-104.28),Vector3(1.06,1.06,.1))
		_palm(Vector3(-25+8.8*s,0,-102),1.31,1.3*s)
		_palm(Vector3(-155+8.21*s,0,8),.91,.77*s)
		_banner(Vector3(-155+9.6*s,5.38,4.02),1.72,3.64,0,"stripe")
	_standard(Vector3(-117,0,-81),.5,"stripe",3.58)


func _halls() -> void:
	for x in [400,450,500,550,600,650]:
		var style := "indigo" if x in [450,600,650] else "stripe"
		_banner(Vector3(x-4.55,4.2,-6.61),1.67,2.17,0,style)
		_banner(Vector3(x+4.55,4.2,-6.61),1.67,2.17,0,style)
		_piece("reeds" if x in [400,450,550] else "sun",Vector3(x-6.03,0,-5.5),.55,.78)
	for s in [-1,1]:
		_piece("sun",Vector3(300+s*3.54,0,6.19),0,1.21)
		_banner(Vector3(300+s*8.67,9.4,5.5),2.55,5.41,0,"indigo")
	_piece("sun",Vector3(279,0,-10.8),.19)
	_piece("reeds",Vector3(322.4,0,-10.48),-.31)


func _west() -> void:
	for i in 3:
		var town: Vector2 = West.TOWNS[i]
		var pos := Vector3(town.x,West.grade(town.x),town.y)
		var style := "stripe" if i==0 else "indigo"
		_banner(pos+Vector3(0,4.73,9.39),3.11,1.17,PI,style)
		_piece(["reeds","sun","hoist"][i],pos+Vector3(5.19,0,5.35),-1.89)
		_piece("reeds",pos+Vector3(-5.8,0,1.54),1.96,.76)
		if i!=1:
			_palm(pos+Vector3(5.89,0,-4.6),.91,i+.65)
			_palm(pos+Vector3(-7.24,0,4.71),1.02,i+.14)
		var bell: Vector2 = West.BELLS[i]
		for s in [-1,1]:
			if i!=2:
				_banner(Vector3(bell.x+3.24*s,West.grade(bell.x)+5.3,bell.y+1.56),1.21,2.82,0,style)
			else:
				_piece("reeds",Vector3(bell.x+4*s,West.grade(bell.x),bell.y),0,.68)


func _coast() -> void:
	for i in 6:
		var p: Vector3 = South.foot(South.SITES[i])
		match i:
			0:
				_piece("stall",p+Vector3(-9,0,1.23),.77)
				for s in [-1,1]:
					_standard(p+Vector3(s*5.1,0,7.76),0 if s==1 else PI,"stripe",4.35)
					_banner(p+Vector3(s*10,3.24,-2.07),4.68,.75,0,"stripe")
					_piece("reeds",p+Vector3(s*5.63,0,7.88),-.4*s,.78)
				_piece("reeds",p+Vector3(-7.33,0,1.97),.36)
			1:
				_piece("hoist",p+Vector3(9.61,0,6.32),-.85,1.16)
				_piece("reeds",p+Vector3(9.31,0,7.3),1.2)
			2:
				for s in [-1,1]:
					_banner(p+Vector3(9.21*s,8,11.52),2.67,5.41,0,"indigo")
			3:
				_piece("hoist",p+Vector3(-6.45,0,4.28),.78,1.3)
			4:
				_standard(p+Vector3(6.2,0,5.1),.73,"stripe")
			5:
				for s in [-1,1]:
					_piece("sun",p+Vector3(s*5.02,0,1.3),-.57*s,1.38)


func _aftercourt() -> void:
	# Support the chamber's overhead pipes at the throat of the gate.
	# Keep the gauge lamps, turning wheels and flood lanes unobstructed.
	for s in [-1,1]:
		var x: float = 780+6.4*s
		_banner(Vector3(x,6.87,.71),2.54,4.15,0,"stripe" if s<0 else "indigo")
		_block("limestone",Vector3(x,1.28,.58),Vector3(3.7,2.54,.26))
		_block("brass",Vector3(x,2.54,.68),Vector3(3.92,.21,.39))
		for k in 7:
			_block("brass",Vector3(x-1.5+k*.5,1.28,.77),Vector3(.073,2.2,.09))
		for j in [0,1]:
			_piece("hoist",Vector3(780+23.3*s,0,15.6+2.6*j),-s*PI*.5,.87)
		# Bookbinders dry their stock on the beams above the public aisle.
		for z in [-16,-5,5,16]:
			var end := Vector3(880+9.03*s,2.23,z)
			_block("wood",end,Vector3(.18,3.96,2.24))
			_block("brass",end+Vector3(-.12*s,0,0),Vector3(.09,2.39,1.38))
			_block("papyrus",end+Vector3(-.18*s,0,0),Vector3(1.24,2.26,.06),-s*PI*.5)
			_block("stamp",end+Vector3(-.22*s,-.27,0),Vector3(.91,.91,.06),-s*PI*.5)
		for j in 3:
			_piece("reeds",Vector3(880+20.75*s,0,19.46+j*.81),s*.48,.89+.13*j)
		_banner(Vector3(880+6.03*s,7.24,21),2.31,4.44,0,"indigo")
	for i in 3:
		var q: Vector2 = [Vector2(-296,108),Vector2(-744,89),Vector2(-344,239)][i]
		var y: float = game.kingdom.height_at(q.x,q.y)
		# Water marks around the copper sampling plinth. No new interactable.
		for j in 12:
			var a := TAU*j/12
			var centre := Vector3(q.x+.92*sin(a),y+.051,q.y+.92*cos(a))
			_block("brass",centre,Vector3(.42,.024,.135),a)
