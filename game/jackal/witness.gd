extends Node3D
# Market residents keep walking their own routes. Stage the shot relative
# to the witness, and leave the usual conversation visible in tight crowds.
var g
var actor
var face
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
 var origin=witness.body.global_position
 var scale_y=actor.visual.scale.y
 var aim=origin+Vector3.UP*1.40*scale_y
 var side=1. if porter else -1.
 var view=(g.you.body.global_position-origin).slide(Vector3.UP).normalized()
 if view.length_squared()<.5:view=Vector3.FORWARD
 var eye
 for turn in [.24*side,0.,-.4*side,1.2*side,-1.2*side]:
  var dir=view.rotated(Vector3.UP,turn)
  var pos=origin+Vector3.UP*1.59*scale_y+dir*1.36
  var query=PhysicsRayQueryParameters3D.create(aim,pos+dir*.22,3,[witness.body.get_rid(),g.you.body.get_rid()])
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
 g.cam.look_at(aim+ray.cross(Vector3.UP).normalized()*.13*side,Vector3.UP)
 var bounce=OmniLight3D.new()
 add_child(bounce)
 bounce.global_position=eye+Vector3.UP*.28+g.cam.global_basis.x*.47*side
 bounce.omni_range=2.7
 bounce.light_color=Color("ffdfb3")
 bounce.light_energy=.7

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
 var beat=smoothstep(.16,.62,elapsed)*(1.-smoothstep(.76,1.41,elapsed))
 var nod=.13 if g.menu=="" else -.045 if porter else .075
 var turn=.11 if porter else -.095
 var rest=actor.rig.get_bone_pose_rotation(actor.head_index)
 actor.rig.set_bone_pose_rotation(actor.head_index,Quaternion.from_euler(Vector3(nod*beat,turn*(1.-beat),.027*sin(2.*elapsed)))*rest)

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
