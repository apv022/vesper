extends Control
## Vesper • solar barque. Parent owns state, layout, and redraw timing.
var state: Dictionary = {}
var portrait: Node
var speaking := false
var bottom_clearance := 0.0
var panel_rect := Rect2()
const BOOK = preload("res://Book.ttf")
const EYE = preload("res://Eye.svg")
const INK := Color("0c1019ed")
const GOLD := Color("e4b966")
const PALE := Color("ffdfa0")
const PAPER := Color("fff0d4")
const BRONZE := Color("947043")
const SHADE := Color("070910ef")
const FAINT := Color("e4b96670")

func _poly(points: Array, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), tint)

func _stroke(a: Vector2, b: Vector2, tint: Color, weight: float = 1.0) -> void:
	draw_line(a, b, tint, weight, true)

func _lozenge(c: Vector2, w: float, h: float, tint: Color) -> void:
	_poly([c+Vector2(-w,0), c+Vector2(0,-h), c+Vector2(w,0), c+Vector2(0,h)], tint)

func _label(words: String, center: Vector2, px: int, tint: Color, cap: float, edge: int = 3) -> void:
	if words.is_empty():
		return
	var w: float = BOOK.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if w > cap:
		px = maxi(12, int(px * cap / w))
		w = BOOK.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var pt := (center + Vector2(-minf(w,cap)*0.5, (BOOK.get_ascent(px)-BOOK.get_descent(px))*0.5)).round()
	if edge > 0:
		draw_string_outline(BOOK, pt, words, HORIZONTAL_ALIGNMENT_LEFT, cap+2, px, edge, SHADE)
	draw_string(BOOK, pt, words, HORIZONTAL_ALIGNMENT_LEFT, cap+2, px, tint)
	draw_string(BOOK, pt+Vector2(.5,0), words, HORIZONTAL_ALIGNMENT_LEFT, cap+2, px, tint)

func _plate(rect: Rect2, ornate: bool = false) -> void:
	var l := rect.position.x
	var r := rect.end.x
	var y := rect.position.y
	var h := rect.end.y
	var cut := 13.0 if ornate else 7.0
	var rim := PackedVector2Array([Vector2(l+cut,y),Vector2(r-cut,y),Vector2(r,y+cut),Vector2(r,h-cut),Vector2(r-cut,h),Vector2(l+cut,h),Vector2(l,h-cut),Vector2(l,y+cut),Vector2(l+cut,y)])
	draw_polyline(rim, Color("06081070"), 5, true)
	draw_colored_polygon(rim.slice(0,8), INK)
	draw_polyline(rim, BRONZE, 1.2, true)
	if ornate:
		for x in [l,r]:
			for v in [y,h]:
				var origin := Vector2(x,v)
				var dx := Vector2(1 if x==l else -1,0)
				var dy := Vector2(0,1 if v==y else -1)
				_stroke(origin+dx*12+dy*12, origin+dx*52+dy*12, FAINT)
				_stroke(origin+dx*12+dy*12, origin+dx*12+dy*45, FAINT)
				_lozenge(origin+(dx+dy)*12, 3, 5, GOLD)

func _sun(center: Vector2, radius: float) -> void:
	draw_circle(center, radius+3, SHADE)
	draw_circle(center, radius, INK)
	draw_circle(center, radius, GOLD, false, 1.4, true)
	draw_circle(center, radius-4, BRONZE, false, 1.0, true)
	draw_texture_rect(EYE, Rect2(center-Vector2(.68,.58)*radius, Vector2(1.36,1.16)*radius), false)

func _bar(start: Vector2, span: float, high: float, amount: float, hue: Color) -> void:
	var x := start.x
	var y := start.y
	var edge := x+span
	var endx := x+(span-6)*clampf(amount*0.01,0,1)
	_poly([Vector2(x,y-2), Vector2(edge+3,y-2), Vector2(edge-5,y+high+2), Vector2(x,y+high+2)], INK)
	_stroke(Vector2(x,y-2),Vector2(edge+3,y-2),GOLD)
	_stroke(Vector2(x,y+high+2),Vector2(edge-5,y+high+2),BRONZE)
	_stroke(Vector2(edge+3,y-2),Vector2(edge-5,y+high+2),GOLD)
	if endx > x:
		draw_rect(Rect2(x,y,endx-x,high),hue)
		draw_rect(Rect2(x,y+high*.62,endx-x,high*.38),Color(0,0,0,.23))
		_stroke(Vector2(x,y+1),Vector2(endx,y+1), Color(1,1,.69,.40))
		_stroke(Vector2(endx,y),Vector2(endx,y+high),PALE,1.1)
	for i in range(1,4):
		var tick := x + (span-6)*i*.25
		_stroke(Vector2(tick,y-2),Vector2(tick,y+2),PALE)

