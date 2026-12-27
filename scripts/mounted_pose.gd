class_name MountedPose
extends SkeletonModifier3D
## Post-animation astride pose. The logical Hero root remains on the actual
## walkable floor, so travel/collision/quests/battle saves never inherit
## saddle height. This modifier changes only the visible skinned model.
var hero:HeroVisual
var riding_pose=false
var seat=Vector3.ZERO
var hip_error=0.
var mount_type=""
func _process_modification():
 if not riding_pose or not is_instance_valid(hero):return
 var rig=get_skeleton()
 var hip=rig.find_bone("Hips")
 # Align the current animated pelvis, not the rest-pose feet, to the
 # saddle's actual animated bone position.
 var hip_pos=hero.to_local(rig.to_global(rig.get_bone_global_pose(hip).origin))
 hero.body.position+=seat-hip_pos
 hip_error=hero.to_local(rig.to_global(rig.get_bone_global_pose(hip).origin)).distance_to(seat)
 for side in ["Left","Right"]:
  var sign_=1. if side=="Left" else -1.
  var leg=rig.find_bone(side+"UpperLeg")
  var root=rig.get_bone_global_pose(leg).origin
  var winged=mount_type in ["griffin","dragon"]
  var knee=root+Vector3(sign_*(.20 if winged else .26),-.25 if winged else -.17,-.10 if winged else .24)
  var ankle=root+Vector3(sign_*(.27 if winged else .34),-.61 if winged else -.45,-.06 if winged else .09)
  leg_pose(rig,side,knee,ankle)
  # Hands rest on the front saddle roll, with elbows bent naturally.
  var shoulder=rig.get_bone_global_pose(rig.find_bone(side+"UpperArm")).origin
  var hand=shoulder+Vector3(sign_*.04,-.30,.20 if winged else .33)
  hero.pose_modifier.arm(rig,side,hand,Basis(Vector3.RIGHT,-.50)*Basis(Vector3.FORWARD,sign_*.18))
func leg_pose(rig:Skeleton3D,side:String,knee_hint:Vector3,target:Vector3):
 var a=rig.find_bone(side+"UpperLeg");var b=rig.find_bone(side+"LowerLeg");var c=rig.find_bone(side+"Foot")
 var hip=rig.get_bone_global_pose(a).origin;var knee=rig.get_bone_global_pose(b).origin;var foot=rig.get_bone_global_pose(c).origin
 var upper=hip.distance_to(knee);var lower=knee.distance_to(foot)
 var direction=(target-hip).normalized()
 var length=clampf(target.distance_to(hip),absf(upper-lower)+.005,upper+lower-.003)
 var bend=knee_hint-hip;var normal=(bend-direction*bend.dot(direction)).normalized()
 if normal.length()<.05:normal=Vector3.BACK
 var along=(upper*upper-lower*lower+length*length)/(2.*length)
 var next=hip+direction*along+normal*sqrt(maxf(0.,upper*upper-along*along))
 hero.pose_modifier.rotate_bone(rig,a,knee-hip,next-hip)
 knee=rig.get_bone_global_pose(b).origin;foot=rig.get_bone_global_pose(c).origin
 hero.pose_modifier.rotate_bone(rig,b,foot-knee,hip+direction*length-knee)
 var pose=rig.get_bone_global_pose(c);pose.basis=Basis(Vector3.RIGHT,-.20)
 rig.set_bone_global_pose(c,pose)
