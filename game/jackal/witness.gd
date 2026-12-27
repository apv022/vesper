extends Node3D
# Market residents keep walking their own routes. Stage the shot relative
# to the witness, and leave the usual conversation visible in tight crowds.
var g
var actor
var arm
var elbow
var wrist
var clay
var lift=0.
var previous
var lens
var shown
var angle
var elapsed=0.
var line=""
var porter

func begin(game,contact):
 g=game
 var witness=g.society.roll[contact]
 actor=witness.rig
 porter=g.menu=="porter"
 var hand="L" if porter else "R"
 arm=actor.rig.find_bone("Arm"+hand)
 elbow=actor.rig.find_bone("Forearm"+hand)
 wrist=actor.rig.find_bone("Hand"+hand)
 var origin=witness.body.global_position
 var scale_y=actor.visual.scale.y
 var aim=origin+Vector3.UP*1.435*scale_y
 var side=1. if porter else -1.
 var view=(g.you.body.global_position-origin).slide(Vector3.UP).normalized()
 if view.length_squared()<.5:view=Vector3.FORWARD
 var eye
 for turn in [.24*side,0.,-.4*side,1.2*side,-1.2*side]:
  var dir=view.rotated(Vector3.UP,turn)
  var pos=origin+Vector3.UP*1.59*scale_y+dir*1.29
  var query=PhysicsRayQueryParameters3D.create(aim,pos+dir*.22,3,[witness.body.get_rid(),g.you.body.get_rid()])
  if not g.get_world_3d().direct_space_state.intersect_ray(query).is_empty():continue
  # Also protect the hand and hair at the sides of the shot.
  var lateral=dir.cross(Vector3.UP).normalized()
  query.from=aim+lateral*.28*side
  if not g.get_world_3d().direct_space_state.intersect_ray(query).is_empty():continue
  query.from=origin+Vector3.UP*1.69*scale_y
  if not g.get_world_3d().direct_space_state.intersect_ray(query).is_empty():continue
  eye=pos
  break
 if eye==null:
  queue_free()
  return
 g.add_child(self)
 g.hud.portrait=self
 lens=g.cam.fov
 previous=g.cam.transform
 shown=g.you.rig.visible
 g.you.rig.hide()
 angle=actor.visual.rotation.y
 var ray=eye-origin
 actor.visual.rotation.y=atan2(ray.x,ray.z)-witness.body.rotation.y-.14*side
 actor.play_clip("Talk")
 actor.state="Talk"
 actor.player.advance(.22 if porter else .62)
 g.cam.fov=44.
 g.cam.global_position=eye
 g.cam.look_at(aim+ray.cross(Vector3.UP).normalized()*.16*side,Vector3.UP)
 var bounce=OmniLight3D.new()
 add_child(bounce)
 bounce.global_position=eye+Vector3.UP*.28+g.cam.global_basis.x*.47*side
 bounce.omni_range=2.7
 bounce.light_color=Color("ffdfb3")
 bounce.light_energy=.7
 if not porter:make_tablet()

func leave():
 g.hud.portrait=null
 g.cam.fov=lens
 g.cam.transform=previous
 g.you.rig.visible=shown
 actor.visual.rotation.y=angle
 actor.player.seek(actor.player.current_animation_position,true)
 queue_free()

