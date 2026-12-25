extends Control
# A north-up reference and a local detail, following the goal + compass pairing
# discussed in https://www.johnnywhiteux.com/mmo-rpg-designs
const BOOK=preload("res://Book.ttf")
const INK=Color("101720")
const GOLD=Color("e7bc76")
const LIGHT=Color("fff0c8")
const TEAL=Color("6ce7d4")
const WATER=Color("26647a")
const BRASS=Color("a17a47")
const STREET=Color("bc955e")
const DOORS=[Vector2(0,-26),Vector2(-10,115),Vector2(-120,130),Vector2(120,28),Vector2(-300,114),Vector2(-522,-98),Vector2(-748,95),Vector2(-522,-116),Vector2(-748,77)]
const ROOMS=["Crimson Palace","Hart’s Rest inn","Archive of Thoth","Orchard workshop","The Measure","Choir loft","Council of Ash","Underworks","Counting house"]
const CENTERS=[300,400,450,500,550,600,650,780,880]
var g
var base=Vector2.ZERO
var scale_map=1.0
var frame=Rect2()
var cooldown=0.
var font_px=16
func setup(game):
 g=game
 visible=false
 z_index=50
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 visibility_changed.connect(queue_redraw)
func _process(dt):
 if is_visible_in_tree():
  cooldown-=dt
  if cooldown<=0:
   cooldown=.09
   queue_redraw()
func inkline(a,b,c,w=1.):
 draw_line(a,b,c,w,true)
func text(p,t,h,c=LIGHT,limit=320.,outline=3):
 var f=BOOK
 var w=f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,h).x
 if w>limit:
  h=maxi(10,floori(h*limit/w))
  w=f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,h).x
 var at=(p+Vector2(-minf(w,limit)*.5,(f.get_ascent(h)-f.get_descent(h))*.5)).round()
 if outline:draw_string_outline(f,at,t,HORIZONTAL_ALIGNMENT_LEFT,limit+3,h,outline,INK)
 draw_string(f,at,t,HORIZONTAL_ALIGNMENT_LEFT,limit+3,h,c)
 draw_string(f,at+Vector2(.65,0),t,HORIZONTAL_ALIGNMENT_LEFT,limit+3,h,c)
func uv(q):
 return base+q*scale_map
func close(v):
 return Vector2(v.x,v.z)
func room(q):
 if q.x<235:return -1
 var n=0
 for i in CENTERS.size():
  if absf(q.x-CENTERS[i])<absf(q.x-CENTERS[n]):n=i
 return n
func pin(q):
 var i=room(q)
 return DOORS[i] if i>=0 else q
func box(x,z,w,d,c):
 draw_rect(Rect2(uv(Vector2(x,z)),Vector2(w,d)*scale_map),c)
func diamond(p,r,c):
 draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r*.78,0),p+Vector2(0,r),p+Vector2(-r*.78,0)]),c)
func icon(p):
 diamond(p,8,INK);diamond(p,6,GOLD);diamond(p,3,INK)
func player(p):
 var d=Vector2(-sin(g.yaw),-cos(g.yaw))
 draw_circle(p,12,INK)
 draw_arc(p,11,0,TAU,28,TEAL,1.35,true)
 var pts=PackedVector2Array([p+d*16,p-d*7+d.orthogonal()*7,p-d*4,p-d*7-d.orthogonal()*7])
 draw_colored_polygon(pts,TEAL)
func target(p):
 var pulse=16+2*sin(Time.get_ticks_msec()*.004)
 draw_arc(p,pulse,0,TAU,32,Color("ffdc84cf"),2,true)
 diamond(p,12,INK);diamond(p,10,Color("ffcc58"));diamond(p,5,Color("843d24"))
func space(area:Rect2,center:Vector2,w,h):
 frame=area
 scale_map=minf(area.size.x/w,area.size.y/h)
 base=area.get_center()-center*scale_map
 draw_rect(area,Color("222f31"))
 draw_rect(area,BRASS,false,1)
