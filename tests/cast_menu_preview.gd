extends Node
## Screen-specific regression: inspect the same equipped hero the player
## photographed, through the real equipment scene (not a design mockup).
var checks=0
var failures=0
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func settle():
 for i in 8:await get_tree().process_frame
func run():
 UserSettings.set_option("muted",true)
 State.new_adventure()
 State.create_hero("Armor preview QA","Paladin",1,0,0,["Ranger","Warrior"],"Male")
 var old:Dictionary=State.hero.equipment.duplicate(true)
 # Visual fixtures only in the isolated QA save; no live player save affected.
 var named={"Weapon":"Dragonbone Greatsword","Shield":"None","Helmet":"Steel Helm","Chest":"Knight’s Harness","Gauntlets":"None","Pants":"Steel Greaves","Boots":"Steel Sabatons","Accessory":"Sunstone Pendant"}
 for slot in named:
  check(named[slot]=="None" or State.equipment_data.has(named[slot]),"Player's pictured item exists: "+named[slot])
  State.hero.equipment[slot]=named[slot]
 State.menu_page="equipment"
 get_tree().change_scene_to_file("res://scenes/character.tscn")
 await settle()
 var menu=get_tree().current_scene
 check(menu.scene_file_path=="res://scenes/character.tscn" and menu.page=="equipment","Real equipment page loaded")
 var actor=menu.preview_actor
 check(actor is HeroVisual and actor.retro_sprite!=null and not actor.body.visible,"Actual visible layered hero sprite, hidden logical rig")
 var sp:RetroActorSprite=actor.retro_sprite
 var image:Image=sp.texture.get_image()
 var cell:int=sp.art_cell
 check(cell>=96 and image.get_width()==cell*sp.hframes and image.get_height()==cell*sp.vframes,"Consistent detailed sprite cell size")
 var camera:Camera3D=menu.preview.get_camera_3d()
 check(is_instance_valid(camera) and camera.global_transform.is_finite(),"Real equipment preview camera")
 var directions={}
 for heading in [0.,PI*.5,PI,-PI*.5]:
  menu.model_yaw=heading
  actor.rotation.y=heading
  sp.refresh_frame()
  directions[sp.last_direction]=true
  var frame=image.get_region(Rect2i(sp.frame_coords.x*cell,sp.frame_coords.y*cell,cell,cell))
  var used=frame.get_used_rect()
  check(used.size.y>cell*.55 and used.end.y<=cell,"Complete visible full-body silhouette direction "+str(sp.last_direction))
  # Test the actual art's opaque bounding corners, not the invisible 3D rig.
  var center=Vector2(cell*.5,cell*.5)+Vector2(-sp.offset.x,sp.offset.y)
  for x in [used.position.x,used.end.x]:
   for y in [used.position.y,used.end.y]:
    var point=sp.global_position+camera.global_basis.x*(float(x)-center.x)*sp.pixel_size+camera.global_basis.y*(center.y-float(y))*sp.pixel_size
    check(camera.is_position_in_frustum(point),"Equipment sprite corner fits preview")
 check(directions.size()==4,"All four menu rotation directions")
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--write-preview="):
   var dir=arg.trim_prefix("--write-preview=")
   DirAccess.make_dir_recursive_absolute(dir)
   image.save_png(dir.path_join("pictured_equipment_atlas.png"))
 # Remove the equipment in the same menu; expected source changes.
 State.hero.equipment=old
 menu.show_page("equipment")
 await settle()
 var plain:RetroActorSprite=menu.preview_actor.retro_sprite
 check(plain.texture.get_image().get_data()!=image.get_data(),"Changing gear changes actual preview artwork")
 print("Cast menu checks: %s failures %s"%[checks,failures])
 await Sound.stop_all()
 get_tree().quit(1 if failures else 0)
