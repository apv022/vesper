extends SceneTree
# A single resident turns to speak, steps away and takes a blow in flight.
# No world simulation or persistent data is needed.
func _initialize():
 var citizen=preload("res://resident.gd").new()
 var body=CharacterBody3D.new()
 root.add_child(body)
 body.add_child(citizen)
 var f={"body":body,"title":"Tavi","ward":0,"job":-1,"hp":100,"hurt":0.,"dodge":-1.,"attack":-1.,"guard":false,"fear":0.,"angry":false,"duty":""}
 citizen.dress(f)
 var peak=0.
 for i in 90:
  body.rotation.y=clampf(i/20.,0.,1.)*.9
  var moving=i>=45 and i<73
  body.velocity=Vector3.FORWARD if moving else Vector3.ZERO
  if i==73:f.hurt=1.
  citizen.animate(f,1./60.,1. if moving else 0.,true)
  peak=maxf(peak,citizen.glance)
  if absf(citizen.facing_lag)>.321 or not citizen.rig.get_bone_global_pose(citizen.head_index).is_finite():
   quit(1)
   return
  if i in [18,44,45,72,73,89]:print(i," ",citizen.state," lag ",citizen.facing_lag," glance ",citizen.glance," blend ",citizen.blend_time)
  if (i in [45,73] and citizen.blend_time<=0.) or (i==72 and citizen.blend_time>0.):
   quit(1)
   return
 quit(0 if peak>.10 and absf(citizen.glance)<.01 and citizen.state=="Flinch" else 1)
