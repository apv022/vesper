extends SceneTree
# Verify both detail presets retain the original mapped material through Hall.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 4:await process_frame
 var hall=current_scene.get_node("Interface/Menu")
 if hall.latest!=-1:
  quit(2)
  return
 hall._launch(1,-1)
 for i in 8:await process_frame
 var g=hall.game
 var mat=g.kingdom.ground
 var keys=["track","loam","crag","track_n","loam_n","crag_n","track_arm","loam_arm","crag_arm","silt","silt_n","moss","roads"]
 var maps={}
 for key in keys:maps[key]=mat.get_shader_parameter(key)
 var ok=true
 var paving=g.city.mats.road
 var stone=paving.get_shader_parameter("stone")
 var relief=paving.get_shader_parameter("relief")
 var gate=g.city.gate_columns
 var finishes=g.city.finishes
 var paint={}
 for finish in finishes:
  var key="paint" if finish.shader.resource_path.contains("fresco") else "base"
  paint[finish]=[key,finish.get_shader_parameter(key)]
 ok=gate.size()==1 and finishes.size()>1
 for preset in [2,1,2,1]:
  hall.choices[0]=preset
  hall._apply()
  await process_frame
  ok=ok and paving==g.city.mats.road and paving.shader.resource_path.ends_with("_low.gdshader")==(preset==1)
  ok=ok and stone!=null and stone==paving.get_shader_parameter("stone") and relief!=null and relief==paving.get_shader_parameter("relief")
  if gate.size()==1:
   var wanted=g.city.shapes.saltLow if preset==1 else g.city.shapes.saltReed
   ok=ok and gate[0].mesh==wanted
  for finish in finishes:
   ok=ok and finish.shader==finishes[finish][int(preset==1)] and paint[finish][1]!=null and finish.get_shader_parameter(paint[finish][0])==paint[finish][1]
  for key in keys:
   if not maps[key] or mat.get_shader_parameter(key)!=maps[key]:
    push_error("Terrain mapping lost "+key)
    ok=false
  ok=ok and mat.get_shader_parameter("economy")==bool(preset==1)
  print("Terrain preset ",preset," retained ",maps.size()," maps ",ok)
 var brine=g.story.brine
 for i in 3:
  var cage=brine.cages[i]
  var base=cage.position
  var bars=cage.get_child(0)
  var caps=cage.get_child(1)
  ok=ok and bars.multimesh.instance_count==9 and caps.multimesh.instance_count==2
  g.state.unlocked=[i]
  brine.sync()
  for j in 3:
   var delta=brine.cages[j].position.y-base.y
   ok=ok and is_equal_approx(delta,4.5 if i==j else 0.)
   ok=ok and brine.crews[j*2].visible==(i!=j) and brine.crews[j*2+1].visible==(i!=j)
  g.state.unlocked=[]
  brine.sync()
 print("Independent lift, both crews, all locks ",ok)
 quit(0 if ok else 1)
