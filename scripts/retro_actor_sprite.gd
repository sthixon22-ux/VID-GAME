class_name RetroActorSprite
extends Sprite3D
## Original authored sprite atlases. The native skeleton remains a hidden
## logical rig so hitboxes, mount seats, animation timings and saved state
## are identical; this is the only visible actor surface.
const ROOT="res://assets/retro/actors/"
const CELL=64
const LIVING_CELL=96
const FRAMES=8
const SKIN=["87394f","c76b61","f3a57d","ffd2a0"]
const DETAIL_SKIN=["96522b","b47443","d99965","efb980","ffd29d","ffe5bc"]
const DETAIL_HAIR=["24126f","35208a","4b33ab","6553c8","8270df","aaa0f1"]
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
var living=false
var art_cell=64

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
 if piece.get_size()!=target.get_size():piece.resize(target.get_width(),target.get_height(),Image.INTERPOLATE_NEAREST)
 target.blend_rect(piece,Rect2i(Vector2i.ZERO,piece.get_size()),Vector2i.ZERO)
static func layer_named(target:Image,kind:String,item:String)->bool:
 var known:Dictionary=catalog.get(kind,{})
 if not known.has(item):return false
 var entry:Array=known[item]
 layer(target,str(entry[0]),int(entry[1]))
 return true
static func color_detail(map:Dictionary,source:Array,target_color:Color):
 var tones=[target_color.darkened(.73),target_color.darkened(.49),target_color.darkened(.26),target_color,target_color.lightened(.23),target_color.lightened(.48)]
 for i in source.size():map[Color(source[i]).to_rgba32()>>8]=tones[i].to_rgba32()>>8
static func insert_detailed_head(image:Image,sex_:String)->Image:
 var heads:Dictionary=catalog.get("detailed_heads",{})
 if not heads.has(sex_):return image
 # Remove only the legacy head, keeping torso/shoulder edge pixels and the
 # fallen character frame. Actual high-detail chibi art is a separate layer,
 # so a chosen hair/skin tone and hood/helmet are applied independently.
 var head_palette={}
 for hue in SKIN+HAIR:head_palette[Color(hue).to_rgba32()>>8]=true
 var ink=Color("27233b").to_rgba32()>>8
 for di in 4:
  for frame in FRAMES:
   if frame==6:continue
   image.fill_rect(Rect2i(frame*CELL,di*CELL,CELL,31),Color.TRANSPARENT)
   var f=1 if di==1 else -1 if di==3 else 0
   var fr=0 if frame==7 else frame
   var center=32+int([0,0,0,-1,2,-2][fr])*f+2*f
   for y in range(31,41):
    for x in range(center-13,center+14):
     var px=image.get_pixel(frame*CELL+x,di*CELL+y)
     var code=px.to_rgba32()>>8
     if head_palette.has(code) or (code==ink and y<=36):
      image.set_pixel(frame*CELL+x,di*CELL+y,Color.TRANSPARENT)
 image.resize(LIVING_CELL*FRAMES,LIVING_CELL*4,Image.INTERPOLATE_NEAREST)
 var row=int(heads[sex_])
 var new_head=atlas_image("detailed_heads").get_region(Rect2i(0,row*LIVING_CELL*4,LIVING_CELL*FRAMES,LIVING_CELL*4))
 image.blend_rect(new_head,Rect2i(Vector2i.ZERO,new_head.get_size()),Vector2i.ZERO)
 return image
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
 if HumanArt.available():return HumanArt.texture_for(gear,appearance,court,horns,weapon_hidden)
 var profile=HeroSkinBook.profile(str(appearance.get("class","Paladin")),str(appearance.get("sex","Female")))
 var wardrobe=WardrobeVisual.profile(str(gear.get("Chest","None")))
 var chest_style=str(wardrobe.style)
 if chest_style=="none":chest_style="cloth" if profile.outfit=="peasant" else "leather"
 if not chest_style in ["cloth","leather","plate","robe","coat"]:chest_style="cloth"
 var body_key=chest_style+"_"+str(profile.sex).to_lower()
 var key=JSON.stringify([gear,appearance,court,horns,weapon_hidden])
 if composed.has(key):return composed[key]
 var image=section("humanoids",int(catalog.humanoids[body_key]))
 image=insert_detailed_head(image,str(profile.sex).to_lower())
 var chest_name=str(gear.get("Chest","None"))
 layer_named(image,"named_armor",chest_name)
 for slot in ["Pants","Boots","Gauntlets"]:layer_named(image,"named_wearables",str(gear.get(slot,"None")))
 var helmet_name=str(gear.get("Helmet","None"))
 var helmet_style=str(State.equipment_data.get(helmet_name,{}).get("style",""))
 if helmet_style=="hood" or (helmet_name=="None" and profile.hood):layer(image,"ornaments",int(catalog.ornaments.hood))
 elif helmet_style=="plate":layer(image,"ornaments",int(catalog.ornaments.plate))
 if not court.is_empty():layer(image,"ornaments",int(catalog.ornaments.get(court,catalog.ornaments.aldren)))
 elif horns:layer(image,"ornaments",int(catalog.ornaments.horns))
 if str(gear.get("Accessory","None"))!="None" and not layer_named(image,"named_wearables",str(gear.get("Accessory"))):layer(image,"ornaments",int(catalog.ornaments.accessory))
 var weapon_name=str(gear.get("Weapon","None"))
 var family=str(State.equipment_data.get(weapon_name,{}).get("weapon_type","unarmed"))
 if not weapon_hidden and catalog.weapons.has(family):
  if not layer_named(image,"named_weapons",weapon_name):layer(image,"weapons",int(catalog.weapons[family]))
 if str(gear.get("Shield","None"))!="None" and not GameRules.TWO_HANDED.has(family):
  if not layer_named(image,"named_wearables",str(gear.get("Shield"))):layer(image,"ornaments",int(catalog.ornaments.shield))
 var map={}
 var skin_colors=["f3a57d","c98c69","987252"]
 var hair_colors=["76422d","bd9755","a5b9c2"]
 colors(map,SKIN,Color(skin_colors[clampi(int(appearance.get("skin",0)),0,2)]))
 colors(map,HAIR,Color(hair_colors[clampi(int(appearance.get("hair",0)),0,2)]))
 color_detail(map,DETAIL_HAIR,Color(hair_colors[clampi(int(appearance.get("hair",0)),0,2)]))
 color_detail(map,DETAIL_SKIN,Color(skin_colors[clampi(int(appearance.get("skin",0)),0,2)]))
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
 living=false;art_cell=texture.get_height()/4
 pixel_size=2.88/float(art_cell);offset=Vector2(0,float(art_cell)*.4375)
 atlas_row=0;vframes=4
 if is_instance_valid(ground_shadow):ground_shadow.scale=Vector3(.84,.72,1.0)
 identity="hero:"+str(appearance.get("class","Paladin"))
 set_meta("retro_identity",identity)
 refresh_frame()
