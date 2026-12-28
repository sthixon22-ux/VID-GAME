extends Node
## Integration audit of actual loaded areas/stages, not a mockup. This
## verifies resource wiring, actor art, camera framing and save isolation.
## It does not claim GPU pixel rendering in a headless Godot process.
var checks=0
var failures=0
var areas=0
var fights=0
var asset_keys:Dictionary={}
var actor_keys:Dictionary={}
func verify(ok:bool,label:String):
 checks+=1
 if not ok:
  failures+=1
  push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path)
 await settle()
 return get_tree().current_scene
func audit(root:Node,label:String):
 var scenery=0
 var actor_count=0
 for node in root.find_children("*","Sprite3D",true,false):
  var key=str(node.get_meta("retro_asset",""))
  var actor=str(node.get_meta("retro_identity",""))
  if key.is_empty() and actor.is_empty():continue
  verify(node.texture!=null and node.texture.get_width()>1 and node.texture.get_height()>1,label+" actual sprite resource "+node.name)
  verify(node.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,label+" nearest pixels "+node.name)
  if not key.is_empty():
   asset_keys[key]=true
   if node.is_visible_in_tree():scenery+=1
  if not actor.is_empty():
   actor_keys[actor]=true
   if node.is_visible_in_tree():actor_count+=1
   verify(node.frame_coords.x>=0 and node.frame_coords.x<node.hframes and node.frame_coords.y>=0 and node.frame_coords.y<node.vframes,label+" frame valid "+actor)
 return [scenery,actor_count]
func audit_camera(root:Node,label:String):
 var cam=root.get_viewport().get_camera_3d()
 verify(cam!=null and cam.projection==Camera3D.PROJECTION_ORTHOGONAL,label+" fixed orthographic view")
 if cam==null:return
 verify(cam.global_transform.is_finite() and cam.size>0,label+" finite composition")
 if "hero" in root and root.hero is Node3D:
  verify(cam.is_position_in_frustum(root.hero.global_position),label+" hero foot in view")
func run():
 UserSettings.set_option("muted",true)
 State.new_adventure()
 State.create_hero("Classic QA","Paladin",0,0,0,["Ranger","Druid"])
 State.save_game()
 var original=FileAccess.get_file_as_bytes(State.SAVE)
 verify(State.begin_tour(),"Tour isolated")
 var title=await scene("res://scenes/title.tscn")
 var title_art=audit(title,"Title")
 verify(title_art[0]>0 and title_art[1]>=2,"Title uses the actual new scenery and actors")
 audit_camera(title,"Title")
 for b in title.find_children("*","Button",true,false):
  verify(b.get_theme_stylebox("normal") is StyleBoxTexture,"Title button uses authored texture "+b.text)
 var visited={}
 for entry in DeveloperTour.destinations():
  # Different terrain spots in first region share the map, so one loaded
  # audit is enough to verify the full set of world assets for that scene.
  if visited.has(entry[1]):continue
  visited[entry[1]]=true
  verify(DeveloperTour.route(entry[1],entry[2]),"Route "+entry[1])
  var area=await scene(State.travel_scene())
  if "contact_grace" in area:area.contact_grace=99999
  if "grace" in area:area.grace=99999
  var art=audit(area,str(entry[1]))
  verify(art[1]>0,str(entry[1])+" visible original actor art")
  verify(art[0]>0,str(entry[1])+" visible original world art")
  audit_camera(area,str(entry[1]))
  areas+=1
 for entry in DeveloperTour.bosses():
  verify(DeveloperTour.fight(entry),"Boss route "+entry[0])
  var battle=await scene("res://scenes/battle.tscn")
  var art=audit(battle,str(entry[0]))
  verify(art[1]>=2,str(entry[0])+" visible hero and boss art")
  verify(art[0]>0,str(entry[0])+" original battle stage art")
  audit_camera(battle,str(entry[0]))
  for actor in battle.actors.values():
   if not actor.visible:continue
   verify(battle.camera.is_position_in_frustum(actor.global_position),str(entry[0])+" actor foot framed")
  fights+=1
 # Every authored enemy model can be instantiated with visible sprite art.
 var enemies:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
 var fixture=Node3D.new();add_child(fixture)
 for id in enemies:
  var model=Art.actor(str(enemies[id].get("model","Goblin")),State.hero.equipment)
  fixture.add_child(model);await get_tree().process_frame
  var counts=audit(model,id)
  verify(counts[1]>0,id+" registered enemy sprite")
  model.queue_free()
  await get_tree().process_frame
 fixture.queue_free()
 State.end_tour()
 verify(FileAccess.get_file_as_bytes(State.SAVE)==original,"Actual normal save remains byte-identical")
 print("Classic art coverage: %s checks, %s failures; %s areas, %s boss stages, %s world art keys, %s actor identities"%[checks,failures,areas,fights,asset_keys.size(),actor_keys.size()])
 await Sound.stop_all()
 get_tree().quit(1 if failures else 0)
