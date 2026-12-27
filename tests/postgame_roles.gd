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
func run():
 State.new_adventure();State.create_hero("Roles Fixture","Paladin",0,0,0,["Ranger","Druid"])
 var p=ExpeditionRules.progress(State.hero)
 State.hero.skills.Ranger=["mythic"]
 State.hero.journey.region="interior";State.hero.town_visit={"region":"underdeep","service":"inn","name":"Quiet Page","position":[8,0,1.1]}
 check(not State.can_change_class() and not State.set_class_slot("primary","Ranger"),"Roles remain fixed before ending")
 check(not State.can_mythic("Ranger"),"Learned secondary mythic unavailable")
 p.allegiance="human_crown";p.ending="human_crown";p.postgame=true
 State.hero.journey.region="underdeep"
 check(not State.can_change_class(),"Reassignment requires designated archive inn")
 State.hero.journey.region="interior"
 check(State.can_change_class(),"Postgame archive inn unlocks reassignment")
 var before=State.hero.skills.duplicate(true);var inventory=State.hero.inventory.duplicate()
 check(State.set_class_slot("primary","Ranger"),"Switch learned secondary into primary")
 check(State.hero.primary=="Ranger" and State.hero.secondary.has("Paladin") and State.can_mythic("Ranger"),"Primary mythic unlocks without reinvesting")
 check(State.hero.skills==before and State.hero.inventory==inventory,"Reassignment preserves learned skills and ownership")
 check(State.save_game(),"Reassigned build saves")
 State.reset();State.load_game()
 check(State.hero.primary=="Ranger" and State.can_mythic("Ranger") and ExpeditionRules.progress(State.hero).ending=="human_crown","Reassignment and ending survive reload")
 check(State.set_class_slot("secondary_1","Monk") and State.hero.secondary.has("Monk"),"A different class can be selected in a controlled location")
 check(State.hero.skills.Ranger.has("mythic"),"Inactive tree progress not erased")
 State.hero.journey.region="interior";State.remember_position(Vector3(0,0,-1))
 get_tree().change_scene_to_file("res://scenes/town_interior.tscn");await settle()
 var inn=get_tree().current_scene
 inn.hero.position=Vector3(0,0,-1);inn.interact()
 var reassign:Button
 for child in inn.panel.get_children():
  if child is Button and child.text.begins_with("Reassign class roles"):reassign=child;break
 check(is_instance_valid(reassign),"Archive inn offers actual postgame role control")
 if is_instance_valid(reassign):
  reassign.pressed.emit();await settle()
  var menu=get_tree().current_scene
  check(menu.scene_file_path=="res://scenes/character.tscn" and menu.page=="skills","Inn opens existing class tree interface")
  menu.selected_class="Druid";menu.show_page("skills")
  var assign:Button
  for child in menu.info.get_children():
   if child is Button and child.text=="Assign Druid as primary":assign=child;break
  check(is_instance_valid(assign),"Selected class exposes designated role button")
  if is_instance_valid(assign):assign.pressed.emit()
  check(State.hero.primary=="Druid" and State.hero.skills.Ranger.has("mythic"),"Actual UI swaps roles and retains inactive mythic unlock")
 print("Postgame roles checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
