extends Control
## Landscape touch overlay for Vesper. Directional control, look and actions
## own distinct finger indices. Coordinates here are in the stretched viewport.
## https://docs.godotengine.org/en/stable/classes/class_inputeventscreendrag.html
## https://docs.godotengine.org/en/stable/classes/class_displayserver.html
## https://developer.android.com/games/sdk/game-controller/recommended-practices
const BOOK = preload("res://Book.ttf")
const INK := Color("0a111ccc")
const SHADE := Color("08091392")
const BRASS := Color("ad8c56")
const IVORY := Color("ffeacf")
const GOLD := Color("f1c676")
const MINT := Color("7edccc")
const MOUSE_ID := -9
var g
var buttons: Array = []
var held: Dictionary = {}
var prev_mouse := true
var saved_mode := false
var center := Vector2.ZERO
var stick := Vector2.ZERO
var travel := Vector2.ZERO
var area := Rect2()
var signature := ""
var details := false
var current_target = null
var old_size := Vector2.ZERO
var mobile := false
var flash := 0.0
var flash_id := ""
var hint := 5.2
var pen:CanvasItem
var atlas:SubViewport
var stamps:Node2D
var regions={}
var copies=[]

func setup(game):
 g=game
 z_index=80
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mobile=OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
 prev_mouse=Input.emulate_mouse_from_touch
 saved_mode=true
 Input.emulate_mouse_from_touch=false
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 resized.connect(_layout)
 _layout()

func _exit_tree():
 _reset()
 if saved_mode:
  Input.emulate_mouse_from_touch=prev_mouse

func _notification(what):
 if what==NOTIFICATION_APPLICATION_RESUMED and atlas:atlas.render_target_update_mode=SubViewport.UPDATE_ONCE
 if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
  _reset()

func _reset():
 held.clear()
 travel=Vector2.ZERO
 stick=center
 if is_instance_valid(g):
  g.touch_move=Vector3.ZERO
  g.touch_run=false
  g.touch_guard=false
 queue_redraw()

func _process(dt):
 if not is_instance_valid(g):return
 if signature!=_signature() or old_size!=get_viewport_rect().size:_layout()
 if current_target!=g.target:
  current_target=g.target
  queue_redraw()
 if flash>0:
  flash-=dt
  if flash<=0:queue_redraw()
 if hint>0:
  hint-=dt
  if hint<=0:queue_redraw()

func _signature():
 return str(g.panel)+"\t"+str(g.menu)+"\t"+str(g.shop)+"\t"+str(details)

func _round(id:String, text:String, point:Vector2, radius:float, key:int):
 buttons.append({"id":id,"label":text,"at":point,"radius":radius,"key":key,"extent":Vector2.ZERO})

func _tile(id:String, text:String, point:Vector2, span:Vector2, key:int):
 buttons.append({"id":id,"label":text,"at":point,"radius":0.0,"key":key,"extent":span})

