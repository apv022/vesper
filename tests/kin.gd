extends SceneTree

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 if FileAccess.file_exists("user://court1.cfg") or FileAccess.file_exists("user://vesper-1.cfg"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 3:await process_frame
 var menu=current_scene.get_node("Interface/Menu")
 for label in ["New Game","Slot 1"]:
  var selected=false
  for i in menu.rows.size():
   if menu.rows[i].text.begins_with(label):
    menu._select(i)
    for down in [true,false]:
     var event=InputEventKey.new()
     event.keycode=KEY_ENTER
     event.pressed=down
     root.push_input(event,true)
    selected=true
    break
  assert(selected)
  for i in 8:await process_frame
 assert(menu.page=="play")
 var g=menu.game
 g.set_physics_process(false)
 var faces={}
 var models={}
 var builds={}
 var peak=0.
 var count=0
 var boot=0.
 var angle=0.
 var widths=[]
 for f in g.society.roll.values():
  var rig=f.rig.rig
  var part
  for child in rig.get_children():
   if str(child.name).begins_with("Face"):part=child
  if not part:continue
  count+=1
  var fit=part.build
  assert(fit!=null)
  assert(part.dyes.Complexion is ShaderMaterial)
  assert(part.near_mesh.get_blend_shape_count()==4 and part.far_mesh.get_blend_shape_count()==0)
  for m in [part.near_mesh,part.far_mesh]:models[m]=true
  faces[str(part.study,fit.skull,fit.face)]=true
  builds[str(fit.shoulders)]=true
  widths.append(fit.shoulders.x)
  f.rig.show()
  for action in ["Idle","Walk","Attack","Carry","Knockdown"]:
   f.rig.play_clip(action)
   f.rig.player.advance(.39)
   var pose=[]
   for i in rig.get_bone_count():pose.append(rig.get_bone_pose(i))
   var sockets={}
   for key in ["FootL","FootR","Sword","GripL","HandR","HandL"]:
    var idx=rig.find_bone(key)
    sockets[idx]=rig.get_bone_global_pose(idx)
   fit._process_modification_with_delta(.03)
   assert(rig.get_bone_pose_scale(fit.chest).is_equal_approx(fit.shoulders))
   for i in sockets:
    var local=rig.get_bone_global_pose(i)
    var error=local.origin.distance_to(sockets[i].origin)
    var tip=Vector3(0,0,.818) if rig.get_bone_name(i)=="Sword" else Vector3.ZERO
    angle=maxf(angle,(local*tip).distance_to(sockets[i]*tip))
    if str(rig.get_bone_name(i)).begins_with("Foot"):boot=maxf(boot,error)
    peak=maxf(peak,error)
   for i in pose.size():rig.set_bone_pose(i,pose[i])
 print("Residents ",count," meshes ",models.size()," faces ",faces.size()," torso profiles ",builds.size()," torso width ",widths.min()," to ",widths.max())
 print("Max contact change in m: boot ",boot," wrist ",peak," extended blade ",angle)
 assert(count==58 and models.size()==10 and faces.size()>=50 and builds.size()>=45)
 assert(boot<.00001 and peak<.002 and angle<.004)
 print("PASS resident morphs")
 quit()
