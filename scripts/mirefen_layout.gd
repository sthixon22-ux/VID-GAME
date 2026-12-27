class_name MirefenLayout
extends RefCounted
# Local coordinates stay stable within each scene. Rivers and bridges are
# defined once here and used by artwork, movement, migration and the minimap.
const TOWN_BOUNDS=Rect2(-28,-25,56,40)
const RIVER_BOUNDS=Rect2(-30,-68,60,78)
const RIVER_GATE=Vector3(0,0,-22)
const RIVER_RETURN=Vector3(0,0,7)
const RIVER_START=Vector3(0,0,4)
const TOWN_RETURN=Vector3(0,0,-19)
const RELIQUARY_GATE=Vector3(3,0,-62)
const RELIQUARY_RETURN=Vector3(3,0,-59.5)
const SLUICE_LEVER=Vector3(7,0,-60)
const WATER=[Rect2(-30,-25,60,8),Rect2(-30,-51,60,8)]
# Each boardwalk spans the complete water strip plus a landing at either end.
const BRIDGES=[Rect2(-18,-26,4,10),Rect2(7,-26,4,10),Rect2(-10,-52,4,10),Rect2(14,-52,4,10)]
const HOUSES=[Vector3(-8,0,-5),Vector3(8,0,-5),Vector3(-8,0,-12),Vector3(8,0,-12),Vector3(-21,0,5),Vector3(21,0,5),Vector3(-21,0,-8),Vector3(21,0,-8),Vector3(-13,0,-19),Vector3(13,0,-19)]
const TOWN_GATEWAYS=[Vector3(0,0,8),RIVER_GATE]
const TOWN_LANDMARKS=[Vector3(-19,0,-16),Vector3(20,0,-18),Vector3(-18,0,0),Vector3(18,0,0)]
const SURVEYS=[Vector3(-15,0,-12),Vector3(21,0,-35),Vector3(-19,0,-57)]
const REEDS=[Vector3(-22,0,-10),Vector3(17,0,-30),Vector3(-22,0,-35),Vector3(12,0,-57)]
const ENCOUNTERS=[Vector3(-5,0,-13),Vector3(19,0,-30),Vector3(-17,0,-39),Vector3(16,0,-56),Vector3(-5,0,-62)]
const TOWN_ROUTES=[
 [Vector3(0,0,8),Vector3(0,0,-8),Vector3(0,0,-22)],
 [Vector3(-24,0,0),Vector3(0,0,0),Vector3(24,0,0)],
 [Vector3(-24,0,-17),Vector3(0,0,-17),Vector3(20,0,-17),Vector3(16,0,-16)]]
const RIVER_ROUTES=[
 [RIVER_RETURN,Vector3(0,0,-4),Vector3(-16,0,-15),Vector3(-16,0,-27),Vector3(-8,0,-35),Vector3(-8,0,-53),Vector3(3,0,-58),RELIQUARY_GATE],
 [Vector3(0,0,-4),Vector3(9,0,-15),Vector3(9,0,-27),Vector3(16,0,-35),Vector3(16,0,-53),Vector3(3,0,-58)],
 [Vector3(-16,0,-15),SURVEYS[0],REEDS[0]],
 [Vector3(16,0,-35),SURVEYS[1]],
 [Vector3(-8,0,-53),SURVEYS[2]]]
static func in_bounds(p:Vector3,r:Rect2)->bool:
 # A sub-centimetre floating-point drift must not make the same bridge
 # edge alternately passable and blocked. Water/land/bridge bounds share
 # this tolerance; the physical rails still define the path.
 const EPS=.015
 return p.x>=r.position.x-EPS and p.x<=r.end.x+EPS and p.z>=r.position.y-EPS and p.z<=r.end.y+EPS
static func bridge_height(p:Vector3)->float:
 for bridge in BRIDGES:
  if in_bounds(p,bridge):return .125
 return 0.0
static func river_walkable(p:Vector3)->bool:
 if not in_bounds(p,RIVER_BOUNDS):return false
 if not LandscapeEdge.gate_clear(p,RIVER_RETURN):return false
 # The actual gate facade and lever bases obstruct traversal, but the
 # approach and both interaction points sit in front of them.
 if p.z< -64.1 and p.x> -4 and p.x<10:return false
 for bridge in BRIDGES:
  if in_bounds(p,bridge):return true
 for water in WATER:
  if in_bounds(p,water):return false
 return true
static func town_walkable(p:Vector3)->bool:
 if not in_bounds(p,TOWN_BOUNDS):return false
 for gate in TOWN_GATEWAYS:
  if not LandscapeEdge.gate_clear(p,gate):return false
 for house in HOUSES:
  if absf(p.x-house.x)<2.02 and absf(p.z-house.z)<1.82:return false
 # Ferry store, pavilion pillars and market stall footprints.
 for box in [Rect2(23,-21,3,3),Rect2(-26,-2,2,4),Rect2(24,-2,2,4)]:
  if box.has_point(Vector2(p.x,p.z)):return false
 return true
static func safe_river_position(p:Vector3)->Vector3:
 if river_walkable(p):return p
 # An old causeway was continuous. Its point may now fall in the actual
 # channel; find the nearest legal point, without moving plot flags.
 var best=RIVER_START
 var distance=p.distance_squared_to(best)
 for z in range(-67,10):
  for x in range(-29,30):
   var candidate=Vector3(x,0,z)
   var d=p.distance_squared_to(candidate)
   if d<distance and river_walkable(candidate):best=candidate;distance=d
 return best