func scatter(x,z,num,high):
 for i in num:
  var p=uv(Vector2(x+cos(i*3.88)*sqrt(i)*6,z+sin(i*3.88)*sqrt(i)*4))
  var r=scale_map*(6.7 if high else 3.55)*(1+cos(i*4)*.23)
  if not frame.grow(-r*2).has_point(p):continue
  if not high and absf((p.x-base.x)/scale_map-26)<13:continue
  var a=p+Vector2(-r,0)
  var b=p+Vector2(0,-r*1.65)
  var c=p+Vector2(r,0)
  draw_colored_polygon(PackedVector2Array([a,b,c]),Color("6c6256") if high else Color("3a5443"))
  draw_colored_polygon(PackedVector2Array([b,p,c]),Color("453e3a") if high else Color("203d33"))
  if high:inkline(a.lerp(b,.54),b,Color("ac9a7e"),1.6)
func detail(q):
 return absf(q.x-26)<46 and absf(q.y)<34
func city_layout():
 for x in [-18,34]:
  box(x,-33,36,66,Color("7f6247"))
  box(x+.8,-32.2,34.4,64.4,Color("463c35"))
  for a in [2,26]:
   for z in [-29,-14,4,21]:
    box(x+a,z,7,9,Color("8f7050"))
  for y in [-18,0,18]:
   box(x+3,y-1.6,30,3.2,Color("a88c64"))
  box(x+16,-26,4,53,Color("a88c64"))
 box(-12,22,4,13,STREET)
 box(65,16,7,4,STREET)
 box(18,-33,16,66,WATER)
 for z in [-18,0,18]:
  box(16,z-2.7,20,5.4,Color("d6b17a"))
func world(area,here,goal):
 if pin(here).x< -185 or pin(goal).x< -185:
  marches(area,here,goal)
  return
 space(area,Vector2(-14,0),422.,338.)
 var p=PackedVector2Array()
 for v in [Vector2(-192,-55),Vector2(-120,-37),Vector2(-89,19),Vector2(-142,73),Vector2(-192,48)]:
  p.append(uv(v))
 draw_colored_polygon(p,Color("714736"))
 for i in 4:
  draw_arc(uv(Vector2(-155,14)),(24+i*7)*scale_map,.16,2.75,24,Color("927146"),1.35,true)
 for v in [[-145,-111],[-80,-122],[56,-130],[137,-100],[-154,-57],[160,-25]]:
  scatter(v[0],v[1],23,true)
 for v in [[-156,111],[-50,40],[-42,133],[-89,80],[-51,-19],[84,52],[59,123],[129,83],[128,-27],[46,-56],[-95,-24],[-17,63]]:
  scatter(v[0],v[1],26,false)
 box(18,-167,16,334,WATER)
 for i in range(-153,155,12):
  var c=uv(Vector2(26+3*cos(i),i))
  inkline(c,c+Vector2(0,6),Color("5895a2"))
 draw_set_transform(uv(Vector2(-70,113)),0,Vector2(1,1.28))
 draw_circle(Vector2.ZERO,21*scale_map,WATER)
 draw_set_transform(Vector2.ZERO)
 for route in g.kingdom.routes.slice(0,8):
  var points=PackedVector2Array()
  for v in route:points.append(uv(v))
  draw_polyline(points,Color("32231b"),4.3,true)
  draw_polyline(points,Color("d1ac74"),2.05,true)
 for bridge in [[-70,113,56],[26,105,32],[26,-92,32]]:
  box(bridge[0]-bridge[2]*.5,bridge[1]-2,bridge[2],4,Color("eebd82"))
 city_layout()
 for i in 3:
  inkline(uv(g.kingdom.villages[i]),uv(DOORS[i+1]),STREET,2.)
 inkline(uv(Vector2(-25,-100)),uv(Vector2(-25,-116)),STREET,2.)
 for q in DOORS.slice(0,4):icon(uv(q))
 for title in g.story.shrines:
  if g.story.points.has(title):
   var loc=uv(close(g.story.points[title]))
   draw_circle(loc,4.5,INK)
   draw_circle(loc,3.5,Color("efa17a"),false,1.7,true)
 var arr=[
  [-25,-116,"Temple of Ra",0,-20],[-112,-75,"Thunder Ridge",-17,-26],
  [-155,3,"Old Heliopolis" if g.story.crowned() else "Buried Court",0,-23],[-120,120,"Lake Archive",-22,-29],
  [-10,105,"Hart’s Rest",14,-29],[120,18,"Orchard",31,-25],
  [26,0,"Heliopolis" if g.story.crowned() else "Crimson Court",0,-47*scale_map]]
 for k in arr:
  var q=Vector2(k[0],k[1])
  if k[1] in [-116,-75,3]:icon(uv(q))
  var h=uv(q)+Vector2(k[3],k[4])
  h.x=clampf(h.x,frame.position.x+54,frame.end.x-54)
  text(h,k[2],font_px,LIGHT,109)
 var compass=Vector2(frame.end.x-32,frame.position.y+45)
 text(compass-Vector2(0,24),"N",18,GOLD)
 diamond(compass,14,GOLD)
 diamond(compass+Vector2(0,5),8,INK)
 var len_px=scale_map*25
 var a=frame.end-Vector2(len_px+15,19)
 inkline(a,a+Vector2(len_px,0),GOLD,2.)
 for i in [0,len_px]:inkline(a+Vector2(i,-4),a+Vector2(i,4),GOLD)
 text(a+Vector2(len_px*.5,-14),"25 m",13,GOLD)
 target(uv(pin(goal)))
 player(uv(pin(here)))
