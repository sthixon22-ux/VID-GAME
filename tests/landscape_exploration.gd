extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL: "+label)
 else:print("PASS: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func change(path:String):
 get_tree().change_scene_to_file(path)
 for i in 7:await get_tree().process_frame
 return get_tree().current_scene
func verify_edges(node:Node3D,walkable:Callable,expected:int):
 var edges=node.find_children("LandscapeBoundary*","Node3D",true,false)
 # Node's generated duplicate names aren't stable: metadata is authoritative.
 edges=[]
 for child in node.get_children():
  if child.has_meta("edge_a"):edges.append(child)
 check(edges.size()==expected,"Authored continuous boundary count")
 for edge in edges:
  var a:Vector3=edge.get_meta("edge_a")
  var b:Vector3=edge.get_meta("edge_b")
  var outward:Vector3=edge.get_meta("outward")
  check(edge.get_child(0) is MeshInstance3D and edge.get_child(0).mesh.get_surface_count()>0,"Boundary has actual continuous visible mesh")
  for i in [0.1,.3,.5,.7,.9]:
   check(not walkable.call(a.lerp(b,i)+outward*.2),"Rendered edge matches navigation boundary")
func reachable(start:Vector3,walkable:Callable)->Dictionary:
 var start_key=Vector2i(roundi(start.x),roundi(start.z))
 var queue:Array[Vector2i]=[start_key]
 var seen:Dictionary={start_key:true}
 var blocked={}
 var read_index=0
 while read_index<queue.size():
  var key=queue[read_index];read_index+=1
  for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var next=key+dir
   if seen.has(next) or blocked.has(next):continue
   var a=Vector3(key.x,0,key.y);var b=Vector3(next.x,0,next.y)
   if not walkable.call(b):
    blocked[next]=true;continue
   # Use the actual exploration motion predicate along the edge, so a
   # grid step cannot teleport across a thin wall.
   var end=ExplorationMotion.move(a,b-a,walkable)
   if end.distance_to(b)>.013:continue
   seen[next]=true;queue.append(next)
 return seen
func can_reach(target:Vector3,visited:Dictionary,walkable:Callable)->bool:
 var key=Vector2i(roundi(target.x),roundi(target.z))
 if visited.has(key) and CompanionFollow.direct(Vector3(key.x,0,key.y),target,walkable):return true
 for x in range(-2,3):
  for z in range(-2,3):
   var pos=key+Vector2i(x,z)
   if visited.has(pos) and Vector3(pos.x,0,pos.y).distance_to(target)<1.7:return true
 return false
func run():
 UserSettings.set_option("muted",true)
 State.new_adventure()
 State.create_hero("Landscape","Ranger",0,0,0,["Druid","Paladin"])
 State.hero.journey.finished=true
 State.choose_companion("dire_wolf")
 State.hero.campaign.reported=true
 State.hero.journey.entered=true
 State.remember_position(Vector3.ZERO)
 var world=await change("res://scenes/world.tscn")
 world.contact_grace=999
 verify_edges(world,world.forest.can_walk,6)
 var forest_route=reachable(Vector3.ZERO,world.forest.can_walk)
 check(can_reach(Forest.SHRINE,forest_route,world.forest.can_walk),"Shrine reachable by real walking from Willowbrook")
 for treasure in world.treasures.chests.values():check(can_reach(treasure.position,forest_route,world.forest.can_walk),"Forest treasure reachable by real route")
 for id in ["willowbrook_old_mill","sunmeadow_watch"]:
  var p=world.treasures.chests[id].position
  check(world.forest.can_walk(p),"New woodland cache is on legal ground: "+id)
  var gold=State.hero.gold
  check(world.treasures.open_near(p),"Chest opens exactly once: "+id)
  check(not world.treasures.open_near(p),"Collected treasure cannot be farmed")
  check(State.hero.gold>gold,"Exploration reward adds actual gold")
 State.hero.journey.region="mirefen";State.remember_position(Vector3.ZERO)
 var mire=await change("res://scenes/mirefen.tscn");mire.grace=999
 verify_edges(mire,mire.walkable,4)
 var town_route=reachable(Vector3.ZERO,mire.walkable)
 check(can_reach(mire.RIVER_GATE,town_route,mire.walkable),"Town gate reachable by real walking")
 State.hero.journey.region="mirefen_river";State.remember_position(MirefenLayout.RIVER_START)
 mire=await change("res://scenes/mirefen_river.tscn");mire.grace=999
 verify_edges(mire,mire.walkable,4)
 var marsh_route=reachable(MirefenLayout.RIVER_START,mire.walkable)
 for treasure in mire.treasures.chests.values():check(can_reach(treasure.position,marsh_route,mire.walkable),"Marsh treasure reachable by real route")
 check(mire.walkable(mire.treasures.chests["reedcross_ferry_cache"].position),"Ferry cache lies on solid bank")
 var progress=ExpeditionRules.progress(State.hero)
 progress.ancestry_revealed=true;progress.seren_met=true
 for region in ExpeditionRules.regions:
  progress.allegiance=str(ExpeditionRules.regions[region].get("requires_allegiance","human_crown"))
  progress.cleared.append(str(ExpeditionRules.regions[region].prior))
  State.hero.journey.region=region
  State.remember_position(Vector3(0,0,10))
  var area=await change(ExpeditionRules.scene(region));area.grace=999
  verify_edges(area,area.walkable,4)
  var route=reachable(Vector3(0,0,10),area.walkable)
  for point in area.reserved_terrain_points():
   check(area.walkable(point),"Landmark stays accessible: "+region)
   check(can_reach(point,route,area.walkable),"Real walking route to landmark: "+region)
  for chest in area.treasures.chests.values():
   check(area.walkable(chest.position),"Exploration reward reachable: "+region)
   check(can_reach(chest.position,route,area.walkable),"Real walking route to cache: "+region)
 # Turn a corner around an actual forbidden strip. Follower must walk
 # through the same narrow passage and end nearby without ever clipping.
 var leader=Node3D.new();add_child(leader);leader.position=Vector3(-2,0,0)
 var pet=Node3D.new();add_child(pet);pet.position=Vector3(-2,0,1)
 var follower=CompanionFollow.new()
 var passable=func(p:Vector3):return not (absf(p.x)<.65 and absf(p.z)>1.1)
 follower.follow(pet,leader,passable,.02)
 for step in [Vector3(-2,0,-2),Vector3(-2,0,0),Vector3(2,0,0),Vector3(2,0,-2)]:
  var start=leader.position
  for i in range(100):
   leader.position=start.lerp(step,float(i+1)/100)
   follower.follow(pet,leader,passable,.025)
   if not passable.call(pet.position):check(false,"Companion clipped through the wall")
 for i in 100:follower.follow(pet,leader,passable,.025)
 check(pet.position.distance_to(leader.position)<2.5,"Follower catches up through the doorway")
 check(passable.call(pet.position),"Follower ends on traversable floor")
 print("Landscape exploration checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
