extends Node
var checks=0
var failures=0
var distance=0.0
func verify(ok:bool,label:String)->bool:
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
 return ok
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func load_scene(path:String):
 get_tree().change_scene_to_file(path)
 await settle()
 return get_tree().current_scene
func area():
 var node=get_tree().current_scene
 if "contact_grace" in node:node.contact_grace=9999
 if "grace" in node:node.grace=9999
 return node
func dismiss(node):
 if not "dialogue" in node:return
 var n=0
 while node.dialogue.active and n<40:
  node.dialogue.advance()
  n+=1
func walkable(node)->Callable:
 if "forest" in node:return node.forest.can_walk
 if node.has_method("can_walk"):return node.can_walk
 if node.has_method("walkable"):return node.walkable
 return func(_p):return true
func move_to(node,target:Vector3,within:float=1.25)->bool:
 var walk=walkable(node)
 var start:Vector3=node.hero.position
 if start.distance_to(target)<within:return true
 # Breadth-first search on the actual collision mask. Axis steps preserve
 # the same movement substep rule used by the live exploration controller.
 # Dungeon tiles are centered on a 2 m grid. Avoid navigating exactly
 # along half-tile boundaries, where floating-point rounding can make
 # the same intended segment alternate between floor and wall.
 var step_size=2.0 if "cells" in node and not node.cells.is_empty() else 1.0
 var origin=Vector2i(roundi(start.x/step_size),roundi(start.z/step_size))
 var aligned=false
 var best=INF
 var start_point=start
 for x in range(-1,2):
  for z in range(-1,2):
   var candidate=origin+Vector2i(x,z)
   var center=Vector3(candidate.x*step_size,0,candidate.y*step_size)
   if not walk.call(center):continue
   var moved=ExplorationMotion.move(start,center-start,walk)
   if Vector2(moved.x-center.x,moved.z-center.z).length()>.05:continue
   if start.distance_to(center)<best:best=start.distance_to(center);start_point=center;aligned=true
 if not aligned:return verify(false,"Cannot align collision-safe walk start near "+str(start))
 node.hero.position=ExplorationMotion.move(start,start_point-start,walk)
 distance+=start.distance_to(node.hero.position)
 origin=Vector2i(roundi(start_point.x/step_size),roundi(start_point.z/step_size))
 var queue:Array[Vector2i]=[origin]
 var came:Dictionary={origin:origin}
 var found=false
 var end=origin
 var head=0
 while head<queue.size() and head<26000:
  var at=queue[head];head+=1
  var pos=Vector3(at.x*step_size,0,at.y*step_size)
  if pos.distance_to(target)<within:
   found=true;end=at;break
  for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var step=at+direction
   if came.has(step):continue
   var dest=Vector3(step.x*step_size,0,step.y*step_size)
   if not walk.call(dest):continue
   if ExplorationMotion.move(pos,dest-pos,walk).distance_to(dest)>.15:continue
   came[step]=at;queue.append(step)
 if not found:return verify(false,"No collision-safe route to "+str(target)+" from "+str(start))
 var path:Array[Vector2i]=[]
 while end!=origin:
  path.push_front(end);end=came[end]
 for point in path:
  var dest=Vector3(point.x*step_size,0,point.y*step_size)
  var before:Vector3=node.hero.position
  node.hero.position=ExplorationMotion.move(before,dest-before,walk)
  distance+=before.distance_to(node.hero.position)
  if Vector2(node.hero.position.x-dest.x,node.hero.position.z-dest.z).length()>.25:return verify(false,"Collision blocked traced path near "+str(dest))
 return verify(node.hero.position.distance_to(target)<within,"Walkable route to "+str(target))

func wait_scene(path:String):
 for i in range(500):
  await get_tree().process_frame
  if get_tree().current_scene and get_tree().current_scene.scene_file_path==path:
   await settle()
   return area()
 verify(false,"Expected "+path)
 get_tree().quit(1)
 return null
