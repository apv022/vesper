extends SceneTree
# Interleaved samples on one process with simulated time independent of the
# host scheduler. The only toggle is viewport occlusion. No actors are hidden.
func ticks():
 if not FileAccess.file_exists("/proc/self/stat"):return 0
 var f=FileAccess.open("/proc/self/stat",FileAccess.READ)
 if not f:return 0
 var parts=f.get_line().rsplit(")",true,1)[-1].strip_edges().split(" ")
 return int(parts[11])+int(parts[12])

func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-") or DisplayServer.get_name()=="headless" or "--market-walls" not in OS.get_cmdline_user_args():
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 var g=current_scene
 var walls=g.kingdom.get_node("MarketWalls")
 g.story.shift(Vector3(0,.1,14.5))
 g.climate.set_conditions(16.,0,1)
 g.time=8;g.tilt=-.15
 print("DEVICE ",RenderingServer.get_video_adapter_name()," ",root.size," ",root.scaling_3d_scale)
 for frame in 6:await process_frame
 print("CORES ",g.city.find_children("*","OccluderInstance3D",true,false).size())
 if not root.use_occlusion_culling:quit(1);return
 walls.set_process(false)
 # Warm both driver paths before timing either one.
 for mode in [true,false]:
  root.use_occlusion_culling=mode
  for frame in 6:await process_frame
 for tag in ["base","cull","cull2","base2","cull3","base3","base4","cull4"]:
  root.use_occlusion_culling=tag.begins_with("cull")
  for frame in 3:await process_frame
  var ms=[]
  var per=[]
  var calls=[]
  var cpu=ticks()
  for frame in 24:
   var then=Time.get_ticks_usec()
   await process_frame
   ms.append((Time.get_ticks_usec()-then)*.001)
   per.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
   calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
  print("SAMPLE ",JSON.stringify([tag,ms,per,calls,ticks()-cpu,Performance.get_monitor(Performance.MEMORY_STATIC)]))
 # Hold the pose and the controller clock for the image check.
 g.process_mode=Node.PROCESS_MODE_DISABLED
 for tag in ["original","optimized"]:
  root.use_occlusion_culling=tag=="optimized"
  for frame in 3:await process_frame
  root.get_texture().get_image().save_png(dir+"/"+tag+".png")
 walls.set_process(true)
 g.process_mode=Node.PROCESS_MODE_PAUSABLE
 g.story.shift(Vector3(-120,.1,120))
 for frame in 4:await process_frame
 if root.use_occlusion_culling:quit(1);return
 print("PASS market exit")
 quit()