func _layout():
 if not is_instance_valid(g) or not is_inside_tree():return
 old_size=get_viewport_rect().size
 area=Rect2(Vector2.ZERO,old_size)
 if mobile:
  var display:=Vector2(DisplayServer.screen_get_size())
  var safe:=Rect2(DisplayServer.get_display_safe_area())
  if display.x>0 and display.y>0 and safe.has_area():
   var factor:=old_size/display
   area=area.intersection(Rect2(safe.position*factor,safe.size*factor))
 var mid:=area.get_center()
 var r:=area.end.x
 var b:=area.end.y
 center=Vector2(area.position.x+164,b-165)
 if g.panel=="":details=false
 signature=_signature()
 _reset()
 buttons.clear()
 if g.panel!="":
  var y:=b-61
  if details:
   var rows=[
    [["eat","Eat bread",KEY_F],["heal","Draught",KEY_P],["wait","Wait 6 h",KEY_T]],
    [["refuge","Return to refuge",KEY_R],["save","Save",KEY_F5],["quality","Graphics",KEY_F3]],
    [["flashes","Storm flashes",KEY_F8],["keys","Touch guide",KEY_H],["watch","Watch",KEY_G]],
    [["pack","Pack",KEY_I],["journal","Journal",KEY_J],["close","Back",KEY_ESCAPE]]]
   for j in rows.size():
    for i in 3:
     var entry=rows[j][i]
     _tile(entry[0],entry[1],mid+Vector2((i-1)*248,-48+j*87),Vector2(232,80),entry[2])
   return
  if g.menu=="map":
   _tile("close","Close map",Vector2(r-125,y),Vector2(184,76),KEY_M)
   return
  var count:=0
  if g.shop:count=2
  elif g.menu in ["brew","solar"]:count=4
  elif g.menu=="trial":count=2 if g.state.secret and g.state.ledger else 1
  elif g.menu=="watch":count=3+int(g.state.oil<5)+int(g.state.mint<7)
  elif g.menu in ["watchfire","pilot","porter","roster","river","trace","minttip","mintlaw","oil","lamps","school","claim","fleet","saltlaw","asylum","tribute","supply","annul","badge","rolls","edda","millvote","weirvote","bayvote","parley","veterans","judgment","constitution"]:count=2
  elif g.menu in ["measure","chronicle","notes","balance","animal","number","tune","shutter","flags","assay","imprint","drums"]:count=3
  elif g.menu in ["names","prayer","hearing","sluice","negative","verdict","delivery","both"]:count=2
  elif g.menu in ["fare","smith","dispatch","dress"]:count=1
  if g.menu in ["coronation","proclaimed"]:
   _tile("cancel","Cancel",Vector2(mid.x-117,y),Vector2(216,80),KEY_ESCAPE)
   _tile("confirm","Continue",Vector2(mid.x+117,y),Vector2(216,80),KEY_E)
  elif count>0:
   var span:=156.0 if g.shop else 106.0
   var start:=mid.x-(count*span+176)*.5
   for i in count:
    var title:=str(i+1)
    if g.shop:title=["1   Buy","2   Sell"][i]
    _tile("opt"+str(i+1),title,Vector2(start+(i+.5)*span,y),Vector2(span-12,82),KEY_1+i)
   _tile("close","Close",Vector2(start+count*span+88,y),Vector2(164,82),KEY_ESCAPE)
  else:
   _tile("continue","Continue",Vector2(mid.x,y),Vector2(234,82),KEY_E)
  return
 # Leave the middle clear for aiming, the current objective and prompts.
 var bar_x:=old_size.x*.5-40
 for i in 5:
  var id:String=["pack","log","map","book","more"][i]
  _tile(id,["Pack","Journal","Map","Solar","More"][i],Vector2(bar_x+(i-2)*83,area.position.y+57),Vector2(79,76),[KEY_I,KEY_J,KEY_M,KEY_B,KEY_H][i])
 _round("attack","Strike",Vector2(r-120,b-159),69,KEY_Z)
 _round("guard","Guard",Vector2(r-254,b-207),55,0)
 _round("jump","Jump",Vector2(r-94,b-299),53,KEY_SPACE)
 _round("roll","Roll",Vector2(r-244,b-78),54,KEY_X)
 _round("use","Use",Vector2(r-229,b-343),67,KEY_E)
 _cache_marks()

func _prompt_rect() -> Rect2:
 # A single target for both the visible border and the tap gesture.
 var span:=Vector2(minf(460.,area.size.x-684.),90.)
 return Rect2(Vector2(area.get_center().x,area.end.y-66)-span*.5,span)
func _prompt_text() -> String:
 var target=str(g.target)
 if target=="Bram" and not g.state.get("paid",false):return "Sell a loaf to Bram   ·   6 copper"
 if target=="Olin" and g.story.crossing.ruling(g.story):return "Olin   ·   Decide the toll"
 if target=="Olin" and g.state.fare:return "Use ferry pass"
 if target=="Sela" and g.state.witch==0:return "Sela   ·   Paid errand"
 if target=="Iven • Crimson King" and g.story.crowned():return "Iven   ·   King emeritus"
 if target in g.story.symbols:return "Turn   ·   "+target
 if target in g.story.portals and not target.begins_with("Leave"):return "Enter   ·   "+target
 return target
func _contains(item:Dictionary,p:Vector2,slop:=0.0) -> bool:
 if item.radius>0:return p.distance_to(item.at)<=item.radius+slop
 return Rect2(item.at-item.extent*.5,item.extent).grow(slop).has_point(p)

func _key(code:int):
 var ev:=InputEventKey.new()
 ev.keycode=code
 ev.pressed=true
 g._input(ev)