func local(area,here,goal):
 var inside=room(here)
 if inside>=0:
  var cx=CENTERS[inside]
  var exit_at=Vector2(cx,22 if inside==0 else 25 if inside>=7 else 6)
  space(area,Vector2(cx,0),68 if inside>=7 else 54 if inside==0 else 33,72 if inside>=7 else 60 if inside==0 else 27)
  for i in range(-2,3):
   var extent=22 if inside==0 else 10
   inkline(uv(Vector2(cx+i*4,-extent)),uv(Vector2(cx+i*4,extent)),Color("3a4749"))
   inkline(uv(Vector2(cx-extent,i*4)),uv(Vector2(cx+extent,i*4)),Color("3a4749"))
  if inside==8:
   for side in [-1,1]:
    for z in [-16,-5,5,16]:box(cx+14*side,z,10.4,1.5,BRASS)
  if inside==7:
   for side in [-1,1]:
    box(cx+15*side,0,24,1,BRASS)
    box(cx+10*side,12,1.5,14,BRASS)
    diamond(uv(Vector2(cx+19*side,10)),5,TEAL)
  text(area.get_center()-Vector2(0,area.size.y*.43),ROOMS[inside],font_px,GOLD,area.size.x-20)
  text(uv(exit_at)+Vector2(0,19),"Exit",font_px)
  target(uv(goal if room(goal)==inside else exit_at))
  player(uv(here))
 elif here.x< -185:
  if here.y>155:
   space(area,Vector2(-530,313),620,530)
   for line in g.kingdom.South.ROAD:
    var trail=PackedVector2Array()
    for q in line:trail.append(uv(q))
    draw_polyline(trail,STREET,2,true)
   salt_labels()
   if frame.has_point(uv(pin(goal))):target(uv(pin(goal)))
   player(uv(here))
   return
  space(area,Vector2(-460,0),655,410)
  text(area.get_center()-Vector2(0,area.size.y*.42),"B E L L   R O A D S",font_px,GOLD)
  for route in g.kingdom.West.ROUTES:
   var poly=PackedVector2Array()
   for q in route:poly.append(uv(q))
   draw_polyline(poly,STREET,2,true)
  for q in g.kingdom.West.BELLS:
   diamond(uv(q),6,TEAL)
   text(uv(q)+Vector2(0,-18),"Bell",font_px)
  player(uv(here))
 else:
  space(area,Vector2(26,0),115,114)
  text(area.get_center()-Vector2(0,area.size.y*.446),"T H E   C A P I T A L",font_px,GOLD,area.size.x-25)
  city_layout()
  for k in [[0,-26,"Palace",-27],[0,0,"Rose Market",-29],[52,0,"Silk Exchange",-29],[-10,33,"South gate",20],[67,18,"East gate",26]]:
   text(uv(Vector2(k[0],k[1]))+Vector2(0,k[3]),k[2],font_px,LIGHT,area.size.x*.34)
  if detail(pin(goal)):target(uv(pin(goal)))
  if detail(here):player(uv(here))
