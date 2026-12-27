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
func control(area,option:int):
 for child in area.puzzle.get_children():
  if child is Button and child.text=="Choose reconstruction "+str(option+1):return child
 return null
func reachable(area,target:Vector3)->bool:
 var goal=Vector2i(roundi(target.x/2),roundi(target.z/2));var visited={Vector2i.ZERO:true};var queue=[Vector2i.ZERO]
 while not queue.is_empty():
  var cell=queue.pop_front()
  if cell==goal:return true
  for edge in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var next=cell+edge
   if not visited.has(next) and area.walkable(Vector3(next.x*2,0,next.y*2)):visited[next]=true;queue.append(next)
 return false
func run():
 UserSettings.set_option("minimal_animations",true);UserSettings.set_option("muted",true)
 State.new_adventure();State.create_hero("Refuge Fixture","Healer",0,0,0,["Wizard","Druid"])
 var p=ExpeditionRules.progress(State.hero)
 check(not ExpeditionRules.accessible(State.hero,"mournglen"),"Mournglen closed until Crucible")
 ExpeditionRules.meet_seren();check(not p.seren_met,"Cannot mark Seren met early")
 p.ancestry_revealed=true;p.cleared.append("cinderfall")
 check(ExpeditionRules.accessible(State.hero,"mournglen") and TravelRules.discovered(State.hero).has("mournglen"),"Crucible unlocks refuge")
 check(TravelRules.town(State.hero,"mournglen"),"Waystone routes to Mournglen")
 var area=await load_area(ExpeditionRules.scene("mournglen"))
 for point in area.targets():check(area.walkable(point),"Historical echo site accessible "+str(point))
 for door in TownServices.DOORS.mournglen:check(area.walkable(door[0]),"Town door accessible "+door[1])
 check(area.walkable(area.SEREN_POS),"Seren's future refuge location accessible")
 area.hero.position=area.SEREN_POS;area.interact();check(not area.dialogue.active,"No early Seren encounter")
 p.briefed.append("mournglen")
 State.hero.journey.region="broken_oaths";State.remember_position(Vector3(0,0,3))
 area=await load_area(ExpeditionRules.scene("broken_oaths"))
 check(not reachable(area,area.BOSS),"Specter chamber blocked")
 for i in 3:
  var barrier=area.echo_barriers[i];var cell=barrier.cells[0];var pos=Vector3(cell.x*2,0,cell.y*2);var key="mournglen"+str(i)
  check(reachable(area,area.MECHANISMS[i]),"Current echo reachable")
  if i<2:check(not reachable(area,area.MECHANISMS[i+1]),"Next echo blocked")
  check(not area.walkable(pos) and barrier.model.visible,"Unreconciled echo physically blocks path")
  area.mechanism(i);var choice=int(area.info.echo_questions[i].answer)
  check(control(area,choice).disabled,"Guard prerequisite")
  p.rooms.append(str(10100+i));area.mechanism(i)
  control(area,(choice+1)%3).pressed.emit()
  check(not p.echoes_reconciled.has(key) and not area.walkable(pos),"Wrong testimony cannot open path")
  check(not area.echo_feedback.is_empty(),"Wrong testimony provides useful feedback")
  control(area,choice).pressed.emit()
  check(p.echoes_reconciled.has(key) and area.walkable(pos),"Evidence opens actual route")
  area.puzzle.get_parent().get_parent().hide()
  check(State.save_game(),"Resolved echo persists")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  area=await load_area(ExpeditionRules.scene("broken_oaths"))
  check(area.walkable(pos) and not area.echo_barriers[i].model.visible,"Reload restores resolved physical path")
 check(ExpeditionRules.can_open(State.hero,"mournglen") and reachable(area,area.BOSS),"All reconciled echoes open boss")
 # Fixture marks guardian clear solely to test real Seren NPC interaction.
 p.cleared.append("mournglen");check(not p.seren_met,"Guardian clear does not equal seeing Seren")
 State.hero.journey.region="mournglen";State.remember_position(Vector3(0,0,10))
 area=await load_area(ExpeditionRules.scene("mournglen"))
 area.hero.position=area.SEREN_POS
 check(area.prompt().contains("Seren"),"Seren appears at refuge after guardian")
 area.interact()
 check(area.dialogue.active and area.dialogue.lines[0][0]=="Seren","Actual Seren NPC interaction")
 while area.dialogue.active:area.dialogue.advance()
 check(p.seren_met,"Witnessed living mother and preserved agency")
 State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
 check(p.seren_met and State.hero.primary=="Healer","Seren story flag persists without class change")
 var bad=State.hero.duplicate(true);bad.campaign.expedition.seren_met="yes"
 check(not SaveStore.valid_nested(bad),"Invalid story state refused")
 print("Mournglen fixture checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
