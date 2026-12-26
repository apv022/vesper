extends SceneTree
const Card=preload("res://hall/journey_card.gd")
func _initialize():
 var s={"stage":0,"witch":0,"pass":false,"sight":false,"coins":4,"bread":1}
 var count=0
 var cases=[
  [{},"Find Vey"],
  [{"stage":1},"Three rays"],
  [{"sight":true},"Crown Bridge"],
  [{"pass":true},"Find Daro"],
  [{"stage":2},"Return to Vey"],
  [{"stage":3},"South gate"],
  [{"stage":13},"Meet Iven"],
  [{"realm":"Heliopolis"},"First decree"],
  [{"hearing":"bread","charter":1},"Saffron Ford"],
  [{"charter":9},"The third bow"],
  [{"bow":8},"The salt coast"],
  [{"muster":8,"cubit":3},"Horus & Ra"],
  [{"river_order":"crossing","cubit":15},"The jackal light"],
  [{"pilot":"guild"},"Explore Heliopolis"],
  [{"follow_parcel":true,"parcel":1},"Ash Weir"],
  [{"oil_track":true,"oil":2},"Find Wren"],
  [{"mint_pin":true,"mint":0},"Find Erin"],
  [{"trail_book":2},"Burial slates"],
  [{"trail_book":9,"mint":-1,"oil":18,"parcel":true},"Explore Heliopolis"]
 ]
 for pair in cases:
  s.merge(pair[0],true)
  var card=Card.describe(s,Vector3.ZERO,47.2,1)
  if card.target!=pair[1] or not "48 health" in card.facts:
   push_error(str(pair,card))
   quit(1)
   return
  count+=1
 print("PASS ",count," read-only preview goals")
 quit()
