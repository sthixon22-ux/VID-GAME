extends Node
var checks:=0
var failures:=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: ",label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():get_tree().current_scene=null;call_deferred("run")
func settle():
 for i in 7:await get_tree().process_frame
func change(path:String):
 get_tree().change_scene_to_file(path);await settle()
 var node=get_tree().current_scene
 if "grace" in node:node.grace=999
 return node
func reachable(start:Vector3,walkable:Callable)->Dictionary:
 var key=Vector2i(roundi(start.x),roundi(start.z))
 var q:Array[Vector2i]=[key];var seen={key:true}
 var read=0
 while read<q.size():
  var a=q[read];read+=1
  var from=Vector3(a.x,0,a.y)
  for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var b=a+offset
   if seen.has(b):continue
   var to=Vector3(b.x,0,b.y)
   if not walkable.call(to):continue
   if ExplorationMotion.move(from,to-from,walkable).distance_to(to)>.015:continue
   q.append(b);seen[b]=true
 return seen
func visit(node,target:Vector3)->void:
 node.hero.position=target
 node.interact()
 await settle()
func run():
 UserSettings.set_option("minimal_animations",true)
 UserSettings.set_option("muted",true)
 State.new_adventure()
 State.create_hero("River walker","Paladin",0,0,0,["Ranger","Druid"],"Male")
 State.hero.journey.finished=true
 State.choose_companion("dire_wolf")
 State.hero.journey.region="mirefen";State.remember_position(Vector3(0,0,4))
 var town=await change("res://scenes/mirefen.tscn")
 var map=reachable(town.hero.position,town.walkable)
 for p in [town.ROYAL,town.IONA,town.SELLA,town.JORY,town.RETURN_GATE,town.RIVER_GATE,town.SAHIR_GATE]:
  check(map.has(Vector2i(p.x,p.z)),"Town destination reachable: "+str(p))
 for door in TownServices.DOORS.mirefen:
  var p:Vector3=door[0]
  check(map.has(Vector2i(p.x,p.z)),"Every town service accessible: "+str(door[1]))
 check(map.size()>1500,"Broad town has over 1,500 connected legal grid points")
 await visit(town,town.RIVER_GATE)
 var river=get_tree().current_scene;river.grace=999
 check(river.scene_file_path=="res://scenes/mirefen_river.tscn" and State.hero.journey.region=="mirefen_river","Town's actual north arch travels to separate river scene")
 var key=InputEventKey.new();key.keycode=KEY_M;key.pressed=true
 river.companion.position=river.hero.position+Vector3(.5,0,0)
 river._unhandled_input(key);await settle()
 check(river.mount.mounted and river.hero.mounted_visual,"New river retains outdoor mount interaction")
 river._unhandled_input(key);await settle()
 check(not river.mount.mounted,"Dismount restores on-foot river exploration")
 map=reachable(river.hero.position,river.walkable)
 for p in river.SURVEYS+river.REEDS+river.ENCOUNTER_POS+[river.RIVER_RETURN,river.RELIQUARY_GATE,river.SLUICE_LEVER]:
  check(map.has(Vector2i(p.x,p.z)),"River destination reachable: "+str(p))
 for id in river.treasures.chests:
  var p:Vector3=river.treasures.chests[id].position
  check(map.has(Vector2i(p.x,p.z)),"All finite cache IDs remain reachable: "+id)
 for rect in MirefenLayout.BRIDGES:
  var c=rect.get_center()
  check(map.has(Vector2i(c.x,c.y)),"Bridge deck is connected on both banks")
 check(not river.walkable(Vector3(0,0,-22)) and not river.walkable(Vector3(0,0,-47)),"Both water strips block crossing off a bridge")
 check(map.size()>3600,"River has broad connected banks, not a straight corridor")
 var saved=State.hero.duplicate(true)
 saved.campaign.version=1;saved.campaign.erase("entrance_open")
 saved.campaign.readings=[0,1];saved.campaign.investigating=true;saved.campaign.reeds=[0]
 saved.journey.region="mirefen";saved.journey.position=[0,0,-22]
 check(SaveStore.write_hero(saved,State.SAVE),"Old combined-causeway save fixture writable")
 State.reset();State.load_game()
 check(State.hero.journey.region=="mirefen_river" and river.walkable(State.return_position),"Legacy save formerly at flooded coordinates migrates to nearest dry bank")
 check(State.hero.campaign.readings==[0,1] and State.hero.campaign.reeds==[0] and not State.hero.campaign.entrance_open,"Migration preserves readings and reeds; does not grant first entrance")
 check(State.travel_scene()=="res://scenes/mirefen_river.tscn","Save routes into actual new river scene")
 saved=State.hero.duplicate(true);saved.campaign.version=1;saved.campaign.erase("entrance_open");saved.campaign.sluice_key=true;saved.campaign.reliquary_west=true;saved.journey.region="reliquary"
 check(SaveStore.write_hero(saved,State.SAVE),"Legacy partial dungeon save fixture writable")
 State.reset();State.load_game()
 check(State.hero.campaign.entrance_open and State.hero.campaign.reliquary_west,"Legacy dungeon save restores unlocked doorway, keeps partial mechanism progress")
 State.hero.campaign.entrance_open=true
 State.hero.journey.region="reliquary";State.remember_position(Vector3(0,0,4))
 var dungeon=await change("res://scenes/reliquary.tscn")
 await visit(dungeon,dungeon.EXIT)
 river=get_tree().current_scene;river.grace=999
 check(river.scene_file_path=="res://scenes/mirefen_river.tscn" and river.walkable(river.hero.position),"Dungeon arch returns to same physical river doorway")
 await visit(river,river.RIVER_RETURN)
 town=get_tree().current_scene
 check(town.scene_file_path=="res://scenes/mirefen.tscn" and town.walkable(town.hero.position),"Return road leaves adventurer safely inside Reedcross")
 print("Mirefen route checks: %s Failures: %s"%[checks,failures]);await Sound.stop_all();get_tree().quit(1 if failures else 0)
