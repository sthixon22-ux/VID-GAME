extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func load_area(path:String):
 get_tree().change_scene_to_file(path)
 for i in 7:await get_tree().process_frame
 var node=get_tree().current_scene
 if "grace" in node:node.grace=9999
 return node
func run():
 UserSettings.set_option("muted",true)
 State.new_adventure()
 State.create_hero("Polish","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.journey.finished=true
 State.choose_companion("dire_wolf")
 State.hero.campaign.reported=true
 ExpeditionRules.progress(State.hero).cleared.append("sahir")
 for region in ["sahir","kharholt"]:
  State.hero.journey.region=region
  State.remember_position(Vector3(0,0,10))
  var node=await load_area(ExpeditionRules.scene(region))
  check(node.rock_footprints.size()>0,"Visible outdoor boulders retained: "+region)
  for footprint in node.rock_footprints:
   check(not node.walkable(footprint.center),"Solid boulder center blocks traversal")
  for point in node.reserved_terrain_points():
   check(node.walkable(point),"Scenery cannot cover an authored destination")
  var dungeon_id:String=node.info.dungeon
  State.hero.journey.region=dungeon_id
  State.remember_position(Vector3(0,0,3))
  node=await load_area(ExpeditionRules.scene(dungeon_id))
  for i in 3:
   var id=dungeon_id+"_vault_"+str(i)
   var chest:Node3D=node.treasures.chests[id]
   check(RoomLayout.contains(node.cells,chest.position),"Relocated vault lies inside authored room: "+id)
   check(chest.position.distance_to(node.MECHANISMS[i])>4.6,"Puzzle interaction no longer overlaps treasure: "+id)
   check(node.treasures.nearby(node.MECHANISMS[i]).is_empty(),"Approaching puzzle does not open chest: "+id)
   # Approach the western puzzle from the north. Previously the
   # unbounded exit test treated any z>1 as a dungeon exit, even 18 m away.
   node.hero.position=node.MECHANISMS[i]+(Vector3(0,0,1.1) if i==0 else Vector3.ZERO)
   check(node.prompt().contains("mechanism"),"Approaching puzzle shows the correct prompt")
   node.interact()
   check(not node.transitioning and node.puzzle.get_parent().get_parent().visible,"E opens the intended puzzle panel without exiting")
   node.puzzle.get_parent().get_parent().hide()
  check(ExpeditionRules.progress(State.hero).chests.is_empty(),"Checking mechanisms spends or claims no treasure")
 # The opening sanctuary used a similarly brittle infinite z boundary.
 # The visible entrance sign should work on a normal approach from below.
 State.hero.journey.region="dungeon";State.hero.journey.entered=true
 State.remember_position(Vector3(0,0,-1.1))
 var sanctuary=await load_area("res://scenes/dungeon.tscn")
 sanctuary.contact_grace=999
 sanctuary.interact()
 for i in 7:await get_tree().process_frame
 check(get_tree().current_scene.scene_file_path=="res://scenes/world.tscn","Sanctuary entrance accepts a prompt-range approach")
 State.menu_page="companions"
 var record=State.companion_record()
 record.level=3;record.xp=200
 var menu=await load_area("res://scenes/character.tscn")
 var labels:Array=menu.find_children("*","Label",true,false)
 check(labels.any(func(label):return label.text.contains("XP 200/600")),"Companion page displays actual XP threshold")
 check(labels.any(func(label):return label.text.contains("Willowbrook quest complete")),"Companion page presents opening as chapter, not game ending")
 print("Frontier polish checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
