extends Node
var total=0
var failures=0
func check(ok:bool,label:String):
 total+=1
 if not ok:failures+=1;push_error(label)
func _ready():get_tree().current_scene=null;call_deferred("run")
func settle():
 for i in 12:await get_tree().process_frame
func run():
 UserSettings.set_option("muted",true)
 State.new_adventure()
 State.create_hero("Patrol QA","Paladin",0,0,0,["Ranger","Druid"])
 State.grant_item("Iron Sword");State.equip("Weapon","Iron Sword")
 var enemy=Node3D.new();add_child(enemy)
 var boundary=func(p):return absf(p.x)<.55 and absf(p.z)<.8
 var moving_frames=0
 var idle_frames=0
 for i in 1080:
  var moved=FieldEncounter.patrol(enemy,Vector3(8,0,8),boundary,i/60.0,1.0/60,102,.72)
  if moved:moving_frames+=1
  else:idle_frames+=1
  check(boundary.call(enemy.position),"Patrol never enters obstacle")
  check(enemy.position.length()<.85,"Patrol stays within authored neighborhood")
 check(moving_frames>120 and idle_frames>60,"Patrol moves and deliberately pauses")
 var before=enemy.position
 check(not FieldEncounter.patrol(enemy,Vector3.ZERO,boundary,20,1,102,.72,false) and enemy.position==before,"Modal screen freezes patrol")
 enemy.hide()
 check(not FieldEncounter.patrol(enemy,Vector3.ZERO,boundary,22,1,102,.72,true) and enemy.position==before,"Cleared hidden monster never moves")
 enemy.queue_free()
 State.hero.story.intro_seen=true;State.hero.story.intro_pending=false
 State.hero.journey.region="dungeon";State.remember_position(Vector3.ZERO)
 get_tree().change_scene_to_file("res://scenes/dungeon.tscn");await settle()
 var area=get_tree().current_scene
 area.contact_grace=999
 while area.dialogue.active:area.dialogue.advance()
 var mob=area.enemies[0];var home=area.enemy_homes[0]
 var sign_:ClassicSign=null
 for child in mob.get_children():
  if child is ClassicSign:sign_=child
 check(sign_!=null,"Monster has readable local sign")
 area.hero.position=Vector3(0,0,0)
 if sign_!=null:
  sign_._process(1)
  check(sign_.modulate.a==0 and sign_.outline_modulate.a==0,"Far sign and its black outline both fade")
 area.hero.position=mob.position+Vector3(0,0,.5)
 if sign_!=null:
  sign_._process(1)
  check(sign_.modulate.a>.95 and sign_.outline_modulate.a>.95,"Nearby sign fully readable")
 area.hero.position=Vector3(0,0,0)
 var traveled=0.0
 for i in 420:
  var old=mob.position
  area._process(1.0/60.0)
  traveled+=mob.position.distance_to(old)
  check(area.can_walk(mob.position) and mob.position.distance_to(home)<.8,"Actual sanctuary monster patrol remains in its room")
 check(traveled>.7,"Actual sanctuary mossling visibly moves")
 check(area.enemies.size()==area.enemy_homes.size(),"All original encounter slots retained")
 # Exercise the actual separate river/reliquary and shared frontier
 # outdoor/dungeon adapters, not just the generic patrol helper.
 check(State.begin_tour(),"Use isolated tour for other live maps")
 for destination in ["mirefen_river","reliquary","sahir","emberglass"]:
  check(DeveloperTour.route(destination,Vector3(0,0,4)),"Tour loads "+destination)
  get_tree().change_scene_to_file(State.travel_scene());await settle()
  var live=get_tree().current_scene
  live.grace=9999
  while live.dialogue.active:live.dialogue.advance()
  var candidate:Node3D
  if destination=="mirefen_river":candidate=live.active_enemies[0]
  elif destination=="reliquary":candidate=live.sentinel
  else:
   for entry in live.mobs:
    if entry.model.visible:candidate=entry.model;break
  check(is_instance_valid(candidate),"Visible ordinary monster in "+destination)
  if not is_instance_valid(candidate):continue
  var origin:Vector3=candidate.get_meta("patrol_home",candidate.position)
  var total_movement=0.0
  for i in 300:
   var previous=candidate.position
   live._process(1.0/30.0)
   total_movement+=candidate.position.distance_to(previous)
   check(live.walkable(candidate.position) and Vector2(candidate.position.x-origin.x,candidate.position.z-origin.z).length()<1.75,"Legal bounded patrol in "+destination)
  check(total_movement>.5,"Actual moving enemy in "+destination)
 State.end_tour()
 print("Living field checks: %s failures %s"%[total,failures])
 await Sound.stop_all()
 get_tree().quit(1 if failures else 0)