func _vitals() -> void:
	var c := Vector2(90,61)
	var health := float(state.get("hp",100.0))
	var stamina := float(state.get("energy",100.0))
	_bar(Vector2(131,46),202,11,health,Color("ed5246") if health<25 else Color("bf3935"))
	_bar(Vector2(131,67),181,8,stamina,Color("5ac3b2"))
	# Paired layers of tapered feathers tucked behind the sun.
	for s in [-1,1]:
		var wing := Vector2(s,0)
		for n in range(4):
			var root := c+wing*26+Vector2(0,-11+7*n)
			var tip := c+wing*(68-6*n)+Vector2(0,-25+11*n)
			_poly([root,tip,tip-wing*6+Vector2(0,8),root+Vector2(0,8)],SHADE)
			_poly([root,tip,tip-wing*8+Vector2(0,6),root+Vector2(0,5)],GOLD.lerp(BRONZE,n*.21))
	_sun(c,31)
	if bool(state.get("sign",false)):
		for k in [-1,0,1]:
			var ray := c + Vector2(16*k,41-4*abs(k))
			_lozenge(ray,5,10,INK)
			_lozenge(ray,3,7,PALE)
	_label(str(roundi(health)),Vector2(358,51),17,PAPER,46)
	_label(str(roundi(stamina)),Vector2(338,71),15,Color("bcf6dd"),43)

