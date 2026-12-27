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
 var visited={Vector2i.ZERO:true}
 var queue=[Vector2i.ZERO]
 while not queue.is_empty():
  var cell=queue.pop_front()
  if cell==goal:return true
  for edge in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var next=cell+edge
   if not visited.has(next) and area.walkable(Vector3(next.x*2,0,next.y*2)):
    visited[next]=true;queue.append(next)
 return false
func run():
 UserSettings.set_option("minimal_animations",true);UserSettings.set_option("muted",true)
 State.new_adventure();State.create_hero("Storm Fixture","Monk",0,0,0,["Ranger","Healer"])
 var p=ExpeditionRules.progress(State.hero)
 check(not ExpeditionRules.accessible(State.hero,"galecrest"),"Galecrest locked before Frostbound")
 p.cleared.append("nivehold")
 check(ExpeditionRules.accessible(State.hero,"galecrest") and TravelRules.discovered(State.hero).has("galecrest"),"Frostbound opens coast route")
 check(TravelRules.town(State.hero,"galecrest"),"Waystone routes to Galecrest")
 var area=await load_area(ExpeditionRules.scene("galecrest"))
 for point in area.targets():check(area.walkable(point),"Beacon accessible "+str(point))
 for door in TownServices.DOORS.galecrest:check(area.walkable(door[0]),"Town door accessible "+door[1])
 p.briefed.append("galecrest")
 State.hero.journey.region="stormwatch";State.remember_position(Vector3(0,0,3))
 area=await load_area(ExpeditionRules.scene("stormwatch"))
 check(not reachable(area,area.BOSS),"Lightning chamber closed")
 for i in 3:
  var bridge=area.wind_bridges[i]
  var cell=bridge.cells[0]
  var pos=Vector3(cell.x*2,0,cell.y*2)
  check(reachable(area,area.MECHANISMS[i]),"Current signal chamber reachable "+str(i))
  if i<2:check(not reachable(area,area.MECHANISMS[i+1]),"Next signal chamber physically inaccessible before grounding "+str(i))
  check(not area.walkable(pos) and not bridge.model.visible,"Wind bridge gap present")
  area.mechanism(i)
  check(control(area,"Rotate wind bridge").disabled and control(area,"Ground lightning rod").disabled,"Living guard blocks bridge and rod")
  p.rooms.append(str(7100+i));area.mechanism(i)
  if int(area.info.wind_targets[i])>0:
   check(control(area,"Ground lightning rod").disabled,"Wrong orientation cannot ground")
  for turns in int(area.info.wind_targets[i]):
   control(area,"Rotate wind bridge").pressed.emit()
  check(not control(area,"Ground lightning rod").disabled,"Correct orientation permits grounding")
  check(not area.walkable(pos),"Alignment alone does not open ungrounded gap")
  check(State.save_game(),"Save orientation before grounding")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  area=await load_area(ExpeditionRules.scene("stormwatch"))
  check(int(p.wind_angles.get("galecrest"+str(i),0))==int(area.info.wind_targets[i]),"Orientation restored from save")
  area.mechanism(i);control(area,"Ground lightning rod").pressed.emit()
  check(area.walkable(pos) and area.wind_bridges[i].model.visible,"Grounded bridge has walkable deck")
  check(control(area,"Rotate wind bridge").disabled,"Grounded bridge cannot strand hero")
  area.puzzle.get_parent().get_parent().hide()
  check(State.save_game(),"Grounded rod saves")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  area=await load_area(ExpeditionRules.scene("stormwatch"))
  check(area.walkable(pos) and area.wind_bridges[i].model.visible,"Reload reconstructs grounded deck")
 check(ExpeditionRules.can_open(State.hero,"galecrest") and reachable(area,area.BOSS),"All bridges allow guardian route")
 var malformed=State.hero.duplicate(true);malformed.campaign.expedition.wind_angles={"galecrest0":9}
 check(not SaveStore.valid_nested(malformed),"Invalid orientation refused by save validation")
 var sim=Combat.new(State.hero,State.stats(),"tempest_sentinel");sim.h.hp=9999;sim.turns=1;sim.enemy_turn()
 check(sim.charging and sim.events.any(func(e):return e.text.contains("Thunderbreak")),"Guardian telegraphs Thunderbreak")
 sim.guarding=true;sim.turns=2;sim.enemy_turn()
 check(sim.sunder==8,"Defending charged strike exposes grounded armor")
 State.mark_rest_checkpoint("galecrest");State.retreat_to_safety();check(State.hero.journey.region=="interior" and State.hero.town_visit.region=="galecrest","Retreat returns to port")
 print("Galecrest fixture checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
