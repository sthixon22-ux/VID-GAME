extends Node3D
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func run():
 UserSettings.set_option("muted",true)
 State.new_adventure()
 State.create_hero("Retro test","Ranger",0,0,0,["Druid","Paladin"])
 var all_bank_keys=[]
 # Load real compressed source art through the same runtime helper as towns.
 for prefix in ["bank_","battle_bank_"]:
  for i in 32:
   var path="res://assets/retro/world/"+prefix+("%02d.json" % i)
   if not FileAccess.file_exists(path):break
   var data=JSON.parse_string(FileAccess.get_file_as_string(path))
   if data is Dictionary:all_bank_keys.append_array(data.keys())
 check(all_bank_keys.size()>=260,"Original source assets cover region tiles and props")
 for key in all_bank_keys:
  var tex=RetroWorld.texture(key)
  check(tex!=null and tex.get_width()>10 and tex.get_height()>10,"Decode complete source artwork: "+key)
 var old=RetroWorld.texture("tree_oak_0")
 check(old==RetroWorld.texture("tree_oak_0"),"One cached texture reused for recurring foliage")
 var fixture=Node3D.new();add_child(fixture)
 var s=RetroWorld.sprite(fixture,"house_forest_weapons_0",Vector3(0,0,1.72),4.92)
 check(s.billboard==BaseMaterial3D.BILLBOARD_ENABLED and s.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,"Actual nearest-filtered billboard")
 check(s.alpha_cut==SpriteBase3D.ALPHA_CUT_DISCARD and not s.shaded,"Painted cutout uses opaque depth-tested pixel edges")
 check(absf(s.position.z-1.72)<.001,"Front door art anchored on physical door")
 var floor_=RetroWorld.ground_sprite(fixture,"plaza_forest",Vector3(0,.07,0),6,6)
 check(floor_.axis==Vector3.AXIS_Y and floor_.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,"Traversable floor medallion drawn on ground")
 await get_tree().process_frame
 # A billboard's conservative AABB expands about all three axes.
 # Inspect the actual unrotated quad to verify the authored foot origin.
 s.billboard=BaseMaterial3D.BILLBOARD_DISABLED
 await get_tree().process_frame
 print("SPRITE_AABB ",s.get_aabb()," GROUND_AABB ",floor_.get_aabb())
 check(s.get_aabb().position.y>=-.01,"Billboard quad anchored at its feet rather than half below ground")
 s.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 for region in RegionalArt.THEMES:
  var house=RegionalArt.house(fixture,Vector3(10,0,0),region,"weapons")
  var front=house.find_child("Door_1_Flat",true,false)
  check(front is Sprite3D and front.position.z>1.6,"Regional visible pixel door: "+region)
  var ground=RetroWorld.ground(region)
  check(ground==RetroWorld.ground(region),"Regional terrain material cached: "+region)
  var dungeon=DungeonArt.floor_material(region,Color.WHITE)
  check(dungeon.get_shader_parameter("stone").get_width()==48,"Regional hand-painted dungeon tile: "+region)
  for underground in [false,true]:
   var stage=Node3D.new();add_child(stage)
   BattleStage.build(stage,region,underground,underground)
   var backdrop=stage.get_node_or_null("RetroBattlePanorama") as Sprite3D
   check(backdrop!=null and backdrop.texture.get_width()==416 and backdrop.texture.get_height()==104,"Composed battle picture: "+region+":"+str(underground))
   check(backdrop.position.z< -4 and backdrop.billboard==BaseMaterial3D.BILLBOARD_ENABLED,"Backdrop safely behind party and enemy")
   check(stage.has_meta("regional_battle_stage"),"Stage metadata preserved")
   stage.queue_free()
   await get_tree().process_frame
 fixture.queue_free()
 await get_tree().process_frame
 print("Retro world art checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
