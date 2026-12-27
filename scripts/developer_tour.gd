class_name DeveloperTour
extends Node
# Test-only sandbox controls; normal saves cannot call any of these routes.
static func setup():
 if not State.tour_active:return
 State.hero.profile={"created":true,"economy":true,"name":"World Tour","sex":"Female","skin":0,"hair":0,"dye":0}
 State.hero.primary="Paladin";State.hero.secondary=["Ranger","Druid"]
 State.hero.level=55;State.hero.points=999;State.hero.gold=100000;State.hero.potions=99
 State.hero.items={"ether":99,"elixir":99,"camp_kit":99,"treat":99}
 for item in State.equipment_data:State.grant_item(item)
 for c in State.hero.skills:State.hero.skills[c]=State.classes[c].nodes.map(func(n):return n.id)
 for f in State.weapon_trees:State.hero.weapon_skills[f]=State.weapon_trees[f].map(func(n):return n.id)
 State.hero.equipment={"Weapon":"Oathforged Sword","Shield":"Oathforged Shield","Chest":"Oathforged Plate","Helmet":"None","Gauntlets":"None","Pants":"None","Boots":"None","Accessory":"Chosen Oath Ring"}
 State.hero.journey.merge({"started":true,"finished":true,"boss":true,"entered":true,"guards":[0,1],"seals":[0,1]},true)
 State.hero.story={"intro_seen":true,"intro_pending":false,"stable_invited":true,"stable_welcomed":true,"bond_explained":true,"reedcross_call":true}
 State.hero.exploration={"herbs":[0,1,2],"quest_done":true,"shrine":true}
 State.hero.puzzles.solved=["dials","song"]
 State.choose_companion("dire_wolf")
 if State.hero.companion.records.has("dire_wolf"):
  State.hero.companion.records.dire_wolf.level=55
 State.hero.companion.postgame_unlocked=true
 prepare("forest")
 State.restore()
static func prepare(area:String):
 if not State.tour_active:return
 State.hero.journey.boss=true
 State.hero.campaign.merge({"audience":true,"investigating":true,"readings":[0,1,2],"sluice_key":true,"entrance_open":true,"reliquary_west":true,"reliquary_east":true,"reliquary_cleared":true,"reported":true},true)
 var p=ExpeditionRules.progress(State.hero)
 p.ancestry_revealed=true;p.seren_met=true
 var previous_ending=str(p.ending)
 var previous_allegiance=str(p.allegiance)
 p.cleared=["mirefen"];p.reports=[];p.briefed=[]
 for region in ExpeditionRules.regions:
  p.cleared.append(region);p.reports.append(region);p.briefed.append(region)
  for i in 3:
   var k=region+str(i)
   for field in ["inscriptions","vines","ice_switches","wind_rods","memory_seals","cooled_channels","echoes_reconciled","court_decrees"]:
    if not p[field].has(k):p[field].append(k)
   p.ward_choices[k]="repair";p.anchor_steps[k]=2
 p.mirrors=[1,3,2];p.lifts=["west","east"]
 var region=ExpeditionRules.region_for(area)
 p.allegiance="demon_throne" if region=="aurel" else ("human_crown" if region=="demon_citadel" or previous_allegiance.is_empty() else previous_allegiance)
 if not previous_ending.is_empty() and (previous_ending!=p.allegiance or area in ["vaelor_keep","aurel_royal_keep"]):
  p.ending="";p.postgame=false
 if ExpeditionRules.is_dungeon(area):p.cleared.erase(region)
 if area=="dungeon":State.hero.journey.boss=false
 if area=="reliquary":State.hero.campaign.reliquary_cleared=false
 State.restore()
static func destinations()->Array:
 var result=[["Willowbrook · camp","forest",Vector3.ZERO],["Moonleaf Bondyard","stable",Vector3(0,0,8.7)],["Whisperwood","forest",Vector3(0,0,-20)],["Sunmeadow Plains","forest",Vector3(40,0,-54)],["Verdant Shrine · exterior","forest",Forest.SHRINE+Vector3(0,0,3)],["Rootbound Sanctuary · dungeon","dungeon",Vector3.ZERO],["Reedcross","mirefen",Vector3(0,0,4)],["Mirefen River","mirefen_river",MirefenLayout.RIVER_START],["Sunken Reliquary","reliquary",Vector3(0,0,4)]]
 for region in ExpeditionRules.regions:
  var d=ExpeditionRules.regions[region]
  result.append([str(d.town)+" · "+str(d.name),region,Vector3(0,0,10)])
  for location in d.locations:result.append([str(d.name)+" · "+str(location[2]),region,Vector3(location[0],0,location[1])])
  result.append([str(d.title)+" · dungeon",str(d.dungeon),Vector3.ZERO])
 return result
