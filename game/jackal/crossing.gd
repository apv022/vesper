extends RefCounted

const TITLE="VI   •   The Jackal Light"
const NAMES=["Watch the south span","Set the eastern mirror","Set the northern mirror","Haul the pilot rope","Olin"]
const MARKS=[Vector3(19,.05,16.25),Vector3(33,.05,16.25),Vector3(33,.05,1.7),Vector3(19,.05,1.7),Vector3(15.7,.05,13)]
const GUIDES=[
 "At the south bridge, inspect the gilded river lamp.",
 "Cross the south span. Turn the camera toward the lost sail.\nUse the eastern mirror when its light turns blue.",
 "Follow the east bank to the middle bridge.\nTurn the second mirror toward the sail and lock it.",
 "Cross the middle span to the capstan. Start the winch,\nthen stay beside it to keep tension on the rope.",
 "The boat is safe. Ask Olin at the west ferry about the toll."]
var scene
var overlook=0.
var winding=false
var progress=0.
var last_mark=-1
var reported=-1

func open(s):
 return s.has("river_order") and not s.has("pilot")
func goal(c):
 var i=c.s.get("beacon",0)
 return [NAMES[i],MARKS[i] if i<4 else c.g.society.roll.Olin.body.position]
func journal(c):
 c.page(TITLE,GUIDES[c.s.get("beacon",0)]+"\n"+("The clinic boat carries a fever patient." if c.s.river_order=="crossing" else "A cutter’s family is trapped on the grain boat."))
func focus(c,p,current,r):
 if not open(c.s):return current
 var i=c.s.get("beacon",0)
 if i==4:return current
 var d=p.distance_to(MARKS[i])
 return NAMES[i] if d<1.8 and (current==null or d<r) else current
func aligned(c):
 var delta=Vector3(26,0,9)-c.g.cam.global_position
 delta.y=0
 return delta.normalized().dot(Vector3.FORWARD.rotated(Vector3.UP,c.g.yaw))>.963
func ruling(c):
 return open(c.s) and c.s.get("beacon")==4 and c.g.you.body.position.distance_to(MARKS[4])<=3.
func use(c,t):
 var s=c.s
 var g=c.g
 if not open(s):return false
 var i=s.get("beacon",0)
 if t!=NAMES[i]:return false
 match i:
  0:
   c.page(TITLE,("The clinic lamp has gone out. A mother on the bank\ncalls to her son through the reeds." if s.river_order=="crossing" else "A grain boat founders. The girl with the oarlocks\nis aboard with her father.")+"\nOlin finds an old toll chain under the water.\n1   Take the dusk watch     2   Come back later","watchfire")
  1,2:
   if not aligned(c):
    g.say("Face the striped sail   ·   Wait for blue")
    return true
   s.beacon+=1
   c.page("The eastern eye" if i==1 else "A line across the river",("The jackal’s eye catches the sun. Someone on board\nraises a mirror in answer." if i==1 else "Two shafts meet above the mast. Olin spots the rope\nwrapped around the old king’s chain.")+"\n"+GUIDES[s.beacon])
  3:
   winding=true
   g.say("Hold position beside the capstan")
  4:
   if not ruling(c):return false
   preload("res://jackal/olin.gd").new().begin(g)
   var witness="“The boy’s mother offered me her last copper. I couldn’t take it." if s.river_order=="crossing" else "“She held on to those oarlocks all the way to shore."
   c.page("Who owns the light?",witness+"\nYour toll paid for this lamp, my king. Do I charge them tomorrow?”\n1   Pilots own the lamps   ·   Free travel and two loaves\n2   Pay the watch   ·   Keep fares and receive "+("4 copper" if s.get("draught",false) else "a draught"),"pilot")
 return true

func choice(c,k):
 var g=c.g
 var s=c.s
 if not open(s) or k not in [KEY_1,KEY_2]:return false
 if g.menu=="watchfire" and not s.has("beacon"):
  if k==KEY_2:
   g.screen("")
   return true
  s.beacon=1
  g.climate.set_conditions(17.9,0)
  c.page("A voice under the bridge",GUIDES[1]+"\nThe lamps on the stone posts show where to stand.")
 elif g.menu=="pilot" and s.get("beacon",0)==4:
  s.pilot="guild" if k==KEY_1 else "crown"
  g.say("The first boat    ·    Hear Ada the porter in Rose Market")
  if k==KEY_1:
   s.fare=true
   s.bread+=2
   c.page("The pilots’ mark","Olin knocks the pin from the toll chain.\n“We’ll put a lamp in every boat. Nobody pays to go home.”\nTwo loaves added. The ferry is free.")
  else:
   var full=s.get("draught",false)
   if full:s.coins+=4
   else:s.draught=true
   c.page("The king’s watch",("The clinic keeps its free crossings." if s.river_order=="crossing" else "Existing passes still stand.")+"\nOlin gives you "+("4 copper." if full else "a draught.")+" “The lamps will burn all night.\nI hope your guards remember why.”")
 else:return false
 g.write_save()
 return true

func tick(c,dt):
 var s=c.s
 if not s.has("river_order"):return
 var i=s.get("beacon",0)
 var close=i in [1,2,3] and c.pos.distance_to(MARKS[i])<2.3 and not c.combat_near
 overlook=lerpf(overlook,1. if close else 0.,1.-exp(-6.*dt))
 if not scene and DisplayServer.get_name()!="headless":
  scene=preload("res://jackal/lanterns.gd").new()
  c.g.city.add_child(scene)
  scene.build(c.g.city,MARKS)
 if scene:
  scene.visible=c.pos.distance_squared_to(Vector3(26,0,9))<58.*58.
  if not scene.visible:scene.sailor.hide()
 if winding and i==3:
  if c.pos.distance_to(MARKS[3])>2.1 or c.combat_near:
   winding=false
   c.g.say("Rope slack   ·   Use the winch to resume")
  else:
   progress=minf(1.,progress+dt/4.)
   var q=int(progress*5.)
   if reported!=q:
    c.g.say("Hauling   ·   %d / 5"%q)
    reported=q
   if progress>=1.:
    winding=false
    s.beacon=4
    i=4
    c.page("The rope holds",("The boy coughs. His mother hears him before she sees him." if s.river_order=="crossing" else "The girl jumps ashore, still clutching the two oarlocks.")+"\n"+GUIDES[4])
    c.g.write_save()
 if scene and scene.visible:
  var ready=i in [1,2] and c.pos.distance_to(MARKS[i])<1.8 and aligned(c)
  if ready and last_mark!=i:c.g.say("Light aligned   ·   "+c.g.instruction("E","Use"))
  last_mark=i if ready else -1
  scene.show_signal(i,ready,1. if i==4 else progress,c.g.time,s.get("pilot",""))
