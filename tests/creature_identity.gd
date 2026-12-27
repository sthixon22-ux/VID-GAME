extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+label)
func _ready():call_deferred("run")
func run():
 var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
 for id in data:
  var info:Dictionary=data[id]
  var enemy=Art.actor(info.model)
  add_child(enemy)
  for i in 3:await get_tree().process_frame
  var native=enemy.native if enemy is FrontierCreature or enemy is MarshCreature else enemy
  check(is_instance_valid(native),"Native actor exists for "+id)
  check(native.find_children("*","MeshInstance3D",true,false).any(func(mesh):return mesh.visible and mesh.mesh!=null),"Enemy has visible geometry "+id)
  check(enemy.has_method("motion") and enemy.has_method("play_action"),"Presented in motion: "+id)
  if native is CompanionActor:
   check(not native.has_meta("bonded_design"),"Wild encounters do not copy companion decorations: "+id)
   var mounts=native.find_children("Wild_*","BoneAttachment3D",true,false)
   check(mounts.size()>0,"Wild art is tied to actual bones: "+id)
   for mount in mounts:
    check(native.skeleton.find_bone(mount.bone_name)>=0,"Valid sculpt mount: "+id)
  elif native is MonsterActor:
   check(native.has_meta("original_monster"),"Distinct original creature identity: "+id)
  enemy.battle=true
  var action=enemy.play_action("Attack")
  check(action>0,"Enemy has action duration: "+id)
  for i in 4:await get_tree().process_frame
  if native is CompanionActor:check(native.player.has_animation(native.player.current_animation),"Native action has legal clip: "+id)
  if native is MonsterActor:check(native.action=="Attack","Original rig action active "+id)
  enemy.play_reaction() if enemy.has_method("play_reaction") else null
  enemy.queue_free()
  await get_tree().process_frame
 print("Creature identity checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
