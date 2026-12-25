extends RefCounted
# No health is staked. A reload forfeits the current bout, never a seal.
const TITLES=["Rose • The second beat","Ford • Turn the wheel","Choir • The gap in the song","Weir • The last gate"]
const INTRO=[
 "“Don’t stare at the edge. Watch my shoulder.”",
 "“A mill wheel never takes the river head on.”",
 "“The gap between two notes belongs to you.”",
 "“If you can read the first and last blows, you can keep a gate.”"]
const STEPS=[["Block","Strike"],["Roll","Strike"],["Strike","Block","Strike"],["Block","Roll","Strike"]]
var town
var offer=""
var rival=""
var mark=0
var points=0
var limit=0.
var g:
 get:return town.g

func setup(world):
 town=world
 if not g.state.has("seals"):g.state.seals=[]

func invite(f):
 offer=f.title
 var reward="Practice   ·   Seal already earned" if f.ward in g.state.seals else "First victory   ·   8 copper and one guild seal"
 g.story.page(TITLES[f.ward],INTRO[f.ward]+"\n"+"   →   ".join(STEPS[f.ward])+"\nComplete the sequence before three touches or 45 seconds.\nNo wounds. Stay within eight metres.\n"+reward+"\n1   Take the field     2   Decline","school")

func choice(k):
 if g.menu!="school" or k not in [KEY_1,KEY_2]:return false
 g.screen("")
 if k==KEY_2:return true
 if town.bill()>0 or g.story.combat_near or g.state.duel or rival!="":
  g.say("Settle the watch or finish your fight first")
  return true
 var f=town.roll[offer]
 rival=offer;points=0;mark=0;limit=g.time+45.
 town.armed=false;town.selected=""
 f.attack=-1.;f.wait=1.;f.guard=false;f.dodge=-1.;f.counter=0.;f.responses=0
 g.say(hint())
 return true

func hint():
 var f=town.roll[rival]
 var move=STEPS[f.ward][mark]
 if move=="Block":move=g.instruction("Hold Q","Hold Guard")
 if move=="Roll":move=g.instruction("X • Roll","Roll")
 return "%s   ·   %d/3 touches   ·   %d s"%[move,points,maxi(0,ceili(limit-g.time))]

func stop(reason):
 if rival=="":return
 var f=town.roll[rival]
 f.attack=-1.;f.guard=false;f.dodge=-1.;f.wait=1.;f.counter=0.
 rival="";town.selected="";g.buffered_strike=0.
 g.say(reason)

func tick():
 if rival=="":return
 var f=town.roll[rival]
 if g.time>=limit or town.bill()>0 or g.you.body.position.distance_to(f.body.position)>8. or g.you.body.position.distance_to(f.home)>15.:
  stop("Field left   ·   Ask the watch to try again")

func score(event):
 var f=town.roll[rival]
 if event=="Touch":
  points+=1
  if points>=3:stop("Three touches   ·   The watch wins");return
 elif STEPS[f.ward][mark]==event:
  mark+=1
  if mark==STEPS[f.ward].size():
   if f.ward in g.state.seals:stop("Clean sequence   ·   Practice complete")
   else:
    g.state.seals.append(f.ward)
    g.state.coins+=8
    var key=town.WARDS[f.ward]
    g.state.standing[key]=mini(4,g.state.standing.get(key,0)+1)
    stop("Watch seals   ·   %d/4   ·   8 copper"%g.state.seals.size())
    g.write_save()
   return
 g.say(hint())
