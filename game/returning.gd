extends RefCounted
# Two survivors carry the original pay book. The player may scout ahead,
# turn back, rest or die. The crew waits at the last safe stretch of road.
const Basin=preload("res://saltreach.gd")
const EAST=[Basin.TOMB,Vector2(-456,252),Basin.KILNS,Vector2(-415,173),Basin.EAST,Vector2(-300,104)]
const WEST=[Basin.TOMB,Vector2(-614,324),Basin.FERRY,Vector2(-616,186),Basin.WEST,Vector2(-748,85)]
const POSTS=["The book in the shroud","The mill register","The weir register"]
const NAMES=["First tallyman","Last tallyman","Chain runner","Chain master"]
var g
var c:
 get:return g.story
var s:
 get:return g.state
var crew=[]
var road:
 get:return EAST if s.exodus==1 else WEST
var foes=[]
var moving=false

func ground(q):
 return Vector3(q.x,g.kingdom.height_at(q.x,q.y)+.03,q.y)

func build(game):
 g=game
 for i in 3:
  var q=[Basin.TOMB+Vector2(-3,2),EAST.back()+Vector2(-5,-4),WEST.back()+Vector2(-5,-4)][i]
  c.brine.spot(POSTS[i],ground(q))
 for i in 2:
  var person=preload("res://marketfolk/citizen.gd").new()
  g.add_child(person)
  person.setup("Merchant" if i==0 else "Mason","Mason" if i==0 else "Priest","None")
  person.player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
  person.player.advance(.29*i)
  crew.append(person)
 for i in 4:
  var path=EAST if i<2 else WEST
  # Stand on the shoulder so passing travellers can use either road.
  var p=ground(path[1+2*(i%2)]+[Vector2(0,3.4),Vector2(-3.8,0),Vector2(3.4,-1.9),Vector2(3.6,0)][i])
  var f=g.actor("Homunculus",p,NAMES[i],PI)
  f.brine=true;f.tally=i;f.hp=162+80*(i%2)
  if i%2:g.armour(f,false)
  foes.append(f)

func sync():
 s.merge({"exodus":0,"leg":1,"column":Basin.TOMB,"tribute":[],"shelter":""})
 show_crew(0.,false)

func active():
 return s.brine==11 and s.shelter==""

func hostile(f):
 return active() and s.exodus==1+int(f.tally/2) and s.leg==1+2*(f.tally%2) and f.tally not in s.tribute

func threat():
 if s.exodus==0 or s.leg not in [1,3]:return null
 var f=foes[(s.exodus-1)*2+int(s.leg/2)]
 return f if f.hp>0 and hostile(f) else null

func goal():
 if s.exodus==0:return ["Sleepers",c.points[POSTS[0]]]
 if s.leg==road.size():return [POSTS[s.exodus],c.points[POSTS[s.exodus]]]
 var p=ground(s.column)
 if p.distance_to(c.pos)>12:return ["Return to the crew",p]
 var f=threat()
 if f and p.distance_to(f.body.position)<17:return [f.title,f.body.position]
 return ["Escort   ·   %d / 5"%s.leg,ground(road[s.leg])]

func journal():
 if s.exodus==0:
  c.page("Names for the living","At Sleepers two sailors have found the original pay book.\nThey need safe passage to a guild. Find the shrouded book.")
 else:
  c.page("Names for the living",("Take the book west through Wreck Bay to Ash Weir." if s.exodus==2 else "Cross Whitekiln to Saffron Ford.")+"\nStay within twelve metres. The crew waits if you leave.\nDefeat the toll keepers or speak at a roadblock to pay.\nSign the register at the north-west edge of the square.\nSafe stretches   ·   %d / 5"%[s.leg-1])

func show_crew(dt,walk):
 var p=ground(s.column)
 var seen=active() and p.distance_squared_to(c.pos)<1024
 var heading=s.column.direction_to(road[mini(5,s.leg)]) if s.exodus>0 else Vector2.UP
 if heading.is_zero_approx():heading=Vector2.UP
 for i in 2:
  var person=crew[i]
  person.visible=seen
  if not seen:continue
  person.position=ground(s.column+heading.orthogonal()*(.83 if i==0 else -.83))
  person.rotation.y=lerp_angle(person.rotation.y,atan2(heading.x,heading.y),1.-exp(-10.*dt))
  var clip="Run" if walk else ("Look" if i==0 else "Rest")
  if person.player.current_animation!=clip:person.play_clip(clip,1.08 if walk else 1.)
  person.player.advance(dt)

func tick(dt):
 if not active():return
 var p=ground(s.column)
 moving=false
 if s.exodus>0 and s.leg<road.size() and p.distance_to(c.pos)<12.:
  var f=threat()
  if f and f.body.position.distance_to(p)<14.:
   c.points["Settle the toll"]=p
  else:
   c.points.erase("Settle the toll")
   s.column=s.column.move_toward(road[s.leg],dt*3.12)
   moving=true
   if s.column==road[s.leg]:
    s.leg+=1
    if s.leg in [3,6]:s.camp=ground(s.column)
    g.say("Sign the register" if s.leg==6 else "Road clear   ·   %d / 5"%(s.leg-1))
    g.write_save()
 show_crew(dt,moving)

func use(t):
 if t=="Settle the toll":
  if threat():
   c.page("The price of passage","“We were promised twelve copper when the lift went quiet.”\n1   Pay twelve copper     2   Refuse","tribute")
  return true
 if t not in POSTS:return false
 if not active():
  c.page(t,"The names are entered at "+s.shelter+"." if s.shelter!="" else "A clean sheet waits for the judgment at Whitekiln.")
 elif t==POSTS[0] and s.exodus==0:
  c.page("Names for the living","“I’m Leda’s sister. I found the book under my own stone.\nTake us to the mill to print it or put us under the weir’s oath.\nWalk with us. At a blockade use the crew to pay, or fight.”\n1   Publish at Saffron Ford     2   Seek shelter at Ash Weir","asylum")
 elif s.leg==6 and t==POSTS[s.exodus]:
  var east=s.exodus==1
  s.shelter="Saffron Ford" if east else "Ash Weir"
  var ward="Ford guild" if east else "Weir guild"
  s.standing[ward]=s.standing.get(ward,0)+3
  if east:s.coins+=25
  else:s.bread+=8;s.draught=true
  show_crew(0.,false)
  c.page(s.shelter,"The press rolls. Leda’s sister inks her living name beneath\nthe notice of her death. The guild pays out the arrears.\n25 copper   ·   Ford standing +3" if east else "Oss sets a stone on the book and lowers it into the weir.\nBoth sailors sign the watch roll under names of their choosing.\n8 bread and a draught   ·   Weir standing +3")
 else:journal()
 return true

func choice(k):
 if k not in [KEY_1,KEY_2]:return false
 if g.menu=="asylum":
  s.exodus=1 if k==KEY_1 else 2
  s.camp=ground(s.column)
  journal()
 elif g.menu=="tribute":
  var f=threat()
  if k==KEY_1 and f and s.coins>=12:
   s.coins-=12;s.tribute.append(f.tally);f.attack=-1.
   c.points.erase("Settle the toll")
   c.page("The old chain","A knife cuts the rope across the road. The crew moves on.")
  else:
   g.screen("")
   if k==KEY_1:g.say("Twelve copper needed")
 else:return false
 g.write_save()
 return true
