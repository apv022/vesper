extends SceneTree
# Matched blink inspections plus a staged turn with the real game rig.
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 var g=current_scene
 g.screen("")
 g.climate.set_conditions(15.,0)
 g.story.shift(Vector3(0.,.1,14.5))
 g.set_physics_process(false)
 g.hud.hide()
 g.you.rig.hide()
 var seen=[]
 var render=DisplayServer.get_name()!="headless"
 for f in g.society.roll.values():
  var part
  for child in f.rig.rig.get_children():
   if str(child.name).begins_with("Face"):part=child
  if not part or part.study in seen:continue
  if part.study in ["Tavi","Sela"] and part.study!=f.title:continue
  seen.append(part.study)
  var old=f.body.position
  f.body.position=Vector3(0,0,14.5)
  f.body.rotation.y=0.
  f.rig.show()
  f.rig.play_clip("Idle")
  f.rig.player.advance(.32)
  var center=f.body.position+Vector3.UP*1.645*f.rig.visual.scale.y
  g.cam.position=center+Vector3(.07,.041,.417)
  g.cam.look_at(center)
  g.cam.fov=41.
  g.time=11.29-part.phase
  for frame in 3:await process_frame
  assert(part.mesh==part.near_mesh)
  assert(part.get_blend_shape_count()==4)
  assert(part.far_mesh.get_blend_shape_count()==0)
  for i in 4:assert(part.mesh.get_blend_shape_name(i)==["Blink","Speak","Breeze","Bound"][i])
  assert(part.get_blend_shape_value(0)<.01)
  if render:root.get_texture().get_image().save_png(dir+"/"+part.study+"Open.png")
  g.time=11.6-part.phase
  for frame in 2:await process_frame
  assert(part.get_blend_shape_value(0)>.98)
  if render:root.get_texture().get_image().save_png(dir+"/"+part.study+"Shut.png")
  f.rig.state="Talk"
  var peak=0.
  var voice=0.
  var closures=0
  for i in 48:
   var yaw=.6*sin(float(i)*TAU/48)
   f.body.rotation.y=yaw
   g.time=20.95-part.phase+i/30.
   part.animate(g.time)
   peak=maxf(peak,absf(part.get_blend_shape_value(2)))
   voice=maxf(voice,part.get_blend_shape_value(1))
   if part.get_blend_shape_value(0)>.95:closures+=1
   if render and part.study=="Sela" and "--portraits-only" not in OS.get_cmdline_user_args():
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(dir+"/turn%02d.png"%i)
  print(part.study," peak sway ",peak," voice ",voice," shut frames ",closures)
  assert(peak>.05 and peak<1. and voice>.1 and closures>0)
  var before=part.wave
  f.body.rotation.y+=1.5
  part.animate(g.time)
  assert(before==part.wave)
  f.rig.state="Knockdown"
  part.animate(g.time+.04)
  assert(part.get_blend_shape_value(0)==1. and part.get_blend_shape_value(1)==0.)
  f.rig.hide()
  f.body.position=old
 assert(seen.size()==5)
 print("PASS eyelids, speech, motion, pause, knockdown and street budget")
 quit()
