class_name RetroActorSprite
extends Sprite3D
## Original authored sprite atlases. The native skeleton remains a hidden
## logical rig so hitboxes, mount seats, animation timings and saved state
## are identical; this is the only visible actor surface.
const ROOT="res://assets/retro/actors/"
const CELL=64
const FRAMES=8
const SKIN=["87394f","c76b61","f3a57d","ffd2a0"]
const HAIR=["49273a","76422d","ba7641","f0ad65"]
const CLOTH=["273e5c","395e88","659fcc","b5d9e2"]
const TRIM=["735236","a7854c","e8bd70","fff0ad"]
const LEGS=["343064","4a467b","6b6797","aaa1be"]
const BOOTS=["4b3140","754c48","ae7663","daad89"]
const HANDS=["643754","9b5e77","ce9b9c","f3c7b3"]
const BLADE=["49385d","7169a0","b4aad6","ece5ff"]
const SHIELD=["37445a","556e73","7fada4","d1e5c2"]
const MARK=["825d46","b78940","edcd75","fff6c9"]
static var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"index.json"))
static var atlases:Dictionary={}
static var source_images:Dictionary={}
static var composed:Dictionary={}
var atlas_row=0
var elapsed=0.0
var duration=0.0
var remaining=0.0
var action=""
var moving=false
var running=false
var mounted=false
var defeated=false
var hover=false
var mounted_seat=Vector3.ZERO
var identity=""
var last_direction=0
var ground_shadow:Sprite3D

func _init():
 name="RetroSprite"
 pixel_size=.045
 texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 billboard=BaseMaterial3D.BILLBOARD_ENABLED
 shaded=false
 double_sided=true
 alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 alpha_scissor_threshold=.5
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 # Image-space offset makes the actual pixel foot anchor coincide with
 # the actor origin even when the orthographic camera is steeply tilted.
 centered=true
 offset=Vector2(0,28)
 position=Vector3(0,.04,0)
 hframes=FRAMES
func _ready():
 ground_shadow=Sprite3D.new()
 ground_shadow.name="PixelContactShadow"
 ground_shadow.texture=atlas_texture("actor_shadow")
 ground_shadow.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 ground_shadow.shaded=false
 ground_shadow.pixel_size=.045
 ground_shadow.rotation.x=-PI/2
 ground_shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 # Child tracks the parent transform but remains at the actor's feet;
 # modest alpha avoids in-world blob halos, no additional render targets.
 add_child(ground_shadow)
 ground_shadow.position=Vector3(0,-.022,0)
 refresh_frame()
static func atlas_texture(key:String)->Texture2D:
 if not atlases.has(key):atlases[key]=load(ROOT+key+".png")
 return atlases[key]
static func atlas_image(key:String)->Image:
 if not source_images.has(key):
  var img:Image=atlas_texture(key).get_image()
  img.convert(Image.FORMAT_RGBA8)
  source_images[key]=img
 return source_images[key]
static func section(key:String,row:int)->Image:
 return atlas_image(key).get_region(Rect2i(0,row*CELL*4,CELL*FRAMES,CELL*4))
static func layer(target:Image,key:String,row:int):
 var piece=section(key,row)
 target.blend_rect(piece,Rect2i(Vector2i.ZERO,piece.get_size()),Vector2i.ZERO)
static func colors(map:Dictionary,source:Array,target_color:Color):
 var tones=[target_color.darkened(.54),target_color.darkened(.24),target_color,target_color.lightened(.34)]
 for i in source.size():
  map[Color(source[i]).to_rgba32()>>8]=tones[i].to_rgba32()>>8
static func recolor(im:Image,remap:Dictionary)->Image:
 var bytes=im.get_data()
 for i in range(0,bytes.size(),4):
  if bytes[i+3]==0:continue
  var key=(int(bytes[i])<<16)|(int(bytes[i+1])<<8)|int(bytes[i+2])
  if remap.has(key):
   var shade:int=remap[key]
   bytes[i]=(shade>>16)&255;bytes[i+1]=(shade>>8)&255;bytes[i+2]=shade&255
 return Image.create_from_data(im.get_width(),im.get_height(),false,Image.FORMAT_RGBA8,bytes)
static func gear_color(gear:Dictionary,slot:String,fallback:String)->Color:
 return Color(State.equipment_data.get(str(gear.get(slot,"None")),{}).get("color",fallback))
