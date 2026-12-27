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
 check(CampaignCatalog.validate(CampaignCatalog.load_data()).is_empty(),"Catalog validates both full finale branches")
 for branch in ["human_crown","demon_throne"]:
  State.new_adventure();State.create_hero("Final Fixture","Druid",0,0,0,["Monk","Healer"])
  var p=ExpeditionRules.progress(State.hero)
  check(not ExpeditionRules.accessible(State.hero,"demon_citadel") and not ExpeditionRules.accessible(State.hero,"aurel"),"Neither final route accessible early")
  p.ancestry_revealed=true;p.seren_met=true;p.cleared.append("black_march")
  for i in 3:p.ward_choices["black_march"+str(i)]="repair" if branch=="human_crown" else "break"
  check(not ExpeditionRules.accessible(State.hero,"demon_citadel") and not ExpeditionRules.accessible(State.hero,"aurel"),"Gate victory alone cannot skip confirmation")
  check(ExpeditionRules.choose_allegiance(branch),"Fixture confirms selected oath: "+branch)
  var region=ExpeditionRules.final_destination(State.hero)
  var other="aurel" if region=="demon_citadel" else "demon_citadel"
  check(ExpeditionRules.accessible(State.hero,region) and not ExpeditionRules.accessible(State.hero,other),"Exactly one destination available")
  check(not TravelRules.town(State.hero,other),"Cannot waystone to opposite stronghold")
  State.hero.journey.region=other
  check(State.travel_scene()=="res://scenes/black_march.tscn","Opposite branch save routing returns safely to outpost")
  check(TravelRules.town(State.hero,region),"Chosen town can be reached")
  var area=await load_area(ExpeditionRules.scene(region))
  for point in area.targets():check(area.walkable(point),"Final witness reachable "+region)
  for door in TownServices.DOORS[region]:check(area.walkable(door[0]),"Final town service accessible "+door[1])
  p.briefed.append(region)
  State.hero.journey.region=ExpeditionRules.regions[region].dungeon;State.remember_position(Vector3(0,0,3))
  area=await load_area(ExpeditionRules.scene(State.hero.journey.region))
  check(not reachable(area,area.BOSS),"Final ruler locked before mechanisms")
  check(area.boss is HeroVisual,"Ruler uses authored humanoid model")
  for i in 3:
   var gate=area.final_gates[i];var cell=gate.cells[0];var pos=Vector3(cell.x*2,0,cell.y*2)
   check(reachable(area,area.MECHANISMS[i]),"Active final chamber reachable")
   if i<2:check(not reachable(area,area.MECHANISMS[i+1]),"Next final chamber gated")
   check(not area.walkable(pos),"Final ward physically blocks floor")
   area.mechanism(i)
   var first="Release forced tether" if region=="demon_citadel" else "Present "+str(area.info.decree_names[i])
   check(control(area,first).disabled,"Guard prerequisite")
   p.rooms.append(str(area.encounter_base()+100+i));area.mechanism(i)
   if region=="demon_citadel":
    check(control(area,"Bind voluntary ward").disabled,"Cannot bind before releasing forced tether")
    control(area,"Release forced tether").pressed.emit()
    check(not area.walkable(pos),"Release alone does not open path")
    check(State.save_game(),"Partial anchor step saves")
    State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
    area=await load_area(ExpeditionRules.scene(State.hero.journey.region));area.mechanism(i)
    check(not control(area,"Bind voluntary ward").disabled,"Released step restored after reload")
    control(area,"Bind voluntary ward").pressed.emit()
   else:
    control(area,"Present "+str(area.info.decree_names[(i+1)%3])).pressed.emit()
    check(not area.walkable(pos),"Wrong evidence cannot open court door")
    control(area,first).pressed.emit()
   check(area.walkable(pos) and area.final_gate_open(i),"Final mechanism opens actual passage")
   area.puzzle.get_parent().get_parent().hide()
   check(State.save_game(),"Final mechanism saves")
   State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
   area=await load_area(ExpeditionRules.scene(State.hero.journey.region))
   check(area.walkable(pos) and not area.final_gates[i].model.visible,"Reload restores final passage")
  check(ExpeditionRules.can_open(State.hero,region) and reachable(area,area.BOSS),"All mechanisms open chosen ruler")
  var chest_id=area.area+"_vault_2"
  var count=State.item_count("elixir")
  check(area.treasures.open_near(area.treasures.chests[chest_id].position) and State.item_count("elixir")==count+1,"Final vault contains one actual recovery elixir")
  check(not area.treasures.open_near(area.treasures.chests[chest_id].position) and State.item_count("elixir")==count+1,"Final recovery supply cannot be farmed")
  var species:String=area.info.boss
  check(species==("vaelor" if branch=="human_crown" else "aldren"),"Correct distinct final king")
  var sim=Combat.new(State.hero,State.stats(),species);sim.h.hp=9999;sim.enemy_hp=roundi(sim.enemy.hp*.4);sim.turns=1
  sim.enemy_turn()
  check(sim.phase_changed and sim.charging,"Final ruler changes phase and telegraphs attack")
  # Separate fixture tests the missed-epilogue recovery; actual earned
  # finales use the real fight and actual guardian dialogue button.
  p.cleared.append(region)
  check(p.ending.is_empty() and not p.postgame,"Victory alone does not skip epilogue")
  area.boss_intro()
  check(area.dialogue.active and area.dialogue.lines.back()[1].contains("repaired wards" if branch=="human_crown" else "opened wards"),"Ending reflects prior gate ward choices")
  while area.dialogue.active:area.dialogue.advance()
  check(p.ending==branch and p.postgame,"Witnessed ending sets branch-aware postgame")
  State.reset();State.load_game();p=ExpeditionRules.progress(State.hero)
  check(p.ending==branch and p.postgame and not ExpeditionRules.accessible(State.hero,other),"Ending and opposite route lock survive reload")
  check(not ExpeditionRules.choose_allegiance("demon_throne" if branch=="human_crown" else "human_crown"),"Confirmed oath cannot switch after ending")
 print("Finale fixture checks: ",checks," failures ",failures)
 get_tree().quit(0 if failures==0 else 1)
