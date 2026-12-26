extends SceneTree

const Pairs=preload("res://shrines.gd").PAIRS
const Gifts=[["Tide","Silver"],["Feather","Harvest"],["Watch","Summer"],["Bolt","Wings"]]
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 var g=current_scene
 var c=g.story
 # A new shrine needs an explicit pantheon review, even if existing rites pass.
 var expected=["Sobek & Thoth","Anubis & Osiris","Horus & Ra","Seth & Isis"]
 if Pairs!=expected or c.shrines.size()!=expected.size():
  push_error("Review the pantheon against the Production Handbook")
  quit(1)
  return
 for i in Pairs.size():
  var t=Pairs[i]
  if not c.points.has(t) or not c.shrines.has(t):
   quit(1)
   return
  var facing=[0.,PI*.5,PI,0.][i]
  c.shift(c.points[t]+Vector3.BACK.rotated(Vector3.UP,facing)*1.36,facing)
  g.climate.set_conditions(10.25,0,1)
  g.time=6
  for j in 8:await process_frame
  if DisplayServer.get_name()!="headless":
   root.get_texture().get_image().save_png(OS.get_environment("XDG_DATA_HOME")+"/rite%d.png"%i)
  if c.focus_at(g.you.body.position,null,2.03)!=t:
   push_error("No interaction at "+t)
   quit(1)
   return
  for j in 2:
   if not c.use(t) or not c.choice(KEY_1+j) or c.blessing()!=Gifts[i][j]:
    quit(1)
    return
  print("PASS ",t," ",Gifts[i])
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 quit(int(current_scene.story.blessing()!="Wings"))
