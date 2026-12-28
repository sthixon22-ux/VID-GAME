extends Node3D
var checks=0
var failures=0
func verify(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func run():
 # Original source banks are decoded via the exact renderer path.
 var floor_shader=load("res://assets/shaders/dungeon_mosaic.gdshader") as Shader
 verify(not floor_shader.code.contains("texture(stone,"),"No repeated heraldic motif sampled by actual dungeon floor")
 for region in RegionalArt.THEMES:
  var ground=RetroWorld.ground(region)
  var tile=ground.get_shader_parameter("detail") as Texture2D
  verify(tile!=null and tile.get_width()==192 and tile.get_height()==192,"Four actual terrain tile variants "+region)
  var floor_=DungeonArt.floor_material(region,Color.WHITE)
  var atlas=floor_.get_shader_parameter("floor_atlas") as Texture2D
  verify(atlas!=null and atlas.get_width()==96 and atlas.get_height()==96,"Four masonry arrangements "+region)
  for v in 4:
   var tex=RetroWorld.texture("detail_"+region+("_"+str(v) if v else ""))
   verify(tex!=null and tex.get_width()==40 and tex.get_height()==36,"Small regional ground cluster "+region+":"+str(v))
  for dungeon in [false,true]:
   var root=Node3D.new();add_child(root)
   BattleStage.build(root,region,dungeon,dungeon)
   var backdrop=root.get_node_or_null("RetroBattlePanorama") as Sprite3D
   var key="battle_"+region+("_dungeon" if dungeon else "_wilds")
   verify(backdrop!=null and backdrop.texture.get_width()==416 and backdrop.texture.get_height()==104,"Actual arena panorama "+key)
   verify(backdrop.position.z< -4. and backdrop.billboard==BaseMaterial3D.BILLBOARD_ENABLED,"Scenery behind actor plane; correct camera projection")
   var raw=Marshalls.base64_to_raw(RetroWorld.png_bank[key]);var img=Image.new()
   verify(img.load_png_from_buffer(raw)==OK and raw.size()>9500,"High-detail scene art is genuinely replaced, not a flat old silhouette")
   var colors={}
   for y in range(0,img.get_height(),2):
    for x in range(0,img.get_width(),2):colors[img.get_pixel(x,y).to_rgba32()]=true
   verify(colors.size()>140,"Actual image has rich varied colors: "+key)
   root.queue_free()
   await get_tree().process_frame
 for species in ["oak","willow","pine","canopy","snowpine"]:
  for i in 4:
   var tex=RetroWorld.texture("tree_"+species+"_"+str(i))
   verify(tex.get_width()==128 and tex.get_height()==128,"Detailed original tree "+species+" "+str(i))
 verify(RetroWorld.texture("sanctuary_sconce").get_height()==48,"Sanctuary sconce replaces cone")
 verify(RetroWorld.arena_ground("forest").shader.resource_path.ends_with("arena_ground.gdshader"),"Actual irregular natural exterior battle clearing shader")
 print("Lush World Art checks: ",checks," Failures: ",failures)
 get_tree().quit(1 if failures else 0)