static func humanoid_texture(gear:Dictionary,appearance:Dictionary,court:String="",horns:bool=false,weapon_hidden:bool=false)->Texture2D:
 var profile=HeroSkinBook.profile(str(appearance.get("class","Paladin")),str(appearance.get("sex","Female")))
 var wardrobe=WardrobeVisual.profile(str(gear.get("Chest","None")))
 var chest_style=str(wardrobe.style)
 if chest_style=="none":chest_style="cloth" if profile.outfit=="peasant" else "leather"
 if not chest_style in ["cloth","leather","plate","robe","coat"]:chest_style="cloth"
 var body_key=chest_style+"_"+str(profile.sex).to_lower()
 var key=JSON.stringify([gear,appearance,court,horns,weapon_hidden])
 if composed.has(key):return composed[key]
 var image=section("humanoids",int(catalog.humanoids[body_key]))
 var helmet_name=str(gear.get("Helmet","None"))
 var helmet_style=str(State.equipment_data.get(helmet_name,{}).get("style",""))
 if helmet_style=="hood" or (helmet_name=="None" and profile.hood):layer(image,"ornaments",int(catalog.ornaments.hood))
 elif helmet_style=="plate":layer(image,"ornaments",int(catalog.ornaments.plate))
 if not court.is_empty():layer(image,"ornaments",int(catalog.ornaments.get(court,catalog.ornaments.aldren)))
 elif horns:layer(image,"ornaments",int(catalog.ornaments.horns))
 if str(gear.get("Accessory","None"))!="None":layer(image,"ornaments",int(catalog.ornaments.accessory))
 var weapon_name=str(gear.get("Weapon","None"))
 var family=str(State.equipment_data.get(weapon_name,{}).get("weapon_type","unarmed"))
 if not weapon_hidden and catalog.weapons.has(family):layer(image,"weapons",int(catalog.weapons[family]))
 if str(gear.get("Shield","None"))!="None" and not GameRules.TWO_HANDED.has(family):layer(image,"ornaments",int(catalog.ornaments.shield))
 var map={}
 var skin_colors=["f3a57d","c98c69","987252"]
 var hair_colors=["76422d","bd9755","a5b9c2"]
 colors(map,SKIN,Color(skin_colors[clampi(int(appearance.get("skin",0)),0,2)]))
 colors(map,HAIR,Color(hair_colors[clampi(int(appearance.get("hair",0)),0,2)]))
 var cloth=Color(profile.cloth) if str(gear.get("Chest","None"))=="None" else Color(wardrobe.color).lerp(Color(profile.cloth),.24)
 match clampi(int(appearance.get("dye",0)),0,2):
  1:cloth=cloth.lerp(Color("99ba7d"),.35)
  2:cloth=cloth.lerp(Color("d08fa8"),.35)
 colors(map,CLOTH,cloth)
 colors(map,TRIM,Color(profile.accent))
 colors(map,LEGS,gear_color(gear,"Pants",profile.dark))
 colors(map,BOOTS,gear_color(gear,"Boots","9a694e"))
 colors(map,HANDS,gear_color(gear,"Gauntlets",skin_colors[clampi(int(appearance.get("skin",0)),0,2)]))
 colors(map,BLADE,gear_color(gear,"Weapon","c6d7e5"))
 colors(map,SHIELD,gear_color(gear,"Shield","92ae82"))
 colors(map,MARK,gear_color(gear,"Accessory",profile.accent))
 var result=ImageTexture.create_from_image(recolor(image,map))
 if composed.size()>=48:composed.erase(composed.keys()[0])
 composed[key]=result
 return result
func use_humanoid(gear:Dictionary,appearance:Dictionary,court:String="",horns:bool=false,weapon_hidden:bool=false):
 texture=humanoid_texture(gear,appearance,court,horns,weapon_hidden)
 atlas_row=0;vframes=4
 identity="hero:"+str(appearance.get("class","Paladin"))
 set_meta("retro_identity",identity)
 refresh_frame()
func use_creature(id:String):
 var row:Array=catalog.creatures.get(id,catalog.creatures.get("intro_wolf"))
 texture=atlas_texture(str(row[0]))
 atlas_row=int(row[1]);vframes=texture.get_height()/(CELL)
 identity=id
 hover=id.contains("Wisp") or id in ["Frostling","MemoryEcho","OathEcho","OathboundSpecter","AshFiend","AshHerald","GateRaider","TetherGuard"]
 set_meta("retro_identity",identity)
 refresh_frame()
