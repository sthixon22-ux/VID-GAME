class_name ExplorationMotion
extends RefCounted
const MAX_STEP=0.12
static func move(position_: Vector3, displacement: Vector3, can_walk: Callable) -> Vector3:
 # Small axis-separated steps preserve the existing slide behavior without
 # letting a single long frame jump across a river, wall or tree trunk.
 var horizontal=Vector3(displacement.x,0,displacement.z)
 var count=maxi(1,ceili(horizontal.length()/MAX_STEP))
 var step=horizontal/count
 var result=position_
 for i in range(count):
  if can_walk.call(Vector3(result.x+step.x,0,result.z)): result.x+=step.x
  if can_walk.call(Vector3(result.x,0,result.z+step.z)): result.z+=step.z
 return result

## Both common RPG movement schemes use the same cardinal world directions.
static func input_direction()->Vector3:
 var east=Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
 var west=Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
 var south=Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
 var north=Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
 return Vector3(float(east)-float(west),0,float(south)-float(north)).normalized()