func _objective(view: Vector2) -> void:
	var goal := str(state.get("goal",""))
	if goal.is_empty():
		return
	var c := Vector2(view.x-69,62)
	var vec := Vector2.UP.rotated(float(state.get("direction",0.0)))
	var across := vec.orthogonal()
	draw_circle(c,31,INK)
	draw_circle(c,30,GOLD,false,1.3,true)
	for k in range(16):
		var d := Vector2.UP.rotated(k*TAU/16)
		_stroke(c+d*28,c+d*(23 if k%4==0 else 26),GOLD)
	_poly([c+vec*21,c-vec*13+across*10,c-vec*6],PALE)
	_poly([c+vec*21,c-vec*13-across*10,c-vec*6],GOLD)
	var span := clampf(BOOK.get_string_size(goal,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+12,125,366)
	var x := c.x-47-span*.5
	draw_rect(Rect2(c.x-53-span,30,span+12,64),Color("0c1019bf"))
	_label(goal,Vector2(x,49),22,PAPER,span,5)
	_stroke(Vector2(c.x-47-span,64),Vector2(c.x-47,64),FAINT)
	_label("%d m" % int(state.get("distance",0)),Vector2(x,79),19,PALE,span,4)

func _window(text: String, view: Vector2) -> void:
	var lines := text.split("\n")
	var row := 31.0
	var h := 104.0+row*(lines.size()-1)
	var w := 515.0
	for j in range(lines.size()):
		w = maxf(w,BOOK.get_string_size(lines[j],HORIZONTAL_ALIGNMENT_LEFT,-1,29 if j==0 else 20).x+88)
	w = minf(w,view.x-100)
	var c := view*.5
	var top := c.y-h*.5
	# Anchor short conversations below the speaker. Retain central space
	# for ledgers and the touch choice row below the dialogue.
	var low := speaking and lines.size()<=6
	if low:
		top=maxf(top,view.y-bottom_clearance-h)
	draw_rect(Rect2(Vector2.ZERO,view),Color("06081119" if low else "06081154"))
	panel_rect=Rect2(c.x-w*.5,top,w,h)
	_plate(panel_rect,true)
	_sun(Vector2(c.x,top),20)
	_label(lines[0],Vector2(c.x,top+48),29,PALE,w-68,0)
	for s in [-1,1]:
		_stroke(Vector2(c.x+s*9,top+76),Vector2(c.x+s*(w*.5-49),top+76),FAINT)
	_lozenge(Vector2(c.x,top+76),4,5,GOLD)
	for j in range(1,lines.size()):
		_label(lines[j],Vector2(c.x,top+73+row*j),23,PAPER,w-70,0)

# The moving tips meet on the first possible contact. Hold them there until
# the sweep is spent or misses. No blink, full-screen pulse or color-only cue.
func _weapon_warning(p: Vector2, progress: float, hook: bool) -> void:
	_plate(Rect2(p-Vector2(127,26),Vector2(254,52)))
	_label("Hook sweep" if hook else "Spear thrust",p+Vector2(12,-5),22,PAPER,164,0)
	var h:=p+Vector2(-69,-6)
	if hook:
		draw_arc(h,9,-1.0,3.9,20,GOLD,2.6,true)
		_stroke(h+Vector2(5,-8),h+Vector2(-5,2),PALE,2.5)
		_lozenge(h+Vector2(-5,2),3,3,PALE)
	else:
		_stroke(h+Vector2(-9,9),h+Vector2(6,-6),GOLD,3)
		_poly([h+Vector2(10,-10),h+Vector2(6,1),h+Vector2(-1,-6)],PALE)
		_stroke(h+Vector2(-7,0),h+Vector2(0,7),GOLD,2)
	var center:=p+Vector2(0,13)
	_lozenge(center,4,6,PAPER)
	for side in [-1,1]:
		var d:=Vector2(side,0)
		var marker:=center+d*(108.-102.*progress)
		_stroke(center+d*6,center+d*110,BRONZE,2)
		_stroke(center+d*110,marker,GOLD,4)
		_poly([marker-d*3,marker+d*5+Vector2.UP*6,marker+d*5+Vector2.DOWN*6],PALE)

func _draw() -> void:
	var view := get_viewport_rect().size
	if portrait:
		portrait.paint(self,view)
		return
	var c := view*.5
	var hurt := clampf(float(state.get("hurt",0)),0,1)
	if hurt > 0:
		for i in range(12):
			draw_rect(Rect2(Vector2.ZERO,view).grow(-4.0*i),Color(.53,.025,.012,hurt*(12-i)*.035),false,8)
	_vitals()
	_objective(view)
	var panel := str(state.get("panel",""))
	var area := str(state.get("area",""))
	if panel.is_empty():
		var progress := float(state.get("windup",-1))
		var impact := float(state.get("impact",0))
		var warning:=str(state.get("warning",""))
		if progress>=0 and not warning.is_empty():
			_weapon_warning(Vector2(c.x,view.y*.71),progress,warning=="HookSweep")
		elif progress >= 0:
			var p := Vector2(c.x,view.y*.71)
			draw_rect(Rect2(p-Vector2(83,5),Vector2(166,10)),INK)
			draw_rect(Rect2(p-Vector2(80,2),Vector2(160*progress,4)),GOLD)
			_lozenge(p+Vector2(160*progress-80,0),6,9,PAPER)
		if impact > 0:
			for i in 4:
				var d := Vector2.ONE.rotated(i*PI/2)
				_stroke(c+d*8,c+d*(10+impact*42),INK,5)
				_stroke(c+d*8,c+d*(10+impact*42),GOLD,2)
	if not panel.is_empty():
		_window(panel,view)
	elif not area.is_empty():
		var center := Vector2(c.x,view.y*.255)
		_label(area,center,41,PAPER,view.x*.7,6)
		_lozenge(center+Vector2(0,37),4,6,PALE)
		for s in [-1,1]:
			_stroke(center+Vector2(s*10,37),center+Vector2(s*146,37),GOLD)
	var prompt := str(state.get("prompt",""))
	if not prompt.is_empty() and panel.is_empty():
		var width := clampf(BOOK.get_string_size(prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+76,192,view.x-90)
		var y := view.y-65
		_plate(Rect2(c.x-width*.5,y-22,width,44))
		for s in [-1,1]:
			_lozenge(Vector2(c.x+s*(width*.5-17),y),3,6,GOLD)
		_label(prompt,Vector2(c.x,y),20,PAPER,width-48,0)
	var msg := str(state.get("message",""))
	if not msg.is_empty():
		_label(msg,Vector2(c.x,view.y-(149 if panel.is_empty() and state.get("touch_target",false) else 116 if panel.is_empty() and not prompt.is_empty() else 66)),20,PALE,view.x*.78,6)
