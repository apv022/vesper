extends RefCounted
# The two witnesses can be read in either order. Keep prayer available
# throughout the case, including after a wrong reading or a cancelled choice.
const SITES=preload("res://shrines.gd").PAIRS
const TITLE="V   •   The missing cubit"
const GUIDE=[
 "Hear the reed cutters at the seat of petitions.",
 "Read the toll stone at Sobek & Thoth.",
 "Compare the west burial tally and the north sun dial.",
 "Find the notch at Anubis & Osiris.",
 "Read the shadow at Horus & Ra.",
 "Set the true flood line at Seth & Isis.",
 "Return to the seat of petitions to settle the debt."]
const MASK=[1,2,4,8]
func step(s):
 return {0:1,1:2,3:4,5:3,7:5,15:6}.get(s.get("cubit",0),1)
func open(s):
 return s.muster==8 and s.get("river_order","")==""
func goal(c):
 var i=step(c.s)
 if not c.s.has("cubit") or i==6:return c.muster_locator()
 var t=SITES[[0,0,1,1,2,3][i]]
 return [t,c.points[t]]
func journal(c):
 var n=c.s.get("cubit",0)
 var lines=[GUIDE[step(c.s)] if c.s.has("cubit") else GUIDE[0]]
 if n&1:lines.append("The tax roll claims nine cubits. Each excess cubit costs a boat.")
 if n&2:lines.append("West   ·   The ferry step stands six cubits above the bed.")
 if n&4:lines.append("North   ·   The flood rose one cubit above the ferry step.")
 if n&8:lines.append("Two boats were taken on a false reading.")
 c.page(TITLE,"\n".join(lines))
func use(c,t):
 var s=c.s
 if not open(s):return false
 if t==c.muster.CHAIR:
  if not s.has("cubit"):
   var paid=s.reward_day==c.g.climate.solar.day
   c.muster.use(t)
   s.cubit=0
   var pay="The assembly has shared its meal." if s.constitution=="assembly" else "The steward has delivered your levy."
   if paid:pay="The petitions are done. One child stays behind."
   c.page(TITLE,pay+"\nA child holds out two oarlocks. “Your men took our boats.\nThey said the flood reached nine. My father can still\nstand on the roof.”\n"+GUIDE[1])
   c.g.write_save()
   return true
  if s.cubit==15:
   c.page("Two boats, one river",("The assembly divides evenly." if s.constitution=="assembly" else "Your seal is the only vote.")+" The child waits.\n1   Return both boats to the cutters   ·   One extra loaf daily\n2   Fund a ferry clinic   ·   Free travel, daily draught\nThe clinic takes any levy income.","river")
   return true
  return false
 var i=SITES.find(t)
 if i<0 or not s.has("cubit") or s.cubit&MASK[i]:return false
 if i in [1,2] and (s.cubit&1)==0:return false
 if i==3 and s.cubit!=7:return false
 c.prayer=t
 c.page(t,"A fresh chisel mark cuts across the old inscription.\n1   Trace the flood marks     2   Offer a prayer","trace")
 return true
func choice(c,k):
 var s=c.s
 var g=c.g
 if not open(s) or not s.has("cubit"):return false
 if g.menu=="trace" and k in [KEY_1,KEY_2]:
  if k==KEY_2:c.pray(c.prayer);return true
  var i=SITES.find(c.prayer)
  if i<0:return false
  if i==3:
   c.page("A line for Isis","The tax man carved a nine. What should the stone read?\n1   Six cubits       2   Seven cubits       3   Eight cubits","measure")
   return true
  s.cubit|=MASK[i]
  var clue=["Thoth’s roll reads nine. Under the wax, two hulls are drawn.\nA boat was owed for each cubit over the true mark.","A ferryman lies here. His daughters carved the height\nof his last step above the river bed. Six cubits.","At noon the bronze pin points to a band of dried silt.\nThe water cleared the ferry step by one cubit."][i]
  c.page(SITES[i],clue+"\n"+GUIDE[step(s)])
 elif g.menu=="measure" and k in [KEY_1,KEY_2,KEY_3] and s.cubit==7:
  if k!=KEY_2:
   c.page("The cord slips","Start at the river bed. Add the rise above the step.\nCheck your journal, then try again.")
   return true
  s.cubit=15
  c.page("The seventh notch","The cord fits. The king’s own signet sealed a false account.\n"+GUIDE[6])
 elif g.menu=="river" and k in [KEY_1,KEY_2] and s.cubit==15:
  s.river_order="cutters" if k==KEY_1 else "crossing"
  if k==KEY_2:s.fare=true
  c.page("The missing cubit","The girl takes the oarlocks back. At dawn the cutters\nbring the first baskets of grain to your door." if k==KEY_1 else "The treasury pays the families from the levy. The child\nrings the bell for the first crossing. Take the ferry for\na healing draught once a day.")
 else:return false
 g.sound("sign",-10)
 g.write_save()
 return true
