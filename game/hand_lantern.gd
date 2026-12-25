extends Node3D
# The handle hangs from the authored left grip. Keep gravity in world
# space so wrist roll doesn't turn the fuel bowl upside down.
var spring=Vector2.ZERO
var velocity=Vector2.ZERO
var light=OmniLight3D.new()
var housing=Node3D.new()

func ring(y,r,h,rim,material):
 var m=CylinderMesh.new()
 m.radial_segments=8;m.rings=0;m.height=h
 m.top_radius=rim;m.bottom_radius=r
 var part=MeshInstance3D.new()
 part.mesh=m;part.material_override=material;part.position.y=y;part.cast_shadow=0
 housing.add_child(part)

func build(f,city):
 f.rig.socket("GripL").add_child(self)
 add_child(housing)
 ring(-.042,.011,.084,.011,city.mats.iron)
 ring(-.096,.12,.07,.035,city.mats.iron)
 ring(-.131,.122,.014,.122,city.mats.gold)
 ring(-.219,.081,.17,.094,city.mats.lit)
 ring(-.308,.105,.023,.114,city.mats.gold)
 ring(-.342,.05,.049,.108,city.mats.iron)
 for j in 4:
  ring(-.217,.009,.17,.009,city.mats.iron)
  housing.get_child(-1).position+=Vector3(.096,0,0).rotated(Vector3.UP,j*PI*.5)
 light.position=Vector3(0,-.213,0)
 light.light_color=Color("ffb767")
 light.omni_range=3.3;light.shadow_enabled=false
 housing.add_child(light)
 hide()

func sway(f,dt,clock,full):
 visible=f.duty=="Lighting the street" and f.hp>0 and f.fear<=0.
 if not visible:return
 var goal=Vector2(-f.body.velocity.z,f.body.velocity.x)*.086
 goal.x+=sin(f.stride)*.063
 dt=minf(dt,.04)
 velocity+=((goal-spring)*76.-velocity*12.)*dt
 spring+=velocity*dt
 housing.global_basis=Basis.from_euler(Vector3(spring.x,0,spring.y))
 light.light_energy=(1.48 if full else .74)+.056*sin(clock*11.)+.023*sin(clock*23.)
