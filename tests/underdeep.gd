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
func glyph(area,symbol:String):
 for child in area.puzzle.get_children():
  if child is Button and child.text=="Glyph: "+symbol:return child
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
 State.new_adventure();State.create_hero("Vault Fixture","Monk",0,0,0,["Warrior","Rogue"])
 var p=ExpeditionRules.progress(State.hero)
 check(not ExpeditionRules.accessible(State.hero,"underdeep"),"Vault closed until Stormwatch restored")
 check(not p.ancestry_revealed,"No ancestry flag at creation")
 ExpeditionRules.complete_guardian_dialogue("underdeep")
 check(not p.ancestry_revealed,"Story cannot be marked witnessed before guardian victory")
 p.cleared.append("galecrest")
 check(ExpeditionRules.accessible(State.hero,"underdeep") and TravelRules.discovered(State.hero).has("underdeep"),"Stormwatch opens Underdeep")
 check(TravelRules.town(State.hero,"underdeep"),"Waypoint routes to Vesper")
 var area=await load_area(ExpeditionRules.scene("underdeep"))
 for point in area.targets():check(area.walkable(point),"Registry fragment accessible "+str(point))
 for door in TownServices.DOORS.underdeep:check(area.walkable(door[0]),"Town door accessible "+door[1])
 p.briefed.append("underdeep")
 State.hero.journey.region="hollow_crown";State.remember_position(Vector3(0,0,3))
 area=await load_area(ExpeditionRules.scene("hollow_crown"))
 check(not reachable(area,area.BOSS),"Witness chamber inaccessible before seals")
 for i in 3:
  var gate=area.seal_gates[i];var cell=gate.cells[0];var pos=Vector3(cell.x*2,0,cell.y*2);var key="underdeep"+str(i)
  check(reachable(area,area.MECHANISMS[i]),"Current witness room reachable "+str(i))
  if i<2:check(not reachable(area,area.MECHANISMS[i+1]),"Next room blocked by seal "+str(i))
  check(not area.walkable(pos) and gate.model.visible,"Witness screen blocks floor")
  area.mechanism(i);check(glyph(area,"Root").disabled,"Guard prerequisite")
  p.rooms.append(str(8100+i));area.mechanism(i)
  var target:Array=area.info.seal_sequences[i]
  glyph(area,target[0]).pressed.emit()
  check(p.seal_inputs[key]==[target[0]],"Valid glyph advances local sequence")
  var wrong="Root" if target[1]!="Root" else "Crown"
  glyph(area,wrong).pressed.emit()
  check(p.seal_inputs[key].is_empty() and not p.memory_seals.has(key),"Wrong glyph resets current phrase without opening")
  glyph(area,target[0]).pressed.emit()
  check(State.save_game(),"Partial sequence saves")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  area=await load_area(ExpeditionRules.scene("hollow_crown"))
  check(p.seal_inputs[key]==[target[0]],"Partial glyph sequence reloads")
  area.mechanism(i)
  for symbol in target.slice(1):glyph(area,symbol).pressed.emit()
  check(p.memory_seals.has(key) and area.walkable(pos) and not area.seal_gates[i].model.visible,"Correct phrase opens physical screen")
  check(glyph(area,"Root").disabled,"Solved phrase cannot be reset")
  area.puzzle.get_parent().get_parent().hide()
 check(ExpeditionRules.can_open(State.hero,"underdeep") and reachable(area,area.BOSS),"All seals open guardian route")
 check(not p.ancestry_revealed,"Solving seals alone does not reveal ancestry")
 # Fixture intentionally sets a cleared boss for a separate missed-dialogue
 # recovery regression; the earned journey runs the actual battle.
 p.cleared.append("underdeep")
 check(ExpeditionRules.revelation_pending(State.hero,"underdeep"),"Guardian victory awaits witnessed dialogue")
 area.boss_intro()
 check(area.dialogue.active and area.dialogue.lines.any(func(line):return line[1].contains("Vaelor is your father")),"Actual keeper dialogue contains canonical reveal")
 while area.dialogue.active:area.dialogue.advance()
 check(p.ancestry_revealed and not ExpeditionRules.revelation_pending(State.hero,"underdeep"),"Completing dialogue marks revelation")
 State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
 check(p.ancestry_revealed and State.hero.primary=="Monk" and State.hero.secondary==["Warrior","Rogue"],"Reveal persists without changing classes")
 var malformed=State.hero.duplicate(true);malformed.campaign.expedition.ancestry_revealed="yes"
 check(not SaveStore.valid_nested(malformed),"Malformed reveal rejected")
 State.mark_rest_checkpoint("underdeep");State.retreat_to_safety();check(State.hero.journey.region=="interior" and State.hero.town_visit.region=="underdeep","Defeat retreats to Vesper")
 print("Underdeep fixture checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
