extends RefCounted
# Nine assay stones, one hollow. Two balances identify the forged die.
# The seal changes with the existing civic record, then persists.
const NAMES=["Erin • hawker","Kelm • porter","Hest • porter","Jan • scribe","Isla • lamplighter","Hale • hawker","Erin • hawker"]
const PLACES=["Rose Market","Saffron Ford","Whitekiln","Wreck Bay","Whitekiln","Ash Weir","Rose Market"]
const MARK=["Heron","Hare","Hound"]
const HINT=[
 "Ask Erin in Rose Market who buys the prisoners’ rings.",
 "Meet Kelm at Saffron Ford on the day shift (06–19).",
 "Ask Hest for the Whitekiln balance. Find the hollow die.",
 "Show the hollow die to Jan at Wreck Bay (06–19).",
 "Find Isla under the Whitekiln lamps by night (19–06).",
 "Confront Hale in Ash Weir with the evidence.",
 "Bring the verdict and the silver to Erin at Rose Market."]
var w
var g:
 get:return w.g
var s:
 get:return g.state
func setup(world):
 w=world
 s.merge({"mint":0,"mint_pin":false,"die":-1,"weighed":false,"numbered":false,"mint_tip":false,"mint_law":""})
func tracking():
 return s.mint_pin and s.mint<7
func goal():
 var who=NAMES[s.mint]
 return [who.get_slice(" •",0),w.roll[who].body.position]
func label():
 if s.mint==7:return "Silver   ·   "+s.mint_law
 return "Unpin silver" if tracking() else "Lost silver"
func clue():
 var row=s.die/3
 var col=s.die%3
 return ("Heron vs Hare   ·   "+["Heron rises","Hare rises","level"][row] if s.weighed else "Compare the animal marks.")+"\n"+("One vs two in every set   ·   "+["one rises","two rises","level"][col] if s.numbered else "Compare the numbers.")
func journal():
 var person=w.roll[NAMES[s.mint]]
 var help=clue() if s.mint==2 else "Watch can suspend the inquiry without losing evidence."
 if person.hp<=0 or person.fear>0:help="Serve a shift in Watch to tend this witness."
 g.story.page("The lost silver",HINT[s.mint]+"\n"+person.duty+"   ·   "+g.story.clock_text()+"\n"+help)
func scales():
 g.story.page("Whitekiln   •   Nine dies","Heron, Hare, Hound. Each bears marks 1, 2 and 3.\nOne hollow die weighs less. The lighter pan rises.\n"+clue()+"\n1   Weigh animals     2   Weigh numbers     3   Name the die","balance")
func advance(title,body):
 s.mint+=1
 g.story.page(title,body+"\n"+HINT[s.mint])
func talk(t):
 if not tracking() or t!=NAMES[s.mint]:return false
 var dark=g.climate.hour<6. or g.climate.hour>=19.
 if (s.mint in [1,3] and dark) or (s.mint==4 and not dark):
  journal()
  return true
 match s.mint:
  0:advance(t,"“My husband paid for his passage with a ring. They sold\nme his seat again this morning.” Erin unfolds two tickets.\nThe same bird is stamped on both.")
  1:
   s.die=posmod(g.climate.solar.day*5+s.stage+s.parcel,9)
   advance(t,"“Every crew has its own die. I took nine from the barge.\nOne has a false bottom. It holds a second stamp.”")
  2:scales()
  3:
   g.story.page("Jan • Two columns","“One ticket to leave, one to stay. Each struck from the\nsame silver.” Jan points out a name on both lists.\n1   Warn Isla privately     2   Seal the list as court evidence","minttip")
  4:
   advance(t,"“I lit the boat out. I saw them turn it back at the chain.”\n"+("Isla gives you the pilot’s signed confession." if s.mint_tip else "Isla won't give a name. The sealed book will have to do."))
  5:
   g.story.page("Hale • The second crossing","“I sold every seat twice. Who else would feed the boats\nwhen the king took their wages?”\n"+("The pilot’s confession secures repayment without a fee." if s.mint_tip else "Without the pilot you must put up 8 copper or ask Isla again.")+"\n1   Refund the families     2   Take the case to court","mintlaw")
  6:
   s.mint=7;s.mint_pin=false
   if s.mint_law=="Refunds":
    s.fare=true;s.bread+=5
    for ward in w.WARDS.slice(1):s.standing[ward]=s.standing.get(ward,0)+2
    g.story.page(t,"The tickets burn. Erin buys passage for the whole quay.\nFive loaves   ·   Guilds +2   ·   Free ferry")
   else:
    var reward=16 if s.mint_tip else 32
    s.coins+=reward;s.standing["Rose Watch"]=s.standing.get("Rose Watch",0)+3
    g.story.page(t,"Erin takes the stand. She wears the ring on a string.\n"+str(reward)+" copper   ·   Rose Watch +3")
 g.write_save()
 return true
var mark=-1
func choice(k):
 if g.menu=="watch" and k==(KEY_5 if s.oil<5 else KEY_4) and s.mint<7:
  s.mint_pin=not tracking()
  if tracking():s.oil_track=false;s.trail_book=-1;journal()
  else:g.screen("")
 elif g.menu in ["balance","animal","number"] and k in [KEY_1,KEY_2,KEY_3]:
  if g.menu=="balance":
   if k==KEY_3:g.story.page("The maker’s mark",clue()+"\n1   Heron     2   Hare     3   Hound","animal")
   else:
    if k==KEY_1:s.weighed=true
    else:s.numbered=true
    scales()
  elif g.menu=="animal":
   mark=k-KEY_1
   g.story.page(MARK[mark],clue()+"\n1   One     2   Two     3   Three","number")
  elif mark*3+k-KEY_1==s.die:
   advance("A second stamp","Hest eases a silver disc out of the die. The reverse\nbears the mark of the prison ferry.")
  else:g.story.page("Solid bronze","Hest taps the die. It rings clear. Try the balance again.")
 elif g.menu=="minttip" and k in [KEY_1,KEY_2]:
  s.mint_tip=k==KEY_1
  advance("A folded page","A private warning may win the pilot’s trust." if s.mint_tip else "The court pays double for an untouched ledger.")
 elif g.menu=="mintlaw" and k in [KEY_1,KEY_2]:
  if k==KEY_1 and not s.mint_tip and s.coins<8:
   s.mint=3
   g.story.page("No surety","Return to Jan at Wreck Bay to reopen the book.\nWarn Isla to obtain the pilot’s signature.")
  else:
   if k==KEY_1 and not s.mint_tip:s.coins-=8
   s.mint_law="Refunds" if k==KEY_1 else "Court"
   advance("The last ticket","Hale signs the writ. A single silver ring falls out of his cuff.")
 else:return false
 g.write_save()
 return true
