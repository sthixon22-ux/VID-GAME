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
func scene(path:String):
 get_tree().change_scene_to_file(path)
 await settle()
 return get_tree().current_scene
func click(root:Node,prefix:String)->bool:
 for node in root.find_children("*","Button",true,false):
  if node.text.begins_with(prefix) and not node.disabled:
   node.pressed.emit()
   return true
 return false
func dismiss(box:Dialogue):
 for i in 40:
  if not box.active:break
  box.advance()
func dimensions(actor:CompanionActor)->Vector2:
 var sprite=actor.retro_sprite
 var image=sprite.texture.get_image()
 var maximum=Vector2.ZERO
 for d in 4:
  for frame in [0,1,2,3,4,5,7]:
   var r=image.get_region(Rect2i(frame*sprite.art_cell,(sprite.atlas_row*4+d)*sprite.art_cell,sprite.art_cell,sprite.art_cell)).get_used_rect()
   maximum=maximum.max(Vector2(r.size)*sprite.pixel_size)
 return maximum
func preview_fits(actor:CompanionActor)->bool:
 var camera:Camera3D=actor.get_viewport().get_camera_3d()
 var viewport:SubViewport=actor.get_viewport()
 if camera.projection!=Camera3D.PROJECTION_ORTHOGONAL:return false
 var sprite=actor.retro_sprite
 var image=sprite.texture.get_image()
 var center=camera.unproject_position(sprite.global_position)
 var factor=float(viewport.size.y)/camera.size*sprite.pixel_size
 for d in 4:
  for frame in [0,1,2,3,4,5,7]:
   var r=image.get_region(Rect2i(frame*sprite.art_cell,(sprite.atlas_row*4+d)*sprite.art_cell,sprite.art_cell,sprite.art_cell)).get_used_rect()
   var left=center.x+(float(r.position.x)-sprite.art_cell*.5+sprite.offset.x)*factor
   var right=center.x+(float(r.end.x)-sprite.art_cell*.5+sprite.offset.x)*factor
   var top=center.y+(float(r.position.y)-sprite.art_cell*.5-sprite.offset.y)*factor
   var bottom=center.y+(float(r.end.y)-sprite.art_cell*.5-sprite.offset.y)*factor
   if left<1 or right>viewport.size.x-1 or top<1 or bottom>viewport.size.y-1:return false
 return true
