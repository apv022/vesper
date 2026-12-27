extends RefCounted
# An optional hearing. Only accepting a witness changes the old ferry save.
const ADA="Ada • porter"
const BATA="Bata • scribe"
const ORDERS={
 "rotate":"Pilots share the dawn shift",
 "seal":"One seal for both banks",
 "wage":"Paid night crew"}

func talk(c,t):
 var s=c.s
 if not s.has("pilot") or t not in [ADA,BATA]:return false
 var stage=s.get("porter_case","")
 var guild=s.pilot=="guild"
 if stage in ORDERS:
  var reply="“I still have the rope burn. At least I see my son at supper.”"
  if stage=="seal":reply="“One clay seal, both ways. My boy ties it to my rope.”"
  elif stage=="wage":reply="“I take the night rope now. I get paid before the first boat.”"
  if t==BATA:reply="“Read the new line yourself, Majesty.”\n"+ORDERS[stage]
  c.page(t,reply)
 elif t==ADA:
  if stage=="heard":
   c.page(t,"“Take my mark to Bata. The scribe works here in Rose Market.\nAsk who pulls the rope before sunrise.”")
  else:
   var account="“I saw your hands bleed on the rope, Majesty.\nThe pilots call it free. I work a second shift for my passage.”"
   if not guild:account="“We pulled the same rope, Majesty. I paid to cross.\nThe watch took a second toll to bring my empty cart home.”"
   c.page(t,account+"\n1   Take Ada’s testimony to Bata\n2   Hear her another day","porter")
 elif stage=="heard":
  var ledger="“Two thumbprints for one day. Both Ada’s.\nThe pilots left their own line blank.”\n1   Put each pilot on the dawn rota"
  if not guild:ledger="“The watch counts a cart on each bank.\nHere’s Ada’s mark beside both charges.”\n1   Seal each cart for the return trip"
  c.page(t,ledger+"\n2   Hire the porters for paid night duty instead","roster")
 else:return false
 return true

func choice(c,k):
 var s=c.s
 if not s.has("pilot") or k not in [KEY_1,KEY_2]:return false
 if c.g.menu=="porter" and not s.has("porter_case"):
  if k==KEY_2:
   c.g.screen("")
   return true
  s.porter_case="heard"
  c.page("A thumbprint in clay","Ada presses her thumb into the wet tablet.\n“Don’t let them smooth it over.”\nFind Bata the scribe in Rose Market.")
 elif c.g.menu=="roster" and s.get("porter_case")=="heard":
  var order="rotate" if s.pilot=="guild" else "seal"
  if k==KEY_2:order="wage"
  s.porter_case=order
  var line="Bata scratches the pilots’ names beside the rising sun.\nAda takes the afternoon shift."
  if order=="seal":line="Bata strings a clay seal through the cart’s axle.\nThe watch returns Ada’s second toll."
  if order=="wage":
   line=("The pilots open their strongbox." if s.pilot=="guild" else "The watch returns the second toll and opens its purse.")+"\nAda trades her day rounds for paid work after sunset."
  c.page("The first boat",line+"\n"+ORDERS[order])
 else:return false
 c.g.write_save()
 return true

func journal(c):
 var cause="a second shift for passage" if c.s.pilot=="guild" else "a second toll on empty carts"
 c.page("The first boat","Ada’s testimony   ·   "+cause+"\nFind Bata the scribe among the Rose Market stalls.\nLook for the second thumbprint.")
