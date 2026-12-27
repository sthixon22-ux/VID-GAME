class_name WeaponPose
extends SkeletonModifier3D
# Presentation-only two-bone arm placement, evaluated after authored animation.
var hero:HeroVisual
var right_target:=Vector3.ZERO
var left_target:=Vector3.ZERO
var grip_error:=0.0
var left_error:=0.0
var single_hand_clearance:Dictionary={}
static func weapon_basis(up:Vector3)->Basis:
 var y=up.normalized()
 var x=y.cross(Vector3(0,0,1)).normalized()
 if x.length()<.1:x=Vector3.RIGHT
 return Basis(x,y,x.cross(y).normalized()).orthonormalized()
func _process_modification():
 if not is_instance_valid(hero) or hero.locked_pose or hero.mounted_visual:return
 var rig=get_skeleton()
 var family=hero.weapon_family
 if hero.action_remaining>0 and not hero.weapon_action and not hero.voice_action:
  if family in ["sword","dagger","wand","mace"]:safe_single_hand(rig,"Right",hero.weapon_prop)
  return
 if family not in ["unarmed","claws"]:
  curl_fingers(rig,"Right",family!="bow" or (hero.weapon_action and phase()<.63))
  if GameRules.TWO_HANDED.has(family) or hero.gear.get("Shield","None")!="None":curl_fingers(rig,"Left",true)
 if family=="bow":bow_pose(rig)
 elif family!="claws" and GameRules.TWO_HANDED.has(family):two_hand_pose(rig)
 elif family in ["sword","dagger","wand","mace"]:
  safe_single_hand(rig,"Right",hero.weapon_prop)
  if family=="dagger":
   var offhand=hero.find_child("EquippedOffhandWeapon",true,false)
   if offhand:safe_single_hand(rig,"Left",offhand)

func arm(rig:Skeleton3D,side:String,target:Vector3,hand_basis:Basis):
 var a=rig.find_bone(side+"UpperArm")
 var b=rig.find_bone(side+"LowerArm")
 var c=rig.find_bone(side+"Hand")
 var root=rig.get_bone_global_pose(a).origin
 var elbow=rig.get_bone_global_pose(b).origin
 var hand=rig.get_bone_global_pose(c).origin
 var upper=root.distance_to(elbow)
 var lower=elbow.distance_to(hand)
 var delta=target-root
 var length=clampf(delta.length(),.04,upper+lower-.002)
 var direction=delta.normalized()
 var bend=Vector3(1 if side=="Left" else -1,-.4,-.3)
 bend=(bend-direction*bend.dot(direction)).normalized()
 var along=(upper*upper-lower*lower+length*length)/(2*length)
 var point=root+direction*along+bend*sqrt(maxf(0,upper*upper-along*along))
 rotate_bone(rig,a,elbow-root,point-root)
 elbow=rig.get_bone_global_pose(b).origin
 hand=rig.get_bone_global_pose(c).origin
 rotate_bone(rig,b,hand-elbow,target-elbow)
 var pose=rig.get_bone_global_pose(c)
 pose.basis=hand_basis
 rig.set_bone_global_pose(c,pose)
func rotate_bone(rig:Skeleton3D,index:int,from:Vector3,to:Vector3):
 if from.length()<.001 or to.length()<.001:return
 var pose=rig.get_bone_global_pose(index)
 pose.basis=Basis(Quaternion(from.normalized(),to.normalized()))*pose.basis
 rig.set_bone_global_pose(index,pose)
func phase()->float:
 if not hero.weapon_action:return 0
 return clampf(hero.action_elapsed/maxf(.01,hero.action_duration),0,1)
