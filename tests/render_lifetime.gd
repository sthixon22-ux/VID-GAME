extends Node
var checks=0
var failures=0
var callbacks=0
var dialogue_lines=0
var battles=0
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
func snapshot(label:String)->Dictionary:
 var stats={"nodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),"objects":Performance.get_monitor(Performance.OBJECT_COUNT),"resources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),"static_mib":Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.}
 print(label," ",stats)
 return stats
func inspect_line(box:Dialogue,who:String,text_:String):
 dialogue_lines+=1
 var name_=State.hero.profile.name if who=="Hero" else who
 check(box.speaker.text==name_ and box.words.text==text_,"Complete named line "+who)
 check(box.find_children("*","SubViewport",true,false).is_empty(),"No dialogue render target")
 check(box.speaker.is_visible_in_tree() and box.words.is_visible_in_tree(),"Speaker and body shown")
 var expected=DialoguePortrait.texture_for(who)
 if is_instance_valid(box.portrait):check(box.portrait.texture==expected,"Stable imported portrait or intentionally none")
 if expected!=null:check(not expected is ViewportTexture and DialoguePortrait.texture_for(who)==expected,"No portrait texture regeneration")
func talking(root:Node):
 var box:Dialogue=root.dialogue if "dialogue" in root else null
 if not is_instance_valid(box):
  box=Dialogue.new();root.add_child(box)
 if box.active:box.finish_lines()
 var lines:Array=[["Mira","The roads are open."],["King Aldren","The gates remember their oath."],["Hero","I will see it through."],["Vorr","Hear my testimony."],["The Hollow Warden","The forest is waking."],["Wolf","The path is clear."]]
 for repetition in 10:
  var start=callbacks
  box.show_lines(lines,func():callbacks+=1)
  for pair in lines:
   inspect_line(box,pair[0],pair[1])
   box.advance()
   await get_tree().process_frame
  check(callbacks==start+1 and not box.active,"Dialogue completion callback once")
 check(box.find_children("*","SubViewport",true,false).is_empty(),"No retained dialogue viewport after many lines")
func fight(entry:Array):
 check(DeveloperTour.fight(entry),"Tour battle route")
 var battle=await scene("res://scenes/battle.tscn")
 check(battle.sim.species==entry[2],"Actual normal battle scene")
 for i in 30:
  if battle.settled:break
  await battle.act(battle.sim.auto_action())
 check(battle.sim.outcome=="Victory","Legal animated battle outcome")
 battles+=1
 # Exercise the real boss aftermath button/cinematic, not a synthetic skip.
 for child in battle.commands.get_children():
  if child is Button and child.text.begins_with("Speak"):
   child.pressed.emit()
   for i in 40:
    if not is_instance_valid(battle) or not battle.dialogue.active:break
    battle.dialogue.advance();await get_tree().process_frame
   await settle()
   return
 battle.return_to_adventure();await settle()
func run():
 Engine.time_scale=12
 UserSettings.set_option("muted",true);UserSettings.set_option("minimal_animations",false);UserSettings.set_option("battle_speed",2.5)
 State.new_adventure();State.create_hero("Render fixture","Paladin",0,0,0,["Ranger","Druid"]);State.save_game()
 var original=FileAccess.get_file_as_bytes(State.SAVE)
 check(State.begin_tour(),"Isolated developer tour session")
 var warm:Dictionary={}
 for cycle in 2:
  for region in ["forest","mirefen","canopy","underdeep","mournglen","aurel"]:
   check(DeveloperTour.route(region,Vector3(0,0,5)),"Actual route "+region)
   var root=await scene(State.travel_scene())
   if "grace" in root:root.grace=99999
   if "contact_grace" in root:root.contact_grace=99999
   await talking(root)
   check(root.get_tree()!=null,"Scene remains live after dialogues: "+region)
  for entry in DeveloperTour.bosses():
   if entry[2] in ["warden","reliquary_keeper","fang_keeper"]:await fight(entry)
  State.menu_page="equipment"
  var menu=await scene("res://scenes/character.tscn")
  for p in ["companions","skills","equipment","inventory","equipment"]:
   menu.show_page(p);await settle()
   var active_viewports=menu.find_children("*","SubViewport",true,false)
   check(active_viewports.size()<=1,"Only the active equipment or companion preview target survives")
  var fixture=WeaponPreview.new();add_child(fixture);await settle()
  fixture.show_item("Iron Sword")
  var model=fixture.pivot.get_child(0)
  for i in 20:fixture.show_item("Iron Sword")
  check(fixture.pivot.get_child_count()==1 and fixture.pivot.get_child(0)==model,"Identical shop preview selection reuses actual actor")
  fixture.queue_free();await settle()
  DeveloperTour.route("forest",Vector3(0,0,0))
  await scene(State.travel_scene())
  var stats=snapshot("completed cycle "+str(cycle))
  if cycle==0:warm=stats
  else:
   check(stats.nodes<=warm.nodes+20,"Warm node count bounded")
   check(stats.objects<=warm.objects+150,"Warm object count bounded")
   check(stats.resources<=warm.resources+30,"Warm resource count bounded")
   check(stats.static_mib<warm.static_mib+20,"Warm static memory bounded")
 State.end_tour()
 check(FileAccess.get_file_as_bytes(State.SAVE)==original,"Long tour leaves normal save byte-identical")
 print("Render lifetime checks: ",checks," failures ",failures," dialogue lines ",dialogue_lines," real bosses ",battles," callbacks ",callbacks)
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