func run():
 Engine.time_scale=8
 UserSettings.set_option("muted",true)
 UserSettings.set_option("minimal_animations",false)
 UserSettings.set_option("battle_speed",2.5)
 State.new_adventure()
 State.create_hero("Sanctuary return","Paladin",0,0,0,["Ranger","Healer"])
 State.hero.story.intro_seen=true
 State.hero.exploration.quest_done=true
 State.hero.exploration.herbs=[0,1,2]
 State.hero.journey.started=true
 State.hero.gold=800
 State.hero.level=12
 State.grant_item("Iron Sword");State.equip("Weapon","Iron Sword")
 State.restore()
 # Fixture begins after Moonleaf return; the subsequent victory, six inn
 # stays, movement, transitions, save/reload and checkpoint are real.
 State.hero.journey.region="forest";State.remember_position(Forest.SHRINE+Vector3(0,0,2))
 var world=await load_scene("res://scenes/world.tscn");world=area()
 world.interact();dismiss(world)
 var dungeon=await wait_scene("res://scenes/dungeon.tscn")
 if dungeon==null:return
 dismiss(dungeon)
 verify(State.hero.journey.entered,"Actual initial sanctuary entry")
 if not move_to(dungeon,dungeon.enemy_homes[0],1.2):get_tree().quit(1);return
 dungeon.interact()
 var battle=await wait_scene("res://scenes/battle.tscn")
 if battle==null:return
 for i in 30:
  if battle.settled:break
  await battle.act(battle.sim.auto_action())
 verify(battle.sim.outcome=="Victory","Actual animated mossling victory")
 battle.return_to_adventure()
 dungeon=await wait_scene("res://scenes/dungeon.tscn")
 if dungeon==null:return
 verify(State.hero.journey.guards.has(0),"Cleared guard persists")
 var warm_nodes=0.
 var warm_objects=0.
 for cycle in 6:
  verify(dungeon.enemies[0].get_child_count()==0 and not dungeon.enemies[0].visible,"Cleared encounter no longer rebuilds geometry")
  verify(dungeon.enemies.size()==6 and dungeon.enemies[1].get_child_count()>0,"Remaining guards remain live")
  if not move_to(dungeon,dungeon.EXIT_POSITION,1.25):get_tree().quit(1);return
  dungeon.interact();dungeon.interact() # duplicate input before deferred transition
  world=await wait_scene("res://scenes/world.tscn")
  if world==null:return
  verify(State.hero.journey.region=="forest","Actual exit to forest")
  var inn_door=TownServices.DOORS.forest[3]
  if not move_to(world,inn_door[0],1.25):get_tree().quit(1);return
  State.hero.hp=1;State.hero.mp=0
  world.interact()
  var inn=await wait_scene("res://scenes/town_interior.tscn")
  if inn==null:return
  verify(inn.service=="inn","Real inn doorway entered")
  if not move_to(inn,Vector3(0,0,-1),1.25):get_tree().quit(1);return
  inn.interact();inn.rest()
  verify(State.hero.hp==State.stats().max_hp and State.hero.mp==State.stats().max_mp,"Paid rest restores health and mana")
  if not move_to(inn,Vector3(0,0,5),1.25):get_tree().quit(1);return
  inn.interact()
  world=await wait_scene("res://scenes/world.tscn")
  if world==null:return
  if not move_to(world,Forest.SHRINE+Vector3(0,0,2),.9):get_tree().quit(1);return
  world.interact()
  dungeon=await wait_scene("res://scenes/dungeon.tscn")
  if dungeon==null:return
  verify(State.hero.journey.region=="dungeon" and dungeon.can_walk(dungeon.hero.position),"Real sanctuary reentry saves a legal arrival")
  verify(not dungeon.dialogue.active and State.hero.journey.guards.has(0),"No replayed first-visit dialogue or revived guard")
  print("cycle ",cycle," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," objects ",Performance.get_monitor(Performance.OBJECT_COUNT)," resources ",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)," static MiB ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.)
  if cycle==0:
   warm_nodes=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
   warm_objects=Performance.get_monitor(Performance.OBJECT_COUNT)
  else:
   verify(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)<warm_nodes+10,"Warm scene node count bounded")
   verify(Performance.get_monitor(Performance.OBJECT_COUNT)<warm_objects+100,"Warm scene object count bounded")
  if cycle==2:
   State.save_game();State.reset();State.load_game()
   dungeon=await load_scene(State.travel_scene());dungeon=area()
   verify(dungeon.scene_file_path.ends_with("dungeon.tscn") and State.hero.journey.guards.has(0),"Reloaded actual sanctuary save stays intact")
 print("Sanctuary exit / healing / reentry stress: ",checks," checks, ",failures," failures; ",distance," legal units walked")
 await Sound.stop_all()
 get_tree().quit(1 if failures else 0)