func two_hand_pose(rig:Skeleton3D):
 var family=hero.weapon_family
 var t=phase()
 var shoulders=(rig.get_bone_global_pose(rig.find_bone("RightUpperArm")).origin+rig.get_bone_global_pose(rig.find_bone("LeftUpperArm")).origin)*.5
 var long_shaft=family in ["spear","scythe","staff"]
 # Low diagonal guard: hilt by the right hip, blade/shaft across the body.
 var rest_orientation=weapon_basis(Vector3(.91,.37,.12))
 var rest_grip=shoulders+Vector3(-.16,-.24,.23)
 var rest_spacing=.62 if long_shaft else (.34 if family in ["axe","hammer"] else .28)
 var orientation=rest_orientation
 var grip=rest_grip
 var spacing=rest_spacing
 if hero.weapon_action:
  var stroke=smoothstep(.25,.65,t)
  var attack_direction=Vector3(lerpf(.56,.91,stroke),lerpf(.82,-.43,stroke),.15).normalized()
  var attack_orientation=weapon_basis(attack_direction)
  var attack_grip=shoulders+Vector3(-.13,lerpf(.06,-.22,stroke),lerpf(.29,.31,stroke))
  var attack_spacing=.22
  if family in ["spear","scythe"]:
   # Thrust slightly across the body from the right flank, keeping the
   # rear of the shaft outside the torso instead of through the spine.
   attack_orientation=weapon_basis(Vector3(.51,.06,.86))
   if family=="scythe":attack_orientation=weapon_basis(Vector3(lerpf(.88,.57,stroke),.12,lerpf(.23,.81,stroke)))
   attack_grip=shoulders+Vector3(-.12,-.18,.27+.045*sin(stroke*PI))
   attack_spacing=.25
  var blend=smoothstep(0,.18,t)*(1-smoothstep(.78,1,t))
  orientation=Basis(rest_orientation.get_rotation_quaternion().slerp(attack_orientation.get_rotation_quaternion(),blend))
  grip=rest_grip.lerp(attack_grip,blend)
  spacing=lerpf(rest_spacing,attack_spacing,blend)
 var safe=choose_dual_pose(rig,grip,orientation,spacing)
 grip=safe.grip;orientation=safe.orientation;spacing=safe.spacing
 var hand_rotation=orientation*hero.grip_basis.inverse()
 right_target=grip-hand_rotation*hero.palm_offset
 arm(rig,"Right",right_target,hand_rotation)
 var palm=grip+orientation*Vector3(0,spacing*hero.weapon_scale,0)
 var left_rotation=orientation*Basis(Vector3.UP,PI)*hero.grip_basis.inverse()
 left_target=palm-left_rotation*hero.palm_offset
 arm(rig,"Left",left_target,left_rotation)
 grip_error=rig.get_bone_global_pose(rig.find_bone("RightHand")).origin.distance_to(right_target)
 left_error=rig.get_bone_global_pose(rig.find_bone("LeftHand")).origin.distance_to(left_target)
func bow_carry(rig:Skeleton3D):
 # The free right arm retains its authored idle/walk/sprint motion.
 var shoulder=rig.get_bone_global_pose(rig.find_bone("LeftUpperArm")).origin
 var orientation=Basis(Vector3.UP,-PI/2)*Basis(Vector3.FORWARD,.12)
 var left_rotation=orientation*Basis(Vector3.UP,PI)*hero.grip_basis.inverse()
 var grip=shoulder+Vector3(.17,-.38,.15)
 left_target=grip-left_rotation*hero.palm_offset
 arm(rig,"Left",left_target,left_rotation)
 left_error=rig.get_bone_global_pose(rig.find_bone("LeftHand")).origin.distance_to(left_target)
 grip_error=0
 hero.update_bow(0,0)
func bow_pose(rig:Skeleton3D):
 if not hero.weapon_action:
  bow_carry(rig)
  return
 var t=phase()
 var draw=smoothstep(.05,.48,t) if hero.weapon_action else .12
 if t>.62:draw=lerpf(1,0,smoothstep(.62,.76,t))
 var chest=rig.find_bone("Chest")
 var torso=rig.get_bone_global_pose(chest)
 torso.basis=Basis(Vector3.UP,-PI*.40*draw)*torso.basis
 rig.set_bone_global_pose(chest,torso)
 var head=rig.find_bone("Head")
 var head_pose=rig.get_bone_global_pose(head)
 head_pose.basis=Basis.IDENTITY
 rig.set_bone_global_pose(head,head_pose)
 var orientation=Basis(Vector3.UP,-PI/2)
 var left_rotation=orientation*Basis(Vector3.UP,PI)*hero.grip_basis.inverse()
 var grip=Vector3(0,1.43,lerpf(.34,.44,draw))
 left_target=grip-left_rotation*hero.palm_offset
 arm(rig,"Left",left_target,left_rotation)
 var right_rotation=Basis(Vector3.UP,PI/2)*hero.grip_basis.inverse()
 var nock=grip+Vector3(0,0,-.08-draw*.23)
 right_target=nock-right_rotation*hero.palm_offset
 arm(rig,"Right",right_target,right_rotation)
 hero.update_bow(draw,t)
 left_error=rig.get_bone_global_pose(rig.find_bone("LeftHand")).origin.distance_to(left_target)
 grip_error=rig.get_bone_global_pose(rig.find_bone("RightHand")).origin.distance_to(right_target)

