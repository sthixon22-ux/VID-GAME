extends Node3D
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+label)
func _ready():call_deferred("run")
func run():
 var clear=func(_p):return true
 var blocked=func(p:Vector3):return absf(p.x)<.15
 for sex in ["Male","Female"]:
  for id in State.companions:
   State.new_adventure()
   State.create_hero("Rider","Paladin",0,0,0,["Ranger","Druid"],sex)
   State.hero.journey.finished=true
   State.choose_companion(id)
   var record=State.companion_record()
   record.level=8 if id=="dragon" else 1
   State.restore_companion()
   var hero=HeroVisual.new({"Chest":"Leather Vest","Weapon":"Iron Sword","Shield":"None"},{"class":"Paladin","sex":sex})
   add_child(hero)
   var pet=CompanionVisual.build(id);add_child(pet)
   pet.position=Vector3(1,0,1)
   for i in 3:await get_tree().process_frame
   var controller=MountTravel.new()
   var eligible=MountTravel.PROFILES.has(id)
   check(MountTravel.eligible(State.hero)==eligible,"Master Plan mount eligibility "+id)
   check(is_equal_approx(State.travel_multiplier(),1.25),"Equivalent baseline speed "+id)
   controller.toggle(hero,pet,clear)
   check(controller.mounted==eligible,"Actual toggle "+id)
   if eligible:
    for i in 8:
     controller.update(hero,pet,clear,true,false)
     await get_tree().process_frame
    check(hero.mounted_visual and hero.mounted_modifier.hip_error<.045,"Hero pelvis attached to animated saddle: "+id+" "+sex+" err "+str(hero.mounted_modifier.hip_error))
    check(hero.position.distance_to(pet.position)<.01 and hero.position.y==0,"Logical player remains on collision-tested ground")
    check(not hero.weapon_prop.visible,"Weapons safely stowed while mounted")
    check(controller.update(hero,pet,blocked,false,false)==false and not controller.mounted,"Narrow path dismounts before visual clipping")
    check(hero.body.position.is_equal_approx(Vector3.ZERO) and hero.weapon_prop.visible,"Dismount restores exact standing root and equipment")
   if id=="dragon":
    record.level=1
    check(not MountTravel.eligible(State.hero),"Dragon requires developed bond before riding")
   hero.queue_free();pet.queue_free();await get_tree().process_frame
 print("Mounted travel checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
