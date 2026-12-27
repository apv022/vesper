extends RefCounted
# Read-only labels. Never create a campaign to inspect a slot, or interpolate
# personal text from the save. The active campaign supplies its exact compass.
const Slots=preload("slots.gd")
const CROWN=["Find Vey","Find Daro","Return to Vey","Hart’s Rest inn","Archive of Thoth","Buried Court","Sanctuary of Ra","Orchard workshop","Palace doors","The furnace","The Black Queen","Find Iven","Leave the palace","Meet Iven"]
const CUBIT={0:"Sobek & Thoth",1:"Compare the tallies",3:"Horus & Ra",5:"Anubis & Osiris",7:"Seth & Isis",15:"Seat of petitions"}
const NOTES=["Roadside bells","Salvage claim","Burial slates"]

static func goal(s:Dictionary,p:Vector3)->String:
 # A field note tracks the nearest remaining clue dynamically.
 var trail=s.get("trail_book",-1)
 if trail is int and trail in range(3):
  var found=s.get(["bells","floats","slates"][trail],[])
  if found is Array and found.size()<3:return NOTES[trail]
 if p.x<250.:
  var mint=s.get("mint",0)
  if s.get("mint_pin")==true and mint is int and mint in range(7):
   return "Find "+preload("res://false_weight.gd").NAMES[mint].get_slice(" •",0)
  var oil=s.get("oil",0)
  if s.get("oil_track")==true and oil is int and oil in range(5):
   return "Find "+preload("res://night_book.gd").NAMES[oil].get_slice(" •",0)
  var parcel=s.get("parcel",0)
  if s.get("follow_parcel")==true and parcel is int and parcel in range(1,7):
   return preload("res://markets.gd").SIGNS[preload("res://markets.gd").DEST[parcel]]
  if s.get("porter_case")=="heard":return "Find Bata"
 if s.has("river_order"):return "The jackal light" if s.get("pilot","") not in ["guild","crown"] else "Explore Heliopolis"
 if s.get("muster")==8:return CUBIT.get(s.get("cubit",-1),"Seat of petitions")
 if s.get("levy")==10:return "The white standard"
 if s.get("vigil")==8:return "The stolen wax"
 var supply=s.get("supply",0)
 if supply==8:return "The counting house"
 if s.get("shelter","") in ["Saffron Ford","Ash Weir"] or (supply is int and supply in range(1,8)):return "The underworks"
 if s.get("brine")==11:return "Lead the convoy"
 if s.get("bow")==8:return "The salt coast"
 if s.get("realm")=="Heliopolis":
  if not s.has("hearing"):return "First decree"
  if s.get("charter")==9:return "The third bow"
 if s.stage==13:
  return ["Meet Iven","Saffron Ford","The kiln register","High Choir","The watch fire","Ash Weir","The brass sluice","Saffron Ford","Meet Iven","Rose Market"][s.get("charter",0)]
 if s.stage<3:
  if s.witch==1:return "Marsh toad"
  if s.witch==2:return "Return to Sela"
  if s.stage==1:
   if not s.sight and p.x<14:return "Three rays"
   if s.sight and not s["pass"] and p.x<18:return "Crown Bridge"
 if s.stage==3 and p.z<32 and p.x> -24 and p.x<69 and p.z> -30:return "South gate"
 if s.stage in range(8,13) and p.x<250.:return "Palace doors"
 return CROWN[s.stage]

static func stamp(id:int)->String:
 if not FileAccess.file_exists(Slots.path(id)):return "No save on disk yet"
 return "Saved   "+Time.get_datetime_string_from_unix_time(FileAccess.get_modified_time(Slots.path(id)),true).left(16)+" UTC"

static func describe(s:Dictionary,p:Vector3,hp:float,id:int,live=""):
 var day=s.get("sun_day",1)
 var hour=s.get("hour",null)
 var time="Day %d"%day if day is int and day>0 and day<100000 else ""
 if Slots.number(hour) and hour>=0 and hour<24:
  time+=("   ·   " if time else "")+"%02d:%02d"%[int(hour),int(fmod(hour,1.)*60)]
 var journey="Heliopolis" if s.get("realm")=="Heliopolis" else "The crown" if s.stage>=8 else "Rose Market" if s.stage<3 else "The sun road"
 var slot="Original" if id==0 else "Slot %d"%id
 var target=live if live else goal(s,p)
 var facts="%d health    ·    %d copper    ·    %d bread"%[ceili(hp),s.coins,s.bread]
 return {"slot":slot,"time":time,"journey":journey,"target":target,"facts":facts,"stamp":stamp(id) if not live else ""}

static func read(id:int):
 var c=Slots.read(id)
 if c==null:return {}
 return describe(c.get_value("game","state"),c.get_value("game","pos"),c.get_value("game","hp"),id)
