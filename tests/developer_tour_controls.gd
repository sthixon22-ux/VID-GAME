extends Node
var checks=0
var failures=0
func verify(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():get_tree().current_scene=null;call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func run():
 State.new_adventure();State.create_hero("Normal","Paladin",0,0,0,["Ranger","Druid"]);State.save_game()
 var original=FileAccess.get_file_as_bytes(State.SAVE)
 State.begin_tour()
 get_tree().change_scene_to_file("res://scenes/developer_tour.tscn");await settle()
 var menu=get_tree().current_scene
 menu.show_ending("demon_throne")
 verify(menu.dialogue.active and menu.dialogue.database.has("aurel_boss_after"),"Ending menu uses authored finale dialogue")
 while menu.dialogue.active:menu.dialogue.advance()
 await settle()
 verify(get_tree().current_scene.scene_file_path=="res://scenes/aurel_royal_keep.tscn","Ending returns to actual finale")
 verify(ExpeditionRules.progress(State.hero).postgame and ExpeditionRules.progress(State.hero).ending=="demon_throne","Ending unlocks postgame")
 DeveloperTour.route("underdeep",Vector3(0,0,10))
 verify(ExpeditionRules.progress(State.hero).postgame and ExpeditionRules.progress(State.hero).allegiance=="demon_throne","Travel retains postgame and allegiance")
 get_tree().change_scene_to_file(State.travel_scene());await settle()
 var key=InputEventKey.new();key.pressed=true;key.keycode=KEY_F8
 State._input(key);await settle()
 verify(get_tree().current_scene is DeveloperTour,"F8 opens tour menu from actual wilderness")
 menu=get_tree().current_scene
 for child in menu.menu.get_children():
  if child is Button and child.text.begins_with("Visit Vesper inn"):child.pressed.emit();break
 await settle()
 verify(get_tree().current_scene.scene_file_path=="res://scenes/town_interior.tscn" and State.can_change_class(),"Direct postgame inn opens real class reassignment location")
 for entry in DeveloperTour.bosses():
  if entry[3]==1000:DeveloperTour.fight(entry);break
 get_tree().change_scene_to_file("res://scenes/battle.tscn");await settle()
 verify(get_tree().current_scene.sim.species=="warden" and State.encounter_id==1000,"Optional Warden Echo uses actual rematch battle")
 State.end_tour()
 get_tree().change_scene_to_file("res://scenes/title.tscn");await settle()
 State._input(key);await settle()
 verify(get_tree().current_scene.scene_file_path=="res://scenes/title.tscn","Normal F8 cannot open developer menu")
 verify(FileAccess.get_file_as_bytes(State.SAVE)==original,"Tour and ending controls leave normal file byte-identical")
 print("Developer tour controls: %s failures %s"%[checks,failures]);await Sound.stop_all();get_tree().quit(1 if failures else 0)