func curl_fingers(rig:Skeleton3D,side:String,closed:bool):
 for finger in ["Index","Middle","Ring","Little"]:
  for part in ["Proximal","Intermediate","Distal"]:
   var index=rig.find_bone(side+finger+part)
   if index>=0:rig.set_bone_pose_rotation(index,Quaternion(Vector3.RIGHT,.85 if closed else .08))

## Skeleton-local capsule test for the dangerous *visible* part of the prop.
## The handle stays in the palm. Test torso and both legs at the current
## animation sample, not the character's static bind pose.
func body_clearance(rig:Skeleton3D,from:Vector3,to:Vector3,margin:float)->float:
 var best=100.0
 var bones=[["Hips","Chest",.145],["Chest","Neck",.15],["Neck","Head",.12],
 ["LeftUpperLeg","LeftLowerLeg",.085],["LeftLowerLeg","LeftFoot",.073],
 ["RightUpperLeg","RightLowerLeg",.085],["RightLowerLeg","RightFoot",.073]]
 for item in bones:
  var a=rig.get_bone_global_pose(rig.find_bone(item[0])).origin
  var b=rig.get_bone_global_pose(rig.find_bone(item[1])).origin
  var pair=Geometry3D.get_closest_points_between_segments(from,to,a,b)
  best=minf(best,pair[0].distance_to(pair[1])-float(item[2])-margin)
 return best

func single_clearance(rig:Skeleton3D,hand:Transform3D,prop:Node3D)->float:
 var t=hand*prop.transform
 # Shorter centerline for the actual solid blade/head, outside the grip.
 var start=.16 if hero.weapon_family in ["sword","dagger"] else .22
 var top=maxf(start+.04,hero.weapon_bounds.end.y-.03)
 var margin=.067 if hero.weapon_family=="mace" else .042
 return body_clearance(rig,t*Vector3(0,start,0),t*Vector3(0,top,0),margin)

func safe_single_hand(rig:Skeleton3D,side:String,prop:Node3D):
 if not is_instance_valid(prop):return
 var index=rig.find_bone(side+"Hand")
 var hand=rig.get_bone_global_pose(index)
 var initial=single_clearance(rig,hand,prop)
 single_hand_clearance[side]=initial
 if initial>=.003:return
 var orientation=(hand.basis*hero.grip_basis).orthonormalized()
 var axis=orientation.y
 var palm=hand*hero.palm_offset
 var outward=Vector3(1 if side=="Left" else -1,0,0)
 var best=hand
 var best_clearance=single_clearance(rig,hand,prop)
 var best_score=-100.
 # Prefer a small wrist correction to a change of supplied motion. If a
 # blade starts inside a thigh, permit a small outward elbow/hand shift.
 for shift in [0.,.06,.12,.18]:
  for direction in [axis+outward*.45,axis+Vector3.BACK*.55,axis+outward*.85+Vector3.BACK*.5,outward+Vector3.DOWN*.55+Vector3.BACK*.45,Vector3.BACK+outward*.38,Vector3.UP+outward*.55]:
   var desired=weapon_basis(direction.normalized())
   var hand_basis=desired*hero.grip_basis.inverse()
   var target_palm=palm+outward*shift
   var candidate=Transform3D(hand_basis,target_palm-hand_basis*hero.palm_offset)
   var space=single_clearance(rig,candidate,prop)
   var score=space*2.+axis.dot(direction.normalized())*.5-shift*1.2
   if space>=.003 and score>best_score:
    best=candidate;best_score=score;best_clearance=space
   elif best_score< -99. and space>best_clearance:
    best=candidate;best_clearance=space
 if not best.is_equal_approx(hand):
  arm(rig,side,best.origin,best.basis)
 single_hand_clearance[side]=single_clearance(rig,rig.get_bone_global_pose(index),prop)

