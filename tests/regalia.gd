extends SceneTree
# Begin at Hall, enter a new save and stage only the campaign prerequisite.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 3:await process_frame
 var menu=current_scene.get_node("Interface/Menu")
 menu._launch(1,-1)
 for i in 5:await process_frame
 var g=menu.game
 g.screen("")
 var actor=g.you
 var traveler=actor.rig.get_node("Pathfinder")
 var capsule=actor.body.get_child(0)
 g.state.stage=13
 g.state.charter=8
 g.story.use(g.story.compact.IVEN)
 assert(g.menu=="coronation")
 assert(g.story.choice(KEY_E))
 assert(g.story.crowned() and g.menu=="proclaimed")
 var suit=actor.plate
 var king=suit.model.get_node("Regalia")
 assert(king.rig==suit.bones and king.rig.get_bone_count()==23)
 assert(king.close==traveler.close and king.far==traveler.far)
 assert(king.display.skin==traveler.display.skin and king.expression==traveler.expression)
 assert(king.display.get_blend_shape_count()==2)
 for i in traveler.rig.get_bone_count():
  var id=king.ids[traveler.rig.get_bone_name(i)]
  assert(king.rig.get_bone_global_rest(id).is_equal_approx(traveler.rig.get_bone_global_rest(i)))
 assert(king.lining!=null and king.lining.cull_mode==BaseMaterial3D.CULL_DISABLED)
 var triangles=[]
 for pair in king.fittings:
  var mesh=pair[0]
  var skin=pair[1]
  king.dress(pair==king.fittings[1])
  var cloth=-1
  for j in mesh.get_surface_count():
   if mesh.surface_get_material(j).resource_name=="Bias lining":cloth=j
  assert(cloth>=0 and king.fitting.get_active_material(cloth)==king.lining)
  var count=0
  for i in skin.get_bind_count():
   var bone=king.rig.find_bone(skin.get_bind_name(i))
   assert(bone>=0)
   assert((king.rig.get_bone_global_rest(bone)*skin.get_bind_pose(i)).is_equal_approx(Transform3D.IDENTITY))
  for i in mesh.get_surface_count():
   count+=mesh.surface_get_array_index_len(i)/3
   var weights=mesh.surface_get_arrays(i)[Mesh.ARRAY_WEIGHTS]
   for j in range(0,weights.size(),4):
    assert(absf(weights[j]+weights[j+1]+weights[j+2]+weights[j+3]-1.)<.001)
  triangles.append(count)
 print("Armor triangles ",triangles)
 assert(triangles[1]<triangles[0]*.5)
 g.story.choice(KEY_E)
 g.story.choice(KEY_1)
 g.screen("")
 for i in 2:await process_frame
 assert(menu.page=="ending")
 menu._resume()
 g.story.shift(Vector3(-10,.07,43),PI)
 g.time=1.17
 g.zoom=1.35
 var blink=0.
 var effort=0.
 var states={}
 var swing=0.
 var close=false
 var far=false
 for i in 163:
  match i:
   10:g.zoom=3.92;g.touch_move=Vector3.FORWARD;g.touch_run=true
   27:g.touch_move=Vector3.RIGHT
   41:g.touch_move=Vector3.LEFT
   52:g.touch_move=Vector3.ZERO;g.touch_run=false
   57:g.roll()
   82:g.zoom=1.35;g.touch_guard=true
   95:g.touch_guard=false;g.strike()
  await process_frame
  states[suit.clip]=true
  assert(king.is_visible_in_tree() and not traveler.is_visible_in_tree())
  assert(actor.body.get_child(0)==capsule)
  if king.display.mesh==king.close:
   close=true
   assert(king.fitting.mesh==king.fittings[0][0])
   blink=maxf(blink,king.display.get_blend_shape_value(0))
   effort=maxf(effort,king.display.get_blend_shape_value(1))
  else:
   far=true
   assert(king.fitting.mesh==king.fittings[1][0])
  for id in 23:assert(king.rig.get_bone_global_pose(id).is_finite())
  swing=maxf(swing,king.angles[2].length())
 print(states," blink ",blink," effort ",effort," braid ",swing)
 assert(states.has("Attack") and states.has("Guard") and states.has("Run") and states.has("Dodge"))
 assert(close and far and blink>.5 and effort>.4 and swing>.1)
 for back in [true,false]:
  g.story.items()
  assert(g.story.choice(KEY_1))
  await process_frame
  assert(traveler.is_visible_in_tree()==back and king.is_visible_in_tree()!=back)
  assert(actor.plate==suit)
 print("Royal transfer, pose and cloak toggle passed")
 quit()
