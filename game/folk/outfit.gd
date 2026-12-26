extends MeshInstance3D
# Every recipe uses the live Marketfolk animation player and rest transforms.
const STUDIES=["Sela","Tavi","Bram","Isla"]
const SIGNATURE={"Sela":0,"Tavi":1,"Bram":2,"Olin":1,"Isla":3,"Ada":3,"Ors":2,"Giles":2,"Mera":0,"Fara":3,"Leda":0,"Enid":3}
const DYES=["384458","972e2c","456459","87522e","503c5a","7e6330","2d505a","54342e"]
const PIGMENTS=["2e1e17","563a26","342623","5b4432","703524","825941","251915","534246"]
const LIVERY=["Slate","Madder","Sage","Russet","Damson","Ochre","Teal","Walnut"]
static var stock={}
var near_mesh:Mesh
var far_mesh:Mesh
var near_skin:Skin
var far_skin:Skin
var dyes:Dictionary
var study:String

func piece(model:String):
 if not stock.has(model):
  var scene=load("res://folk/"+model+".glb").instantiate()
  var part=scene.find_children("*","MeshInstance3D",true,false)[0]
  stock[model]=[part.mesh,part.skin]
  scene.free()
 return stock[model]

func equip(f):
 var rig=f.rig.rig
 var key=f.title.split(" • ")[0]
 var index=SIGNATURE.get(key,absi(key.hash())%4)
 var model="Watch" if f.job==3 else STUDIES[index]
 study=model
 var detailed=piece(model)
 var distant=piece(model+"Far")
 near_mesh=detailed[0]
 near_skin=detailed[1]
 far_mesh=distant[0]
 far_skin=distant[1]
 for i in near_mesh.get_surface_count():
  var mat=near_mesh.surface_get_material(i)
  dyes[mat.resource_name]=mat
 for i in far_mesh.get_surface_count():
  var mat=far_mesh.surface_get_material(i)
  if dyes.has(mat.resource_name):far_mesh.surface_set_material(i,dyes[mat.resource_name])
 # Label the visible garment by its actual cloth dye, independent of identity.
 var livery=""
 if key!=model:
  for slot in ["Doublet","Shawl","Locks"]:
   var dye=dyes[slot].duplicate()
   var tint=absi((key+slot).hash())%DYES.size()
   if model=="Watch":tint=1 if slot=="Shawl" else 0
   if slot=="Doublet":livery=LIVERY[tint]
   dye.albedo_color=Color(PIGMENTS[tint] if slot=="Locks" else DYES[tint])
   dyes[slot]=dye
 for part in rig.get_children():
  if part is MeshInstance3D and part.name!="Crate":part.free()
 name="Face"+model+livery
 skeleton=NodePath("..")
 change(false)
 rig.add_child(self)

func change(close):
 mesh=near_mesh if close else far_mesh
 skin=near_skin if close else far_skin
 for i in mesh.get_surface_count():
  var mat=mesh.surface_get_material(i)
  set_surface_override_material(i,dyes[mat.resource_name])

func _process(_dt):
 if not is_visible_in_tree():return
 var cam=get_viewport().get_camera_3d()
 if not cam:return
 var limit=3.9 if mesh==near_mesh else 3.35
 var close=cam.global_position.distance_squared_to(global_position+Vector3.UP*1.35)<limit*limit
 if close!=(mesh==near_mesh):change(close)