func run():
 UserSettings.set_option("muted",true)
 UserSettings.set_option("minimal_animations",true)
 State.new_adventure()
 State.create_hero("Bond Tester","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.journey.finished=true
 State.hero.journey.region="stable"
 State.hero.story.intro_seen=true
 State.hero.story.stable_welcomed=true
 State.remember_position(Vector3(0,0,8.7))
 var yard=await scene("res://scenes/stable.tscn")
 var measurements={}
 for id in State.companions:
  check(yard.animals.has(id),"Actual stable companion "+id)
  var animal:CompanionActor=yard.animals[id]
  var extent=dimensions(animal)
  measurements[id]=extent
  check(animal.retro_sprite.identity==id and not animal.body.visible,"Original sprite preserved "+id)
  check(extent.x>=.65 and extent.x<=2.45 and extent.y>=1.0 and extent.y<=2.40,"Scaled walking/idle/attack silhouette "+id+" "+str(extent))
 var loan:CompanionActor=yard.companion
 measurements["intro_wolf"]=dimensions(loan)
 check(measurements.intro_wolf.y>=1 and measurements.intro_wolf.y<1.7,"Borrowed wolf keeps compact field scale")
 var drake=CompanionActor.new("drake",false)
 yard.add_child(drake)
 await settle()
 measurements["drake"]=dimensions(drake)
 check(measurements.drake.y>=1.7 and measurements.drake.y<=2.3,"Ordinary drake art and scale intact")
 drake.queue_free()
 check(measurements.dragon.y>=1.5 and measurements.dragon.y<=1.76 and measurements.dragon.x<=1.72,"Young dragon is compact in all rendered directions")
 check(measurements.golem.y>measurements.dragon.y and measurements.golem.x>measurements.dragon.x,"Golem remains deliberately bulkier than young dragon")
 check(measurements.griffin.y>measurements.dragon.y and measurements.griffin.x>measurements.dragon.x,"Griffin still reads as larger winged companion")
 check(measurements.warhorse.y>measurements.dire_wolf.y,"Horse reads appropriately taller than wolf")
 yard.hero.position=yard.STALLS[4][2]
 yard.interact()
 check(click(yard.selection,"Consider this companion"),"Actual stable inspect enters confirmation")
 check(is_instance_valid(yard.companion_name_input) and yard.companion_name_input.placeholder_text==CompanionRules.species_name("dragon"),"First permanent bond includes optional nickname input and default")
 yard.companion_name_input.text="  Ember  "
 check(click(yard.selection,"Confirm permanent bond"),"Actual confirmation button chooses named dragon")
 check(State.hero.companion.current=="dragon" and State.hero.companion.owned==["dragon"],"Canonical species identity and first-bond limit unchanged")
 check(State.companion_name()=="Ember" and State.companion_record().nickname=="Ember","Trimmed nickname saved on species record")
 check(yard.plaques.dragon.text.contains("Ember") and yard.plaques.dragon.text.contains(CompanionRules.species_name("dragon")),"Bondyard plaque displays nickname and species")
 check(str(yard.dialogue.lines).contains("Ember"),"Mira's bond dialogue uses nickname")
 check(not State.choose_companion("golem","Early"),"First named bond cannot bypass second-bond gate")
 dismiss(yard.dialogue)
 check(State.save_game(),"Named first companion saves")
 State.reset();State.load_game()
 check(State.hero.companion.current=="dragon" and State.companion_name()=="Ember","Reload keeps actual first buddy nickname")
 check(UI.companion_vitals(State.hero).name=="Ember","Shared party vitals uses saved display name")
 State.hero.journey.region="forest";State.remember_position(Vector3.ZERO)
 var world=await scene("res://scenes/world.tscn")
 world.contact_grace=999
 check(world.hud_layer.companion_name.text.contains("Ember"),"Actual overworld HUD displays saved nickname")
 check(is_equal_approx(world.wolf.retro_sprite.pixel_size,.0185),"Actual exploration uses young dragon scale")
 var key=InputEventKey.new();key.keycode=KEY_M;key.pressed=true
 world.wolf.position=world.hero.position+Vector3(1,0,1)
 world._unhandled_input(key)
 check(not world.mount.mounted and not MountTravel.eligible(State.hero),"Young dragon cannot mount at low bond")
 State.companion_record().level=8;State.restore_companion()
 world.wolf.position=world.hero.position+Vector3(1,0,1)
 world._unhandled_input(key)
 await settle()
 check(world.mount.mounted and world.hero.mounted_visual,"Actual M key mounts eligible adult dragon")
 check(is_equal_approx(world.wolf.retro_sprite.pixel_size,.028) and is_equal_approx(world.wolf.scale.x,MountTravel.PROFILES.dragon.scale),"Mounted dragon has independent adult visual scale and existing rig multiplier")
 check(world.wolf.get_meta("mounted_companion_presentation",false),"Mounted presentation explicitly recorded without changing save")
 world._unhandled_input(key);await settle()
 check(not world.mount.mounted and is_equal_approx(world.wolf.retro_sprite.pixel_size,.0185) and world.wolf.scale.is_equal_approx(Vector3.ONE),"Dismount restores exact young visual and standing scale")
 check(State.companion_name()=="Ember" and State.hero.companion.current=="dragon","Mount/dismount leaves nickname and species identity untouched")
 State.hero.journey.region="dungeon";State.enemy_id="goblin";State.encounter_id=123
 State.companion_record().hp=0
 State.hero.items.treat=1
 var battle=await scene("res://scenes/battle.tscn")
 var card=battle.companion_hp_meter.bar.get_parent()
 check(card.get_children().any(func(n):return n is Label and n.text=="Ember"),"Actual battle card displays nickname")
 check(is_equal_approx(battle.actors.Wolf.retro_sprite.pixel_size,.0185),"Actual combat also uses compact dragon")
 check(battle.actors.Wolf.locked_pose and battle.status.text.contains("Companion down"),"Named fallen companion down in real battle")
 await battle.act("Companion Ration")
 await settle()
 check(battle.sim.wolf_hp>0 and battle.sim.h.items.treat==0,"Ration restores actual named companion and consumes item")
 check(not battle.actors.Wolf.locked_pose and not battle.actors.Wolf.retro_sprite.defeated and battle.status.text.contains("Companion active"),"Named companion visually revives and status updates")
 check(CompanionRules.display_name(battle.sim.h)=="Ember","Battle state preserves nickname metadata")
 State.hero=battle.sim.h
 State.retreat_to_safety()
 check(State.companion_record().hp==State.companion_max_hp() and State.companion_name()=="Ember","Checkpoint restore retains name and restores actual health")
 State.hero.companion.postgame_unlocked=true
 State.menu_page="companions"
 var menu=await scene("res://scenes/character.tscn")
 var golem_name=CompanionRules.species_name("golem")
 check(click(menu.body,golem_name+" · Choose permanently"),"Actual postgame menu can choose second species")
 await settle()
 check(is_instance_valid(menu.pending_companion_name),"Second permanent companion confirmation has optional nickname input")
 menu.pending_companion_name.text="Granite"
 check(click(menu.body,"Confirm permanent bond"),"Actual postgame confirmation saves second named buddy")
 await settle()
 check(State.hero.companion.owned==["dragon","golem"] and State.hero.companion.current=="golem","Two canonical identities and exact ownership limit")
 check(State.companion_name()=="Granite" and State.companion_name("dragon")=="Ember","Two independent per-species nicknames")
 check(not State.choose_companion("warhorse","Third"),"Named choices cannot bypass lifetime two-bond cap")
 check(click(menu.body,"Ember · "+CompanionRules.species_name("dragon")+" · OWNED"),"Actual roster uses names and species, activating original ID")
 await settle()
 check(State.hero.companion.current=="dragon","Roster activation keeps identity separate from nickname")
 var old_record=State.companion_record().duplicate(true)
 check(click(menu.body,"Name / rename companion"),"Existing players can name an already bonded companion")
 await settle()
 check(is_instance_valid(menu.rename_companion_name) and menu.rename_companion_name.text=="Ember","Existing nickname prefilled for explicit rename")
 menu.rename_companion_name.text="  Spark "
 check(click(menu.body,"Save companion name"),"Explicit rename button")
 await settle()
 var updated=State.companion_record().duplicate(true)
 updated.erase("nickname");old_record.erase("nickname")
 check(State.companion_name()=="Spark" and updated==old_record,"Renaming changes only display field, not stats, ownership or skills")
 check(State.companion_name("golem")=="Granite","Renaming one species does not affect another")
 check(not State.rename_companion("intro_wolf","Not Mine"),"Borrowed wolf cannot be renamed")
 for id in State.companions:
  menu.pending_companion=id
  menu.show_page("companions")
  await settle()
  var preview=menu.preview_actor as CompanionActor
  check(preview!=null and preview.companion_id==id,"Real companion preview uses exact species "+id)
  check(preview_fits(preview),"Actual sprite extents fit preview across all poses/directions "+id)
  if id=="dragon":check(is_equal_approx(preview.retro_sprite.pixel_size,.0185),"Preview keeps youth scale, not mounted adult")
 check(State.save_game(),"Named save durable after menu activity")
 State.reset();State.load_game()
 check(State.companion_name("dragon")=="Spark" and State.companion_name("golem")=="Granite","Both independent names survive saved reload")
 # Older saves have no nickname key. F9-style live reload must not merge
 # the running session's name into an unnamed, otherwise identical record.
 var legacy=State.hero.duplicate(true)
 for id in legacy.companion.records:legacy.companion.records[id].erase("nickname")
 check(SaveStore.write_hero(legacy,State.SAVE),"Legacy unnamed companion record still accepted at same schema")
 State.load_game()
 check(State.companion_name("dragon")==CompanionRules.species_name("dragon") and State.companion_name("golem")==golem_name,"Legacy/F9 load preserves default species names")
 check(not State.hero.companion.records.dragon.has("nickname") and not State.hero.companion.records.golem.has("nickname"),"Legacy records do not gain fabricated names")
 check(CompanionRules.clean_nickname("  A\nB  ")=="AB","One-line nickname removes control characters")
 check(CompanionRules.clean_nickname("X".repeat(80)).length()==CompanionRules.NICKNAME_LIMIT,"Nickname normalization bounds length")
 check(State.rename_companion("dragon","   ") and State.companion_name("dragon")==CompanionRules.species_name("dragon"),"Blank naming retains default")
 var malformed=State.hero.duplicate(true);malformed.companion.records.dragon.nickname=12
 check(not SaveStore.valid_nested(malformed),"Save validation rejects malformed nickname type")
 print("Companion naming and scale checks: "+str(checks)+" failures "+str(failures))
 await Sound.stop_all()
 get_tree().quit(1 if failures else 0)
