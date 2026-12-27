extends Node3D
var checks=0
var failures=0
var sampled=0
var unframed=0
var blocked_shots=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle(frames:int=6):
 for i in frames:await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path)
 await settle()
 return get_tree().current_scene
func point_in_xz(bounds:AABB,p:Vector3)->bool:
 return bounds.position.x<=p.x and bounds.end.x>=p.x and bounds.position.z<=p.z and bounds.end.z>=p.z
func ground_boxes(root:Node3D)->Array[AABB]:
 var result:Array[AABB]=[]
 for child in root.get_children():
  if not child is MeshInstance3D or not child.mesh is BoxMesh or not child.material_override is ShaderMaterial:continue
  var shader=child.material_override.shader
  if shader.resource_path.ends_with("fantasy_ground.gdshader") or shader.resource_path.ends_with("frontier_ground.gdshader"):
   check(not shader.code.contains("ALPHA="),"Opaque ground has no alpha write")
   result.append(child.global_transform*child.mesh.get_aabb())
 return result
func route(start:Vector3,target:Vector3,walkable:Callable)->Array[Vector3]:
 var origin=Vector2i(roundi(start.x),roundi(start.z));var goal=Vector2i(roundi(target.x),roundi(target.z))
 var queue:Array[Vector2i]=[origin];var parents:Dictionary={origin:origin};var index=0
 var found=origin
 while index<queue.size():
  var key:Vector2i=queue[index];index+=1
  if key.distance_to(goal)<2:found=key;break
  for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var next=key+direction
   if parents.has(next):continue
   var a=Vector3(key.x,0,key.y);var b=Vector3(next.x,0,next.y)
   if not walkable.call(b) or ExplorationMotion.move(a,b-a,walkable).distance_to(b)>.01:continue
   parents[next]=key;queue.append(next)
 var result:Array[Vector3]=[]
 if found==origin and origin.distance_to(goal)>=2:return result
 var p=found
 while p!=origin:
  result.push_front(Vector3(p.x,0,p.y));p=parents[p]
 return result
func run_route(root:Node3D,start:Vector3,end:Vector3,walkable:Callable,label:String):
 var points=route(start,end,walkable)
 check(not points.is_empty(),label+" sprint route found")
 var boxes=ground_boxes(root)
 var mosaic=root.get_node_or_null("MosaicFloor") as MultiMeshInstance3D
 var camera:ExplorationCamera=root.camera
 var hero:HeroVisual=root.hero
 var bad_before=blocked_shots
 var unframed_before=unframed
 var sample_before=sampled
 hero.position=start
 var sweep_id=camera.sweep_shape.get_instance_id()
 var floor_bounds=AABB()
 if mosaic:
  floor_bounds=mosaic.global_transform*mosaic.multimesh.custom_aabb
  check(mosaic.multimesh.instance_count>20,"Dungeon actual floor instances")
  check(mosaic.multimesh.custom_aabb.size.length()>2,"Dungeon explicit positive floor render bounds")
  check(mosaic.multimesh.instance_count==root.cells.size(),"Mosaic has one rendered instance per authored Reliquary cell")
  # Godot gives duplicate node names an @ prefix; identify by metadata.
  var wall_count=0
  for child in root.get_children():
   if child is MultiMeshInstance3D and child.has_meta("dungeon_masonry"):
    if child.multimesh.mesh is BoxMesh:
     wall_count+=child.multimesh.instance_count
     check(child.multimesh.custom_aabb.size.length()>1,"Wall batch has explicit AABB")
  var expected=0
  for cell in root.cells:
   for edge in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
    if root.cells.has(cell+edge):continue
    expected+=3
    if edge!=Vector2i.DOWN and (cell.x+cell.y)%3==0:expected+=1
  check(wall_count==expected,"Batched wall boxes preserve authored geometry")
 for i in points.size():
  var point=points[i]
  var displacement=point-hero.position
  hero.position=ExplorationMotion.move(hero.position,displacement,walkable)
  check(Vector2(hero.position.x,hero.position.z).distance_to(Vector2(point.x,point.z))<.035,label+" legal sprint step")
  hero.rotation.y=atan2(-displacement.x,-displacement.z)
  hero.motion(true,true)
  if mosaic:check(point_in_xz(floor_bounds,hero.position) and RoomLayout.contains(root.cells,hero.position),label+" floor bounds / legal tile under runner")
  elif not boxes.is_empty():check(boxes.any(func(b):return point_in_xz(b,hero.position)),label+" continuous terrain bounds under runner")
  # Exercise both repeated running and abrupt orbit across obstacle edges.
  var yaw=i*.23
  var pitch=-.28-.58*(.5+.5*sin(i*.17))
  var focus=hero.position+Vector3.UP*1.2
  camera.update_view(focus,Vector3(sin(yaw)*cos(pitch)*8,-sin(pitch)*8+.3,cos(yaw)*cos(pitch)*8),.13)
  sampled+=1
  if not camera.point_clear(camera.position):blocked_shots+=1
  if not camera.is_position_in_frustum(hero.position):unframed+=1
  check(camera.position.is_finite() and camera.global_basis.is_finite() and camera.near>0 and camera.far>camera.near,label+" finite sprint camera")
  check(camera.sweep_shape.get_instance_id()==sweep_id,label+" reusable physics sweep")
  if i%4==0:await get_tree().physics_frame
 check(blocked_shots==bad_before,label+" no camera inside blockers on sampled route")
 check(unframed-unframed_before<=float(sampled-sample_before)*.05,label+" runner stays framed in at least 95% of samples")
 print(label," samples=",sampled-sample_before," obstructed=",blocked_shots-bad_before," unframed=",unframed-unframed_before)
