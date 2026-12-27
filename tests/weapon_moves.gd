extends Node
var checks=0
var failures=0
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: ",label)
 else:failures+=1;push_error("FAIL: "+label)
func prepare(family:String):
 State.new_adventure()
 var primary="Paladin"
 for c in State.classes:
  if State.classes[c].proficiencies.has(family):primary=c;break
 State.create_hero("Weapon Test",primary,0,0,0)
 State.hero.level=30;State.hero.points=60
 var gear="None"
 if family not in ["shield","unarmed"]:
  for item in State.equipment_data:
   var d=State.equipment_data[item]
   if d.slot=="Weapon" and d.get("weapon_type","")==family:gear=item;break
 elif family=="shield":
  gear="Iron Sword"
  State.hero.equipment.Shield="Oak Shield"
 State.hero.equipment.Weapon=gear
 State.hero.companion.active=false
 State.restore()
func sim_for()->Combat:
 var s=Combat.new(State.hero,State.stats(),"goblin")
 s.enemy_hp=100000;s.enemy.hp=100000;s.enemy.dexterity=0;s.enemy.defense=30;s.enemy.attack=1
 return s
func run():
 UserSettings.set_option("muted",true);UserSettings.set_option("minimal_animations",true)
 for family in State.weapon_trees:
  prepare(family)
  var stage=Node3D.new();add_child(stage)
  var hero=Art.actor("Hero",State.hero.equipment);stage.add_child(hero)
  var foe=Node3D.new();stage.add_child(foe);foe.position=Vector3(2,0,0)
  var granted=[]
  var names=[]
  for node in State.weapon_trees[family]:
   var before=State.stats()
   for id in node.get("grants",[]):
    check(not sim_for().legal(id),"Locked before node: "+id)
   check(State.learn_weapon(family,node.id),"Legal authored path "+family+"/"+node.id)
   if not node.get("grants",[]).is_empty():
    check(node.bonus.is_empty() and State.stats()==before,"Move only, no passive stats: "+node.name)
   for id in node.get("grants",[]):
    granted.append(id)
    var entry=AbilityBook.entry(id)
    names.append(entry.name)
    var sim=sim_for()
    check(AbilityBook.techniques(State.hero).has(id) and sim.legal(id),"Learned move in combat list and legal: "+id)
    sim.h.hp=50;sim.h.mp=State.stats().max_mp-12
    sim.enemy_hp=30000 if entry.get("conditional","")=="low_hp" else 100000
    sim.marked=1 if entry.get("conditional","")=="afflicted" else 0
    sim.weakened=1 if entry.get("conditional","")=="weakened" else 0
    sim.charging=entry.get("conditional","")=="charging"
    var initial_hp=sim.enemy_hp
    var mana=sim.h.mp
    sim.demo_hero_turn(entry.name)
    check(sim.enemy_hp<initial_hp and sim.events.any(func(event):return event.actor=="Hero" and event.target=="Goblin" and event.amount>0),"Real attacking damage dispatched: "+id)
    check(sim.h.mp==mana-int(entry.mp)+int(entry.get("mp_drain",0)),"Correct MP spent/restored: "+id)
    if entry.has("sunder"):check(sim.sunder==int(entry.sunder) and sim.sunder_rounds>0,"Armor break applied")
    if entry.has("wound"):check(sim.wound==int(entry.wound) and sim.wound_rounds>0,"Bleed applied")
    if entry.has("burn"):check(sim.burn==int(entry.burn) and sim.burn_rounds>0,"Burn applied")
    if entry.has("guard_strike"):check(sim.guarding,"Strike raises guard")
    if entry.has("ward"):check(sim.buffs.has("defense"),"Ward applied")
    if entry.has("evasion"):check(sim.buffs.has("dexterity"),"Evasion applied")
    if entry.has("life_steal"):check(sim.h.hp>50,"Leech restores health")
    if entry.has("mark_turns"):check(sim.marked>0,"Mark applied")
    if entry.has("hits"):check(sim.events.filter(func(e):return e.actor=="Hero" and e.target=="Goblin" and e.amount>0).size()==int(entry.hits),"Multiple real damage events")
    if entry.has("cooldown"):check(not sim.legal(id),"Cooldown prevents immediate repetition")
    var duration=hero.play_action(entry.name)
    check(duration>0 and hero.last_action==entry.name and hero.player.current_animation!="","Native animation dispatched: "+entry.name)
    if entry.has("visual"):
     check(ThematicEffects.show(stage,hero,foe,entry.name),"Specific bounded visual effect dispatched: "+entry.name)
    # Same purchased node must not authorize a different equipped family.
    var original=State.hero.equipment.duplicate(true)
    State.hero.equipment.Weapon="None" if family not in ["unarmed","shield"] else "Iron Sword"
    if family=="shield":State.hero.equipment.Shield="None"
    check(not sim_for().legal(id),"Wrong weapon or missing shield prevents move: "+id)
    State.hero.equipment=original
  check(granted.size()==6 and names.size()==6 and State.hero.points==0 and State.hero.weapon_skills[family].has("master"),"Six distinctive moves and Freedom in original 60-point path: "+family)
  check(AbilityBook.proficient(State.hero,family),"Freedom preserves permanent proficiency")
  State.save_game();State.reset();State.load_game()
  check(granted.all(func(id):return AbilityBook.techniques(State.hero).has(id)),"Learned move IDs persist across reload: "+family)
  stage.queue_free()
  await get_tree().process_frame
 print("Weapon move checks: %s failures %s"%[checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
