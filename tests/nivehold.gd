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
 var area=get_tree().current_scene
 area.grace=999
 return area
func thaw_button(area):
 for child in area.puzzle.get_children():
  if child is Button and child.text=="Thaw ice switch":return child
 return null
func run():
 UserSettings.set_option("minimal_animations",true)
 UserSettings.set_option("muted",true)
 State.new_adventure();State.create_hero("Winter Fixture","Ranger",0,0,0,["Druid","Healer"])
 var p=ExpeditionRules.progress(State.hero)
 check(not ExpeditionRules.accessible(State.hero,"nivehold"),"Nivehold closed before Silvana")
 p.cleared.append("canopy")
 check(ExpeditionRules.accessible(State.hero,"nivehold") and TravelRules.discovered(State.hero).has("nivehold"),"Silvana opens winter road")
 check(TravelRules.town(State.hero,"nivehold"),"Waystone routes to Snowmere")
 var area=await load_area(ExpeditionRules.scene("nivehold"))
 for door in TownServices.DOORS.nivehold:check(area.walkable(door[0]) and not TownServices.nearby("nivehold",door[0]).is_empty(),"Door accessible: "+door[1])
 for point in area.targets():check(area.walkable(point),"Expedition record accessible: "+str(point))
 p.briefed.append("nivehold")
 State.hero.journey.region="frostbound";State.remember_position(Vector3(0,0,3))
 area=await load_area(ExpeditionRules.scene("frostbound"))
 check(not area.walkable(area.BOSS),"Frozen guardian chamber remains locked")
 for i in 3:
  var gate=area.ice_gates[i]
  var cell=gate.cells[0]
  var pos=Vector3(cell.x*2,0,cell.y*2)
  check(not area.walkable(pos) and gate.model.visible,"Ice barrier blocks real movement: "+str(i))
  area.mechanism(i)
  check(thaw_button(area).disabled,"Cannot open while guard lives")
  p.rooms.append(str(6100+i));area.mechanism(i)
  check(thaw_button(area).disabled,"Cannot thaw switch with cold hands")
  area.puzzle.get_parent().get_parent().hide()
  area.hero.position=area.HEAT_SHELTERS[i]
  check(area.prompt().contains("Warm hands"),"Shelter prompt is distinct")
  area.interact()
  check(p.warmth.has("nivehold"),"Actual shelter interaction grants warmth")
  check(State.save_game(),"Warmth saves before spending")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  area=await load_area(ExpeditionRules.scene("frostbound"))
  check(p.warmth.has("nivehold"),"Warmth persists when reloaded")
  area.mechanism(i);check(not thaw_button(area).disabled,"Warm and guarded cleared switch can thaw")
  thaw_button(area).pressed.emit()
  check(not p.warmth.has("nivehold") and p.ice_switches.has("nivehold"+str(i)),"Heat consumed by switch exactly once")
  check(area.walkable(pos) and not area.ice_gates[i].model.visible,"Thawed passage traversable")
  area.puzzle.get_parent().get_parent().hide()
  check(State.save_game(),"Saved thawed switch")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  area=await load_area(ExpeditionRules.scene("frostbound"))
  check(area.walkable(pos) and not area.ice_gates[i].model.visible,"Thawed passage restored on reload")
 check(ExpeditionRules.can_open(State.hero,"nivehold") and area.walkable(area.BOSS),"Three thawed switches open boss chamber")
 var bad=State.hero.duplicate(true);bad.campaign.expedition.ice_switches=1
 check(not SaveStore.valid_nested(bad),"Malformed ice switches rejected")
 var earlier=State.hero.duplicate(true);earlier.campaign.expedition.erase("warmth");earlier.campaign.expedition.erase("ice_switches")
 check(ExpeditionRules.progress(earlier).warmth.is_empty() and ExpeditionRules.progress(earlier).ice_switches.is_empty(),"Existing saves receive empty warmth and ice state")
 var sim=Combat.new(State.hero,State.stats(),"frost_warden");sim.h.hp=9999;sim.turns=1;sim.enemy_turn()
 check(sim.charging and sim.events.any(func(e):return e.text.contains("Whiteout")),"Frost guardian telegraphs Whiteout")
 State.mark_rest_checkpoint("nivehold");State.retreat_to_safety();check(State.hero.journey.region=="interior" and State.hero.town_visit.region=="nivehold","Defeat retreats to Snowmere")
 print("Nivehold fixture checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
