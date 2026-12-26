extends Node3D
# This shot owns only presentation while the choice pauses world physics.
# Use the resident's live rig so the same build, hair, blink and speech apply.
var g
var olin
var actor
var pose
var lens
var camera_pose
var seal
var shown
var facing
var elapsed=0.
var line=""
var arm
var elbow
var wrist
var neck

func begin(game):
 g=game
 olin=g.society.roll.Olin
 actor=olin.rig
 pose=actor.rig
 g.add_child(self)
 g.hud.portrait=self
 lens=g.cam.fov
 camera_pose=g.cam.transform
 shown=g.you.rig.visible
 facing=actor.visual.rotation.y
 g.you.rig.hide()
 actor.visual.rotation.y=-1.02-olin.body.rotation.y
 arm=pose.find_bone("ArmL")
 elbow=pose.find_bone("ForearmL")
 wrist=pose.find_bone("HandL")
 neck=pose.find_bone("Head")
 actor.play_clip("Talk")
 actor.state="Talk"
 actor.player.advance(.19)
 var p=olin.body.global_position
 var scale_y=actor.visual.scale.y
 g.cam.fov=47.
 g.cam.global_position=p+Vector3(-1.09,1.62*scale_y,.61)
 g.cam.look_at(p+Vector3(.04,1.405*scale_y,.074))
 var bounce=OmniLight3D.new()
 add_child(bounce)
 bounce.global_position=p+Vector3(-.68,1.93,1.)
 bounce.light_color=Color("ffe2b9")
 bounce.light_energy=.83
 bounce.omni_range=2.6
 make_seal()
 _process(0.)

func leave():
 g.hud.portrait=null
 g.cam.fov=lens
 g.you.rig.visible=shown
 actor.visual.rotation.y=facing
 actor.player.seek(actor.player.current_animation_position,true)
 g.cam.transform=camera_pose
 queue_free()

func _process(dt):
 if is_queued_for_deletion():return
 if line!=g.panel:
  line=g.panel
  elapsed=0.
 elapsed+=dt
 actor.player.advance(dt)
 var ruling=g.state.get("pilot","")
 var t=elapsed
 # Offer the seal, then draw the elbow in. A short nod for the pilots,
 # a held downward glance for the watch. Keep breathing after each beat.
 var offer=smoothstep(0.,.64,t)*(1.-smoothstep(2.9,4.6,t)) if ruling=="" else 1.-smoothstep(0.,1.27,t)
 var beat=smoothstep(.15,.69,t)*(1.-smoothstep(.73,1.56 if ruling!="crown" else 3.3,t))
 var down=.065 if ruling=="" else .19 if ruling=="guild" else .28
 var head=Quaternion.from_euler(Vector3(.035+down*beat,.07-.11*beat if ruling!="guild" else .12,.034*sin(2.*t)))
 pose.set_bone_pose_rotation(neck,head*pose.get_bone_pose_rotation(neck))
 pose.set_bone_pose_rotation(arm,pose.get_bone_pose_rotation(arm).slerp(Quaternion.from_euler(Vector3(-1.17,-.26,.09)),offer))
 pose.set_bone_pose_rotation(elbow,pose.get_bone_pose_rotation(elbow).slerp(Quaternion.from_euler(Vector3(-1.6,.07,-.06)),offer))
 pose.set_bone_pose_rotation(wrist,pose.get_bone_pose_rotation(wrist).slerp(Quaternion.from_euler(Vector3(-.08,-1.24,.12)),offer))

 # A short length of brass chain hangs from the royal stamp.
 seal.visible=offer>.28
 if seal.visible:
  var hand=pose.global_transform*pose.get_bone_global_pose(wrist)
  seal.global_position=hand*Vector3(-.045,-.071,.002)
  seal.global_rotation=Vector3(-.15,-1.09,.078*sin(6.*elapsed))

func make_seal():
 seal=Node3D.new()
 add_child(seal)
 var gold=StandardMaterial3D.new()
 gold.albedo_color=Color("fad578")
 gold.metallic=.48
 gold.roughness=.35
 var wax=StandardMaterial3D.new()
 wax.albedo_color=Color("8f1e11")
 var disc=CylinderMesh.new()
 disc.top_radius=.031
 disc.bottom_radius=.032
 disc.height=.008
 disc.radial_segments=20
 disc.rings=1
 part(disc,wax,Vector3.ZERO,Vector3(PI*.5,0,0))
 var rim=ring(.031,.003)
 part(rim,gold,Vector3(0,0,.004),Vector3(PI*.5,0,0))
 var eye=part(ring(.016,.0027),gold,Vector3(0,0,.005),Vector3(PI*.5,0,0))
 eye.scale.z=.57
 var pupil=part(disc,gold,Vector3(0,0,.006),Vector3(PI*.5,0,0))
 pupil.scale=Vector3(.16,.75,.16)
 var link=ring(.011,.0024)
 for i in 5:
  var piece=part(link,gold,Vector3(.004*sin(i*.8),-.038-.015*i,.003),Vector3(PI*.5,.83 if i%2 else -.25,0))
  piece.scale.x=.73

func ring(radius,wire):
 var torus=TorusMesh.new()
 torus.inner_radius=radius-wire
 torus.outer_radius=radius+wire
 torus.rings=18
 torus.ring_segments=6
 return torus

func part(mesh,material,p,angles):
 var piece=MeshInstance3D.new()
 piece.mesh=mesh
 piece.material_override=material
 piece.position=p
 piece.rotation=angles
 seal.add_child(piece)
 return piece

func paint(h,view):
 var lines=g.panel.split("\n")
 var choice=g.menu=="pilot"
 var w=minf(1040.,view.x-70.)
 var x=view.x*.5
 var height=196. if choice else 174.
 var y=view.y-(127. if g.mobile else 34.)-height
 h.panel_rect=Rect2(x-w*.5,y,w,height)
 h._plate(h.panel_rect,true)
 h._label("O L I N    •    W E S T   F E R R Y",Vector2(x,y+19),16,h.GOLD,w-60,0)
 h._label(lines[0],Vector2(x,y+49),30,h.PALE,w-60,0)
 for i in range(1,3 if choice else lines.size()-1):
  h._label(lines[i],Vector2(x,y+52+i*29),23,h.PAPER,w-60,0)
 if choice:
  h._stroke(Vector2(x-w*.46,y+132),Vector2(x+w*.46,y+132),h.FAINT)
  for i in 2:
   var parts=lines[i+3].split("   ·   ")
   var center=x+w*(i-.5)*.5
   h._label(parts[0],Vector2(center,y+151),23,h.PALE,w*.46,0)
   h._label(parts[1],Vector2(center,y+177),20,h.PAPER,w*.46,0)
  h._lozenge(Vector2(x,y+162),4,7,h.GOLD)
 elif not g.mobile:
  h._label(lines[-1],Vector2(x,view.y-17),20,h.PALE,w,5)
