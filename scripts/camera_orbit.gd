class_name CameraOrbit
extends RefCounted
## Kept as a lightweight compatibility entry point for all area scene
## scripts. The Classic Edition always uses a north-up view.
static func step(_yaw:float,_pitch:float,_delta:float)->Vector2:
 return Vector2(0.,-1.012)
