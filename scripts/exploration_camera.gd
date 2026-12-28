class_name ExplorationCamera
extends Camera3D
const RADIUS=0.22
const PADDING=0.08
const MIN_FRAME_DISTANCE=2.2
var distance=8.0
var initialized=false
var smooth_direction=Vector3.BACK
var render_direction=Vector3.BACK
var recovering_from_blocker=false
var last_safe_distance=8.0
# Reuse the physics resources rather than recreating a server shape during a
# sprint or orbit. Ray and endpoint overlap checks are important: a motion
# cast alone ignores a collider which already overlaps the sweep sphere.
var sweep_shape=SphereShape3D.new()
var sweep_query=PhysicsShapeQueryParameters3D.new()
var ray_query=PhysicsRayQueryParameters3D.new()
func _ready():
 sweep_shape.radius=RADIUS
 sweep_query.shape=sweep_shape
 sweep_query.collision_mask=CameraObstacles.LAYER
 sweep_query.margin=0.02
 ray_query.collision_mask=CameraObstacles.LAYER
 ray_query.hit_from_inside=true
func point_clear(point:Vector3)->bool:
 sweep_query.transform=Transform3D(Basis.IDENTITY,point)
 sweep_query.motion=Vector3.ZERO
 return get_world_3d().direct_space_state.intersect_shape(sweep_query,1).is_empty()
func clearance(focus:Vector3,direction:Vector3,desired_distance:float)->float:
 var space=get_world_3d().direct_space_state
 sweep_query.transform=Transform3D(Basis.IDENTITY,focus)
 sweep_query.motion=direction*desired_distance
 var hit=space.cast_motion(sweep_query)
 var safe=desired_distance
 if hit.size()>0 and hit[0]<1.0:safe=maxf(.05,desired_distance*hit[0]-PADDING)
 # If the focus sphere starts grazing a wall, the sweep can miss that wall
 # entirely. The center-line ray catches the crossing and leaves clearance.
 ray_query.from=focus;ray_query.to=focus+direction*desired_distance
 var crossing=space.intersect_ray(ray_query)
 if not crossing.is_empty():safe=minf(safe,maxf(.05,focus.distance_to(crossing.position)-RADIUS-PADDING))
 # A camera parked in an obstacle is worse than a temporarily shortened boom.
 if not point_clear(focus+direction*safe):return .05
 return safe
func camera_anchor(focus:Vector3)->Vector3:
 # At the very edge of a wall the logical character can overlap a camera-
 # only volume. Prefer the nearest unobstructed anchor on the previous
 # camera side instead of allowing cast_motion to go through the volume.
 if point_clear(focus):return focus
 var previous=(position-focus);previous.y=0
 if previous.length_squared()<.01:previous=Vector3.BACK
 previous=previous.normalized()
 for radius in [.30,.55,.85]:
  for angular in [0.,PI/2.,-PI/2.,PI]:
   var candidate=focus+previous.rotated(Vector3.UP,angular)*radius
   if point_clear(candidate):return candidate
 return focus
func update_legacy_view(focus: Vector3, desired_offset: Vector3, delta: float):
 var desired_distance=desired_offset.length()
 if desired_distance<0.01 or not is_inside_tree(): return
 var direction=desired_offset/desired_distance
 if not initialized:
  smooth_direction=direction
  render_direction=direction
  recovering_from_blocker=false
  distance=desired_distance
  initialized=true
 else:
  var blended=smooth_direction.lerp(direction,1.0-exp(-12.0*delta))
  smooth_direction=direction if blended.length_squared()<.0001 else blended.normalized()
 var anchor=camera_anchor(focus)
 var view_direction=smooth_direction
 var safe_distance=clearance(anchor,view_direction,desired_distance)
 # Pulling the boom right into the player's torso makes the ground and even
 # the player's feet leave the viewport. Keep the normal orbit when there is
 # room; near a blocker try an elevated or side-on shot with actual clearance.
 # No fallback is applied unless the normal shot is too tight to frame a hero.
 var fallback=false
 if safe_distance<MIN_FRAME_DISTANCE or (recovering_from_blocker and safe_distance<2.8):
  var best_score=safe_distance+.35+.25*smooth_direction.dot(render_direction)
  var candidates:Array[Vector3]=[(smooth_direction+Vector3.UP*.7).normalized()]
  for angle in [PI/3.,-PI/3.,PI/2.,-PI/2.,PI]:
   candidates.append(smooth_direction.rotated(Vector3.UP,angle))
  for candidate in candidates:
   var candidate_distance=clearance(anchor,candidate,desired_distance)
   var score=candidate_distance+.35*candidate.dot(smooth_direction)+.25*candidate.dot(render_direction)
   if candidate_distance>safe_distance+.2 and score>best_score:
    best_score=score;safe_distance=candidate_distance;view_direction=candidate;fallback=true
 # Hysteresis and a clearance-checked angular blend return to the usual
 # orbit without flickering from left to right as a runner passes a corner.
 if fallback or recovering_from_blocker:
  var blended=render_direction.lerp(view_direction,1.0-exp(-9.0*delta))
  if blended.length_squared()>.0001:
   blended=blended.normalized()
   var blend_clearance=clearance(anchor,blended,desired_distance)
   if blend_clearance>=MIN_FRAME_DISTANCE:
    view_direction=blended;safe_distance=blend_clearance
  recovering_from_blocker=fallback or view_direction.dot(smooth_direction)<.998
 render_direction=view_direction
 last_safe_distance=safe_distance
 # Pull in immediately; ease out only after an obstruction has cleared.
 # A clear alternate shot must not remain stuck in last frame's tiny zoom.
 if fallback and safe_distance>=MIN_FRAME_DISTANCE and distance<MIN_FRAME_DISTANCE:
  distance=minf(safe_distance,MIN_FRAME_DISTANCE)
 distance=minf(safe_distance,lerpf(distance,safe_distance,1.0-exp(-5.0*delta))) if safe_distance>distance else safe_distance
 # During a retreat from a colliding anchor, make sure the chosen actual
 # camera position is also clear before interpolating toward it.
 if not point_clear(anchor+view_direction*distance) and point_clear(anchor+view_direction*safe_distance):distance=safe_distance
 position=anchor+view_direction*distance
 near=0.12 if distance>.45 else .04
 far=150.0
 look_at(focus)

# Classic Edition: north-up orthographic framing. The actual world, collision
# map and quest coordinates are unchanged. High fixed vantage keeps the
# camera out of roof/wall geometry and eliminates orbit-dependent movement.
const CLASSIC_OFFSET=Vector3(0,39,24.4)
const CLASSIC_SIZE=15.8
func update_view(focus:Vector3,_desired_offset:Vector3,_delta:float):
 if not is_inside_tree():return
 projection=Camera3D.PROJECTION_ORTHOGONAL
 var scene=get_tree().current_scene
 var compact=is_instance_valid(scene) and scene.scene_file_path in ["res://scenes/town_interior.tscn","res://scenes/stable.tscn"]
 size=11.8 if compact else CLASSIC_SIZE
 near=.1;far=180.
 distance=CLASSIC_OFFSET.length()
 # Track the feet rather than the old over-the-shoulder head target. The
 # slight north lead shows approaching roads and village facades.
 var center=Vector3(focus.x,0,focus.z-.8)
 position=center+CLASSIC_OFFSET
 look_at(center,Vector3.UP)
 initialized=true
