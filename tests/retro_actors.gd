extends Node3D
var checks=0
var failures=0
func _ready():call_deferred("run")
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error(label)
func run():
 State.reset()
 var camera=Camera3D.new();add_child(camera)
 camera.position=Vector3(0,8,6);camera.look_at(Vector3.ZERO);camera.current=true
 var gear={"Weapon":"Iron Sword","Chest":"Leather Vest","Shield":"Oak Shield","Helmet":"Ranger Hood"}
 var hero=HeroVisual.new(gear,{"class":"Ranger","sex":"Female","skin":1,"hair":2,"dye":2})
 add_child(hero)
 await get_tree().process_frame
 var sprite=hero.retro_sprite
 # Billboard bounds are an intentionally inflated cube; disable billboard
 # for the geometric feet-anchor check, then restore before animation.
 sprite.billboard=BaseMaterial3D.BILLBOARD_DISABLED
 await get_tree().process_frame
 await get_tree().process_frame
 print("Sprite local AABB: ",sprite.get_aabb()," offset ",sprite.offset)
 check(absf(sprite.get_aabb().position.y+.18)<.02 and sprite.get_aabb().end.y>2.6,"foot-anchored atlas geometry")
 sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 check(sprite.texture!=null and sprite.vframes==4 and sprite.hframes==8 and not hero.body.visible,"Original humanoid sprite is the visible art")
 for heading in [0,PI/2,PI,-PI/2]:
  hero.rotation.y=heading;sprite.refresh_frame()
  check(sprite.last_direction in [0,1,2,3],"Directional pose")
  print("heading ",heading," -> ",sprite.last_direction)
 hero.rotation.y=PI
 hero.motion(true)
 sprite.refresh_frame()
 check(sprite.frame_coords.x in [1,2],"Walk sprite frames")
 hero.play_action("Attack")
 sprite.refresh_frame();check(sprite.frame_coords.x==3,"Wind-up frame")
 sprite.remaining=.1;sprite.duration=1;sprite.refresh_frame()
 check(sprite.frame_coords.x==0,"Action settles into idle frame")
 hero.play_reaction();sprite.refresh_frame();check(sprite.frame_coords.x==5,"Reaction frame")
 hero.set_mounted_visual(true);sprite.refresh_frame();check(sprite.frame_coords.x==7,"Seated mount sprite")
 hero.set_mounted_visual(false)
 hero.play_action("Defeat");sprite.refresh_frame();check(sprite.frame_coords.x==6,"Defeat pose remains locked")
 hero.queue_free()
 for class_ in State.classes:
  var actor=HeroVisual.new({"Weapon":"None","Chest":"None"},{"class":class_,"sex":"Male"})
  add_child(actor)
  check(actor.retro_sprite.texture!=null and not actor.body.visible,"Class sprite visible: "+class_)
  actor.queue_free()
 var models=JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
 var seen={}
 for id in models:
  var enemy=Art.actor(str(models[id].model));add_child(enemy)
  var art=enemy.find_child("RetroSprite",true,false) as RetroActorSprite
  check(art!=null and art.texture!=null and art.visible,"Enemy sprite: "+id)
  if art!=null:
   var src=enemy.native if enemy is MarshCreature or enemy is FrontierCreature else enemy
   check(not src.body.visible,"Legacy body hidden: "+id)
   if art.identity.begins_with("hero:"):check(enemy is HeroVisual,"Royal court art uses hero gear")
   else:
    check(not seen.has(art.identity),"Unique atlas identity "+art.identity)
    seen[art.identity]=true
  enemy.queue_free()
 for id in State.companions.keys()+["intro_wolf"]:
  var pet=CompanionVisual.build(id);add_child(pet)
  check(pet.retro_sprite.identity==id and not pet.body.visible,"Companion sprite: "+id)
  pet.queue_free()
 for item in State.equipment_data:
  var e=State.equipment_data[item]
  var icon=RetroActorSprite.item_texture(item)
  check(icon!=null and icon.get_width()>1 and icon.get_height()>1,"Item artwork: "+item)
 for id in InventoryBook.data:
  var icon=RetroActorSprite.item_texture(id)
  check(icon!=null and icon.get_width()>1 and icon.get_height()>1,"Supply artwork: "+id)
 await get_tree().process_frame
 print("Retro actor checks: %s Failures: %s"%[checks,failures])
 get_tree().quit(1 if failures else 0)
