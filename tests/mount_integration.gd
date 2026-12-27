extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+label)
func _ready():
 get_tree().current_scene=null;call_deferred("run")
func change(path:String):
 get_tree().change_scene_to_file(path)
 for i in 8:await get_tree().process_frame
 return get_tree().current_scene
func settle():
 for i in 8:await get_tree().process_frame
func run():
 State.new_adventure();State.create_hero("Mounted","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.journey.finished=true;State.choose_companion("warhorse");State.restore_companion()
 State.hero.campaign.reported=true
 var key=InputEventKey.new();key.keycode=KEY_M;key.pressed=true
 for region in ["forest","mirefen","sahir"]:
  State.hero.journey.region=region;State.remember_position(Vector3(0,0,0))
  var node=await change("res://scenes/world.tscn" if region=="forest" else ExpeditionRules.scene(region))
  if "contact_grace" in node:node.contact_grace=999
  if "grace" in node:node.grace=999
  node._unhandled_input(key)
  await settle()
  check(node.mount.mounted,"Actual M key mounts in "+region)
  var pet=node.wolf if region=="forest" else node.companion
  check(node.hero.position.distance_to(pet.position)<.01,"Rider and mount use same logical movement position")
  var walk=node.forest.can_walk if region=="forest" else node.walkable
  node.hero.position=ExplorationMotion.move(node.hero.position,Vector3(0,0,2),walk)
  await settle()
  check(node.hero.position.distance_to(pet.position)<.05,"Companion travels with hero after mounted movement")
  node._unhandled_input(key);await settle()
  check(not node.mount.mounted and not node.hero.mounted_visual,"M dismount restores actual hero")
  check(State.travel_multiplier()==1.25,"Mount does not grant a faster class/companion bonus")
  # Mount once more before entering a real indoor service. The mount pose
  # must not leak into the interior save or the character model.
  pet.position=node.hero.position+Vector3(1,0,1)
  node._unhandled_input(key);await settle()
  var door=TownServices.DOORS[region][0]
  node.hero.position=door[0];node.interact();await settle()
  var inside=get_tree().current_scene
  check(inside.scene_file_path=="res://scenes/town_interior.tscn" and not inside.hero.mounted_visual,"Actual building entry dismounts")
  check(State.hero.journey.position[1]==0.0,"Mounted save has ground-level hero position")
  inside.leave();await settle()
 print("Mount scene integration checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
