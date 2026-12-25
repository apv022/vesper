extends RefCounted
# The lamp tax. Every name here belongs to a mobile, vulnerable adult.
const NAMES=["Nox • lamplighter","Jori • scribe","Wren • lamplighter","Dun • carrier","Nox • lamplighter"]
const TOWNS=["Rose Market","Saffron Ford","High Choir","Ash Weir","Rose Market"]
const HINTS=[
 "Find Nox after dusk among the stalls of Rose Market.",
 "Jori keeps the scales at Saffron Ford. Ask for the oil account.",
 "Ask Wren at High Choir why the brass measure was cut.",
 "Find Dun at Ash Weir. Look for a seal inside his empty flask.",
 "Bring the flask back to Nox on the night shift in Rose Market."]
const LINES=[
 "“A lamp went dark last night. A cart went into the river.\nThe watch says I drank the missing oil. Smell my breath.”\nIt smells of cloves. Nox tears a page from the duty book.",
 "Jori’s ledger records a pint for every lamp. Beneath the ink\nyou find a second set of sums, half as large, struck through.\n“Look at the cup Wren uses. Then tell me which figure to sign.”",
 "Wren unscrews the base of a measuring cup. A second floor\nslides out. “I did it. Before you turn me in, ask the carrier\nwhere the other half of each pint is going.”",
 "Dun gives you a flask. Pressed into the stopper is the seal\nof the infirmary. “Those beds burn oil all night. They stopped\npaying us when the old king disappeared.”"]
var world
var s:
 get:return world.g.state
func setup(society):
 world=society
 s.merge({"oil":0,"oil_track":false,"oil_law":""})
func tracking():
 return s.oil_track and s.oil<5
func goal():
 return [NAMES[s.oil].get_slice(" •",0),world.roll[NAMES[s.oil]].body.position]
func journal():
 world.g.story.page("The short measure",HINTS[s.oil]+"\nLamplighters work 19:00–06:00.\n"+world.g.story.clock_text()+"\nUse Watch to change the compass.")
func label():
 if s.oil==5:return "Lamp tax   ·   "+s.oil_law
 return ("Resume the main road" if tracking() else "Follow the lamp tax   ·   "+TOWNS[s.oil])
func talk(t):
 var g=world.g
 if s.oil>=5 or NAMES[s.oil]!=t:return false
 if s.oil in [0,2,4] and g.climate.hour>=6 and g.climate.hour<19:
  g.story.page(t,"“Ask me on the night shift, when the watch changes.”\n19:00–06:00   ·   "+g.story.clock_text())
 elif s.oil==4:
  g.story.page("An honest pint","Nox sets two lamps on the scales. One for the road, one for a bed.\n1   Seize the false measures. Earn 24 copper and watch favour.\n2   Protect the infirmary. Receive free care during service.\nThe ledger will bear your mark.","lamps")
 elif s.oil==0:
  g.story.page("The short measure",LINES[0]+"\n1   Take the duty book     2   Leave it with Nox","oil")
 else:
  var line=LINES[s.oil]
  s.oil+=1
  g.story.page(t,line+"\n"+HINTS[s.oil]);g.write_save()
 return true
func choice(k):
 var g=world.g
 if g.menu=="watch" and k==KEY_4 and s.oil<5:
  s.oil_track=not tracking()
  if tracking():s.mint_pin=false;s.trail_book=-1;journal()
  else:g.screen("")
 elif g.menu=="oil" and k in [KEY_1,KEY_2]:
  if k==KEY_1:s.oil=1;s.mint_pin=false;s.trail_book=-1;s.oil_track=true;journal()
  else:g.screen("")
 elif g.menu=="lamps" and k in [KEY_1,KEY_2] and s.oil==4:
  s.oil=5;s.oil_track=false
  if k==KEY_1:
   s.oil_law="Full measure";s.coins+=24
   s.standing["Rose Watch"]=s.standing.get("Rose Watch",0)+3
   g.story.page("Full measure","The road burns bright again. Nox walks it twice that night.\nAt the infirmary the surgeons finish before dusk.\n24 copper   ·   Rose Watch +3")
  else:
   s.oil_law="Bedside lamps"
   for district in world.WARDS.slice(1):s.standing[district]=s.standing.get(district,0)+2
   g.story.page("Bedside lamps","Nox marks every bend in white chalk. The road stays dim.\nThe infirmary keeps a lamp for you. Service restores health.\nAll western guilds +2")
 else:return false
 g.write_save()
 return true
