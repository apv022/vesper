extends "res://pathfinder/wayfarer.gd"
# Share the exact traveler meshes. Ash Court retains animation ownership.
var fitting:MeshInstance3D
var fittings=[]
var dyes={}
var lining:StandardMaterial3D

func fit(model:Node3D, live:Skeleton3D, traveler):
 name="Regalia"
 game=traveler.game
 rig=live
 close=traveler.close
 far=traveler.far
 # Both models use the same named bind transforms. Only the five hair
 # bones are missing from the original 18-bone Ash Court armature.
 for i in traveler.rig.get_bone_count():
  var label=traveler.rig.get_bone_name(i)
  var index=rig.find_bone(label)
  if index<0:
   index=rig.add_bone(label)
   var parent=traveler.rig.get_bone_parent(i)
   rig.set_bone_parent(index,rig.find_bone(traveler.rig.get_bone_name(parent)))
   rig.set_bone_rest(index,traveler.rig.get_bone_rest(i))
   rig.reset_bone_pose(index)
  ids[label]=index
 for old in model.find_children("*","MeshInstance3D",true,false):
  old.hide()
 model.add_child(self)
 display=MeshInstance3D.new()
 display.name="Heir"
 display.mesh=close
 display.skin=traveler.display.skin
 display.extra_cull_margin=.85
 rig.add_child(display)
 display.skeleton=NodePath("..")
 expression=traveler.expression
 sources.Head={"basis":Basis.IDENTITY}
 # Use per-instance material overrides so the traveling cloak stays blue.
 var colors={"Woad":"b51e36","Flax":"505162","Oxhide":"514349","Enamel":"ba1c35","Saffron":"efb550"}
 for i in close.get_surface_count():
  var mat=close.surface_get_material(i)
  if mat.resource_name in colors:
   var dye=mat.duplicate()
   dye.albedo_color=Color(colors[mat.resource_name])
   if mat.resource_name=="Woad":
    # Both the scarf and mantle can be viewed from inside their folds.
    dye.cull_mode=BaseMaterial3D.CULL_DISABLED
    lining=dye
   dyes[i]=dye
 for prefab in [preload("Sunplate.glb"),preload("SunplateFar.glb")]:
  var temp=prefab.instantiate()
  var part=temp.find_children("*","MeshInstance3D",true,false)[0]
  # Reuse the Ash Court metal wear maps at both levels.
  for i in part.mesh.get_surface_count():
   var finish=part.mesh.surface_get_material(i)
   if finish.resource_name in ["Pomegranate","Bias lining"]:continue
   finish.albedo_texture=preload("res://ashcourt/Patina.png")
   finish.roughness_texture=preload("res://ashcourt/Scuff.png")
   finish.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
   finish.roughness=.58
  fittings.append([part.mesh,part.skin])
  temp.free()
 fitting=MeshInstance3D.new()
 fitting.name="Sunplate"
 fitting.extra_cull_margin=.85
 rig.add_child(fitting)
 fitting.skeleton=NodePath("..")
 dress(false)

func dress(distant):
 var pair=fittings[1 if distant else 0]
 fitting.mesh=pair[0]
 fitting.skin=pair[1]
 for i in fitting.mesh.get_surface_count():
  if fitting.mesh.surface_get_material(i).resource_name=="Bias lining":
   fitting.set_surface_override_material(i,lining)
 display.mesh=far if distant else close
 for i in dyes:display.set_surface_override_material(i,dyes[i])

func _process(dt):
 if not is_visible_in_tree():return
 var camera=get_viewport().get_camera_3d()
 if camera:
  var distance=camera.global_position.distance_to(game.you.body.global_position+Vector3.UP*1.52)
  var cutoff=2.55 if game.low else 3.35
  cutoff+=.16 if display.mesh==close else -.16
  if (distance>cutoff)!=(display.mesh==far):dress(distance>cutoff)
 if game.panel!="":return
 if display.mesh==close:expression.animate(display,game,dt)
 sources.Head.basis=rig.get_bone_global_pose(ids.Head).basis
 style_hair(sin(PI*maxf(0.,game.you.dodge)))
