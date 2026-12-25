extends RefCounted
## One shared opaque mesh. Each frond has a rib and paired, tapering leaflets.
var surface := SurfaceTool.new()
var rng := RandomNumberGenerator.new()

func _vertex(p: Vector3, colour: Color) -> void:
	surface.set_color(colour)
	surface.add_vertex(p)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color) -> void:
	_vertex(a,colour.darkened(.16))
	_vertex(b,colour)
	_vertex(c,colour)
	_vertex(a,colour.darkened(.16))
	_vertex(c,colour)
	_vertex(d,colour.darkened(.08))


func _stem(t: float) -> Vector3:
	return Vector3(.46*t*t,5.65*t,.21*sin(t*PI))


func _rib(v: Vector3, rise: float, t: float) -> Vector3:
	return _stem(1)+v*(2.48*t)+Vector3.UP*(rise*t+1.01*sin(PI*t))


func build() -> ArrayMesh:
	rng.seed = 9328
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 34:
		var t := j/34.0
		var top := (j+1)/34.0
		var r := .238-.113*t+.055*pow(t,9)
		for i in 10:
			var a := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/10)
			var b := Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/10)
			var wood := Color("856347").darkened(rng.randf_range(0,.23))
			_quad(_stem(t)+a*r,_stem(t)+b*r,_stem(top)+b*(r+.026),_stem(top)+a*(r+.026),wood)
			_quad(_stem(top)+a*(r+.026),_stem(top)+b*(r+.026),_stem(top)+b*(r-.009),_stem(top)+a*(r-.009),Color("513728"))
	for i in 19:
		var dir := Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var side := dir.cross(Vector3.UP)
		var rise := -1.21+i*.173
		var v := dir*(1.02-.37*pow(i/18.0,3))
		var hue := Color("89713d") if i<3 else Color("4b642e").lerp(Color("a7b752"),i/23.0)
		for j in 21:
			var t := j/21.0
			var start := _rib(v,rise,t)
			var end := _rib(v,rise,t+.049)
			var r := side*(.043-.031*t)
			_quad(start-r,start+r,end+r,end-r,hue.lightened(.12))
			if j<2:
				continue
			for s in [-1,1]:
				var length := (.22+.56*sin(PI*t))*rng.randf_range(.81,1.12)
				var out: Vector3 = (side*s*.68+dir*(.24+.45*t))*length
				var mid: Vector3 = start+out*.53+Vector3.UP*(.12-.19*t)
				var tip: Vector3 = start+out-Vector3.UP*(length*(.24+.37*t))
				var colour := hue.darkened(rng.randf_range(.01,.26))
				_quad(start,end,mid+dir*.077,mid,colour)
				_quad(mid,mid+dir*.077,tip+dir*.007,tip,colour.lightened(.07))
	surface.generate_normals()
	surface.index()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .92
	surface.set_material(mat)
	return surface.commit()