## Full forged weapon shaft and head clearance for a two-hand pose.
func dual_clearance(rig:Skeleton3D,grip:Vector3,orientation:Basis)->float:
 var scale_=hero.weapon_scale
 var box=hero.weapon_bounds
 var origin=grip-orientation*Vector3(0,hero.weapon_grip_y,0)*scale_
 var a=origin+orientation*Vector3(0,box.position.y+.015,0)*scale_
 var b=origin+orientation*Vector3(0,box.end.y-.015,0)*scale_
 var margin=.05 if hero.weapon_family=="greatsword" else .035
 var result=body_clearance(rig,a,b,margin)
 if hero.weapon_family in ["axe","hammer","scythe"]:
  var y=(box.end.y+maxf(box.position.y+.25,.45))*.5
  var c=origin+orientation*Vector3(box.position.x,y,0)*scale_
  var d=origin+orientation*Vector3(box.end.x,y,0)*scale_
  result=minf(result,body_clearance(rig,c,d,.065))
 return result

func arm_reach(rig:Skeleton3D,side:String,target:Vector3)->float:
 var shoulder=rig.get_bone_global_pose(rig.find_bone(side+"UpperArm")).origin
 var elbow=rig.get_bone_global_pose(rig.find_bone(side+"LowerArm")).origin
 var wrist=rig.get_bone_global_pose(rig.find_bone(side+"Hand")).origin
 return shoulder.distance_to(elbow)+elbow.distance_to(wrist)-.004-shoulder.distance_to(target)
func choose_dual_pose(rig:Skeleton3D,grip:Vector3,orientation:Basis,spacing:float)->Dictionary:
 var result={"grip":grip,"orientation":orientation,"spacing":spacing}
 var r=orientation*hero.grip_basis.inverse()
 var l=orientation*Basis(Vector3.UP,PI)*hero.grip_basis.inverse()
 var target=grip+orientation*Vector3(0,spacing*hero.weapon_scale,0)
 var first_space=dual_clearance(rig,grip,orientation)
 if first_space>=.005 and arm_reach(rig,"Right",grip-r*hero.palm_offset)>=0 and arm_reach(rig,"Left",target-l*hero.palm_offset)>=0:return result
 var best=-1000.
 var axis=orientation.y
 for off in [Vector3.ZERO,Vector3(0,0,.055),Vector3(-.055,0,.05),Vector3(.055,0,.05),Vector3(0,-.06,.085),Vector3(0,.045,.07),Vector3(-.10,-.05,.06),Vector3(.06,-.06,.10),Vector3(0,0,.12),Vector3(-.07,0,-.025)]:
  var g=grip+off
  for direction in [axis,axis.lerp(Vector3(.91,.37,.12),.35),axis.lerp(Vector3(.91,.37,.12),.7),Vector3(.91,.37,.12),Vector3(.82,-.37,.24),Vector3(.56,.15,.82),Vector3(.78,.05,.62)]:
   var o=weapon_basis(direction.normalized())
   var rr=o*hero.grip_basis.inverse()
   var ll=o*Basis(Vector3.UP,PI)*hero.grip_basis.inverse()
   var space=dual_clearance(rig,g,o)
   for distance in [spacing,maxf(.25,spacing*.78),.28]:
    var left=g+o*Vector3(0,distance*hero.weapon_scale,0)
    var reach=minf(arm_reach(rig,"Right",g-rr*hero.palm_offset),arm_reach(rig,"Left",left-ll*hero.palm_offset))
    var score=space*4.+reach*3.-off.length()*1.8-axis.angle_to(o.y)*.28-absf(distance-spacing)*.25
    if space>=.003 and reach>=0:score+=4.
    if score>best:
     best=score;result={"grip":g,"orientation":o,"spacing":distance}
 return result
