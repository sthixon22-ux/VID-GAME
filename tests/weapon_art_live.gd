extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func click(root:Node,prefix:String)->bool:
 for child in root.get_children():
  if child is Button and child.text.begins_with(prefix) and not child.disabled:
   child.pressed.emit();return true
 return false
func run():
 Engine.time_scale=8
 UserSettings.set_option("muted",true);UserSettings.set_option("minimal_animations",false);UserSettings.set_option("battle_speed",2.5)
 State.new_adventure();State.create_hero("Greatsword Trial","Warrior",0,0,0,["Barbarian","Paladin"])
 State.hero.story.intro_seen=true;State.hero.story.reedcross_call=true
 State.hero.journey.finished=true;State.hero.level=8;State.hero.points=12;State.hero.gold=300
 State.choose_companion("dire_wolf");State.restore()
 State.hero.journey.region="mirefen";State.remember_position(Vector3(0,0,4))
 get_tree().change_scene_to_file("res://scenes/mirefen.tscn");await settle()
 var town=get_tree().current_scene
 town.hero.position=TownServices.DOORS.mirefen[0][0];town.interact();await settle()
 var shop=get_tree().current_scene
 check(shop.scene_file_path=="res://scenes/town_interior.tscn","Entered actual Reedcross weapon shop")
 shop.hero.position=Vector3(0,0,-1);shop.interact();await settle()
 check(get_tree().current_scene.scene_file_path=="res://scenes/character.tscn","Actual weapon vendor menu")
 check(State.buy("Dragonbone Greatsword"),"Purchase actual regional greatsword")
 check(State.equip("Weapon","Dragonbone Greatsword"),"Equip actual two-handed weapon")
 var points=int(State.hero.points)
 check(State.learn_weapon("greatsword","edge"),"Learn first passive node")
 var before=State.stats()
 check(State.learn_weapon("greatsword","flow"),"Learn Wide Cleave from earned-type point budget")
 check(State.stats()==before,"Learning Wide Cleave does not provide a hidden or explicit stat bonus")
 check(State.learn_weapon("greatsword","focus"),"Learn Half-Sword Thrust separately")
 check(State.hero.points==points-8,"Only the authored eight points spent")
 get_tree().current_scene.leave();await settle();get_tree().current_scene.leave();await settle()
 town=get_tree().current_scene
 State.restore()
 # Navigate actual river scene and fight real mire leech, with animation
 # enabled rather than only pure simulator or direct move-dispatch tests.
 State.hero.journey.region="mirefen_river";State.remember_position(MirefenLayout.RIVER_START)
 get_tree().change_scene_to_file("res://scenes/mirefen_river.tscn");await settle()
 var river=get_tree().current_scene
 river.grace=999;river.hero.position=river.ENCOUNTER_POS[0];river._battle(0);await settle()
 var battle=get_tree().current_scene
 check(battle.scene_file_path=="res://scenes/battle.tscn" and battle.sim.species=="mire_leech","Actual river encounter starts")
 check(click(battle.commands,"Weapon Skills"),"Live battle menu opens Weapon Skills")
 var wide=false;var thrust=false
 for b in battle.commands.get_children():
  if b is Button and not b.disabled and b.text.begins_with("Wide Cleave"):wide=true
  if b is Button and not b.disabled and b.text.begins_with("Half-Sword Thrust"):thrust=true
 check(wide and thrust,"Both learned greatsword moves appear as selectable actions")
 var prior_mp=int(battle.sim.h.mp)
 check(click(battle.commands,"Wide Cleave"),"User can select new move from actual battle menu")
 while battle.busy:await get_tree().process_frame
 check(battle.sim.turns==1,"Real legal round completed")
 check(battle.sim.h.mp<=prior_mp-3 or battle.sim.outcome=="Victory","Real MP cost applied")
 check(battle.actors.Hero.last_action=="Wide Cleave" or battle.actors.Hero.last_action=="Victory" or battle.sim.events.any(func(e):return str(e.text).contains("Wide Cleave")),"Real greatsword animation/action resolved")
 check(battle.hero_mp_meter.bar.value==battle.sim.h.mp,"New attack refreshes MP gauge")
 print("Live weapon art checks: %s failures %s"%[checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
