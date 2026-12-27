extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():call_deferred("run")
func run():
 State.new_adventure();State.create_hero("Supply Fixture","Paladin",0,0,0,["Ranger","Druid"])
 var hero=State.hero.duplicate(true);hero.mp=6;hero.items.ether=1
 var attrs=State.stats();attrs.max_mp=100;attrs.max_hp=200;hero.hp=200
 var sim=Combat.new(hero,attrs,"gate_engine")
 check(sim.auto_action()=="battle_ether","Six stranded MP no longer prevents use of owned ether")
 sim.round_(sim.auto_action())
 check(sim.h.items.ether==0 and sim.h.mp==26,"Ether consumes actual item and restores 20 MP")
 hero.items.elixir=1;hero.hp=50;hero.mp=7
 sim=Combat.new(hero,attrs,"gate_engine")
 check(sim.auto_action()=="battle_elixir","Critical resources use owned Royal Elixir")
 sim.round_(sim.auto_action())
 check(sim.h.items.elixir==0 and sim.h.mp==attrs.max_mp,"Elixir consumed and restores actual MP")
 sim=Combat.new(hero,attrs,"vaelor");sim.charging=true
 check(sim.auto_action()=="Defend","Telegraphed heavy blow retains defensive priority")
 State.new_adventure();State.create_hero("FrailCaster","Wizard",0,0,0,["Sorcerer","Healer"])
 var caster=State.hero.duplicate(true)
 caster.hp=35;caster.potions=3;caster.items.ether=2;caster.items.elixir=0
 var caster_stats=State.stats();caster_stats.max_hp=90;caster_stats.defense=5;caster_stats.healing=0
 var threat=Combat.new(caster,caster_stats,"reed_stalker")
 check(threat.auto_action()=="Items" or AbilityBook.entry(threat.auto_action()).effect in ["heal","renewal"],"Threatened caster chooses immediate recovery instead of mana-only ether")
 print("Combat supply checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