func use_creature(id:String):
 var source:Dictionary=catalog.get("living_creatures",{})
 var row:Array=source.get(id,[])
 living=not row.is_empty()
 if not living:row=catalog.creatures.get(id,catalog.creatures.get("intro_wolf"))
 art_cell=LIVING_CELL if living else CELL
 pixel_size=float(row[2]) if living else .045
 offset=Vector2(0,42 if living else 28)
 texture=atlas_texture(str(row[0]))
 atlas_row=int(row[1]);vframes=texture.get_height()/art_cell
 identity=id
 hover=id.contains("Wisp") or id in ["Frostling","MemoryEcho","OathEcho","OathboundSpecter","AshFiend","AshHerald","GateRaider","TetherGuard","VoidWatcher"]
 if is_instance_valid(ground_shadow):
  var ratio=clampf(pixel_size/.024,.65,1.65) if living else 1.0
  ground_shadow.scale=Vector3(ratio,ratio,1.0)
 set_meta("retro_identity",identity)
 set_meta("detailed_sprite",living)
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
func revive():
 defeated=false;action="";remaining=0.0;duration=0.0
 moving=false;running=false
 refresh_frame()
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
 elif moving:
  if living:
   # One stride cycle: weight transfer, neutral, opposite foot, neutral.
   var stride=[1,0,2,0]
   pose=stride[int(elapsed*(12.0 if running else 8.0))%4]
  else:pose=1+int(elapsed*(12.0 if running else 7.0))%2
 elif living:pose=7 if int(elapsed*(2.6 if hover else 1.8))%2==0 else 0
 elif hover:pose=1 if int(elapsed*2.5)%2==0 else 0
 frame_coords=Vector2i(pose,atlas_row*4+last_direction)
func _process(delta:float):
 elapsed+=delta
 remaining=maxf(0,remaining-delta)
 if mounted:position=mounted_seat-Vector3(0,.38,0)
 else:
  var drift=.0 if defeated else (sin(elapsed*3.0)*.11+.19 if hover and living else sin(elapsed*3.0)*.04 if hover else 0.)
  position=Vector3(0,.04+drift,0)
 if is_instance_valid(ground_shadow):
  ground_shadow.position.y=.018-position.y
  if living:
   var ratio=clampf(pixel_size/.024,.65,1.65)
   ground_shadow.scale=Vector3(ratio*1.3 if defeated else ratio,ratio*.62 if defeated else ratio,1.0)
 refresh_frame()
static func item_texture(item_name:String)->Texture2D:
 if HumanArt.available() and HumanArt.has_icon(item_name):return HumanArt.icon_for(item_name)
 var data:Dictionary=State.equipment_data.get(item_name,{})
 var kind=str(data.get("weapon_type",""))
 var key="icon:"+item_name
 if composed.has(key):return composed[key]
 var img:Image
 var named_icons:Dictionary=catalog.get("named_weapon_icons",{})
 if named_icons.has(item_name):
  var item_index=int(named_icons[item_name])
  img=atlas_image("named_weapon_icons").get_region(Rect2i((item_index%10)*CELL,(item_index/10)*CELL,CELL,CELL))
 elif catalog.weapons.has(kind):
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
