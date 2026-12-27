extends Node3D
## Validate model envelope vs live skeleton body capsules after the actual
## animation modifier has solved both hands, including wide heads.
class ContactProbe extends SkeletonModifier3D:
 var hero:HeroVisual
 var space=100.
 func _process_modification():
  var rig=get_skeleton()
  var prop=hero.weapon_prop
  if not prop:return
  if hero.weapon_family=="bow":
   var t=rig.get_bone_global_pose(rig.find_bone("LeftHand"))*prop.transform
   var box=hero.weapon_bounds
   space=hero.pose_modifier.body_clearance(rig,t*Vector3(0,box.position.y+.02,0),t*Vector3(0,box.end.y-.02,0),.035)
  else:
   var hand=rig.get_bone_global_pose(rig.find_bone("RightHand"))
   var orientation=(hand.basis*hero.grip_basis).orthonormalized()
   var grip=hand*hero.palm_offset
   space=hero.pose_modifier.dual_clearance(rig,grip,orientation)
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+label)
func _ready():call_deferred("run")
func run():
 State.reset()
 for sex in ["Male","Female"]:
  for name_ in ["Greatsword","Iron Axe","War Hammer","Training Spear","Field Scythe","Oak Staff","Woodland Bow","Oathforged Greatsword","Oathforged Axe","Oathforged Hammer","Oathforged Spear","Oathforged Scythe","Oathforged Staff","Oathforged Bow"]:
   var hero=HeroVisual.new({"Weapon":name_,"Chest":"Steel Cuirass","Shield":"None"},{"class":"Warrior","sex":sex})
   add_child(hero);hero.battle=true
   var probe=ContactProbe.new();probe.hero=hero;hero.skeleton.add_child(probe)
   for i in 3:await get_tree().process_frame
   check(probe.space>=-.012,"Idle body clearance %s %s %.3f" % [sex,name_,probe.space])
   hero.play_action("Attack");hero.set_process(false)
   var clip=hero.player.current_animation
   for phase in [.05,.12,.22,.35,.47,.60,.73,.85,.95]:
    hero.player.seek(hero.player.get_animation(clip).length*phase,true)
    hero.player.pause()
    hero.action_elapsed=hero.action_duration*phase
    for i in 3:await get_tree().process_frame
    check(probe.space>=-.012,"Live weapon envelope clears body %s %s %.2f %.3f" % [sex,name_,phase,probe.space])
    check(hero.pose_modifier.grip_error<.030 and hero.pose_modifier.left_error<.030,"Both live hand anchors remain attached %s %s %.2f" % [sex,name_,phase])
   hero.queue_free();await get_tree().process_frame
 print("Two-handed clearance checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
