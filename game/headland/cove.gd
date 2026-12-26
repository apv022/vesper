extends RefCounted
# Cut a wadeable tidal pool in the rise west of Wreck Bay. The kingdom
# generates collision and visible terrain from these same height samples.
const TIDE=1.94
const CENTER=Vector2(-728,226)

static func bed(x,z,h,dist):
 var edge=Vector2(x+728,(z-226)*1.35).length()+1.8*sin(z*.32)+1.3*sin(x*.37)
 var weight=(1.-smoothstep(31.,40.,edge))*smoothstep(6.,11.,dist)*smoothstep(695.,703.,-x)
 var beach=TIDE-.69+.87*smoothstep(20.,32.,edge)+.09*cos(x*.67+sin(z*.4))
 var basin=lerpf(h,beach,weight)
 # The north and south spurs drop away at the entrance to the inlet.
 var back=smoothstep(751.,765.,-x)*(1.-smoothstep(768.,802.,-x))
 var spur=smoothstep(15.,28.,absf(z-226.+1.4*sin(x*.26)))
 var collar=smoothstep(701.,731.,-x)*(1.-smoothstep(752.,773.,-x))
 var walls=8.+1.8*sin(x*.22+z*.16)+1.1*cos(x*.33-z*.115)
 var screen=maxf(back,spur*collar)*smoothstep(6.,14.,dist)
 var mask=smoothstep(695.,716.,-x)*(1.-smoothstep(749.,789.,-x))
 mask*=1.-smoothstep(16.,38.,absf(z-226.))
 var bank=maxf(beach,screen*walls)
 var coast=lerpf(basin,bank,mask*smoothstep(6.,11.,dist))
 # Bury the reverse of the southern scan at the port approach. Fade the
 # buttress before the towpath and match the surrounding ridge at the rim.
 var shoulder=Vector2((x+724.)*.76,z-256.+.75*sin(x*.39)).length()
 var crown=7.2+1.2*sin(x*.37)+.9*cos(x*.71+z*.31)
 var rise=(1.-smoothstep(2.,14.,shoulder))*smoothstep(6.,14.,dist)
 return maxf(coast,crown*rise*(1.-smoothstep(261.,266.,z)))

static func build(k):
 k.ground.set_shader_parameter("wreck_bay",true)
 var visuals=preload("res://headland/bay_visuals.gd").new()
 visuals.name="BayVisuals"
 k.add_child(visuals)
 var bank=pair("headland")
 var reef=pair("skerry")
 # Face the bay, bedding the scanned edges back into the rising slopes.
 place(k,bank,Vector3(-758,.58,226),1.57,Vector3(.84,1.4,1.25))
 place(k,bank,Vector3(-729,.66,204),.025,Vector3(.71,1.24,1.13))
 place(k,bank,Vector3(-736,.24,246),2.94,Vector3(.57,.91,1.03))
 place(k,reef,Vector3(-713,1.57,219),.92,Vector3(.81,1.,.76))
 place(k,reef,Vector3(-712,1.77,242),-.18,Vector3(.68,1.1,.63))
 place(k,reef,Vector3(-745,1.85,216),.2,Vector3(1.27,2.6,1.04))
 place(k,reef,Vector3(-730,1.51,236),-1.16,Vector3(.57,.74,.86))
 place(k,reef,Vector3(-702,1.98,229),.62,Vector3(.35,.35,.39))
 place(k,reef,Vector3(-720,3.28,251),.98,Vector3(.74,3.45,.72))
 var state=k.rng.state
 k.rng.seed=719772
 for a in [[-711.,246.,2.4],[-705.,205.,2.8],[-707.,242.,1.7],[-713.,240.,1.2],[-703.,222.,1.3]]:
  k.plant("stone",a[0],a[1],a[2])
 for j in 470:
  var x=k.rng.randf_range(-711,-693)
  var z=k.rng.randf_range(215,248)
  if k.height_at(x,z)<TIDE+.1 or k.path_dist(Vector2(x,z))<6:continue
  if sin(x*1.32)+sin(z*.89)>.16:
   k.plant("grass",x,z,k.rng.randf_range(.31,.84))
  elif j%7==0:k.plant("stone",x,z,k.rng.randf_range(.055,.22))
 k.rng.state=state
 water(k)

static func pair(key):
 var path="res://headland/"+key
 var proxy=load(path+"_collision.glb").instantiate()
 var child=proxy if proxy is MeshInstance3D else proxy.find_children("*","MeshInstance3D",true,false)[0]
 var faces=child.transform*child.mesh.get_faces()
 proxy.free()
 return [path+".glb",faces]

static func place(k,scene,p,yaw,size):
 var frame=Transform3D(Basis(Vector3.UP,yaw).scaled_local(size),p)
 k.get_node("BayVisuals").register(scene[0],frame)
 # Bake the non-uniform scale into physics vertices, not the physics body.
 var tri=frame*scene[1]
 var body=StaticBody3D.new()
 body.add_to_group("headland")
 var shape=CollisionShape3D.new()
 shape.shape=ConcavePolygonShape3D.new()
 shape.shape.set_faces(tri)
 body.add_child(shape)
 k.add_child(body)

static func water(k):
 var sheet=MeshInstance3D.new()
 var surface=PlaneMesh.new()
 surface.size=Vector2(80,64)
 surface.subdivide_width=79
 surface.subdivide_depth=63
 var arrays=surface.get_mesh_arrays()
 var depth=PackedVector2Array()
 for p in arrays[Mesh.ARRAY_VERTEX]:
  depth.append(Vector2(TIDE-k.height_at(CENTER.x+p.x,CENTER.y+p.z),0))
 # One-metre water quads align with the two-metre terrain grid. Drop a
 # quad only when all four terrain corners are above the highest wave
 # (0.058 m), retaining the original ripples and foam at the wet edge.
 var indices=arrays[Mesh.ARRAY_INDEX]
 var visible=PackedInt32Array()
 var stride=surface.subdivide_width+2
 for z in range(0,surface.subdivide_depth+1,2):
  for x in range(0,surface.subdivide_width+1,2):
   var a=z*stride+x
   var b=a+2*stride
   if maxf(maxf(depth[a].x,depth[a+2].x),maxf(depth[b].x,depth[b+2].x))<-.07:continue
   for row in [z,z+1]:
    var i=(row*(stride-1)+x)*6
    visible.append_array(indices.slice(i,i+12))
 arrays[Mesh.ARRAY_INDEX]=visible
 arrays[Mesh.ARRAY_TEX_UV2]=depth
 sheet.mesh=ArrayMesh.new()
 sheet.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 sheet.position=Vector3(CENTER.x,TIDE,CENTER.y)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://headland/brine.gdshader")
 mat.set_shader_parameter("ripples",preload("res://nature/dry_mud_field_001_nor_gl.jpg"))
 sheet.material_override=mat
 sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 k.add_child(sheet)
