extends RefCounted

# One double-sided strip across both slopes, with scallops below the rails.
static func sail():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var panels=28
 var profile=[Vector2(-1.59,1.84),Vector2(-1.59,2.1),Vector2(-1.21,2.38),
  Vector2(-.63,2.54),Vector2(0,2.93),Vector2(.63,2.54),Vector2(1.21,2.38),
  Vector2(1.59,2.1),Vector2(1.59,1.84)]
 for j in panels+1:
  var t=float(j)/panels
  var z=(t-.5)*3.99
  var sag=.19*maxf(0.,1.-pow(z/1.63,2.))
  var ripple=cos(t*TAU*7.)
  for i in profile.size():
   var v=profile[i]
   var edge=i==0 or i==8
   var drop=sag*(.95 if absf(v.x)>1. else .68)
   v.y-=drop
   if edge:
    v.y+=.066*ripple
    v.x+=signf(v.x)*(.042*cos(t*TAU*3.)-.018*ripple)
   elif i!=4:
    v.y+=.022*ripple
   st.set_uv(Vector2(t*7.,(i-4)*.5))
   st.add_vertex(Vector3(v.x,v.y,z))
   if i>0 and j>0:
    var k=j*profile.size()+i
    for a in [k-10,k,k-1,k-10,k-9,k]:st.add_index(a)
 st.generate_normals()
 st.generate_tangents()
 return st.commit()

static func dye():
 var m=ShaderMaterial.new()
 m.shader=preload("res://rose/awning.gdshader")
 m.set_shader_parameter("cloth",preload("res://pathfinder/cloth/linen_color.jpg"))
 m.set_shader_parameter("weave",preload("res://pathfinder/cloth/linen_normal.jpg"))
 m.set_shader_parameter("finish",preload("res://pathfinder/cloth/linen_arm.jpg"))
 return m
