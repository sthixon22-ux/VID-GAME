class_name MirefenRules
extends RefCounted
# Additive campaign revision; schema-four hero files remain readable.
static func defaults() -> Dictionary:
 return {"version":2,"audience":false,"investigating":false,"readings":[],"sluice_key":false,"entrance_open":false,"reliquary_west":false,"reliquary_east":false,"reliquary_cleared":false,"reported":false,"desert_clue":false,"cache":false,"reeds":[]}
static func campaign(hero:Dictionary) -> Dictionary:
 if not hero.get("campaign") is Dictionary: hero.campaign={}
 for key in defaults():
  if not hero.campaign.has(key): hero.campaign[key]=defaults()[key]
 return hero.campaign
# Save layout v1 used one combined town/causeway. Progress dictionaries and
# encounter IDs are unchanged; only wilderness position and gate state migrate.
static func migrate_layout(hero:Dictionary,previous_version:int):
 var c=campaign(hero)
 if previous_version>=2:return
 c.version=2
 var area=str(hero.journey.region)
 if area=="reliquary" or c.reliquary_cleared or c.reliquary_west or c.reliquary_east:
  c.entrance_open=bool(c.sluice_key)
 if area=="mirefen":
  var saved=hero.journey.get("position",[0,0,4])
  var p=Vector3(float(saved[0]),0,float(saved[2]))
  if p.z< -18:
   hero.journey.region="mirefen_river"
   p=MirefenLayout.safe_river_position(p)
   hero.journey.position=[p.x,p.y,p.z]
 elif area=="reliquary":
  c.entrance_open=bool(c.sluice_key)
static func goal(hero:Dictionary)->String:
 var c=campaign(hero)
 var area=str(hero.journey.region)
 if c.reported:
  return "Return along the river road to Reedcross · eastern caravan arch leads to Sahir" if area=="mirefen_river" else "Eastern caravan road open · travel to Sahir from Reedcross"
 if c.reliquary_cleared:return "Leave the Reliquary and follow the river road to Warden Iona in Reedcross"
 if c.sluice_key:
  if area=="reliquary":return "Drain the west basin, divert the east channel, quiet the heart"
  if area=="mirefen":return "Follow Reedcross's north sluice road to the River · use Iona’s key"
  return "Cross the ferry bridges to the Sunken Reliquary · enter the doorway" if c.entrance_open else "Cross the river to the Sunken Reliquary · turn the iron sluice lever"
 if c.readings.size()==3:return "Bring the three water-readings back to Warden Iona in Reedcross"
 if c.investigating:
  return "Take the north sluice road to Mirefen River" if area=="mirefen" else "Read three blue survey stones across the river banks (%s/3)" % c.readings.size()
 if c.audience:return "Speak with Warden Iona at Reedcross's northern square"
 return "Meet King Aldren and his messenger in Reedcross"
static func collect(hero:Dictionary,kind:String,index:int)->bool:
 var c=campaign(hero)
 if kind not in ["readings","reeds"] or c[kind].has(index):return false
 if kind=="readings" and not c.investigating:return false
 c[kind].append(index)
 return true
static func valve(hero:Dictionary,west:bool)->String:
 var c=campaign(hero)
 if not c.sluice_key:return "Iona’s sluice key is required."
 if not west and not c.reliquary_west:return "Drain the western basin first."
 c["reliquary_west" if west else "reliquary_east"]=true
 return "West basin drained. Cross the dry bed to the eastern valve." if west else "East flow diverted. The inner passage is open."
