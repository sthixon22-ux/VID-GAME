extends Node
var failures=0
var checks=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null;call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func click(root:Node,label:String)->bool:
 for button in root.find_children("*","Button",true,false):
  if button.text==label and not button.disabled:button.pressed.emit();return true
 return false
func run():
 UserSettings.set_option("muted",true)
 State.new_adventure();State.create_hero("Roles Fixture","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.level=20;State.hero.points=40
 State.invest_skill("Ranger","oath")
 State.learn_weapon("sword","edge")
 var p=ExpeditionRules.progress(State.hero)
 State.hero.journey.region="interior";State.hero.town_visit={"region":"underdeep","service":"inn","name":"Quiet Page","position":[8,0,1.1]}
 check(not State.can_change_class() and not State.set_class_slot("primary","Ranger"),"Roles remain fixed before ending without mentor")
 p.allegiance="human_crown";p.ending="human_crown";p.postgame=true
 State.hero.journey.region="underdeep"
 check(not State.can_change_class(),"Postgame requires designated archive inn")
 State.hero.journey.region="interior"
 check(State.can_change_class(),"Unused full respec accessible at archive inn")
 # Old saves without the new entitlement field retain one new full reset.
 State.hero.erase("respec");State.save_game();State.reset();State.load_game()
 check(not State.hero.respec.used and not State.hero.respec.rescued and State.can_change_class(),"Legacy postgame save receives one new full respec")
 State.remember_position(Vector3(0,0,-1))
 get_tree().change_scene_to_file("res://scenes/town_interior.tscn");await settle()
 var inn=get_tree().current_scene
 inn.hero.position=Vector3(0,0,-1);inn.interact()
 check(click(inn.panel,"Review one-time full respec"),"Actual archive inn offers full respec")
 await settle()
 var menu=get_tree().current_scene
 check(menu.scene_file_path=="res://scenes/character.tscn" and menu.page=="respec","Archive inn opens actual full reset page")
 menu.select_respec_role(0,"Monk");menu.select_respec_role(1,"Druid")
 check(click(menu.respec_panel,"Review selected classes"),"Review full new role combination")
 check(click(menu.respec_panel,"Confirm one-time respec"),"Confirm actual archive respec")
 check(State.hero.primary=="Monk" and State.hero.points==40 and State.hero.skills.Ranger.is_empty() and State.hero.weapon_skills.sword.is_empty(),"New roles and all earned points refunded")
 check(ExpeditionRules.progress(State.hero).ending=="human_crown" and State.hero.respec.used,"Ending and one-time flag preserved")
 State.hero.respec.rescued=true;State.hero.journey.region="canopy";State.remember_position(State.RESPEC_MENTOR_POS)
 check(not State.can_change_class() and not State.respec_classes("Ranger",["Paladin","Druid"]),"Canopy mentor also refuses already spent gift")
 print("Postgame roles checks: ",checks," failures ",failures)
 await Sound.stop_all();get_tree().quit(0 if failures==0 else 1)
