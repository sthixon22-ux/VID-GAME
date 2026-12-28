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
# Short, collision-constrained patrols bring ordinary monsters to life.
# Each has its own phase and deliberate pauses; no encounter IDs, puzzle
# locks or rewards are changed. Dungeon guards stay near their rooms.
static func patrol(enemy:Node3D,hero_pos:Vector3,walkable:Callable,clock:float,delta:float,id:int,radius:float=.75,active:bool=true,pursue:bool=false)->bool:
 if not is_instance_valid(enemy) or not enemy.visible or not active:return false
 if not enemy.has_meta("patrol_home"):enemy.set_meta("patrol_home",enemy.position)
 var home:Vector3=enemy.get_meta("patrol_home")
 track(enemy,hero_pos)
 var phase=clock+float(posmod(id*13,29))*.31
 var cycle=fposmod(phase,5.8)
 var heading=float(floori(phase/5.8))*2.399963+float(id%17)*.83
 var point=home+Vector3(cos(heading),0,sin(heading))*radius
 var target=point if cycle<3.15 else home
 var speed=.90 if radius<1.0 else 1.5
 if pursue and enemy.get_meta("field_alerted",false) and home.distance_to(hero_pos)<radius+3.0 and State.starter_ready():
  var chase=hero_pos-home
  chase.y=0
  target=home+chase.limit_length(radius)
  speed=2.15
 # The short still periods are intentional, not an endless skating loop.
 elif cycle>5.25:return false
 var before=enemy.position
 var displacement=target-before;displacement.y=0
 if displacement.length()<.075:return false
 enemy.position=ExplorationMotion.move(before,displacement.limit_length(speed*delta),walkable)
 var moved=enemy.position-before
 moved.y=0
 if moved.length()<.0005:return false
 enemy.rotation.y=lerp_angle(enemy.rotation.y,atan2(-moved.x,-moved.z),minf(1,delta*15))
 return true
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