func wall_regression():
 var fixture=Node3D.new();add_child(fixture)
 CameraObstacles.box(fixture,Vector3(0,1.5,0),Vector3(12,3,.3))
 var camera=ExplorationCamera.new();fixture.add_child(camera);camera.current=true
 for i in 3:await get_tree().physics_frame
 # These exact points reproduced a torso-close camera and boom crossing an
 # already-overlapping physics wall in the old camera implementation.
 for z in [1.,.5,.35,.25,.16,.10]:
  camera.initialized=false
  var focus=Vector3(0,1.2,z)
  camera.update_view(focus,Vector3(0,3,-8),.016)
  check(camera.position.z>0,"Camera stays on runner side of wall")
  check(camera.point_clear(camera.position),"Camera does not sit inside wall")
  check(camera.is_position_in_frustum(Vector3(0,0,z)),"Runner feet remain in frustum near wall")
 fixture.queue_free();await settle()
func run():
 UserSettings.set_option("muted",true)
 State.new_adventure();State.create_hero("Terrain stress","Ranger",0,0,0,["Druid","Paladin"])
 State.hero.journey.finished=true;State.choose_companion("dire_wolf")
 State.grant_item("Reed Bow");State.equip("Weapon","Reed Bow")
 State.hero.campaign.reported=true;State.hero.campaign.audience=true;State.hero.campaign.investigating=true;State.hero.campaign.readings=[0,1,2];State.hero.campaign.sluice_key=true;State.hero.campaign.reliquary_west=true;State.hero.campaign.reliquary_east=true
 await wall_regression()
 State.hero.journey.region="forest";State.remember_position(Vector3.ZERO)
 var world=await scene("res://scenes/world.tscn");world.contact_grace=99999
 await run_route(world,world.hero.position,Forest.SHRINE,world.forest.can_walk,"Willowbrook woodland")
 State.hero.journey.region="mirefen";State.remember_position(Vector3.ZERO)
 var marsh=await scene("res://scenes/mirefen.tscn");marsh.grace=99999
 await run_route(marsh,marsh.hero.position,Vector3(0,0,-12),marsh.walkable,"Reedcross")
 State.hero.journey.region="mirefen_river";State.remember_position(MirefenLayout.RIVER_START)
 var river=await scene("res://scenes/mirefen_river.tscn");river.grace=99999
 await run_route(river,river.hero.position,MirefenLayout.RELIQUARY_GATE,river.walkable,"Mirefen river bridges")
 State.hero.journey.region="reliquary";State.remember_position(Vector3(0,0,4))
 var dungeon=await scene("res://scenes/reliquary.tscn");dungeon.grace=99999
 await run_route(dungeon,dungeon.hero.position,Vector3(18,0,-31),dungeon.walkable,"Reliquary east wing")
 var progress=ExpeditionRules.progress(State.hero)
 for region in ["sahir","galecrest"]:
  if not progress.cleared.has(str(ExpeditionRules.regions[region].prior)):progress.cleared.append(str(ExpeditionRules.regions[region].prior))
  State.hero.journey.region=region;State.remember_position(Vector3(0,0,10))
  var frontier=await scene(ExpeditionRules.scene(region));frontier.grace=99999
  await run_route(frontier,frontier.hero.position,Vector3(36,0,-43),frontier.walkable,region)
 var last=get_tree().current_scene;get_tree().current_scene=null;last.queue_free();await settle()
 print("Terrain+camera sprint checks: %s failures %s; samples %s, obstructed %s, feet outside frustum %s" % [checks,failures,sampled,blocked_shots,unframed])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
