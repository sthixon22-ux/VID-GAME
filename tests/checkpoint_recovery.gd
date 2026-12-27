extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: ",label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func load_scene(path:String):
 get_tree().change_scene_to_file(path)
 await settle()
 return get_tree().current_scene
func fresh():
 State.new_adventure()
 State.create_hero("Ash","Paladin",0,0,0,["Ranger","Druid"],"Male")
 State.hero.story.intro_seen=true
 State.grant_item("Iron Sword");State.equip("Weapon","Iron Sword")
func run():
 UserSettings.set_option("muted",true);UserSettings.set_option("minimal_animations",true);UserSettings.set_option("battle_speed",2.5)
 fresh()
 State.hero.hp=1;State.hero.mp=0;State.hero.companion.active=false
 State.hero.journey.region="dungeon";State.remember_position(Vector3(0,0,-20))
 State.enemy_id="mossling";State.encounter_id=101
 var battle=await load_scene("res://scenes/battle.tscn")
 for n in 5:
  if battle.sim.outcome!="":break
  await battle.act("Defend")
 check(battle.sim.outcome=="Defeat","Actual legal combat defeat")
 check(State.hero.journey.region=="forest" and State.return_position==Vector3.ZERO,"Defeat recovers at initial camp")
 check(State.hero.hp==State.stats().max_hp and State.hero.mp==State.stats().max_mp and State.hero.companion.intro_hp==55,"Full recovery after normal battle")
 check(State.species_wins("mossling")==0 and not State.hero.journey.guards.has(1),"No victory or guard clear on defeat")
 battle.return_to_adventure();await settle()
 check(get_tree().current_scene.scene_file_path=="res://scenes/world.tscn","Returns to actual camp scene")
 fresh()
 State.hero.journey.finished=true;State.hero.gold=200
 State.choose_companion("dire_wolf")
 State.hero.hp=1;State.hero.mp=0;State.companion_record().hp=1
 check(TownServices.rest("mirefen"),"Paid inn rest succeeds")
 check(State.hero.checkpoint=={"region":"mirefen","kind":"inn"},"Last paid inn recorded")
 State.hero.journey.region="reliquary";State.remember_position(Vector3(4,0,-34))
 State.hero.hp=1;State.hero.mp=0;State.hero.companion.active=false
 State.enemy_id="drowned_sentinel";State.encounter_id=2200
 battle=await load_scene("res://scenes/battle.tscn")
 for n in 5:
  if battle.sim.outcome!="":break
  await battle.act("Defend")
 check(battle.sim.outcome=="Defeat","Actual Reedwood sentinel defeat")
 check(State.hero.journey.region=="interior" and State.hero.town_visit.region=="mirefen" and State.hero.town_visit.service=="inn","Returns to last paid inn")
 check(State.return_position==Vector3(0,0,3.5) and State.hero.hp==State.stats().max_hp,"Inn spawn full health")
 check(State.companion_record().hp==State.companion_max_hp(),"Companion healed")
 battle.return_to_adventure();await settle()
 var inn=get_tree().current_scene
 check(inn.scene_file_path=="res://scenes/town_interior.tscn" and inn.service=="inn" and inn.town=="mirefen" and inn.walkable(inn.hero.position),"Actual inn recovery scene")
 State.save_game();State.reset();State.load_game()
 check(State.hero.checkpoint=={"region":"mirefen","kind":"inn"},"Checkpoint survives reload")
 State.hero.gold=0
 check(not TownServices.rest("forest") and State.hero.checkpoint.region=="mirefen","Unaffordable rest does not replace checkpoint")
 State.hero.journey.region="reliquary";State.remember_position(Vector3(4,0,-34))
 State.hero.hp=1;State.hero.mp=0;State.hero.companion.active=false
 State.hero.monsters.drowned_sentinel=10
 State.enemy_id="drowned_sentinel";State.encounter_id=2200
 var area=await load_scene("res://scenes/reliquary.tscn")
 area.grace=999;area.auto_panel.open("drowned_sentinel");area.auto_panel.resolve()
 check(area.auto_panel.defeated and State.hero.hp==State.stats().max_hp,"Auto-battle defeat restores HP")
 for i in 12:await get_tree().process_frame
 check(State.return_position==Vector3(0,0,3.5),"Old scene cannot overwrite checkpoint as result is displayed")
 area.auto_panel.close();await settle()
 check(get_tree().current_scene.scene_file_path=="res://scenes/town_interior.tscn","Auto-defeat returns to actual last inn scene")
 var malformed=State.hero.duplicate(true);malformed.checkpoint.region="bogus"
 check(not SaveStore.valid_nested(malformed),"Invalid checkpoint rejected")
 State.mark_rest_checkpoint("forest","camp");State.hero.journey.region="reliquary";State.hero.hp=0;State.retreat_to_safety()
 check(State.hero.journey.region=="forest" and State.hero.hp==State.stats().max_hp,"Camp rest replaces inn; full recovery")
 State.hero.erase("checkpoint")
 check(SaveStore.valid_nested(State.hero),"Legacy save without checkpoint remains valid")
 State.save_game();State.reset();State.load_game()
 check(State.hero.checkpoint.kind=="camp","Legacy save gets camp default")
 print("Checkpoint recovery checks: %s failures %s"%[checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
