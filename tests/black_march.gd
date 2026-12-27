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
func control(area,prefix:String):
 for child in area.puzzle.get_children():
  if child is Button and child.text.begins_with(prefix):return child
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
 State.new_adventure();State.create_hero("Gate Fixture","Assassin",0,0,0,["Rogue","Necromancer"])
 var p=ExpeditionRules.progress(State.hero)
 check(not ExpeditionRules.accessible(State.hero,"black_march"),"Gate closed until Mournglen")
 check(not ExpeditionRules.choose_allegiance("human_crown"),"Cannot commit oath early")
 p.cleared.append("mournglen")
 check(not ExpeditionRules.accessible(State.hero,"black_march"),"Mournglen boss clear alone cannot skip Seren")
 p.ancestry_revealed=true;ExpeditionRules.meet_seren()
 check(ExpeditionRules.accessible(State.hero,"black_march"),"Seren encounter unlocks outpost")
 check(TravelRules.town(State.hero,"black_march"),"Waypoint to Black March")
 var area=await load_area(ExpeditionRules.scene("black_march"))
 for point in area.targets():check(area.walkable(point),"Wardstone reachable "+str(point))
 for door in TownServices.DOORS.black_march:check(area.walkable(door[0]),"Town door accessible "+door[1])
 p.briefed.append("black_march")
 State.hero.journey.region="obsidian_gate";State.remember_position(Vector3(0,0,3))
 area=await load_area(ExpeditionRules.scene("obsidian_gate"))
 check(not reachable(area,area.BOSS),"Guardian chamber locked")
 for i in 3:
  var gate=area.ward_gates[i];var cell=gate.cells[0];var pos=Vector3(cell.x*2,0,cell.y*2);var key="black_march"+str(i)
  check(reachable(area,area.MECHANISMS[i]),"Current wardstone chamber reachable")
  if i<2:check(not reachable(area,area.MECHANISMS[i+1]),"Next ward chamber blocked")
  check(not area.walkable(pos) and gate.old.visible,"Undecided ward blocks path")
  area.mechanism(i);check(control(area,"Repair ward").disabled and control(area,"Break ward").disabled,"Guard blocks both decisions")
  p.rooms.append(str(11100+i));area.mechanism(i)
  control(area,"Repair ward").pressed.emit()
  check(p.ward_choices[key]=="repair" and area.walkable(pos) and gate.repaired.visible,"Repair opens safe path")
  control(area,"Break ward").pressed.emit()
  check(p.ward_choices[key]=="break" and area.walkable(pos) and gate.broken.visible,"Breaking also opens path; can reconsider")
  check(p.allegiance.is_empty(),"Ward choices never choose a crown")
  area.puzzle.get_parent().get_parent().hide()
  check(State.save_game(),"Ward choice saves")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  area=await load_area(ExpeditionRules.scene("obsidian_gate"))
  check(p.ward_choices[key]=="break" and area.walkable(pos),"Reload preserves deliberate ward choice")
 check(ExpeditionRules.can_open(State.hero,"black_march") and reachable(area,area.BOSS),"Ward choices open guardian")
 check(not ExpeditionRules.choose_allegiance("human_crown"),"All wards still cannot commit oath before guardian")
 # Fixture marks only boss cleared to test the independent real choice UI.
 p.cleared.append("black_march")
 State.hero.journey.region="black_march";State.remember_position(Vector3(0,0,10))
 area=await load_area(ExpeditionRules.scene("black_march"))
 area.hero.position=area.GUIDE;area.interact()
 while area.dialogue.active:area.dialogue.advance()
 check(area.puzzle.get_parent().get_parent().visible and p.allegiance.is_empty(),"Guide opens explicit choice panel")
 control(area,"Accept Aldren").pressed.emit()
 check(area.pending_allegiance=="human_crown" and p.allegiance.is_empty(),"First preview does not commit")
 control(area,"Reconsider both").pressed.emit()
 control(area,"Accept Vaelor").pressed.emit()
 check(area.pending_allegiance=="demon_throne" and p.allegiance.is_empty(),"Second preview remains reversible")
 control(area,"Reconsider both").pressed.emit()
 control(area,"Accept Aldren").pressed.emit()
 control(area,"Confirm allegiance").pressed.emit()
 check(p.allegiance=="human_crown","Explicit confirmation commits selected oath")
 check(not ExpeditionRules.choose_allegiance("demon_throne"),"Cannot silently switch confirmed oath")
 State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
 check(p.allegiance=="human_crown","Confirmed oath persists after reload")
 State.hero.journey.region="obsidian_gate";area=await load_area(ExpeditionRules.scene("obsidian_gate"));area.mechanism(0)
 check(control(area,"Repair ward").disabled and control(area,"Break ward").disabled,"Confirmed oath locks earlier ward choices")
 var bad=State.hero.duplicate(true);bad.campaign.expedition.allegiance="secret"
 check(not SaveStore.valid_nested(bad),"Malformed allegiance rejected")
 print("Black March fixture checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
