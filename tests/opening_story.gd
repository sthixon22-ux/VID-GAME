extends Node
var checks=0
var failures=0
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: ",label)
 else:failures+=1;push_error("FAIL: "+label)
func settle():
 for i in 10:await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path);await settle()
 return get_tree().current_scene
func dismiss(node):
 if "dialogue" in node:
  for i in 20:
   if not node.dialogue.active:break
   node.dialogue.advance()
func click(panel:Node,label:String)->bool:
 for button in panel.get_children():
  if button is Button and button.text==label and not button.disabled:
   button.pressed.emit();return true
 return false
func run():
 UserSettings.set_option("muted",true);UserSettings.set_option("minimal_animations",true)
 for suffix in ["",".previous",".tmp",".v5.backup","backup.json"]:DirAccess.remove_absolute(State.SAVE+suffix)
 State.new_adventure()
 var creator=await scene("res://scenes/create.tscn")
 creator.name_field.text="Aster"
 creator.select_class("Wizard")
 creator.update_secondaries("Healer")
 creator.begin();await settle()
 var intro=get_tree().current_scene
 check(intro.scene_file_path=="res://scenes/opening.tscn","Creation starts actual cinematic")
 check(State.hero.story.intro_pending and not State.hero.story.intro_seen and State.travel_scene()=="res://scenes/opening.tscn","Opening pending in saved state")
 State.reset();State.load_game()
 check(State.hero.profile.name=="Aster" and State.hero.primary=="Wizard" and State.hero.story.intro_pending,"Reload preserves customization and prologue handoff")
 if intro.scene_file_path!="res://scenes/opening.tscn":get_tree().quit(1);return
 intro.advance();check(intro.shot==1 and intro.subtitle.text.contains("Willowbrook"),"Cinematic has authored road-to-town sequence")
 intro.advance();intro.advance()
 check(intro.subtitle.text.contains("wolf"),"Mira introduces the borrowed wolf at camp")
 intro.advance();await settle()
 check(get_tree().current_scene.scene_file_path=="res://scenes/world.tscn" and State.hero.story.intro_seen and not State.hero.story.intro_pending,"Cinematic finishes at playable camp")
 check(State.hero.gold==120 and State.hero.equipment.Weapon=="None" and State.hero.companion.current=="intro_wolf","Original fresh inventory and loan wolf unchanged")
 var world=get_tree().current_scene
 world.hero.position=Forest.STABLE_GATE;world.interact();await settle()
 check(get_tree().current_scene==world and State.hero.companion.owned.is_empty(),"Cannot first-bond before the guardian quest")
 world.hero.position=Forest.SHRINE;world.interact()
 check(world.dialogue.active and world.dialogue.lines==world.dialogue.database["sealed"],"Physical shrine doorway is sealed before Moonleaf")
 dismiss(world)
 check(world.forest.shrine_leaves.size()==2 and world.forest.can_walk(Forest.SHRINE),"Sanctuary uses two visible door leaves and reachable threshold")
 # Stage the first quest at the point where the player returns from its boss.
 # Fresh full campaigns exercise the boss/quest battles independently.
 State.hero.journey.boss=true;State.hero.exploration.quest_done=true
 world.hero.position=Forest.MIRA_HOME
 world.interact();dismiss(world);await settle()
 check(State.hero.journey.finished and State.hero.story.stable_invited and get_tree().current_scene==world,"Mira ends quest in-world without abrupt menu")
 check(world.escort_index>=0,"Mira starts a real walk to stable")
 for point in Forest.ESCORT_ROUTE:
  for n in 100:
   if world.forest.mira.position.distance_to(point)<.25:break
   world.hero.position=world.forest.mira.position
   world.update_escort(.15)
  check(world.forest.can_walk(world.forest.mira.position) and world.forest.mira.position.distance_to(point)<.5,"Escort passes authored waypoint "+str(point))
 check(world.forest.mira.position.distance_to(Forest.MIRA_AT_STABLE)<.2,"Mira reaches actual stable")
 # Menu cannot bypass the physical first-bond event.
 world.open_character("companions");await settle()
 var menu=get_tree().current_scene
 var locked=0
 for button in menu.body.find_children("*","Button",true,false):
  if button.text.contains("Meet at the Bondyard") and button.disabled:locked+=1
 check(locked==6,"All first-bond choices are disabled in generic menu")
 menu.leave();await settle()
 world=get_tree().current_scene
 world.hero.position=Forest.STABLE_GATE;world.interact();await settle()
 var yard=get_tree().current_scene
 check(yard.scene_file_path=="res://scenes/stable.tscn" and State.hero.journey.region=="stable","Enter separate walkable stable scene")
 if yard.scene_file_path!="res://scenes/stable.tscn":get_tree().quit(1);return
 dismiss(yard)
 check(yard.animals.size()==6 and State.hero.companion.owned.is_empty(),"All six real companion actors are present")
 for entry in yard.STALLS:
  check(yard.walkable(entry[2]) and yard.animals.has(entry[0]),"Reachable encounter stall "+str(entry[0]))
 yard.hero.position=yard.STALLS[0][2];yard.interact()
 check(yard.pending=="dire_wolf" and click(yard.selection,"Consider this companion") and yard.confirming,"Physical interaction presents informed confirmation")
 check(click(yard.selection,"Not yet") and not yard.confirming and State.hero.companion.owned.is_empty(),"Choice is reversible before confirming")
 check(click(yard.selection,"Keep looking"),"Selection can be closed without commitment")
 yard.hero.position=yard.STALLS[2][2];yard.interact()
 check(yard.pending=="spirit_fox" and click(yard.selection,"Consider this companion") and click(yard.selection,"Confirm permanent bond"),"Player confirms chosen companion through real buttons")
 check(State.hero.companion.current=="spirit_fox" and State.hero.companion.owned==["spirit_fox"],"Permanent bond replaces loan wolf exactly once")
 check(yard.dialogue.active and yard.dialogue.lines[2][1].contains("Reedcross"),"Postbond dialogue points toward Reedcross")
 dismiss(yard)
 check(State.hero.story.bond_explained,"Postbond dialogue persisted")
 State.save_game();State.reset();State.load_game()
 check(State.travel_scene()=="res://scenes/stable.tscn" and State.hero.companion.owned==["spirit_fox"],"Restored stable save preserves first bond")
 yard.hero.position=yard.EXIT;yard.interact();await settle()
 world=get_tree().current_scene
 check(world.scene_file_path=="res://scenes/world.tscn" and world.forest.elian.visible,"Exit stable into village with messenger")
 world.hero.position=Forest.ELIAN_POS;world.interact();dismiss(world)
 check(State.hero.story.reedcross_call,"Elian gives explicit village/king/Iona direction")
 world.hero.position=Vector3(0,0,13);world.interact();await settle()
 check(get_tree().current_scene.scene_file_path=="res://scenes/mirefen.tscn","Southern road leads to Reedcross")
 # A legacy quest-complete save lacking the new story keys remains usable.
 State.hero.erase("story");State.save_game();State.reset();State.load_game()
 check(State.hero.story.intro_seen and not State.hero.story.intro_pending and State.hero.story.reedcross_call,"Old progressed save skips arrival and does not repeat handoff")
 print("Opening story checks: %s failures %s"%[checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
