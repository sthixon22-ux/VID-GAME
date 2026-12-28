class_name FieldEncounter
extends RefCounted
## Actual movement contact only; no reward, XP, status, turn or kill is
## granted by the opener. A nonlethal attack is consumed once per contact;
## a genuinely respawned ordinary foe can be caught unaware again.
static var pending:Dictionary={}
static var enemies:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
static func clear():pending.clear()
static func forward(actor:Node3D)->Vector3:
 var f=-actor.global_basis.z;f.y=0
 return f.normalized()
static func notices(enemy:Node3D,hero_pos:Vector3)->bool:
 var delta=hero_pos-enemy.global_position;delta.y=0
 return delta.length()<5.0 and delta.length()>.05 and forward(enemy).dot(delta.normalized())>=.20
static func track(enemy:Node3D,hero_pos:Vector3):
 if notices(enemy,hero_pos):enemy.set_meta("field_alerted",true)
 elif enemy.global_position.distance_to(hero_pos)>7:enemy.set_meta("field_alerted",false)
static func catches_unaware(hero:Node3D,enemy:Node3D,from:Vector3)->bool:
 if not is_instance_valid(hero) or not is_instance_valid(enemy) or not enemy.visible:return false
 if enemy.get_meta("field_alerted",false):return false
 var before=from-enemy.global_position;before.y=0
 var after=hero.global_position-enemy.global_position;after.y=0
 var movement=hero.global_position-from;movement.y=0
 if before.length()<.15 or before.length()>4.0 or movement.length()<.008:return false
 if after.length()>=before.length() or after.length()>1.6:return false
 # Must actually be moving towards the target's back. No stationary
 # contact, facing-the-enemy teleport, side swipe or alerted pursuit.
 return forward(enemy).dot(before.normalized())<-.45 and movement.normalized().dot(-before.normalized())>.5
static func eligible(species:String,id:int)->bool:
 return id>=0 and enemies.has(species) and not enemies[species].get("boss",false)
static func arm(hero:Node3D,enemy:Node3D,from:Vector3,species:String,id:int):
 clear()
 if eligible(species,id) and catches_unaware(hero,enemy,from):
  pending={"id":id,"species":species,"region":str(State.hero.journey.region),"ms":Time.get_ticks_msec()}
static func consume(sim:Combat)->int:
 var offer=pending.duplicate();clear()
 if offer.is_empty() or offer.id!=State.encounter_id or offer.species!=sim.species or offer.region!=str(State.hero.journey.region) or Time.get_ticks_msec()-int(offer.ms)>60000:return 0
 if not eligible(sim.species,State.encounter_id):return 0
 var amount=mini(maxi(1,int(sim.enemy.hp*.18)),maxi(1,sim.damage(maxi(1,int(sim.stats.attack*.72)),int(sim.enemy.defense))))
 amount=mini(amount,sim.enemy_hp-1)
 if amount<=0:return 0
 sim.enemy_hp-=amount
 return amount
static func alert(enemy:Node3D)->Sprite3D:
 if not is_instance_valid(enemy):return null
 var existing=enemy.get_node_or_null("FieldEncounterAlert")
 if is_instance_valid(existing):return existing
 var label=FieldCue.icon(Color("ff514c"));label.name="FieldEncounterAlert"
 enemy.add_child(label);label.position=Vector3(0,3.2,0)
 enemy.get_tree().create_timer(1.2).timeout.connect(label.queue_free)
 return label
static func launch(scene:Node,enemy:Node3D=null):
 # Existing caller sets its transition guard before this function. The
 # real renderer shows the alert before battle; tests retain frame-based
 # transitions without artificial real-time waits.
 if is_instance_valid(enemy):
  alert(enemy)
  if DisplayServer.get_name()!="headless":await scene.get_tree().create_timer(.32).timeout
 if not is_instance_valid(scene) or not scene.is_inside_tree():clear();return
 var tree=scene.get_tree()
 if tree.current_scene!=scene:clear();return
 tree.change_scene_to_file.call_deferred("res://scenes/battle.tscn")
