extends RefCounted
# A field record assembled from save evidence. A player may deliberately
# interrupt an investigation and return to it without losing clues.
var c
var g:
 get:return c.g
var s:
 get:return c.s
const TITLES=["Roadside bells","Salvage claim","Burial slates"]
const LEADS=[
 "Three bells can recall the Unsworn. Ring all three before\nasking for the watch key. Each bell pays six copper.",
 "Find every float before negotiating at Wreck Bay to claim\nthe ship. The lead key and the cord identify its owner.",
 "Bring all three slates to the gauge in the underworks.\nThey give you another way past the Keeper."]
func setup(campaign):
 c=campaign
 if not s.has("trail_book"):s.trail_book=-1
func remaining(i):
 var sites=[c.compact.BELLS,c.brine.CACHE,c.reign.TRACES][i]
 var found=[s.bells,s.floats,s.slates][i]
 var open=[]
 for j in 3:
  if (j if i==2 else sites[j]) not in found:open.append(sites[j])
 return open
func tracking():
 return s.trail_book>=0 and not remaining(s.trail_book).is_empty()
func goal():
 var next=""
 var best=INF
 for site in remaining(s.trail_book):
  var d=c.pos.distance_squared_to(c.points[site])
  if d<best:next=site;best=d
 return c.reign.locate(next)
func overview():
 if tracking():
  var i=s.trail_book
  var missing=remaining(i)
  c.page(TITLES[i],LEADS[i]+"\nStill missing   ·   "+", ".join(missing))
 else:c.journal()
 var text=g.panel.trim_suffix("\n"+g.instruction("E   Continue","Tap Continue"))
 g.screen(text+"\n1   Decisions     2   Field notes     3   Follow the crown")
 g.menu="chronicle"
func archive():
 var record=[]
 if s.water!="":record.append("The compact   ·   "+("Mill water" if s.water=="mill" else "Reed water"))
 if s.has("hearing"):record.append("First decree   ·   "+("Public ovens" if s.hearing=="bread" else "Free crossings"))
 if s.verdict!="":record.append("The third bow   ·   "+("Testimony published" if s.verdict=="publish" else "Royal pardon"))
 if s.salt_law!="":record.append("Chain Lift   ·   "+("Crew shares" if s.salt_law=="shares" else "Wages"))
 if s.water_law!="":record.append("Clean water   ·   "+("Fever ward" if s.water_law=="care" else "Grain"))
 if s.names_law!="":record.append("The names   ·   "+("Sealed" if s.names_law=="sealed" else "Public"))
 if s.testimony!="":record.append("Edda   ·   "+("Released" if s.testimony=="mercy" else "Confession"))
 if s.settlement!="":record.append("The army   ·   "+("Fishers" if s.settlement=="fleet" else "Paid guard"))
 if s.trial!="":record.append("Iven   ·   "+("Trial" if s.trial=="trial" else "Field work"))
 if s.constitution!="":record.append("The law   ·   "+("Assembly" if s.constitution=="assembly" else "Royal seal"))
 if s.has("river_order"):record.append("Flood boats   ·   "+("Reed cutters" if s.river_order=="cutters" else "Public crossing"))
 if s.has("pilot"):record.append("The Jackal Light   ·   "+("Pilot guild" if s.pilot=="guild" else "Royal watch"))
 if s.get("porter_case","") in c.porter.ORDERS:record.append("Ada   ·   "+c.porter.ORDERS[s.porter_case])
 if record.is_empty():record.append("Iven’s hand is on every law in the city. Yours is on none.")
 c.page("The record of the crown","\n".join(record))
func notes():
 var lines=[]
 for i in 3:
  lines.append("%d   %s   ·   %d / 3"%[i+1,TITLES[i],3-remaining(i).size()])
 c.page("Field notes","Choose a trail to mark its nearest lost object.\n"+"\n".join(lines)+"\nWatch school   ·   %d / 4     Winter light   ·   %d / 7"%[s.seals.size(),s.parcel]+"\nLamp tax   ·   %d / 5     Lost silver   ·   %d / 7"%[s.oil,s.mint],"notes")
func choice(k):
 if g.menu not in ["notes","chronicle"] or k not in [KEY_1,KEY_2,KEY_3]:return false
 if g.menu=="chronicle":
  if k==KEY_1:archive();return true
  if k==KEY_2:notes();return true
  s.trail_book=-1
 else:
  var i=k-KEY_1
  if remaining(i).is_empty():
   c.page(TITLES[i],"All three accounted for. Your compass is unchanged.")
   return true
  s.trail_book=i
 s.oil_track=false;s.mint_pin=false;s.follow_parcel=false
 g.write_save()
 overview()
 return true
