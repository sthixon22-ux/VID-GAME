class_name CompanionFollow
extends RefCounted
## Companion follows a trail of legal hero footsteps. Direct shortcut is
## only allowed if every sampled point is traversable, including gates.
## This keeps paws on bridges instead of gliding through the river/walls.
var breadcrumbs:Array[Vector3]=[]
var last_leader=Vector3.INF
static func direct(a:Vector3,b:Vector3,walkable:Callable)->bool:
 var count=maxi(1,ceili(a.distance_to(b)/.16))
 for i in range(count+1):
  if not walkable.call(a.lerp(b,float(i)/count)):return false
 return true
func follow(actor:Node3D,leader:Node3D,walkable:Callable,delta:float)->bool:
 var here=Vector3(actor.position.x,0,actor.position.z)
 var hero=Vector3(leader.position.x,0,leader.position.z)
 if not walkable.call(hero):return false
 if not walkable.call(here) or last_leader==Vector3.INF or hero.distance_to(last_leader)>12:
  breadcrumbs.clear()
  var preferred=hero+Vector3(1,0,1.25).rotated(Vector3.UP,leader.rotation.y)
  here=preferred if direct(hero,preferred,walkable) else hero
  actor.position=here+Vector3.UP*leader.position.y
  last_leader=hero
  breadcrumbs.append(hero)
  return false
 if last_leader.distance_to(hero)>.25:
  breadcrumbs.append(hero)
  last_leader=hero
 # Never discard the only route around a solid corner. Clear old entries
 # only when a newer legal point is directly reachable from the follower.
 var goal=hero+Vector3(1,0,1.25).rotated(Vector3.UP,leader.rotation.y)
 if direct(here,goal,walkable) and direct(hero,goal,walkable):
  breadcrumbs.clear()
  breadcrumbs.append(hero)
 else:
  goal=here
  for i in range(breadcrumbs.size()-1,-1,-1):
   if breadcrumbs[i].distance_to(hero)<.95:continue
   if direct(here,breadcrumbs[i],walkable):
    goal=breadcrumbs[i]
    if i>0:breadcrumbs=breadcrumbs.slice(i)
    break
  if goal==here and here.distance_to(hero)>2.0 and direct(here,hero,walkable):
   goal=hero+(here-hero).normalized()*1.15
 var displacement=goal-here
 if displacement.length()<.09:return false
 var step=displacement.limit_length(delta*minf(12.0,maxf(4.2,displacement.length()*3.5)))
 var next=ExplorationMotion.move(here,step,walkable)
 var movement=next-here
 if movement.length()<.002:return false
 actor.position=next+Vector3.UP*leader.position.y
 actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-movement.x,-movement.z),minf(1,delta*10))
 return true
