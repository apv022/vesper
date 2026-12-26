extends SceneTree
# Real campaign, teleport, cross the retention boundary and revisit the shore.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or "--coast-pilot" not in OS.get_cmdline_user_args():
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var bay=g.kingdom.get_node("BayVisuals")
 var town=g.you.body.position
 g.low=true
 g.quality()
 g.screen("")
 var shore=g.story.brine.at(1,-17,0)
 for target in [town,shore,town,shore]:
  g.story.shift(target)
  for i in 5:await process_frame
  var expected=0 if target==town else 11
  var count=0
  for group in bay.get_children():count+=group.get_child_count()
  print("Bay visuals at ",g.cam.position," = ",count)
  if count!=expected or get_nodes_in_group("headland").size()!=9 or get_nodes_in_group("wreck_hulls").size()!=2:
   quit(1)
   return
  for path in ["res://headland/headland_coastal_cliff_01_diff_2k.jpg","res://headland/skerry_coast_rocks_03_diff_1k.jpg","res://lighter/lighter_diff.jpg"]:
   if ResourceLoader.has_cached(path)!=(expected>0):
    push_error("Unexpected cache state for "+path)
    quit(1)
    return
 quit()