func _activate(item):
 flash_id=item.id
 flash=.15
 if item.id=="more":
  details=true
  _key(KEY_H)
 elif details:
  details=false
  if item.id!="keys":
   _key(KEY_ESCAPE)
   if item.key!=KEY_ESCAPE:_key(item.key)
 else:
  _key(item.key)
 if signature!=_signature():_layout()
 queue_redraw()

func _taken(id:String) -> bool:
 for h in held.values():
  if h.id==id:return true
 return false

func _steer(p:Vector2):
 travel=(p-stick).limit_length(87.)
 var f:=travel.length()/87.
 var dir:=travel.normalized()
 var weight:=clampf((f-.14)/.68,0.,1.)
 g.touch_move=Vector3(dir.x,0,dir.y)*weight
 g.touch_run=f>(.76 if g.touch_run else .87)
 queue_redraw()

func _down(index:int,p:Vector2):
 if held.has(index):_up(index,p,true)
 for item in buttons:
  if _contains(item,p,1.5):
   if _taken(item.id):return
   held[index]={"id":item.id,"item":item,"pos":p,"target":g.target}
   if item.id=="guard":g.touch_guard=true
   elif item.id in ["attack","jump","roll"]:_activate(item)
   queue_redraw()
   return
 if g.panel!="":return
 var dim:=get_viewport_rect().size
 if g.target!=null and _prompt_rect().has_point(p):
  held[index]={"id":"prompt","pos":p,"target":g.target}
  return
 if p.x<dim.x*.42 and p.y>dim.y*.37:
  if _taken("move"):return
  held[index]={"id":"move","pos":p}
  stick=center if p.distance_to(center)<116 else p
  _steer(p)
 elif p.x>=dim.x*.42:
  held[index]={"id":"look","pos":p}
  hint=0
  queue_redraw()

func _drag(index:int,p:Vector2):
 if not held.has(index):return
 var h=held[index]
 var before:Vector2=h.pos
 h.pos=p
 if h.id=="move":_steer(p)
 elif h.id=="look" and g.panel=="":
  for other_id in held:
   if other_id!=index and held[other_id].id=="look":
    var anchor:Vector2=held[other_id].pos
    g.zoom=clampf(g.zoom+(before.distance_to(anchor)-p.distance_to(anchor))*.011,1.35,6.7)
    return
  # Positions are in viewport units, so a full-height swipe has the same
  # angular travel at different physical densities and resolution scales.
  var delta:Vector2=(p-before)/maxf(1.,area.size.y)
  g.yaw-=delta.x*3.62*g.look_scale
  g.tilt=clampf(g.tilt-delta.y*2.85*g.look_scale*g.vertical,-.91,.76)

func _up(index:int,p:Vector2,canceled:bool):
 if not held.has(index):return
 var h=held[index]
 held.erase(index)
 match h.id:
  "move":
   travel=Vector2.ZERO
   stick=center
   g.touch_move=Vector3.ZERO
   g.touch_run=false
  "guard":g.touch_guard=false
  "prompt":
   if not canceled and h.target==g.target and _prompt_rect().has_point(p):_activate({"id":"prompt","key":KEY_E})
  "use":
   if not canceled and h.target==g.target and _contains(h.item,p,12.):_activate(h.item)
  "attack","roll","jump","look":pass
  _:
   if not canceled and _contains(h.item,p,12.):_activate(h.item)
 queue_redraw()

func _input(ev):
 if not is_instance_valid(g) or not is_visible_in_tree():return
 if signature!=_signature():_layout()
 if ev is InputEventScreenTouch:
  if ev.pressed and not ev.canceled:_down(ev.index,ev.position)
  else:_up(ev.index,ev.position,ev.canceled)
 elif ev is InputEventScreenDrag:
  _drag(ev.index,ev.position)
 elif ev is InputEventMouseButton:
  # Desktop --touch can use a single real mouse pointer for accessibility.
  # Ignore touch-emulated mouse clicks, including their release events.
  if not mobile and ev.device!=-1 and ev.button_index==MOUSE_BUTTON_LEFT:
   if ev.pressed:_down(MOUSE_ID,ev.position)
   else:_up(MOUSE_ID,ev.position,false)
 elif ev is InputEventMouseMotion:
  if not mobile and ev.device!=-1:_drag(MOUSE_ID,ev.position)
 else:return
 get_viewport().set_input_as_handled()

