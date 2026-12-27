extends Node
var failures=0
var checks=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 call_deferred("run")
func build(primary:String,secondary:Array,weapon:String):
 State.new_adventure()
 check(State.create_hero("Trial",primary,0,0,0,secondary,"Female"),"Created "+primary+" build")
 State.shop_id="willowbrook_weapons"
 check(State.buy(weapon) and State.equip("Weapon",weapon),"Purchased and equipped "+weapon)
func run():
 build("Wizard",["Sorcerer","Healer"],"Oak Staff")
 check(not State.compatible("Sunsteel Sword"),"Caster has no sword proficiency")
 var mp=State.stats().max_mp
 State.award_warden_reward()
 check(State.hero.journey.boss and State.owns("Sunsteel Sword"),"Caster receives guardian reward")
 check(State.hero.equipment.Weapon=="Oak Staff" and State.stats().max_mp==mp,"Caster retains staff and mana capacity")
 check(State.save_game(),"Caster victory saves")
 State.reset();State.load_game()
 check(State.hero.equipment.Weapon=="Oak Staff" and State.owns("Sunsteel Sword"),"Caster load preserves staff and reward")
 build("Rogue",["Ranger","Assassin"],"Twin Daggers")
 State.award_warden_reward()
 check(State.compatible("Sunsteel Sword") and State.hero.equipment.Weapon=="Twin Daggers","Proficient rogue retains chosen dagger specialization")
 build("Paladin",["Ranger","Druid"],"Iron Sword")
 State.award_warden_reward()
 check(State.hero.equipment.Weapon=="Sunsteel Sword","Sword wielder receives compatible direct upgrade")
 State.grant_item("Flamebrand")
 if State.compatible("Flamebrand") and State.equipment_data.Flamebrand.attack>State.equipment_data["Sunsteel Sword"].attack:
  check(State.equip("Weapon","Flamebrand"),"Later sword equips normally")
  State.award_warden_reward()
  check(State.hero.equipment.Weapon=="Flamebrand","Optional Warden echo cannot downgrade later weapon")
 print("Warden reward checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
