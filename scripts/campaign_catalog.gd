class_name CampaignCatalog
extends RefCounted

# Campaign registry: twelve main-story dungeons with two finale routes; later records remain planning.
const PATH := "res://data/campaign.json"
const CLASSES := ["Warrior", "Barbarian", "Paladin", "Wizard", "Sorcerer", "Healer", "Ranger", "Rogue", "Assassin", "Monk", "Druid", "Necromancer"]

static func load_data() -> Dictionary:
 var file := FileAccess.open(PATH, FileAccess.READ)
 if file == null:
  return {}
 var parsed = JSON.parse_string(file.get_as_text())
 return parsed if parsed is Dictionary else {}

static func validate(data: Dictionary) -> Array[String]:
 var errors: Array[String] = []
 if int(data.get("schema_version", -1)) != 1:
  errors.append("Unsupported catalog schema version")
 for key in ["regions", "towns", "dungeons"]:
  if not data.get(key) is Array:
   errors.append("Missing array: " + key)
 if not errors.is_empty():
  return errors
 var regions: Dictionary = {}
 var towns: Dictionary = {}
 var dungeons: Dictionary = {}
 for region in data.regions:
  if not region is Dictionary or String(region.get("id", "")).is_empty():
   errors.append("Region missing id")
   continue
  if regions.has(region.id):
   errors.append("Duplicate region: " + region.id)
  regions[region.id] = region
 for town in data.towns:
  if not town is Dictionary or String(town.get("id", "")).is_empty():
   errors.append("Town missing id")
   continue
  if towns.has(town.id):
   errors.append("Duplicate town: " + town.id)
  towns[town.id] = town
  if not regions.has(town.get("region_id", "")):
   errors.append("Town has unknown region: " + town.id)
  var specialties = town.get("shop_specialties", {})
  if not specialties is Dictionary:
   errors.append("Missing specialties for " + town.id)
   continue
  for name in specialties.get("classes", []):
   if not CLASSES.has(name):
    errors.append("Unknown shop class " + str(name) + " in " + town.id)
 for dungeon in data.dungeons:
  if not dungeon is Dictionary or String(dungeon.get("id", "")).is_empty():
   errors.append("Dungeon missing id")
   continue
  if dungeons.has(dungeon.id):
   errors.append("Duplicate dungeon: " + dungeon.id)
  dungeons[dungeon.id] = dungeon
  if not regions.has(dungeon.get("region_id", "")):
   errors.append("Unknown dungeon region: " + dungeon.id)
  if int(dungeon.get("level_min", -1)) < 1 or int(dungeon.get("level_max", 0)) < int(dungeon.get("level_min", -1)):
   errors.append("Invalid level band for " + dungeon.id)
 if dungeons.size() != 12:
  errors.append("Campaign must define twelve dungeons")
 for n in range(1, 13):
  var id = "dungeon_%s" % n
  if not dungeons.has(id):
   errors.append("Missing dungeon: " + id)
   continue
  var dungeon: Dictionary = dungeons[id]
  if int(dungeon.get("number", -1)) != n:
   errors.append("Dungeon order incorrect: " + id)
  for prerequisite in dungeon.get("requires", []):
   if not dungeons.has(prerequisite):
    errors.append("Missing dungeon prerequisite: " + str(prerequisite))
  if n == 12:
   var branches = dungeon.get("branch_options", {})
   if not branches is Dictionary or not branches.has("human_crown") or not branches.has("demon_throne"):
    errors.append("Final dungeon must have both allegiance branches")
 for region in regions.values():
  if not towns.has(region.get("starting_town", "")):
   errors.append("Unknown region starting town: " + region.id)
  if not dungeons.has(region.get("main_dungeon", "")):
   errors.append("Unknown region dungeon: " + region.id)
 # Playable entries must name real, loaded content, not just plans.
 var enemies:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
 var dialogue:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
 var equipment:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment.json"))
 var shops:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/shops.json"))
 for region in ExpeditionRules.regions:
  var record:Dictionary=ExpeditionRules.regions[region]
  if not regions.has(region):
   errors.append("Authored region absent from campaign catalog: "+region);continue
  var chapter:Dictionary=dungeons.get(regions[region].main_dungeon,{})
  if not chapter.get("playable",false):errors.append("Authored region not marked playable: "+region)
  if int(chapter.get("number",0))==12:
   var branch:Dictionary=chapter.get("branch_options",{}).get(record.get("requires_allegiance",""),{})
   if branch.get("final_boss_id","")!=record.boss or branch.get("region_id","")!=region or branch.get("existing_scene","")!=ExpeditionRules.scene(record.dungeon):errors.append("Final branch mismatch: "+region)
  elif chapter.get("boss_id","")!=record.boss:errors.append("Guardian ID mismatch: "+region)
  if not ResourceLoader.exists(ExpeditionRules.scene(region)) or not ResourceLoader.exists(ExpeditionRules.scene(record.dungeon)):errors.append("Missing region scene: "+region)
  if not enemies.get(record.boss,{}).get("boss",false):errors.append("Missing real guardian: "+region)
  if not equipment.has(record.boss_reward):errors.append("Missing guardian gear: "+region)
  for encounter in record.mobs:
   if not enemies.has(encounter[2]):errors.append("Missing wilderness enemy: "+str(encounter[2]))
  for foe in record.dungeon_mobs:
   if not enemies.has(foe):errors.append("Missing dungeon enemy: "+str(foe))
  for suffix in ["_intro","_key","_after","_tablet_0","_tablet_1","_tablet_2","_boss_before","_boss_after"]:
   if not dialogue.has(region+suffix):errors.append("Missing regional dialogue: "+region+suffix)
  for service in ["weapons","armor","items"]:
   var shop:Dictionary=shops.get(region+"_"+service,{})
   if shop.is_empty():errors.append("Missing regional service: "+region+" "+service)
   for item in shop.get("equipment",[]):
    if not equipment.has(item):errors.append("Unknown shop equipment: "+str(item))
  if not TownServices.DOORS.has(region):errors.append("Missing town entrances: "+region)
  if not str(record.next).is_empty() and not ExpeditionRules.regions.has(record.next):errors.append("Route points to unauthored region: "+region)
 return errors

static func dungeon(id: String) -> Dictionary:
 for entry in load_data().get("dungeons", []):
  if entry.get("id", "") == id:
   return entry
 return {}

static func region(id: String) -> Dictionary:
 for entry in load_data().get("regions", []):
  if entry.get("id", "") == id:
   return entry
 return {}
