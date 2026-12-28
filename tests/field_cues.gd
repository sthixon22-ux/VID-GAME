extends Node
var checks=0
var failures=0
func verify(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():get_tree().current_scene=null;call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func change(path:String):
 get_tree().change_scene_to_file(path);await settle()
 var scene=get_tree().current_scene
 if "grace" in scene:scene.grace=999
 if "contact_grace" in scene:scene.contact_grace=999
 return scene
func setup():
 State.new_adventure();State.create_hero("Field tester","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.story.intro_seen=true;State.hero.story.intro_pending=false
 State.grant_item("Iron Sword");State.equip("Weapon","Iron Sword")
 State.hero.journey.region="forest";State.remember_position(Vector3.ZERO)
func run():
 setup()
 var world=await change("res://scenes/world.tscn")
 world.hero.position=world.forest.mira.position+Vector3(0,0,1)
 await settle()
 verify(world.hud_layer.interaction_mark.visible and world.hud_layer.interaction_mark is Sprite3D,"Mira has a font-independent yellow marker")
 world.interact();await settle()
 verify(world.dialogue.active and not world.hud_layer.interaction_mark.visible,"Dialogue hides field marker")
 while world.dialogue.active:world.dialogue.advance()
 await settle()
 verify(world.hud_layer.interaction_mark.visible,"Marker returns on dialogue close")
 world.hero.position=Vector3(0,0,-20);await settle()
 verify(not world.hud_layer.interaction_mark.visible,"No yellow marker on empty route")
 var enemy=world.goblins[0]
 enemy.position=Vector3(2,0,-21);enemy.rotation.y=0;enemy.set_meta("field_alerted",false)
 world.hero.position=enemy.position+Vector3(0,0,1.1)
 var from=enemy.position+Vector3(0,0,1.7)
 verify(FieldEncounter.catches_unaware(world.hero,enemy,from),"Moving rear approach qualifies")
 verify(not FieldEncounter.catches_unaware(world.hero,enemy,world.hero.position),"Stationary contact never qualifies")
 enemy.set_meta("field_alerted",true)
 verify(not FieldEncounter.catches_unaware(world.hero,enemy,from),"Previously alerted foe denies opener")
 enemy.set_meta("field_alerted",false)
 world.hero.position=enemy.position+Vector3(0,0,-1.1)
 verify(not FieldEncounter.catches_unaware(world.hero,enemy,enemy.position+Vector3(0,0,-1.7)),"Front approach is ordinary battle")
 world.hero.position=enemy.position+Vector3(0,0,1.1)
 world.check_contact(from)
 verify(is_instance_valid(enemy.get_node_or_null("FieldEncounterAlert")) and enemy.get_node("FieldEncounterAlert") is Sprite3D,"Real field contact emits red font-independent alert")
 await settle()
 var battle=get_tree().current_scene
 verify(battle.scene_file_path=="res://scenes/battle.tscn","Contact enters actual normal battle")
 verify(battle.sim.enemy_hp<int(battle.sim.enemy.hp) and battle.sim.enemy_hp>0 and battle.sim.turns==0,"First strike deals nonlethal damage before turn one")
 verify(battle.log_label.text.contains("FIRST STRIKE"),"Real battle tells player about opening damage")
 var remaining=battle.sim.enemy_hp
 verify(FieldEncounter.consume(battle.sim)==0 and battle.sim.enemy_hp==remaining,"Token consumed exactly once")
 setup()
 world=await change("res://scenes/world.tscn")
 enemy=world.goblins[0];enemy.rotation.y=0;enemy.set_meta("field_alerted",false)
 world.hero.position=enemy.position+Vector3(0,0,1.1)
 FieldEncounter.arm(world.hero,enemy,enemy.position+Vector3(0,0,1.7),"goblin",0)
 State.enemy_id="goblin";State.encounter_id=0
 var sim=Combat.new(State.hero,State.stats(),"goblin")
 verify(FieldEncounter.consume(sim)>0,"A new legitimate contact on same respawned enemy can qualify")
 FieldEncounter.arm(world.hero,enemy,enemy.position+Vector3(0,0,1.7),"warden",200)
 verify(FieldEncounter.pending.is_empty(),"Boss cannot qualify")
 FieldEncounter.arm(world.hero,enemy,enemy.position+Vector3(0,0,1.7),"goblin",0)
 State.encounter_id=1
 verify(FieldEncounter.consume(sim)==0,"Wrong encounter cannot inherit the token")
 State.hero.monsters.goblin=10
 FieldEncounter.arm(world.hero,enemy,enemy.position+Vector3(0,0,1.7),"goblin",0)
 world.auto_panel.open("goblin",true)
 verify(not FieldEncounter.pending.is_empty(),"Mastered enemy can still qualify if normal battle chosen")
 world.auto_panel.close()
 verify(FieldEncounter.pending.is_empty(),"Cancel auto panel discards opener")
 FieldEncounter.arm(world.hero,enemy,enemy.position+Vector3(0,0,1.7),"goblin",0)
 world.auto_panel.open("goblin",true)
 world.auto_panel.resolve()
 verify(FieldEncounter.pending.is_empty(),"Auto battle cannot consume field advantage")
 FieldEncounter.arm(world.hero,enemy,enemy.position+Vector3(0,0,1.7),"goblin",0)
 State.retreat_to_safety()
 verify(FieldEncounter.pending.is_empty(),"Defeat recovery clears transient opener")
 State.save_game()
 var bytes=FileAccess.get_file_as_bytes(State.SAVE)
 State.begin_tour()
 for area in ["dungeon","mirefen","mirefen_river","reliquary","sahir","emberglass","stable"]:
  DeveloperTour.route(area,Vector3(0,0,4))
  var scene=await change(State.travel_scene())
  verify(scene.scene_file_path==State.travel_scene(),"Actual exploration adapter loads: "+area)
  if area=="stable":scene.hero.position=scene.MIRA+Vector3(0,0,1)
  elif area=="mirefen":scene.hero.position=scene.ROYAL+Vector3(0,0,1)
  elif area=="mirefen_river":
   scene.hero.position=scene.SURVEYS[0]+Vector3(0,0,1);await settle()
   verify(not scene.hud.interaction_mark.visible,"Recorded survey does not display misleading cue")
   scene.hero.position=scene.RIVER_RETURN
  elif area=="sahir":scene.hero.position=scene.GUIDE+Vector3(0,0,1)
  elif area=="emberglass":scene.hero.position=Vector3(0,0,3)
  elif area=="reliquary":scene.hero.position=scene.EXIT
  else:scene.hero.position=scene.EXIT_POSITION
  await settle()
  var hud=scene.hud_layer if "hud_layer" in scene else scene.hud
  verify(hud.interaction_mark.visible,"Actionable target has marker in "+area)
 for region in ExpeditionRules.regions:
  for dungeon in [false,true]:
   var area=ExpeditionRules.regions[region].dungeon if dungeon else region
   DeveloperTour.route(area,Vector3(0,0,4))
   var scene=await change(State.travel_scene())
   scene.hero.position=Vector3(0,0,3) if dungeon else scene.GUIDE+Vector3(0,0,1)
   await settle()
   verify(scene.hud.interaction_mark.visible,"Actual shared adapter marker: "+area)
 verify(FileAccess.get_file_as_bytes(State.SAVE)==bytes,"Tour exploration does not affect normal save")
 State.end_tour();State.load_game()
 verify(FieldEncounter.pending.is_empty(),"Tour exit and reload clear transient opener")
 print("Field cue checks: %s failures %s"%[checks,failures]);await Sound.stop_all();get_tree().quit(1 if failures else 0)
