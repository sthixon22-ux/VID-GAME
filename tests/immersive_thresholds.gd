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
 for i in 9:await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path)
 await settle()
 var area=get_tree().current_scene
 if "grace" in area:area.grace=999
 return area
func dismiss(area):
 while area.dialogue.active:area.dialogue.advance()
func run():
 UserSettings.set_option("muted",true)
 UserSettings.set_option("minimal_animations",true)
 State.reset()
 State.hero.profile.created=true;State.hero.journey.finished=true;State.hero.campaign.reported=true
 var p=ExpeditionRules.progress(State.hero);p.ancestry_revealed=true;p.seren_met=true
 for region in ExpeditionRules.regions:
  var info=ExpeditionRules.regions[region]
  if info.has("requires_allegiance"):p.allegiance=info.requires_allegiance
  if not p.cleared.has(info.prior):p.cleared.append(info.prior)
  State.hero.journey.region=region;State.remember_position(Vector3(0,0,10))
  var area=await scene(ExpeditionRules.scene(region))
  check(p.arrivals.has(region) and area.message.contains(str(info.quest_npc)),"Named first-visit direction: "+region)
  check(area.hud.map.markers.any(func(m):return m.position==area.GUIDE),"Guide marked on real local map: "+region)
  area.hero.position=RoadStory.GREETER
  area.interact()
  check(area.dialogue.active and area.dialogue.lines[0][0]=="Gate attendant" and area.dialogue.lines[0][1].contains(info.quest_npc),"Optional in-world greeting: "+region)
  dismiss(area)
  area.hero.position=area.TOMB
  check(is_instance_valid(area.threshold) and area.threshold.left_leaf.get_child_count()>0 and area.threshold.right_leaf.get_child_count()>0,"Door has tangible paired leaves: "+region)
  check(area.walkable(area.TOMB) and not area.walkable(area.threshold.position+Vector3(0,0,-2)),"Approach accessible and facade physically blocked: "+region)
  area.interact()
  check(area.dialogue.active and area.dialogue.lines[0][1].contains(info.quest_npc),"Sealed doorway names its guide: "+region)
  dismiss(area)
  check(State.hero.journey.region==region and not area.transitioning,"Unbriefed entrance cannot shortcut the story: "+region)
  area.hero.position=area.GUIDE;area.interact();dismiss(area)
  for point in area.targets():
   area.hero.position=point;area.interact();dismiss(area)
  check(ExpeditionRules.count(State.hero,region)==3 and ExpeditionRules.goal(State.hero,region).contains(str(info.quest_npc)),"Return instruction after three actual readings: "+region)
  area.hero.position=area.GUIDE;area.interact()
  check(area.dialogue.active and str(area.dialogue.lines[-1][1]).contains(RoadStory.action(region)),"Guide names specific physical latch: "+region)
  dismiss(area)
  check(p.briefed.has(region),"Actual guide cleared entrance: "+region)
  area.hero.position=area.TOMB
  if region=="sahir":
   UserSettings.set_option("minimal_animations",false)
   area.interact()
   check(area.transitioning and State.hero.journey.region==region,"Door animation defers travel until crossing")
   await get_tree().create_timer(.22).timeout
   check(is_instance_valid(area) and absf(area.threshold.left_leaf.rotation.y)>.13,"Visible hinge opens in normal animation mode")
   await get_tree().create_timer(1.2).timeout
   await settle()
   UserSettings.set_option("minimal_animations",true)
  else:area.interact();await settle()
  var dungeon=get_tree().current_scene
  dungeon.grace=999
  check(dungeon.scene_file_path==ExpeditionRules.scene(info.dungeon) and State.hero.journey.region==info.dungeon,"Physical threshold leads into correct dungeon: "+region)
  check(is_instance_valid(dungeon.exit_threshold) and dungeon.exit_threshold.left_leaf.rotation.y>.5,"Actual return door opened inside dungeon: "+region)
  dungeon.hero.position=Vector3(0,0,3);dungeon.interact();await settle()
  var back=get_tree().current_scene
  check(back.scene_file_path==ExpeditionRules.scene(region) and back.hero.position.distance_to(Vector3(0,0,-46))<.1,"Exit returns to same physical approach: "+region)
  check(p.arrivals.has(region),"Arrival direction remains remembered: "+region)
 print("Immersive threshold checks: %s failures %s"%[checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
