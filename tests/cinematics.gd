extends Node
var checks=0
var failures=0
var callbacks=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():get_tree().current_scene=null;call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func change(path:String):
 get_tree().change_scene_to_file(path);await settle()
 return get_tree().current_scene
func run():
 State.new_adventure()
 State.create_hero("Cinematic","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.story.intro_pending=false;State.hero.story.intro_seen=true
 State.hero.journey.entered=true;State.hero.journey.seals=[0,1]
 State.hero.exploration.quest_done=true
 State.hero.journey.region="dungeon";State.remember_position(Vector3(0,0,-25))
 State.save_game()
 var dungeon=await change("res://scenes/dungeon.tscn")
 var box:Dialogue=dungeon.dialogue
 var camera:Camera3D=dungeon.camera
 box.show_id("boss",func():callbacks+=1)
 check(box.active and is_instance_valid(box.cinematic),"Actual sanctuary dialogue creates in-world cinematic")
 check(get_viewport().get_camera_3d()==box.cinematic.cinematic_camera,"Real cinematic camera is active, not exploration camera")
 for i in 3:
  box.advance();await settle()
 check(box.active and box.cinematic.cinematic_camera.global_position.is_finite(),"Successive story shots use valid scene camera transforms")
 box.skip_scene()
 check(callbacks==1 and not box.active,"Skip completes original callback exactly once")
 check(get_viewport().get_camera_3d()==camera,"Skip restores real exploration camera")
 box.skip_scene();box.advance();check(callbacks==1,"Repeated skip/advance does not invoke callback twice")
 check(State.hero.campaign.cinematics_seen.has("boss"),"Completed cutscene flag persisted")
 State.reset();State.load_game()
 check(State.hero.campaign.cinematics_seen.has("boss"),"Completed flag survives actual reload")
 dungeon=await change("res://scenes/dungeon.tscn")
 box=dungeon.dialogue
 box.show_id("boss",func():callbacks+=1)
 check(box.active and not is_instance_valid(box.cinematic),"Revisit shows ordinary dialogue without repeating cinematic")
 while box.active:box.advance()
 check(callbacks==2,"Repeated scene retains ordinary gameplay callback")
 State.hero.campaign.cinematics_seen.erase("boss")
 dungeon.hero.position=Vector3(0,0,-27)
 dungeon.interact()
 check(dungeon.dialogue.active and is_instance_valid(dungeon.dialogue.cinematic),"Actual boss interaction triggers cinematic")
 dungeon.dialogue.skip_scene()
 await settle()
 var battle=get_tree().current_scene
 check(battle.scene_file_path=="res://scenes/battle.tscn" and battle.sim.species=="warden","Skip still enters actual Hollow Warden battle")
 battle.dialogue.show_id("boss_win")
 check(battle.dialogue.active and is_instance_valid(battle.dialogue.cinematic),"Boss victory conversation has in-world camera")
 for i in 3:battle.dialogue.advance()
 check(is_instance_valid(battle.dialogue.cinematic.emblem),"Royal seal line stages original three-vine seal")
 while battle.dialogue.active:battle.dialogue.advance()
 check(State.hero.campaign.cinematics_seen.has("boss_win"),"Finishing via ordinary advance records once-only flag")
 for region in ExpeditionRules.regions:
  check(not CinematicBeat.title_for(region+"_boss_before").is_empty(),"Guardian story has authored cinematic title: "+region)
  check(not CinematicBeat.title_for(region+"_boss_after").is_empty(),"Guardian aftermath has cinematic: "+region)
 var malformed=State.hero.duplicate(true);malformed.campaign.cinematics_seen=42
 check(not SaveStore.valid_nested(malformed),"Malformed cinematic collection cannot overwrite save")
 var legacy=State.hero.duplicate(true);legacy.campaign.erase("cinematics_seen")
 check(SaveStore.valid_nested(legacy),"Legacy save may omit cinematic flags")
 State.save_game()
 var original=FileAccess.get_file_as_bytes(State.SAVE)
 State.begin_tour();DeveloperTour.route("dungeon",Vector3(0,0,-25))
 dungeon=await change(State.travel_scene())
 dungeon.dialogue.show_id("boss",func():callbacks+=100)
 check(is_instance_valid(dungeon.dialogue.cinematic),"Isolated tour can view cinematic")
 var key=InputEventKey.new();key.pressed=true;key.keycode=KEY_F8
 State._input(key);await settle()
 check(get_tree().current_scene is DeveloperTour and callbacks==2,"F8 abandons scene safely without stale gameplay callback")
 check(FileAccess.get_file_as_bytes(State.SAVE)==original,"Tour cinematic cannot change normal save")
 DeveloperTour.route("mirefen",Vector3(0,0,4))
 var town=await change(State.travel_scene())
 town.hero.position=town.ROYAL;town.interact()
 check(town.dialogue.active and is_instance_valid(town.dialogue.cinematic),"Actual royal audience creates cinematic")
 var king:Node3D
 for child in town.get_children():
  if child.has_meta("story_speaker") and child.get_meta("story_speaker")=="King Aldren":king=child;break
 check(is_instance_valid(king) and town.dialogue.cinematic.other_position(town.hero.position,"King Aldren").is_equal_approx(king.global_position),"King is framed by real NPC actor, not floating words")
 town.dialogue.skip_scene()
 var guardian:Array=[]
 for entry in DeveloperTour.bosses():
  if entry[2]=="memory_keeper":guardian=entry;break
 check(DeveloperTour.fight(guardian),"Actual archive guardian route")
 ExpeditionRules.progress(State.hero).ancestry_revealed=false
 battle=await change("res://scenes/battle.tscn")
 battle.sim.outcome="Victory";battle.finish();await settle()
 check(battle.actors.Goblin.visible and battle.actors.Goblin.scale.length()>1.0 and battle.actors.Goblin.get_meta("story_subdued",false),"Victory guardian stays visibly subdued for scene, not scaled away")
 battle.dialogue.show_id("underdeep_boss_after",func():ExpeditionRules.complete_guardian_dialogue("underdeep"))
 check(battle.dialogue.active and is_instance_valid(battle.dialogue.cinematic) and not ExpeditionRules.progress(State.hero).ancestry_revealed,"Archive reveal occurs through authored aftermath before flag")
 for i in 4:battle.dialogue.advance()
 check(is_instance_valid(battle.dialogue.cinematic.emblem),"Witness seal is visibly staged on the actual reveal line")
 battle.dialogue.skip_scene()
 check(ExpeditionRules.progress(State.hero).ancestry_revealed,"Actual reveal callback completes when cinematic closes")
 check(FileAccess.get_file_as_bytes(State.SAVE)==original,"Archive reveal in tour leaves normal save untouched")
 State.end_tour()
 print("Cinematic checks: %s failures %s"%[checks,failures]);await Sound.stop_all();get_tree().quit(1 if failures else 0)
