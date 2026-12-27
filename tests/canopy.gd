extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func load_area(path:String):
 get_tree().change_scene_to_file(path);await settle()
 var scene=get_tree().current_scene
 scene.grace=999
 return scene
func button(area,prefix:String):
 for child in area.puzzle.get_children():
  if child is Button and child.text.begins_with(prefix):return child
 return null
func run():
 UserSettings.set_option("minimal_animations",true)
 UserSettings.set_option("muted",true)
 State.new_adventure()
 State.create_hero("Vine Fixture","Wizard",0,0,0,["Sorcerer","Healer"])
 var p=ExpeditionRules.progress(State.hero)
 check(not ExpeditionRules.accessible(State.hero,"canopy"),"Canopy blocked before Ironroot")
 p.cleared.append("kharholt")
 check(ExpeditionRules.accessible(State.hero,"canopy") and TravelRules.discovered(State.hero).has("canopy"),"Ironroot unlocks Leafhaven")
 check(TravelRules.town(State.hero,"canopy"),"Town waystone reaches Leafhaven")
 var area=await load_area(ExpeditionRules.scene("canopy"))
 check(area.mobs.size()==6,"Six authored jungle encounters")
 for pos in area.targets():check(area.walkable(pos),"Wardstone accessible "+str(pos))
 for door in TownServices.DOORS.canopy:check(area.walkable(door[0]) and not TownServices.nearby("canopy",door[0]).is_empty(),"Usable town door "+door[1])
 check(TownServices.shop("canopy","weapons")=="canopy_weapons" and TownServices.inn_price("canopy")==50,"Regional services and paid rest")
 p.briefed.append("canopy")
 State.hero.journey.region="verdant_fangs";State.remember_position(Vector3(0,0,3))
 area=await load_area(ExpeditionRules.scene("verdant_fangs"))
 check(not area.walkable(area.BOSS),"Guardian locked before growing vines")
 for i in 3:
  var bridge=area.vine_bridges[i]
  var pos=Vector3(bridge.cells[0].x*2,0,bridge.cells[0].y*2)
  check(not area.walkable(pos) and not bridge.model.visible,"Bridge gap "+str(i)+" blocks movement")
  area.mechanism(i)
  var control=button(area,["Water","Open the sunwell","Wake"][i])
  check(is_instance_valid(control) and control.disabled,"Guard prerequisite "+str(i))
  p.rooms.append(str(5100+i))
  area.mechanism(i)
  control=button(area,["Water","Open the sunwell","Wake"][i])
  check(is_instance_valid(control) and not control.disabled,"Earned guard opens mechanism "+str(i))
  control.pressed.emit()
  check(area.walkable(pos) and bridge.model.visible,"Bridge "+str(i)+" grows actual walkable path")
  area.puzzle.get_parent().get_parent().hide()
  check(State.save_game(),"Saved vine progress "+str(i))
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  check(p.vines.has("canopy"+str(i)),"Reload retains grown vine "+str(i))
  area=await load_area(ExpeditionRules.scene("verdant_fangs"))
  check(area.walkable(pos) and area.vine_bridges[i].model.visible,"Reload reconstructs vine bridge "+str(i))
 check(ExpeditionRules.can_open(State.hero,"canopy") and area.walkable(area.BOSS),"All three bridges unlock fang guardian")
 var malformed=State.hero.duplicate(true);malformed.campaign.expedition.vines="false"
 check(not SaveStore.valid_nested(malformed),"Malformed vine progress cannot overwrite saves")
 var old=State.hero.duplicate(true);old.campaign.expedition.erase("vines")
 check(ExpeditionRules.progress(old).vines.is_empty(),"Old schema-four save gains empty vine state")
 var sim=Combat.new(State.hero,State.stats(),"fang_keeper")
 sim.h.hp=9999
 sim.enemy_turn()
 sim.turns=1;sim.enemy_turn()
 check(sim.charging and sim.events.any(func(e):return e.text.contains("Briar Judgement")),"Guardian telegraphs its heavy blow")
 State.mark_rest_checkpoint("canopy");State.retreat_to_safety()
 check(State.hero.journey.region=="interior" and State.hero.town_visit.region=="canopy","Retreat returns to Leafhaven")
 print("Canopy fixture checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
