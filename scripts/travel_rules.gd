class_name TravelRules
extends RefCounted
const TOWNS={"forest":"Willowbrook","mirefen":"Reedcross","sahir":"Qasira","kharholt":"Kharholt Forge","canopy":"Leafhaven","nivehold":"Snowmere","galecrest":"Galecrest Port","underdeep":"Vesper Archive","cinderfall":"Cinderfall Encampment","mournglen":"Mournglen Refuge","black_march":"Black March Outpost","demon_citadel":"Crossing Refuge","aurel":"Capital Aurel"}
const ENTRANCES={"dungeon":["forest",Vector3(64,0,-57)],"reliquary":["mirefen_river",MirefenLayout.RELIQUARY_RETURN],"emberglass":["sahir",Vector3(0,0,-46)],"ironroot":["kharholt",Vector3(0,0,-46)],"verdant_fangs":["canopy",Vector3(0,0,-46)],"frostbound":["nivehold",Vector3(0,0,-46)],"stormwatch":["galecrest",Vector3(0,0,-46)],"hollow_crown":["underdeep",Vector3(0,0,-46)],"ashen_crucible":["cinderfall",Vector3(0,0,-46)],"broken_oaths":["mournglen",Vector3(0,0,-46)],"obsidian_gate":["black_march",Vector3(0,0,-46)],"vaelor_keep":["demon_citadel",Vector3(0,0,-46)],"aurel_royal_keep":["aurel",Vector3(0,0,-46)]}
static func discovered(hero:Dictionary)->Array:
 var result:Array=["forest"]
 if hero.journey.finished:result.append("mirefen")
 if hero.get("campaign",{}).get("reported",false):result.append("sahir")
 for region in ExpeditionRules.regions:
  if region!="sahir" and ExpeditionRules.accessible(hero,region):result.append(region)
 return result
static func escape(hero:Dictionary)->bool:
 var area=str(hero.journey.region)
 if not ENTRANCES.has(area):return false
 var destination=ENTRANCES[area]
 hero.journey.region=destination[0]
 State.remember_position(destination[1])
 return true
static func town(hero:Dictionary,destination:String)->bool:
 if not discovered(hero).has(destination):return false
 hero.journey.region=destination
 State.remember_position(Vector3(0,0,5) if destination=="forest" else Vector3(0,0,10) if ExpeditionRules.is_region(destination) else Vector3(0,0,3))
 return true
static func breadcrumb(area:String,action:String):
 var path="user://journey-events.log"
 if FileAccess.file_exists(path):
  var existing=FileAccess.open(path,FileAccess.READ)
  var length=existing.get_length() if existing else 0
  if existing:existing.close()
  if length>262144:
   if FileAccess.file_exists(path+".previous"):DirAccess.remove_absolute(path+".previous")
   DirAccess.rename_absolute(path,path+".previous")
 var file=FileAccess.open(path,FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
 if file:
  file.seek_end();file.store_line(JSON.stringify({"time":Time.get_datetime_string_from_system(),"area":area,"action":action}));file.close()
static func resource_sample(area:String):
 # These are local coarse diagnostics only. Some backends report 0 for
 # video/texture bytes, so that value is not evidence of no GPU allocation.
 var counters={"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),"objects":int(Performance.get_monitor(Performance.OBJECT_COUNT)),"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),"static_bytes":int(Performance.get_monitor(Performance.MEMORY_STATIC)),"video_bytes":int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)),"texture_bytes":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),"fps":int(Performance.get_monitor(Performance.TIME_FPS))}
 breadcrumb(area,"resource sample "+JSON.stringify(counters))
static func waypoints(hero:Dictionary)->Array:
 return {
  "forest":[["Willowbrook",Vector3.ZERO],["Woodland crossing",Vector3(0,0,-20)],["Sunmeadow trail",Vector3(40,0,-54)],["Shrine approach",Vector3(64,0,-57)]],
  "mirefen":[["Reedcross square",Vector3(0,0,3)],["North sluice road",MirefenLayout.TOWN_RETURN]],
  "mirefen_river":[["Reedcross road",MirefenLayout.RIVER_START],["East ferry",Vector3(16,0,-35)],["Reliquary approach",MirefenLayout.RELIQUARY_RETURN]],
  "sahir":[["Qasira",Vector3(0,0,10)],["Oasis approach",Vector3(-27,0,-12)],["Observatory",Vector3(-22,0,-35)],["Kharholt pass",Vector3(36,0,-40)]],
  "demon_citadel":[["Crossing Refuge",Vector3(0,0,10)],["Refugee terrace",Vector3(-27,0,-10)],["Tether works",Vector3(26,0,-14)],["Citadel approach",Vector3(0,0,-46)]],
  "aurel":[["Capital Aurel",Vector3(0,0,10)],["Civil quarter",Vector3(-26,0,-8)],["Trade hall",Vector3(28,0,-17)],["Royal keep approach",Vector3(0,0,-46)]],
  "black_march":[["Black March Outpost",Vector3(0,0,10)],["Border pilgrimage",Vector3(-27,0,-10)],["Toll arch",Vector3(26,0,-14)],["Gate approach",Vector3(0,0,-46)]],
  "mournglen":[["Mournglen Refuge",Vector3(0,0,10)],["Treaty memorial",Vector3(-27,0,-10)],["Border post",Vector3(29,0,-15)],["Palace approach",Vector3(0,0,-46)]],
  "cinderfall":[["Relief camp",Vector3(0,0,10)],["Displaced settlement",Vector3(-26,0,-11)],["Coolant works",Vector3(27,0,-17)],["Crucible approach",Vector3(0,0,-46)]],
  "underdeep":[["Vesper Archive",Vector3(0,0,10)],["Treaty gallery",Vector3(-24,0,-10)],["Crown of roots",Vector3(28,0,-16)],["Vault approach",Vector3(0,0,-46)]],
  "galecrest":[["Galecrest",Vector3(0,0,10)],["Breakwater",Vector3(-30,0,-6)],["Wreck approach",Vector3(29,0,-20)],["Spire approach",Vector3(0,0,-46)]],
  "nivehold":[["Snowmere",Vector3(0,0,10)],["Lost shelter",Vector3(-27,0,-8)],["Silver pass",Vector3(26,0,-14)],["Citadel approach",Vector3(0,0,-46)]],
  "canopy":[["Leafhaven",Vector3(0,0,10)],["Rootgate nursery",Vector3(-27,0,-8)],["Broken embassy",Vector3(26,0,-14)],["Temple approach",Vector3(0,0,-46)]],
  "kharholt":[["Forge town",Vector3(0,0,10)],["Splitpine overlook",Vector3(-27,0,-8)],["Stormwatch ruins",Vector3(26,0,-14)],["Bastion approach",Vector3(0,0,-46)]]
 }.get(str(hero.journey.region),[])
static func flight(hero:Dictionary,index:String)->bool:
 if not index.is_valid_int():return false
 var points=waypoints(hero);var selected=int(index)
 if selected<0 or selected>=points.size():return false
 State.remember_position(points[selected][1])
 return true
