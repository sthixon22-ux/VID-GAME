extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null;call_deferred("run")
func load_area(path:String):
 get_tree().change_scene_to_file(path)
 for i in 8:await get_tree().process_frame
 var area=get_tree().current_scene;area.grace=999;return area
func control(area,label:String):
 for child in area.puzzle.get_children():
  if child is Button and child.text==label:return child
 return null
func reachable(area,target:Vector3)->bool:
 var goal=Vector2i(roundi(target.x/2),roundi(target.z/2))
 var visited={Vector2i.ZERO:true};var queue=[Vector2i.ZERO]
 while not queue.is_empty():
  var cell=queue.pop_front()
  if cell==goal:return true
  for edge in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var next=cell+edge
   if not visited.has(next) and area.walkable(Vector3(next.x*2,0,next.y*2)):visited[next]=true;queue.append(next)
 return false
func run():
 UserSettings.set_option("minimal_animations",true);UserSettings.set_option("muted",true)
 State.new_adventure();State.create_hero("Crucible Fixture","Warrior",0,0,0,["Barbarian","Monk"])
 var p=ExpeditionRules.progress(State.hero)
 check(not ExpeditionRules.accessible(State.hero,"cinderfall"),"Cinderfall closed before Underdeep")
 p.cleared.append("underdeep")
 check(not ExpeditionRules.accessible(State.hero,"cinderfall") and not TravelRules.discovered(State.hero).has("cinderfall"),"Boss victory alone cannot skip the ancestry revelation")
 ExpeditionRules.complete_guardian_dialogue("underdeep")
 check(ExpeditionRules.accessible(State.hero,"cinderfall") and TravelRules.discovered(State.hero).has("cinderfall"),"Witnessed revelation opens Cinderfall")
 check(TravelRules.town(State.hero,"cinderfall"),"Waystone routes to relief camp")
 var area=await load_area(ExpeditionRules.scene("cinderfall"))
 for point in area.targets():check(area.walkable(point),"Relief marker accessible "+str(point))
 for door in TownServices.DOORS.cinderfall:check(area.walkable(door[0]),"Town door accessible "+door[1])
 p.briefed.append("cinderfall")
 State.hero.journey.region="ashen_crucible";State.remember_position(Vector3(0,0,3))
 area=await load_area(ExpeditionRules.scene("ashen_crucible"))
 check(not reachable(area,area.BOSS),"Crucible guardian chamber initially locked")
 for i in 3:
  var channel=area.magma_channels[i];var cell=channel.cells[0];var pos=Vector3(cell.x*2,0,cell.y*2);var key="cinderfall"+str(i)
  check(reachable(area,area.MECHANISMS[i]),"Current coolant room reachable")
  if i<2:check(not reachable(area,area.MECHANISMS[i+1]),"Next chamber blocked by molten channel")
  check(not area.walkable(pos) and channel.hot.visible and not channel.cooled.visible,"Molten floor blocks real passage")
  area.mechanism(i);check(control(area,"Increase pressure").disabled,"Guard blocks valve")
  p.rooms.append(str(9100+i));area.mechanism(i)
  check(control(area,"Release coolant").disabled,"Unbalanced valves block release")
  var target:Array=area.info.coolant_targets[i]
  for turn in int(target[0]):control(area,"Increase pressure").pressed.emit()
  check(control(area,"Release coolant").disabled,"Pressure alone cannot cool channel")
  check(State.save_game(),"Partial coolant settings save")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  area=await load_area(ExpeditionRules.scene("ashen_crucible"))
  check(int(p.coolant_settings[key][0])==int(target[0]) and int(p.coolant_settings[key][1])==0,"Pressure setting survives reload")
  area.mechanism(i)
  for turn in int(target[1]):control(area,"Increase flow").pressed.emit()
  check(not control(area,"Release coolant").disabled,"Balanced settings permit release")
  if control(area,"Release coolant").disabled:get_tree().quit(1);return
  control(area,"Release coolant").pressed.emit()
  check(p.cooled_channels.has(key) and area.walkable(pos) and not area.magma_channels[i].hot.visible,"Coolant transforms magma into traversable basalt")
  check(control(area,"Release coolant").disabled,"Cooled valve cannot reset progress")
  area.puzzle.get_parent().get_parent().hide()
  check(State.save_game(),"Cooled path saves")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  area=await load_area(ExpeditionRules.scene("ashen_crucible"))
  check(area.walkable(pos) and area.magma_channels[i].cooled.visible,"Reload restores basalt path")
 check(ExpeditionRules.can_open(State.hero,"cinderfall") and reachable(area,area.BOSS),"All cooling channels open boss")
 var malformed=State.hero.duplicate(true);malformed.campaign.expedition.coolant_settings={"cinderfall0":[4,0]}
 check(not SaveStore.valid_nested(malformed),"Invalid settings cannot overwrite saves")
 State.mark_rest_checkpoint("cinderfall");State.retreat_to_safety();check(State.hero.journey.region=="interior" and State.hero.town_visit.region=="cinderfall","Retreat to camp")
 print("Cinderfall fixture checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