func locomotion(active:bool,sprint_:bool=false):
 moving=active;running=sprint_
func mount_pose(active:bool,seat:Vector3=Vector3.ZERO):
 mounted=active;mounted_seat=seat
 if is_instance_valid(ground_shadow):ground_shadow.visible=not mounted
func start_action(label:String,seconds:float):
 action=label
 duration=maxf(.1,seconds);remaining=duration
 if label=="Defeat":defeated=true
func react(seconds:float):
 if not defeated:start_action("Hit",seconds)
func direction()->int:
 var host=get_parent() as Node3D
 if host==null or not host.is_inside_tree():return 0
 var forward=-host.global_basis.z;forward.y=0
 # In overhead villages a stationary resident faces the road, then turns
 # to greet a nearby hero. Only the rendered facing changes; encounter
 # awareness, combat rotations, and player movement still use the rig.
 var scene=get_tree().current_scene
 if identity.begins_with("hero:") and not moving and remaining<=0 and is_instance_valid(scene) and "hero" in scene and is_instance_valid(scene.hero) and scene.hero is Node3D and scene.hero!=host and scene.get_viewport()==get_viewport():
  var toward=scene.hero.global_position-host.global_position
  toward.y=0
  forward=toward.normalized() if toward.length()>.10 and toward.length()<4.2 else Vector3.BACK
 if forward.length_squared()<.001:return last_direction
 forward=forward.normalized()
 var cam=get_viewport().get_camera_3d()
 var camera_south=Vector3.BACK
 var right=Vector3.RIGHT
 if cam:
  camera_south=cam.global_basis.z;camera_south.y=0
  right=cam.global_basis.x;right.y=0
 if camera_south.length_squared()<.001:camera_south=Vector3.BACK
 if right.length_squared()<.001:right=Vector3.RIGHT
 var front=forward.dot(camera_south.normalized());var lateral=forward.dot(right.normalized())
 if absf(lateral)>absf(front):return 1 if lateral>0 else 3
 return 0 if front>0 else 2
func refresh_frame():
 if texture==null:return
 last_direction=direction()
 var pose=0
 if defeated:pose=6
 elif mounted:pose=7
 elif remaining>0:
  pose=5 if action=="Hit" else (3 if remaining/duration>.58 else 4 if remaining/duration>.15 else 0)
 elif moving:pose=1+int(elapsed*(12.0 if running else 7.0))%2
 elif hover:pose=1 if int(elapsed*2.5)%2==0 else 0
 frame_coords=Vector2i(pose,atlas_row*4+last_direction)
func _process(delta:float):
 elapsed+=delta
 remaining=maxf(0,remaining-delta)
 if mounted:position=mounted_seat-Vector3(0,.38,0)
 else:position=Vector3(0,.04+(sin(elapsed*3.0)*.04 if hover else 0.0),0)
 if is_instance_valid(ground_shadow):ground_shadow.position.y=.018-position.y
 refresh_frame()
static func item_texture(item_name:String)->Texture2D:
 var data:Dictionary=State.equipment_data.get(item_name,{})
 var kind=str(data.get("weapon_type",""))
 var key="icon:"+item_name
 if composed.has(key):return composed[key]
 var img:Image
 if catalog.weapons.has(kind):
  img=atlas_image("weapon_icons").get_region(Rect2i(int(catalog.weapons[kind])*CELL,0,CELL,CELL))
  var map={}
  colors(map,BLADE,gear_color({"Weapon":item_name},"Weapon","d4e4ed"))
  img=recolor(img,map)
 else:
  var item_kind=str(data.get("slot",item_name))
  var item_index=int(catalog.items.get(item_kind,catalog.items.Accessory))
  img=atlas_image("gear_icons").get_region(Rect2i(item_index*CELL,0,CELL,CELL))
  var map={}
  var color=Color(data.get("color",InventoryBook.data.get(item_name,{}).get("color","c7bd88")))
  colors(map,BLADE,color)
  img=recolor(img,map)
 var used=img.get_used_rect()
 if used.size.x>0 and used.size.y>0:img=img.get_region(used.grow(2).intersection(Rect2i(Vector2i.ZERO,img.get_size())))
 var result=ImageTexture.create_from_image(img)
 if composed.size()>=48:composed.erase(composed.keys()[0])
 composed[key]=result
 return result
