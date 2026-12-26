extends SceneTree
# Staged campaign states, real interactions. Do not register protected story
# contacts for civilian combat merely to change their appearance.
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-") or FileAccess.file_exists("user://vesper-1.cfg"):
  quit(2)
  return
 seed(137)
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 4:await process_frame
 var menu=current_scene.get_node("Interface/Menu")
 for page in ["title","new"]:
  if menu.page!=page:
   quit(1)
   return
  for down in [true,false]:
   var ev=InputEventKey.new()
   ev.keycode=KEY_ENTER
   ev.pressed=down
   root.push_input(ev,true)
  for i in 6:await process_frame
 var g=menu.game
 for row in [["Ilan • innkeeper",3],["Nefra • keeper of ink",4],["Teren • glassblower",7]]:
  var name=row[0]
  var f=g.story.people[name]
  g.screen("")
  g.state.stage=row[1]
  g.time=11.
  g.story.shift(f.home+Vector3(-.39,.04,.98).rotated(Vector3.UP,-.45),-.45)
  g.climate.set_conditions(13.,0,1)
  g.zoom=3.92 if "--chase" in OS.get_cmdline_user_args() else 1.42
  g.update_cam()
  for i in 10:await process_frame
  print(name," focus ",g.target," protected ",not f.has("ward"))
  if g.target!=name or f.has("ward") or g.society.roll.has(name) or g.story.hostile(f):
   quit(1)
   return
  if "--baseline" not in OS.get_cmdline_user_args() and (not f.has("host") or f.rig.state!="Talk"):
   quit(1)
   return
  var t=g.time
  g.interact()
  for i in 4:await process_frame
  if g.panel=="" or (row[1]==3 and g.state.letters!=1) or (row[1]==4 and g.menu!="names") or (row[1]==7 and not g.state.forge):
   print("Interaction failed ",g.menu," ",g.panel)
   quit(1)
   return
  if "--baseline" not in OS.get_cmdline_user_args():
   var face
   for child in f.rig.rig.get_children():
    if child.name.begins_with("Face"):face=child
   if not face or face.mesh!=face.near_mesh or face.line_time<=0. or g.time!=t:
    print("Dialogue lost close speaker ",face," ",g.time-t)
    quit(1)
    return
   if row[1]==4 and "--film" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
    for i in 72:
     await process_frame
     await RenderingServer.frame_post_draw
     root.get_texture().get_image().save_png(dir+"/speech%03d.png"%i)
   var clock=face.line_time
   paused=true
   for i in 4:await process_frame
   if face.line_time!=clock:
    quit(1)
    return
   paused=false
   for i in 3:await process_frame
   if face.line_time<=clock or g.time!=t:
    quit(1)
    return
  if DisplayServer.get_name()!="headless":
   root.get_texture().get_image().save_png(dir+"/"+name.split(" ")[0]+".png")
 print("PASS protected story hosts, letter, archive choice and glass forge")
 quit()
