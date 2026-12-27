class_name ExpeditionRules
extends RefCounted
static var regions:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/frontier_regions.json"))
static func defaults()->Dictionary:
 return {"chests":[],"discoveries":[],"inscriptions":[],"briefed":[],"cleared":[],"arrivals":[],"reports":[],"side_claimed":[],"mirrors":[0,0,0],"lifts":[],"rooms":[],"boss_intro":[],"vines":[],"warmth":[],"ice_switches":[],"wind_angles":{},"wind_rods":[],"seal_inputs":{},"memory_seals":[],"ancestry_revealed":false,"coolant_settings":{},"cooled_channels":[],"echoes_reconciled":[],"seren_met":false,"ward_choices":{},"allegiance":"","ending":"","postgame":false,"anchor_steps":{},"court_decrees":[]}
static func progress(hero:Dictionary)->Dictionary:
 var c=MirefenRules.campaign(hero)
 if not c.get("expedition") is Dictionary:c.expedition={}
 for key in defaults():
  if not c.expedition.has(key):c.expedition[key]=defaults()[key]
 return c.expedition
static func region_for(area:String)->String:
 for region in regions:
  if regions[region].dungeon==area:return region
 return area
static func is_region(area:String)->bool:return regions.has(area)
static func is_dungeon(area:String)->bool:return region_for(area)!=area and regions.has(region_for(area))
static func is_area(area:String)->bool:return is_region(area) or is_dungeon(area)
static func boss_region(species:String)->String:
 for region in regions:
  if regions[region].boss==species:return region
 return ""
static func room_guard(id:int)->bool:
 for region in regions:
  var start=int(regions[region].get("encounter_base",int(regions[region].number)*1000))+100
  if id>=start and id<start+100:return true
 return false
static func scene(area:String)->String:return "res://scenes/"+area+".tscn"
static func accessible(hero:Dictionary,area:String)->bool:
 var p=progress(hero)
 var region=region_for(area)
 if not regions.has(region):return false
 if region=="sahir":return hero.campaign.get("reported",false)
 return p.cleared.has(regions[region].prior) and (not regions[region].get("requires_ancestry",false) or p.ancestry_revealed) and (not regions[region].get("requires_seren",false) or p.seren_met) and (not regions[region].has("requires_allegiance") or p.allegiance==regions[region].requires_allegiance)
static func count(hero:Dictionary,region:String)->int:
 var p=progress(hero)
 var n=0
 for i in 3:
  if p.inscriptions.has(region+str(i)):n+=1
 return n
static func goal(hero:Dictionary,region:String)->String:
 var p=progress(hero)
 var d:Dictionary=regions[region]
 if p.cleared.has(region):
  if revelation_pending(hero,region):return "Speak with the Memory Keeper to learn the sealed history" if region=="underdeep" else "Speak with the defeated ruler to witness the ending"
  if region=="mournglen" and not p.seren_met:return "Find Seren in the Mournglen Refuge"
  if regions[region].has("requires_allegiance") and p.ending==regions[region].requires_allegiance:return "CAMPAIGN COMPLETE · "+("the crossings remain free" if p.ending=="human_crown" else "the blockade has ended")+" · explore the world"
  if region=="black_march":
   if p.allegiance.is_empty():return "Return to Avar and make your final allegiance decision"
   return "Chosen oath: oppose "+("Vaelor" if p.allegiance=="human_crown" else "Aldren")+" · follow the final road"
  if not p.reports.has(region):return "Return to "+str(d.quest_npc)+" for the next road"
  return d.goal_cleared
 if p.briefed.has(region):
  return d.title+" · Solve chamber mechanisms and face the guardian" if is_dungeon(str(hero.journey.region)) else RoadStory.action(region)+" at "+str(d.title)+" (north)"
 var read=count(hero,region)
 if read==0:return "Speak with "+str(d.quest_npc)+" in "+str(d.town)+" · explore freely"
 if read==3:return "Bring the three records to "+str(d.quest_npc)
 return "Discover the three marked sites (%s/3); then return to %s" % [read,d.quest_npc]
static func boss_win(species:String):
 var region=boss_region(species)
 if region.is_empty():return
 var p=progress(State.hero)
 if not p.cleared.has(region):
  p.cleared.append(region)
  State.grant_item(regions[region].boss_reward)
  State.notice="Guardian restored. Return to "+regions[region].quest_npc+"."
static func revelation_pending(hero:Dictionary,region:String)->bool:
 var p=progress(hero)
 if region=="underdeep":return p.cleared.has(region) and not p.ancestry_revealed
 return regions.has(region) and regions[region].has("requires_allegiance") and p.cleared.has(region) and p.ending.is_empty()
static func complete_guardian_dialogue(region:String):
 if not revelation_pending(State.hero,region):return
 var p=progress(State.hero)
 if region=="underdeep":
  p.ancestry_revealed=true
  State.notice="The sealed name is known. Your choices remain your own."
 elif regions[region].has("requires_allegiance") and p.allegiance==regions[region].requires_allegiance:
  p.ending=p.allegiance;p.postgame=true
  State.notice="Campaign complete. Your chosen oath is remembered. Explore freely."
 State.save_game()
static func meet_seren():
 var p=progress(State.hero)
 if p.cleared.has("mournglen") and p.ancestry_revealed and not p.seren_met:
  p.seren_met=true
  State.notice="Seren is alive. You are free to choose your own oath."
  State.save_game()
static func final_destination(hero:Dictionary)->String:
 var destination={"human_crown":"demon_citadel","demon_throne":"aurel"}.get(progress(hero).allegiance,"")
 return destination if regions.has(destination) else ""
static func choose_allegiance(choice:String)->bool:
 var p=progress(State.hero)
 if choice not in ["human_crown","demon_throne"] or not p.cleared.has("black_march") or not p.seren_met or not can_open(State.hero,"black_march") or not p.allegiance.is_empty():return false
 p.allegiance=choice
 if not State.save_game():p.allegiance="";return false
 return true
static func can_open(hero:Dictionary,region:String)->bool:
 var p=progress(hero)
 match regions[region].mechanic:
  "mirrors":return p.mirrors==[1,3,2]
  "lifts":return p.lifts.has("west") and p.lifts.has("east")
  "vines":return p.vines.has(region+"0") and p.vines.has(region+"1") and p.vines.has(region+"2")
  "heat":return p.ice_switches.has(region+"0") and p.ice_switches.has(region+"1") and p.ice_switches.has(region+"2")
  "wind":return p.wind_rods.has(region+"0") and p.wind_rods.has(region+"1") and p.wind_rods.has(region+"2")
  "ancestral":return p.memory_seals.has(region+"0") and p.memory_seals.has(region+"1") and p.memory_seals.has(region+"2")
  "coolant":return p.cooled_channels.has(region+"0") and p.cooled_channels.has(region+"1") and p.cooled_channels.has(region+"2")
  "echoes":return p.echoes_reconciled.has(region+"0") and p.echoes_reconciled.has(region+"1") and p.echoes_reconciled.has(region+"2")
  "wards":return p.ward_choices.has(region+"0") and p.ward_choices.has(region+"1") and p.ward_choices.has(region+"2")
  "anchors":return int(p.anchor_steps.get(region+"0",0))==2 and int(p.anchor_steps.get(region+"1",0))==2 and int(p.anchor_steps.get(region+"2",0))==2
  "decrees":return p.court_decrees.has(region+"0") and p.court_decrees.has(region+"1") and p.court_decrees.has(region+"2")
 return false