func _process(dt):
 if is_queued_for_deletion():return
 if line!=g.panel:
  line=g.panel
  elapsed=0.
 elapsed+=dt
 actor.player.advance(dt)
 var side=1. if porter else -1.
 var choosing=g.menu!=""
 var beat=smoothstep(.12,.59,elapsed)*(1.-smoothstep(.74,1.42,elapsed))
 # The scribe reads down the two impressions before meeting the player's gaze.
 var read=(1.-smoothstep(.63,1.29,elapsed)) if choosing and not porter else 0.
 var nod=(.16 if not choosing else -.035 if porter else .06)*beat+.21*read
 var turn=.13*side*(1.-beat)-read*(.24+.10*smoothstep(.21,.62,elapsed))
 var rest=actor.rig.get_bone_pose_rotation(actor.head_index)
 actor.rig.set_bone_pose_rotation(actor.head_index,Quaternion.from_euler(Vector3(nod,turn,.024*sin(2.*elapsed)))*rest)
 if wrist<0 or arm<0 or elbow<0:return
 if choosing:
  lift=smoothstep(.02,.32,elapsed)*(1.-.16*smoothstep(2.6,4.1,elapsed))
 else:
  lift=move_toward(lift,0.,dt*.91)
 # Mirror the same palm-up motion on opposite sides of the countershot.
 var pose=actor.rig
 var tilt=.025*sin(elapsed*3.1)
 for pair in [[arm,Vector3(-1.09+tilt,-.19*side,.14*side)],[elbow,Vector3(-1.63,.08*side,-.06*side)],[wrist,Vector3(-.09,-1.25*side,.1*side)]]:
  var q=pose.get_bone_pose_rotation(pair[0])
  pose.set_bone_pose_rotation(pair[0],q.slerp(Quaternion.from_euler(pair[1]),lift))
 if clay:
  var hand=pose.global_transform*pose.get_bone_global_pose(wrist)
  var frame=g.cam.global_basis
  clay.global_position=hand*Vector3(.045,-.071,.002)+frame.z*.045-frame.y*.012
  clay.global_basis=frame*Basis.from_euler(Vector3(-.14+tilt,.19,-.115+tilt))

func make_tablet():
 # A rolled edge around a soft slab. The two recessed thumb marks share
 # the same surface as the ruling lines, so raking light catches the rims.
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 const W=36
 const H=42
 for j in H+1:
  for i in W+1:
   var uv=Vector2(float(i)/W,float(j)/H)
   var p=(uv-Vector2(.5,.5))*Vector2(.142,.158)
   var edge=(p.abs()-Vector2(.055,.064)).max(Vector2.ZERO).length()
   var roll=smoothstep(.003,.022,edge)
   var y=absf(p.y)-.031
   var radius=Vector2((p.x-.035)*1.26,y).length()
   var mark=1.-smoothstep(.009,.019,radius)
   var furrow=1.-smoothstep(.0008,.0037,minf(absf(p.y),absf(absf(p.y)-.059)))
   if absf(p.x)>.062:furrow=0.
   var notch=1.-smoothstep(.001,.004,absf(p.x+.034+.25*y))
   if absf(y)>.012:notch=0.
   var stamp=maxf(furrow,notch)
   var ink=.33*roll+.5*mark+.56*stamp
   st.set_color(Color("ffc28f").lerp(Color("462313"),ink))
   st.set_uv(uv*.28)
   st.add_vertex(Vector3(p.x*(1.-roll*.051),p.y*(1.-roll*.045),.011-.021*roll-.006*mark-.003*stamp))
   if i and j:
    var k=j*(W+1)+i
    for index in [k-W-2,k-1,k,k-W-2,k,k-W-1]:st.add_index(index)
 st.generate_normals()
 var earth=StandardMaterial3D.new()
 earth.albedo_texture=preload("res://nature/dry_mud_field_001_Diffuse.jpg")
 earth.vertex_color_use_as_albedo=true
 earth.roughness=.8
 earth.cull_mode=BaseMaterial3D.CULL_DISABLED
 clay=MeshInstance3D.new()
 clay.mesh=st.commit()
 clay.material_override=earth
 clay.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(clay)

func paint(h,view):
 var lines=g.panel.split("\n")
 var width=minf(990.,view.x-56.)
 var height=56.+(lines.size()-1)*29.
 var y=view.y-height-(130. if g.mobile else 32.)
 var x=view.x*.5
 h.panel_rect=Rect2(x-width*.5,y,width,height)
 h._plate(h.panel_rect,true)
 h._label(lines[0],Vector2(x,y+26),28,h.PALE,width-60,0)
 h._stroke(Vector2(x-width*.42,y+46),Vector2(x+width*.42,y+46),h.FAINT)
 for i in range(1,lines.size()):
  var option=g.menu!="" and i>=3
  h._label(lines[i],Vector2(x,y+35+i*29),22,h.GOLD if option else h.PAPER,width-54,0)
