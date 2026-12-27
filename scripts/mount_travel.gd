class_name MountTravel
extends RefCounted
## Outdoor mounted visual travel for the four rideable species specified
## by the Master Plan. Movement still uses the exact same 1.25 baseline
## bonus available to every permanent companion; never unlocks story gates.
const PROFILES={
 "dire_wolf":{"bone":"Torso2","raise":.145,"z":.14,"scale":1.48,"radius":.54},
 "griffin":{"bone":"Torso2","raise":.20,"z":.23,"scale":1.29,"radius":.66},
 "dragon":{"bone":"Torso","raise":.34,"z":.30,"scale":1.26,"radius":.75},
 "warhorse":{"bone":"Torso2","raise":.29,"z":.055,"scale":1.18,"radius":.60}}
var mounted=false
var original_scale=Vector3.ONE
static func eligible(hero:Dictionary)->bool:
 var id=str(hero.companion.get("current",""))
 if not hero.companion.active or not PROFILES.has(id) or not hero.companion.get("owned",[]).has(id):return false
 var record:Dictionary=hero.companion.records.get(id,{})
 return int(record.get("hp",0))>0 and (id!="dragon" or int(record.get("level",1))>=8)
static func outdoor(area:String)->bool:
 return area in ["forest","mirefen"] or ExpeditionRules.is_region(area)
func clear_space(hero:HeroVisual,walkable:Callable,radius:float)->bool:
 var right=Vector3.RIGHT.rotated(Vector3.UP,hero.rotation.y)
 var forward=Vector3.FORWARD.rotated(Vector3.UP,hero.rotation.y)
 for offset in [right*radius,-right*radius,forward*radius*.65,-forward*radius*.65]:
  if not walkable.call(hero.position+offset):return false
 return true
func toggle(hero:HeroVisual,companion:Node3D,walkable:Callable)->String:
 if mounted:
  dismount(hero,companion);return "Dismounted safely."
 if not outdoor(str(State.hero.journey.region)):return "Mounting is only available outdoors."
 if not eligible(State.hero):
  return "Your dragon can be ridden at bond level 8." if State.hero.companion.current=="dragon" else "This companion travels beside you."
 if not companion is CompanionActor or companion.position.distance_to(hero.position)>3.0:return "Wait for your companion to catch up."
 var definition:Dictionary=PROFILES[State.hero.companion.current]
 if not clear_space(hero,walkable,float(definition.radius)):return "Find a little more open ground to mount."
 original_scale=companion.scale
 mounted=true;companion.scale=original_scale*float(definition.scale)
 companion.position=hero.position;companion.rotation.y=hero.rotation.y
 hero.set_mounted_visual(true)
 update(hero,companion,walkable,false,false)
 return "Mounted "+State.companion_name()+" · [M] Dismount."
func dismount(hero:HeroVisual,companion:Node3D):
 mounted=false
 companion.scale=original_scale
 hero.set_mounted_visual(false)
func update(hero:HeroVisual,companion:Node3D,walkable:Callable,moving:bool,sprint:bool)->bool:
 if not mounted:return false
 if not eligible(State.hero) or not outdoor(str(State.hero.journey.region)):
  dismount(hero,companion);return false
 var definition:Dictionary=PROFILES[State.hero.companion.current]
 if not clear_space(hero,walkable,float(definition.radius)):
  dismount(hero,companion);State.notice="Dismounted at the narrow passage.";return false
 companion.position=hero.position
 companion.rotation.y=hero.rotation.y
 companion.motion(moving,sprint)
 var rig:Skeleton3D=companion.skeleton
 var idx=rig.find_bone(definition.bone)
 if idx<0:
  dismount(hero,companion);return false
 var local=companion.to_local(rig.to_global(rig.get_bone_global_pose(idx).origin))
 local+=Vector3(0,float(definition.raise),float(definition.z))
 hero.mounted_modifier.seat=hero.to_local(companion.to_global(local))
 hero.motion(false)
 return true