# Store the ten inactive action marks once, independent of safe areas.
# Active touches and every label that depends on game state stay live.
func _cache_marks():
 if atlas or DisplayServer.get_name()=="headless":return
 atlas=SubViewport.new()
 atlas.disable_3d=true
 atlas.transparent_bg=true
 atlas.size=Vector2i(1140,360)
 atlas.render_target_update_mode=SubViewport.UPDATE_ONCE
 add_child(atlas)
 var sheet=Node2D.new()
 sheet.scale=Vector2.ONE*1.5
 atlas.add_child(sheet)
 var marks=buttons.duplicate(true)
 for i in marks.size():
  var origin=Vector2(152*(i%5),0 if i<5 else 88)
  regions[marks[i].id]=Rect2(origin,Vector2(152,88 if i<5 else 152))
 sheet.draw.connect(_paint_marks.bind(sheet,marks))
 stamps=Node2D.new()
 var blend=CanvasItemMaterial.new()
 blend.blend_mode=CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
 stamps.material=blend
 stamps.draw.connect(_stamp)
 add_child(stamps)

func _paint_marks(sheet,marks):
 pen=sheet
 for item in marks:
  _button(item,regions[item.id].get_center(),false,false,true)
 pen=self

func _stamp():
 for item in copies:
  var zone:Rect2=regions[item.id]
  var dest=Rect2(item.at-zone.size*.5,zone.size)
  stamps.draw_texture_rect_region(atlas.get_texture(),dest,Rect2(zone.position*1.5,zone.size*1.5))