func _draw():
 if not is_instance_valid(g) or not is_instance_valid(g.kingdom) or not g.you:return
 var here=close(g.you.body.position)
 var objective=g.goal()
 var goal=close(objective[1])
 var s=get_viewport_rect().size
 var width=s.x-32
 var height=s.y-129
 font_px=clampi(roundi(minf(width,height)*.031),15,21)
 draw_rect(Rect2(Vector2.ZERO,s),Color("080f18f8"))
 text(Vector2(s.x*.5,30),("H E L I O P O L I S" if g.story.crowned() else "V E S P E R")+"     •     Year of the Fox",24,GOLD,width-12)
 var a:Rect2
 var b:Rect2
 if width>height*1.20:
  var cut=clampf(width*.35,210,width*.46)
  a=Rect2(16,59,width-cut-11,height)
  b=Rect2(a.end.x+11,59,cut,height)
 else:
  var cut=height*.365
  a=Rect2(16,59,width,height-cut-11)
  b=Rect2(16,a.end.y+11,width,cut)
 world(a,here,goal)
 local(b,here,goal)
 var metric="  ·  "+str(roundi(pin(here).distance_to(pin(goal))))+" m"
 if room(here)>=0 or room(goal)>=0:
  metric="  ·  "+str(roundi(here.distance_to(goal)))+" m" if room(here)==room(goal) else "  ·  via doorway"
 text(Vector2(s.x*.5,s.y-48),str(objective[0])+metric,font_px+3,GOLD,width-16)
 text(Vector2(s.x*.5,s.y-20),g.instruction("M   Close     •     ","")+"Teal arrow   You     •     Gold diamond   Objective      Copper ring   Shrine",font_px,TEAL,width-12)

func marches(area,here,goal):
 space(area,Vector2(-315,169),1060,763)
 salt_labels()
 for v in [[-509,-30],[-458,-116],[-591,-125],[-479,128],[-679,40],[-248,-50]]:
  scatter(v[0],v[1],24,v[0]> -600)
 for route in g.kingdom.routes:
  var poly=PackedVector2Array()
  for q in route:poly.append(uv(q))
  draw_polyline(poly,STREET,2,true)
 inkline(uv(Vector2(-10,32)),uv(Vector2(0,-26)),GOLD,2)
 for v in [[-300,104,"Saffron Ford"],[-522,-108,"High Choir"],[-748,85,"Ash Weir"],[-120,120,"Archive"],[0,0,"Capital"],[-300,-36,"Kiln"],[-660,-114,"Watch"],[-573,43,"Sluice"]]:
  var p=uv(Vector2(v[0],v[1]))
  icon(p)
  text(p+Vector2(0,23 if v[1]>0 else -23),v[2],font_px,LIGHT,110)
 for q in g.kingdom.West.BELLS:diamond(uv(q),5,TEAL)
 target(uv(pin(goal)))
 player(uv(pin(here)))

func salt_labels():
 for i in g.kingdom.South.SITES.size():
  var p=uv(g.kingdom.South.SITES[i])
  diamond(p,5,BRASS)
  text(p+Vector2(0,17),g.kingdom.South.LABELS[i],font_px,LIGHT,85)