static func bosses()->Array:
 var result=[["Hollow Warden","dungeon","warden",200,Vector3(0,0,-25)],["Reliquary Keeper","reliquary","reliquary_keeper",2300,Vector3(0,0,-40)],["Warden Echo · optional rematch","forest","warden",1000,Vector3.ZERO]]
 for region in ExpeditionRules.regions:
  var d=ExpeditionRules.regions[region]
  result.append([str(d.boss_title),str(d.dungeon),str(d.boss),int(d.boss_id),Vector3(0,0,-34)])
 return result
static func route(area:String,pos:Vector3)->bool:
 if not State.tour_active:return false
 if area not in ["forest","stable","mirefen","mirefen_river","dungeon","reliquary"] and not ExpeditionRules.is_area(area):return false
 prepare(area)
 State.hero.story.intro_pending=false;State.hero.story.intro_seen=true
 State.hero.journey.region=area;State.remember_position(pos)
 return true
static func fight(entry:Array)->bool:
 if not route(entry[1],entry[4]):return false
 State.enemy_id=entry[2];State.encounter_id=entry[3]
 return true
static func ending(choice:String)->bool:
 if not State.tour_active or choice not in ["human_crown","demon_throne"]:return false
 var region="demon_citadel" if choice=="human_crown" else "aurel"
 var area=ExpeditionRules.regions[region].dungeon
 route(area,Vector3(0,0,-34))
 var p=ExpeditionRules.progress(State.hero)
 p.cleared.append(region)
 ExpeditionRules.complete_guardian_dialogue(region)
 return p.ending==choice
var menu:VBoxContainer
var dialogue:Dialogue
func _ready():
 if not State.tour_active:
  get_tree().change_scene_to_file.call_deferred("res://scenes/title.tscn");return
 menu=UI.panel(self,Vector2(170,45),Vector2(940,625))
 UI.label(menu,"DEVELOPER WORLD TOUR · disposable sandbox").add_theme_font_size_override("font_size",30)
 UI.label(menu,"Choose a destination. Dungeons have their story gates opened with guardian battles available. This is a level 55 inspection hero; nothing is saved to your normal adventure.")
 UI.button(menu,"Resume current area",func():get_tree().change_scene_to_file(State.travel_scene()))
 UI.button(menu,"Exit tour · restore previous adventure",func():State.end_tour();get_tree().change_scene_to_file("res://scenes/title.tscn"))
 UI.button(menu,"Replay opening cinematic",func():
  route("forest",Vector3.ZERO)
  State.hero.story.intro_seen=false;State.hero.story.intro_pending=true
  get_tree().change_scene_to_file("res://scenes/opening.tscn"))
 UI.label(menu,"BOSSES — real combat")
 for b in bosses():
  UI.button(menu,"Fight · "+str(b[0]),func():if fight(b):get_tree().change_scene_to_file("res://scenes/battle.tscn"))
 UI.label(menu,"CHAPTER 5 · NEW PATH")
 UI.button(menu,"Visit Mentor Taran · one-time respec",func():
  if route("canopy",State.RESPEC_MENTOR_POS+Vector3(0,0,1.0)):
   State.hero.respec.rescued=true
   get_tree().change_scene_to_file(State.travel_scene()))
 UI.label(menu,"ENDING / POSTGAME PREVIEWS")
 for choice in ["human_crown","demon_throne"]:
  UI.button(menu,"Watch ending · "+("oppose Vaelor" if choice=="human_crown" else "oppose Aldren"),func():show_ending(choice))
  UI.button(menu,"Explore postgame · "+choice.replace("_"," ").capitalize(),func():if ending(choice):get_tree().change_scene_to_file(State.travel_scene()))
 UI.button(menu,"Visit Vesper inn · unused one-time respec",func():
  if not ExpeditionRules.progress(State.hero).postgame:ending("human_crown")
  if route("underdeep",Vector3(0,0,10)):
   for door in TownServices.DOORS.underdeep:
    if door[1]=="inn":TownServices.enter(get_tree(),"underdeep",door);break)
 UI.label(menu,"PLACES — actual maps, not previews")
 for d in destinations():
  UI.button(menu,str(d[0]),func():if route(d[1],d[2]):get_tree().change_scene_to_file(State.travel_scene()))
func show_ending(choice:String):
 if not ending(choice):return
 if not is_instance_valid(dialogue):dialogue=Dialogue.new();add_child(dialogue)
 var region="demon_citadel" if choice=="human_crown" else "aurel"
 menu.get_parent().get_parent().hide()
 dialogue.show_id(region+"_boss_after",func():get_tree().change_scene_to_file(State.travel_scene()))