func _word(text:String,point:Vector2,px:int,color:Color):
 var offset:=Vector2(-BOOK.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5,(BOOK.get_ascent(px)-BOOK.get_descent(px))*.5)
 pen.draw_string(BOOK,(point+offset).round(),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _line(points:Array,tint:Color,width:=2.2):
 pen.draw_polyline(PackedVector2Array(points),tint,width,true)

func _icon(id:String,point:Vector2,tint:Color):
 pen.draw_set_transform(point)
 match id:
  "attack":
   _line([Vector2(-12,8),Vector2(12,-18),Vector2(21,-20),Vector2(18,-11),Vector2(-7,12)],tint,3)
   _line([Vector2(-18,4),Vector2(-3,19)],tint,4)
   _line([Vector2(-10,11),Vector2(-21,22)],tint,4)
  "guard":
   _line([Vector2(0,-17),Vector2(16,-11),Vector2(13,7),Vector2(0,18),Vector2(-13,7),Vector2(-16,-11),Vector2(0,-17)],tint,2.8)
   _line([Vector2(0,-10),Vector2(0,11)],tint)
  "jump":
   for j in [-9,5]:_line([Vector2(-17,j+7),Vector2(0,j-6),Vector2(17,j+7)],tint,3)
  "roll":
   pen.draw_arc(Vector2.ZERO,15,-.21,4.85,26,tint,2.8,true)
   _line([Vector2(-1,-22),Vector2(8,-15),Vector2(-1,-7)],tint,3)
  "use":
   _line([Vector2(0,-19),Vector2(15,0),Vector2(0,19),Vector2(-15,0),Vector2(0,-19)],tint)
   pen.draw_circle(Vector2.ZERO,5,tint)
  "pack":
   _line([Vector2(-13,-9),Vector2(13,-9),Vector2(14,11),Vector2(-14,11),Vector2(-13,-9),Vector2(0,1),Vector2(13,-9)],tint)
   _line([Vector2(-6,-9),Vector2(-6,-14),Vector2(6,-14),Vector2(6,-9)],tint)
  "log":
   pen.draw_rect(Rect2(-10,-13,21,26),tint,false,2)
   for y in [-6,0,6]:_line([Vector2(-5,y),Vector2(6,y)],tint,1.6)
  "map":
   _line([Vector2(-16,-8),Vector2(-5,-13),Vector2(5,-8),Vector2(16,-13),Vector2(16,8),Vector2(5,13),Vector2(-5,8),Vector2(-16,13),Vector2(-16,-8)],tint)
   for i in [-1,1]:_line([Vector2(i*5,-10+2*i),Vector2(i*5,10+2*i)],tint,1.5)
  "book":
   pen.draw_circle(Vector2.ZERO,7,tint,false,2,true)
   for j in 8:
    var v:=Vector2.UP.rotated(TAU*j/8)
    _line([v*10,v*16],tint)
  "more":
   for k in [-1,0,1]:pen.draw_circle(Vector2(k*12,0),3.4,tint)
 pen.draw_set_transform(Vector2.ZERO)

func _panel(p:Vector2,span:Vector2,fill:Color,edge:Color):
 var x:=span.x*.5
 var y:=span.y*.5
 var sides:=PackedVector2Array([Vector2(-x+8,-y),Vector2(x-8,-y),Vector2(x,-y+8),Vector2(x,y-8),Vector2(x-8,y),Vector2(-x+8,y),Vector2(-x,y-8),Vector2(-x,-y+8)])
 pen.draw_set_transform(p)
 pen.draw_colored_polygon(sides,fill)
 sides.append(sides[0])
 pen.draw_polyline(sides,edge,1.5,true)
 pen.draw_set_transform(Vector2.ZERO)

func _draw():
 pen=self
 copies.clear()
 if stamps:stamps.queue_redraw()
 if not is_instance_valid(g):return
 if g.panel=="":
  draw_circle(stick,102,Color("0a142857"))
  draw_circle(stick,100,BRASS,false,1.8,true)
  draw_circle(stick,75,Color("ffe7b74d"),false,1.3,true)
  for i in 4:
   var d:=Vector2.UP.rotated(i*PI*.5)
   _line([stick+d*82,stick+d*96],GOLD,3)
  if g.touch_run:
   draw_arc(stick,102,travel.angle()-.8,travel.angle()+.8,28,MINT,5,true)
  draw_circle(stick+travel,41,INK)
  draw_circle(stick+travel,38,MINT if g.touch_run else GOLD,false,2.25,true)
  _word("Run" if g.touch_run else "Move",stick+travel,19,IVORY)
  if g.target!=null:
   var rect:=_prompt_rect()
   var middle:=rect.get_center()
   _panel(middle,rect.size,GOLD if _taken("prompt") else Color("ffdb8c"),IVORY)
   _word("TAP TO USE",middle-Vector2(0,18),21,Color("6a3817"))
   var name_text:=_prompt_text()
   var px:=mini(31,int(31.*(rect.size.x-26.)/maxf(1.,BOOK.get_string_size(name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,31).x)))
   _word(name_text,middle+Vector2(0,14),px,Color("151520"))
  if hint>0:
   _word("Swipe to look   ·   Pinch to zoom",Vector2(area.end.x-233,area.position.y+144),19,IVORY)
 elif details:
  draw_rect(Rect2(Vector2.ZERO,old_size),Color("0508137c"))
  var mid:=area.get_center()
  _panel(mid,Vector2(824,564),Color("111521"),BRASS)
  _word("Traveler’s tools",mid-Vector2(0,219),32,GOLD)
  _word("Move with the left stick. Reach the outer circle to run.",mid-Vector2(0,159),23,IVORY)
  _word("Swipe on the right to look. Pinch to zoom. Hold Guard to block.",mid-Vector2(0,119),23,IVORY)

 for item in buttons:
  var p:Vector2=item.at
  var active:bool=_taken(item.id) or (flash>0 and flash_id==item.id)
  var highlight:bool=item.id=="use" and g.target!=null
  if atlas and g.panel=="" and not active and not highlight and regions.has(item.id):
   copies.append(item)
  else:
   _button(item,p,active,highlight,g.panel=="")

func _button(item:Dictionary,p:Vector2,active:bool,highlight:bool,bar:bool):
 var tone:=MINT if active else GOLD
 var fill:=Color("135047f6") if active else INK
 if item.radius>0:
  var radius:float=item.radius
  if item.id=="attack" and not active:fill=Color("61232ccc")
  if highlight:
   fill=GOLD
   tone=Color("201523")
   pen.draw_circle(p,radius+7,IVORY,false,3,true)
  pen.draw_circle(p,radius+2,SHADE)
  pen.draw_circle(p,radius,fill)
  pen.draw_circle(p,radius,tone,false,2,true)
  pen.draw_circle(p,radius-5,BRASS,false,1,true)
  _icon(item.id,p-Vector2(0,12),tone)
  _word(item.label,p+Vector2(0,radius*.42),28 if item.id=="use" else 20,tone if item.id=="use" else IVORY)
 else:
  _panel(p,item.extent,fill,tone if active else BRASS)
  if bar:
   _icon(item.id,p-Vector2(0,12),tone)
   _word(item.label,p+Vector2(0,17),17,IVORY)
  else:
   _word(item.label,p,27 if item.label.length()==1 else 22,IVORY)
