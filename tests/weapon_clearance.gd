extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+label)
func _ready():call_deferred("run")
func run():
 for sex in ["Male","Female"]:
  for name_ in ["Iron Sword","Dawnforged Saber","Oathforged Sword","Nightfang Daggers","Dawnwatch Mace","Starseeker Wand"]:
   var hero=HeroVisual.new({"Chest":"Steel Cuirass","Weapon":name_,"Shield":"None"},{"class":"Warrior","sex":sex})
   add_child(hero)
   for i in 3:await get_tree().process_frame
   hero.set_process(false)
   for clip in ["Idle","Walk","Sprint","Sword_Idle","Sword_Attack","Sword_Regular_C","Spell_Simple_Shoot"]:
    hero.player.play(clip,0)
    hero.weapon_action=clip.begins_with("Sword_") and clip!="Sword_Idle"
    hero.action_remaining=1. if hero.weapon_action else 0.
    var length=hero.player.get_animation(clip).length
    for phase in [0.05,.2,.38,.55,.71,.89]:
     hero.player.seek(length*phase,true)
     hero.player.pause()
     for i in 3:await get_tree().process_frame
     var clearance=hero.pose_modifier.single_hand_clearance.get("Right",-100.)
     check(clearance>=-.015,"Right hand blade clearance %.3f: %s %s %s %.2f" % [clearance,sex,name_,clip,phase])
     if hero.weapon_family=="dagger":
      var off=hero.pose_modifier.single_hand_clearance.get("Left",-100.)
      check(off>=-.015,"Left-hand dagger clearance %.3f: %s %s %.2f" % [off,sex,clip,phase])
   hero.queue_free();await get_tree().process_frame
 print("Weapon body clearance checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
