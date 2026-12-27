extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func change(path:String):
 get_tree().change_scene_to_file(path)
 for i in 8:await get_tree().process_frame
 return get_tree().current_scene
func run():
 UserSettings.set_option("muted",true)
 UserSettings.set_option("minimal_animations",true)
 State.new_adventure()
 State.create_hero("Wayfarer","Ranger",0,0,0,["Druid","Paladin"])
 State.hero.journey.finished=true
 State.choose_companion("dire_wolf")
 State.hero.campaign.reported=true
 var progress=ExpeditionRules.progress(State.hero)
 progress.ancestry_revealed=true;progress.seren_met=true
 for region in ExpeditionRules.regions:
  progress.cleared.append(str(ExpeditionRules.regions[region].prior))
  progress.allegiance=str(ExpeditionRules.regions[region].get("requires_allegiance","human_crown"))
  State.hero.journey.region=region;State.remember_position(Vector3(0,0,10))
  var area=await change(ExpeditionRules.scene(region));area.grace=9999
  var houses=area.get_children().filter(func(child):return child.has_meta("regional_architecture"))
  check(houses.size()==4 and houses.all(func(house):return house.get_meta("regional_architecture")==region),"Four locally designed town buildings: "+region)
  var point=area.optional_landmark()
  check(not point.is_empty(),"Optional discovery actually exists: "+region)
  if not point.is_empty():
   area.hero.position=point[0]
   check(area.walkable(point[0]),"Discovery is on traversable land")
   check(area.prompt().contains("discovery"),"Actual interaction presents scenic discovery")
   var gold=State.hero.gold;var potions=State.hero.potions
   area.interact()
   check(ExpeditionRules.progress(State.hero).discoveries.has(region) and State.hero.gold>gold and State.hero.potions==potions+1,"Finite discovery reward delivered")
   gold=State.hero.gold;potions=State.hero.potions
   area.interact()
   check(State.hero.gold==gold and State.hero.potions==potions,"Discovery cannot farm reward")
   check(SaveStore.valid_nested(State.hero),"Save validates new discovery record")
  var id=TownServices.shop(region,"weapons")
  var stock=ShopBook.stock(id)
  var display=ShopBook.display_stock(id,false)
  check(stock.size()==display.size() and display.all(func(item):return stock.has(item)),"Specialty display preserves all stock")
  check(not display.is_empty() and ShopBook.featured(display[0],id),"Region features its actual specialist weapon stock")
  # Actual distinct battle environment loads both wilderness and guardian.
  State.hero.journey.region=region
  State.enemy_id=str(ExpeditionRules.regions[region].mobs[0][2])
  var battle=await change("res://scenes/battle.tscn")
  check(battle.has_meta("regional_battle_stage") and str(battle.get_meta("regional_battle_stage")).begins_with(region+":wilds"),"Regional wilderness encounter arena: "+region)
  State.hero.journey.region=str(ExpeditionRules.regions[region].dungeon)
  State.enemy_id=str(ExpeditionRules.regions[region].boss)
  battle=await change("res://scenes/battle.tscn")
  check(str(battle.get_meta("regional_battle_stage"))==region+":dungeon:guardian","Distinct guardian stage: "+region)
 print("Regional identity checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
