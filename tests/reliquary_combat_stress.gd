extends Node
var checks=0
var failures=0
const DUNGEON="res://scenes/reliquary.tscn"
const FIGHTS=[["drowned_sentinel",2200,Vector3(4,0,-34)],["bog_wisp",2202,Vector3(-23,0,-15)],["drowned_sentinel",2201,Vector3(-17,0,-15)],["reliquary_keeper",2250,Vector3(0,0,-43)],["mire_leech",2100,Vector3(4,0,-34)],["reed_stalker",2101,Vector3(4,0,-34)]]
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle(frames:int=8):
 for i in frames:await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path)
 await settle()
 return get_tree().current_scene
func trace(label:String):
 print(label," objects=",Performance.get_monitor(Performance.OBJECT_COUNT)," resources=",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)," nodes=",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," static_mib=",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.)
func run():
 Engine.time_scale=12
 UserSettings.set_option("muted",true);UserSettings.set_option("minimal_animations",false);UserSettings.set_option("reduced_camera_motion",false);UserSettings.set_option("battle_speed",2.5)
 State.new_adventure();State.create_hero("Reliquary stress","Ranger",0,0,0,["Wizard","Healer"],"Female")
 State.hero.level=18;State.hero.journey.finished=true;State.choose_companion("golem")
 State.grant_item("Reed Bow");check(State.equip("Weapon","Reed Bow"),"Equip bow")
 State.grant_item("Ranger Hood");State.equip("Helmet","Ranger Hood")
 for c in State.classes:State.hero.skills[c]=State.classes[c].nodes.map(func(n):return n.id)
 for family in State.weapon_trees:State.hero.weapon_skills[family]=State.weapon_trees[family].map(func(n):return n.id)
 State.hero.campaign.audience=true;State.hero.campaign.investigating=true;State.hero.campaign.readings=[0,1,2];State.hero.campaign.sluice_key=true;State.hero.campaign.reliquary_west=true;State.hero.campaign.reliquary_east=true
 var warm_objects=0.
 var warm_resources=0.
 var warm_nodes=0.
 for cycle in range(2):
  for fight in FIGHTS:
   State.hero.journey.region="reliquary";State.remember_position(fight[2]);State.restore()
   State.enemy_id=fight[0];State.encounter_id=fight[1]
   var battle=await scene("res://scenes/battle.tscn")
   check(battle.scene_file_path.ends_with("battle.tscn"),"Battle loaded")
   check(battle.sim.species==fight[0],"Correct enemy")
   # Test animation/transition lifecycle with repeated legal actions; only
   # this stress fixture amplifies HP to allow full enemy and hero effects.
   battle.sim.enemy_hp=99999;battle.sim.enemy.hp=99999;battle.sim.stats.max_hp=99999;battle.sim.h.hp=99999
   var string_mesh=battle.actors.Hero.bow_string.mesh
   check(string_mesh!=null and string_mesh.get_surface_count()==1,"Animated bowstring has actual geometry")
   for n in range(5):
    battle.sim.h.mp=999;battle.sim.h.hp=99999
    var action=["Attack","Defend","Arcane Bolt","Healing Light","Attack"][n]
    if not battle.sim.legal(action):action="Attack"
    await battle.act(action)
    check(not battle.busy and is_instance_valid(battle.actors.Goblin),"Animated round returns controls")
    check(battle.camera.position.is_finite() and battle.actors.Hero.position.is_finite(),"Finite camera / actor")
   check(battle.sim.turns==5,"Five normal actions resolved")
   if string_mesh:check(battle.actors.Hero.bow_string.mesh==string_mesh,"Bow mesh reused")
   # Retire fixture before outcome rather than bypassing the real simulator
   # by injecting a victory. The final separate round plays an actual win.
   State.remember_position(Vector3(0,0,4));battle.return_to_adventure();await settle(12)
   var dungeon=get_tree().current_scene
   check(dungeon.scene_file_path==DUNGEON and is_instance_valid(dungeon.hero),"Returned to live Reliquary")
   if dungeon.scene_file_path!=DUNGEON: get_tree().quit(1);return
   dungeon.grace=99999
   check(dungeon.walkable(dungeon.hero.position),"Encounter return is walkable")
   trace("cycle %s %s" % [cycle,fight[0]])
  if cycle==0:
   warm_objects=Performance.get_monitor(Performance.OBJECT_COUNT)
   warm_resources=Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
   warm_nodes=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
  else:
   # Resource caches warm in the first identical cycle. The final dungeon
   # is the same shape; check that objects/resources do not grow unbounded.
   check(Performance.get_monitor(Performance.OBJECT_COUNT)<warm_objects+200,"Warm object count bounded")
   check(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)<warm_resources+100,"Warm resource count bounded")
   check(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)<warm_nodes+20,"Warm node count bounded")
 # Explicitly leave a fixture during a pending animation timer. The real
 # scene should load without a stale callback touching freed UI/actor nodes.
 State.enemy_id="drowned_sentinel";State.encounter_id=2201;State.hero.journey.region="reliquary";State.remember_position(Vector3(0,0,4))
 var interrupted=await scene("res://scenes/battle.tscn")
 interrupted.act("Attack")
 await get_tree().process_frame
 interrupted.return_to_adventure();await settle(15)
 check(get_tree().current_scene.scene_file_path==DUNGEON,"Deferred return with a pending animation timer is safe")
 # A real victory via legal turns, including final animation and result UI.
 State.restore();State.hero.level=30;State.restore();State.enemy_id="bog_wisp";State.encounter_id=2202;State.hero.journey.region="reliquary";State.remember_position(Vector3(-23,0,-15))
 var final=await scene("res://scenes/battle.tscn")
 for i in 30:
  if final.settled:break
  await final.act(final.sim.auto_action())
 check(final.settled and final.sim.outcome=="Victory","Legal animated combat settles victory")
 final.return_to_adventure();await settle(12)
 check(get_tree().current_scene.scene_file_path==DUNGEON,"Victory returns to Reliquary")
 var last=get_tree().current_scene;get_tree().current_scene=null;last.queue_free();await settle()
 trace("after final scene freed")
 print("Reliquary animated stress: %s checks, %s failures" % [checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
