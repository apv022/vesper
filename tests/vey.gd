extends SceneTree

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var f=g.society.roll["Lieutenant Vey"]
 var rig=f.rig.rig
 var officer=rig.get_node_or_null("Officer")
 assert((officer!=null)==("--vey" in OS.get_cmdline_user_args()))
 if officer:
  var triangles=[]
  for mesh in [officer.near_mesh,officer.far_mesh]:
   var count=0
   var tip=0.
   var grip=false
   var skin=officer.near_skin if mesh==officer.near_mesh else officer.far_skin
   for i in mesh.get_surface_count():
    var arrays=mesh.surface_get_arrays(i)
    count+=mesh.surface_get_array_index_len(i)/3
    var weights=arrays[Mesh.ARRAY_WEIGHTS]
    var bones=arrays[Mesh.ARRAY_BONES]
    var vertices=arrays[Mesh.ARRAY_VERTEX]
    for v in range(0,weights.size(),4):
     var total=weights[v]+weights[v+1]+weights[v+2]+weights[v+3]
     assert(absf(total-1.)<.001)
     if weights[v]>.999:
      match skin.get_bind_name(bones[v]):
       "Sword":tip=maxf(tip,vertices[v/4].z)
       "GripL":grip=true
   print("Blade ",tip," shield ",grip)
   assert(absf(tip-.818)<.003 and grip)
   triangles.append(count)
  print("Triangles ",triangles," bones ",rig.get_bone_count()," binds ",officer.near_skin.get_bind_count())
  assert(triangles[1]<triangles[0]*.4)
  for i in officer.far_mesh.get_surface_count():
   assert(officer.near_mesh.surface_get_material(i)==officer.far_mesh.surface_get_material(i))
  for skin in [officer.near_skin,officer.far_skin]:
   for i in skin.get_bind_count():
    var bone=rig.find_bone(skin.get_bind_name(i))
    assert(bone>=0)
    var bind=rig.get_bone_global_rest(bone)*skin.get_bind_pose(i)
    assert(bind.is_equal_approx(Transform3D.IDENTITY),str(skin.get_bind_name(i),bind))
   assert(skin.get_bind_count()==rig.get_bone_count())
 g.screen("")
 g.time=10.
 g.story.shift(f.home+Vector3(-.45,.04,1.13),.28)
 g.zoom=3.92
 for i in 6:await process_frame
 if officer:assert(officer.mesh==officer.far_mesh)
 g.zoom=1.35
 for i in 24:await process_frame
 if officer:assert(officer.mesh==officer.near_mesh)
 if officer:
  var ray=PhysicsRayQueryParameters3D.create(f.body.position+Vector3.UP*.3,f.body.position+Vector3.DOWN*.3,1)
  var floor_hit=f.body.get_world_3d().direct_space_state.intersect_ray(ray)
  assert(not floor_hit.is_empty())
  for pair in [[officer.near_mesh,officer.near_skin],[officer.far_mesh,officer.far_skin]]:
   var mesh=pair[0]
   var skin=pair[1]
   var soles={"FootL":INF,"FootR":INF}
   var eye_height=0.
   for surface in mesh.get_surface_count():
    var data=mesh.surface_get_arrays(surface)
    var vertices=data[Mesh.ARRAY_VERTEX]
    var bones=data[Mesh.ARRAY_BONES]
    var weights=data[Mesh.ARRAY_WEIGHTS]
    for j in vertices.size():
     var index=bones[j*4]
     var bone=skin.get_bind_name(index)
     if bone in soles and weights[j*4]>.999:
      var posed=rig.global_transform*rig.get_bone_global_pose(rig.find_bone(bone))*skin.get_bind_pose(index)*vertices[j]
      soles[bone]=minf(soles[bone],posed.y-floor_hit.position.y)
     if mesh.surface_get_material(surface).resource_name=="Iris":
      eye_height=maxf(eye_height,vertices[j].y)
   print("Sole gaps ",soles," iris top ",eye_height)
   assert(absf(eye_height-1.687)<.035)
   for gap in soles.values():assert(absf(gap)<.03)
 assert(g.target==f.title)
 g.interact()
 assert(g.state.stage==1)
 g.screen("")
 g.state.stage=2
 var coins=g.state.coins
 g.interact()
 assert(g.state.stage==3 and g.state["pass"] and g.state.coins==coins+15)
 g.screen("")
 var hp=g.you.hp
 f.angry=true
 f.wait=0.
 var actions={}
 for i in 48:
  await process_frame
  actions[f.rig.state]=true
  assert(rig.get_bone_global_pose(rig.find_bone("Sword")).is_finite())
 print("Vey ",actions," damage ",hp-g.you.hp)
 assert(actions.has("Attack") and g.you.hp<hp)
 f.hp=0.
 g.society.incident(f)
 for i in 12:await process_frame
 assert(f.rig.state=="Knockdown")
 g.society.revive(f)
 for i in 3:await process_frame
 assert(f.hp==100 and f.rig.state!="Knockdown")
 print("Vey passed")
 quit()
