class_name HumanArt
extends RefCounted
## Original high-detail raster humans. Every chest is separately painted
## front/right/back/left; physical gear is fitted to the actual source
## body's head, wrist and foot landmarks. No creature assets are altered.
const ROOT="res://assets/retro/humans/"
const CELL=128
const FRAMES=8
const FLOOR=120
static var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"index.json"))
static var banks:Dictionary={}
static var textures:Dictionary={}
static var icons:Dictionary={}
static func available()->bool:
 return not catalog.get("bodies",{}).is_empty()
static func bank(key:String)->Image:
 if not banks.has(key):
  var texture:Texture2D=load(ROOT+key+".png")
  var image=texture.get_image();image.convert(Image.FORMAT_RGBA8);banks[key]=image
 return banks[key]
static func cell(entry:Array,di:int)->Image:
 return bank(str(entry[0])).get_region(Rect2i(di*CELL,int(entry[1])*CELL,CELL,CELL))
static func vector(a:Array)->Vector2i:return Vector2i(int(a[0]),int(a[1]))
static func rect(a:Array)->Rect2i:return Rect2i(int(a[0]),int(a[1]),int(a[2]),int(a[3]))
static func blank()->Image:
 return Image.create_empty(CELL,CELL,false,Image.FORMAT_RGBA8)
static func blend(target:Image,piece:Image,at:Vector2i):
 # Godot blend_rect's destination must be in range. Clip transparently
 # when a long polearm reaches the edge of its sprite cell.
 var dest=Rect2i(at,piece.get_size()).intersection(Rect2i(Vector2i.ZERO,target.get_size()))
 if dest.size.x<=0 or dest.size.y<=0:return
 var source=Rect2i(dest.position-at,dest.size)
 target.blend_rect(piece,source,dest.position)
static func crop(image:Image)->Image:
 var used=image.get_used_rect()
 return image.get_region(used) if used.has_area() else image
static func fit(image:Image,size:Vector2i,keep_aspect:bool=false)->Image:
 var result=crop(image)
 var w=maxi(1,size.x);var h=maxi(1,size.y)
 if keep_aspect:
  var ratio=minf(float(w)/maxi(1,result.get_width()),float(h)/maxi(1,result.get_height()))
  w=maxi(1,roundi(result.get_width()*ratio));h=maxi(1,roundi(result.get_height()*ratio))
 result.resize(w,h,Image.INTERPOLATE_NEAREST)
 return result
static func layer_rect(target:Image,piece:Image,r:Rect2i,keep_aspect:bool=false):
 var shaped=fit(piece,r.size,keep_aspect)
 var at=r.position+Vector2i((r.size.x-shaped.get_width())/2,r.size.y-shaped.get_height())
 blend(target,shaped,at)
static func shades(source:Array,tone:Color,out:Dictionary):
 var colors=[tone.darkened(.79),tone.darkened(.64),tone.darkened(.46),tone.darkened(.25),tone,tone.lightened(.19),tone.lightened(.37),tone.lightened(.56)]
 for i in source.size():out[Color(str(source[i])).to_rgba32()>>8]=colors[i].to_rgba32()>>8
static func recolored(base:Image,appearance:Dictionary,profile:Dictionary,chest:String,helmeted:bool)->Image:
 var map={}
 var skin_colors=["f3b58b","c58c65","956f56"]
 var hair_colors=["704326","b39151","99aeb8"]
 shades(catalog.skin_tags,Color(skin_colors[clampi(int(appearance.get("skin",0)),0,2)]),map)
 shades(catalog.hair_tags,Color(hair_colors[clampi(int(appearance.get("hair",0)),0,2)]),map)
 var cloth=Color(str(profile.get("cloth","536780")))
 var dye=clampi(int(appearance.get("dye",0)),0,2)
 var dye_color=Color("90ad83") if dye==1 else Color("c28ca8")
 if dye!=0:cloth=cloth.lerp(dye_color,.32)
 shades(catalog.cloth_tags,cloth,map)
 var hair_tags={}
 if helmeted:
  for code in catalog.hair_tags:hair_tags[Color(str(code)).to_rgba32()>>8]=true
 var bytes=base.get_data()
 for i in range(0,bytes.size(),4):
  if bytes[i+3]==0:continue
  var code=(int(bytes[i])<<16)|(int(bytes[i+1])<<8)|int(bytes[i+2])
  # Headgear naturally hides the hair under it. Keep the full face visible
  # through the generated transparent visor/hood opening.
  if helmeted and hair_tags.has(code):
   bytes[i+3]=0;continue
  if map.has(code):
   var changed:int=map[code]
   bytes[i]=(changed>>16)&255;bytes[i+1]=(changed>>8)&255;bytes[i+2]=changed&255
  elif dye!=0 and chest!="None":
   var py=int(i/4)/CELL
   if py>34 and py<105 and maxi(int(bytes[i]),maxi(int(bytes[i+1]),int(bytes[i+2])))-mini(int(bytes[i]),mini(int(bytes[i+1]),int(bytes[i+2])))>23:
    bytes[i]=roundi(lerpf(bytes[i],dye_color.r*255.,.12))
    bytes[i+1]=roundi(lerpf(bytes[i+1],dye_color.g*255.,.12))
    bytes[i+2]=roundi(lerpf(bytes[i+2],dye_color.b*255.,.12))
 return Image.create_from_data(CELL,CELL,false,Image.FORMAT_RGBA8,bytes)
static func wearable(name:String,di:int)->Image:
 var item:Array=catalog.wearables.get(name,[])
 if item.is_empty():return blank()
 return cell(item,int(item[2]) if item.size()>2 else di)
static func tone_piece(image:Image,tone:Color,amount:float)->Image:
 var bytes=image.get_data()
 for i in range(0,bytes.size(),4):
  if bytes[i+3]==0:continue
  var value=maxf(float(bytes[i]),maxf(float(bytes[i+1]),float(bytes[i+2])))/255.
  bytes[i]=roundi(lerpf(bytes[i],tone.r*value*255.,amount))
  bytes[i+1]=roundi(lerpf(bytes[i+1],tone.g*value*255.,amount))
  bytes[i+2]=roundi(lerpf(bytes[i+2],tone.b*value*255.,amount))
 return Image.create_from_data(image.get_width(),image.get_height(),false,Image.FORMAT_RGBA8,bytes)
static func equip_body(base:Image,gear:Dictionary,meta:Dictionary,di:int,helmet:String,court:String,horns:bool)->Image:
 var output=base.duplicate()
 var head=rect(meta.head);var feet=rect(meta.feet);var calves=rect(meta.greaves)
 var pants=str(gear.get("Pants","None"));var boots=str(gear.get("Boots","None"))
 var chest=str(gear.get("Chest","None"))
 var feet_parts:Array=meta.get("foot_parts",[meta.feet])
 if pants!="None" and catalog.wearables.has(pants):
  # The actual shin plates follow each separated boot's anatomical center;
  # a cape's frayed silhouette never determines the plate's width.
  var covering=di==2 and (chest.contains("Robe") or chest.contains("Mantle") or chest.contains("Vestments") or chest.contains("Coat") or chest=="Stormcloak")
  var pair=crop(wearable(pants,di))
  if pants=="Ranger Trousers":pair=tone_piece(pair,Color("536c50"),.34)
  var side_view=di in [1,3]
  for i in feet_parts.size():
   var foot=rect(feet_parts[i]);var piece=pair
   if not side_view:
    var half=maxi(1,pair.get_width()/2)
    piece=pair.get_region(Rect2i(mini(i,1)*half,0,half,pair.get_height()))
   var width=clampi(foot.size.x+1,7,15)
   var height=7 if covering else 21
   var region=Rect2i(foot.get_center().x-width/2,FLOOR-11-height,width,height)
   layer_rect(output,piece,region)
 if boots!="None" and catalog.wearables.has(boots):
  var pair=crop(wearable(boots,di));var side_view=di in [1,3]
  for i in feet_parts.size():
   var foot=rect(feet_parts[i]);var shoe=pair
   if not side_view:
    var half=maxi(1,pair.get_width()/2)
    shoe=pair.get_region(Rect2i(mini(i,1)*half,0,half,pair.get_height()))
   var width=clampi(foot.size.x+2,7,17);var height=11
   # Real shoe has its sole at the actual actor floor anchor.
   layer_rect(output,shoe,Rect2i(foot.get_center().x-width/2,FLOOR-height,width,height))
 var gloves=str(gear.get("Gauntlets","None"))
 if gloves!="None" and catalog.wearables.has(gloves):
  var pair=crop(wearable(gloves,di))
  for hand_index in 2:
   var anchor=vector(meta.hands[hand_index])
   var half=pair.get_width()/2
   var glove=pair.get_region(Rect2i(hand_index*half,0,half,pair.get_height()))
   var glove_size=Vector2i(8,13 if gloves=="Steel Gauntlets" else 10)
   layer_rect(output,glove,Rect2i(anchor-Vector2i(4,glove_size.y-3),glove_size),true)
 if helmet!="None" and catalog.wearables.has(helmet):
  var hood=helmet=="Ranger Hood"
  var region=Rect2i(head.position-Vector2i(1,2),head.size+Vector2i(2,3 if not hood else 4))
  layer_rect(output,wearable(helmet,di),region)
 if not court.is_empty():
  var crown=wearable("Royal Crown",0)
  if court=="vaelor":crown=tone_piece(crown,Color("8b384e"),.48)
  layer_rect(output,crown,Rect2i(head.position+Vector2i(-1,-5),Vector2i(head.size.x+2,9)),true)
 elif horns:
  # Rare demonic fallback only. Narrow shaded horns follow the real head.
  for side in [-1,1]:
   var x=head.get_center().x+side*(head.size.x/2-1);var y=head.position.y+1
   for h in 5:
    var d=side*maxi(0,2-h/2)
    if x+d>=0 and x+d<CELL and y-h>=0:output.set_pixel(x+d,y-h,Color("927065"))
 var accessory=str(gear.get("Accessory","None"))
 if accessory!="None" and di!=2:
  var source=accessory if catalog.wearables.has(accessory) else ("Moonleaf Charm" if str(State.equipment_data.get(accessory,{}).get("style",""))=="leaf" else "Sunstone Pendant")
  var charm=wearable(source,0)
  if source!=accessory:charm=tone_piece(charm,Color(str(State.equipment_data.get(accessory,{}).get("color","b8c4c3"))),.40)
  var at=Vector2i(head.get_center().x-4,head.end.y+2)
  layer_rect(output,charm,Rect2i(at,Vector2i(9,11)),true)
 return output
static func held_weapon(name:String,variant:int,facing_left:bool)->Image:
 var entry:Array=catalog.weapons.get(name,[])
 if entry.is_empty():return blank()
 var image=cell(entry,clampi(variant,0,2))
 if facing_left:image.flip_x()
 return image
static func place_weapon(output:Image,prop:Image,hand:Vector2i):
 # Foreshorten only enough to keep the entire original blade tip in frame.
 # This is a uniform scale about the actual grip, never a cropped weapon
 # tip or a relocated palm. Reserve margin for the attack-lunge transform.
 var used=prop.get_used_rect()
 if not used.has_area():return
 var pivot=Vector2i(CELL/2,CELL/2)
 var space=[hand.x-4,CELL-4-hand.x,hand.y-4,CELL-4-hand.y]
 var extent=[pivot.x-used.position.x,used.end.x-pivot.x,pivot.y-used.position.y,used.end.y-pivot.y]
 var scale=1.0
 for i in 4:
  if extent[i]>0:scale=minf(scale,float(maxi(1,space[i]))/float(extent[i]))
 if scale<1.0:
  var n=maxi(1,floori(CELL*scale))
  prop=prop.duplicate();prop.resize(n,n,Image.INTERPOLATE_NEAREST);pivot=Vector2i(n/2,n/2)
 blend(output,prop,hand-pivot)
static func hand_patch(output:Image,body:Image,hand:Vector2i):
 # The actual source palm covers the center of the grip: no floating hilt or
 # detached sword crossing the face/leg. Keep pixels local to the wrist.
 var bounds=Rect2i(hand-Vector2i(2,3),Vector2i(5,7)).intersection(Rect2i(Vector2i.ZERO,Vector2i(CELL,CELL)))
 if bounds.has_area():
  var patch=body.get_region(bounds);blend(output,patch,bounds.position)
static func equip_hands(body:Image,gear:Dictionary,meta:Dictionary,di:int,pose:int,hidden:bool)->Image:
 var output=body.duplicate()
 var name=str(gear.get("Weapon","None"));var family=str(State.equipment_data.get(name,{}).get("weapon_type","unarmed"))
 var shield=str(gear.get("Shield","None"))
 if hidden or pose==7:return output
 var left=di==3 or (family=="bow" and di==0)
 var hand_index=0 if left else 1
 var hand=vector(meta.hands[hand_index]);hand.y-=1
 var other=vector(meta.hands[1-hand_index]);other.y-=1
 if catalog.weapons.has(name):
  var variant=1 if pose==3 else 2 if pose==4 else 0
  var prop=held_weapon(name,variant,left)
  place_weapon(output,prop,hand)
  hand_patch(output,body,hand)
  if family in ["claws","dagger"] and shield=="None" and hand.distance_to(other)>5.:
   place_weapon(output,held_weapon(name,variant,not left),other)
   hand_patch(output,body,other)
 if shield!="None" and not GameRules.TWO_HANDED.has(family) and catalog.wearables.has(shield):
  var shield_size=Vector2i(27 if di in [0,2] else 18,34)
  layer_rect(output,wearable(shield,di),Rect2i(other-Vector2i(shield_size.x/2,shield_size.y/2),shield_size),true)
 return output
static func translated(image:Image,dx:int,dy:int)->Image:
 var out=blank();blend(out,image,Vector2i(dx,dy));return out
static func fallen(image:Image,di:int)->Image:
 var tmp=crop(image)
 tmp.rotate_90(CLOCKWISE if di in [0,1] else COUNTERCLOCKWISE)
 tmp=fit(tmp,Vector2i(106,35),false)
 var dst=blank();blend(dst,tmp,Vector2i((CELL-tmp.get_width())/2,FLOOR-tmp.get_height()));return dst
static func pose_image(image:Image,pose:int,di:int,meta:Dictionary)->Image:
 if pose==0:return image
 if pose==6:return fallen(image,di)
 var f=1 if di==1 else -1 if di==3 else 0
 if pose in [1,2]:
  # Alternate the actual lower leg weight transfer while the torso bobs.
  # Keep all held equipment attached to the same upper-body raster.
  var result=blank()
  var split=FLOOR-25
  var upper=image.get_region(Rect2i(0,0,CELL,split))
  blend(result,upper,Vector2i(0,-1))
  var center=rect(meta.feet).get_center().x
  var l=image.get_region(Rect2i(0,split,center,CELL-split))
  var r=image.get_region(Rect2i(center,split,CELL-center,CELL-split))
  var phase=1 if pose==1 else -1
  blend(result,l,Vector2i(-phase if f!=0 else 0,split-1 if phase>0 else split))
  blend(result,r,Vector2i(center+phase if f!=0 else center,split if phase>0 else split-1))
  return result
 if pose==3:return translated(image,-f,1)
 if pose==4:return translated(image,f*2,-1)
 if pose==5:return tone_piece(translated(image,-f*2,0),Color("ffe6bd"),.10)
 if pose==7:
  # Mounted rider sprite folds the knees and brings boots forward. The
  # mount rig determines seat position; this is only a visual sitting pose.
  var result=blank();var split=FLOOR-39
  var upper=image.get_region(Rect2i(0,0,CELL,split))
  blend(result,upper,Vector2i(0,9))
  var lower=image.get_region(Rect2i(0,split,CELL,FLOOR-split))
  lower.resize(CELL,30,Image.INTERPOLATE_NEAREST)
  blend(result,lower,Vector2i(0,FLOOR-30))
  return result
 return image
static func texture_for(gear:Dictionary,appearance:Dictionary,court:String="",horns:bool=false,weapon_hidden:bool=false)->Texture2D:
 var signature=JSON.stringify([gear,appearance,court,horns,weapon_hidden])
 if textures.has(signature):return textures[signature]
 var profile=HeroSkinBook.profile(str(appearance.get("class","Paladin")),str(appearance.get("sex","Female")))
 var chest=str(gear.get("Chest","None"))
 var sex=str(profile.sex)
 var body_key=("Default" if chest=="None" else chest)+"|"+sex
 var entry:Array=catalog.bodies.get(body_key,catalog.bodies.get("Default|"+sex,catalog.bodies["Default|Male"]))
 var helmet=str(gear.get("Helmet","None"))
 if helmet=="None" and bool(profile.get("hood",false)):helmet="Ranger Hood"
 var atlas=Image.create_empty(CELL*FRAMES,CELL*4,false,Image.FORMAT_RGBA8)
 for di in 4:
  var meta:Dictionary=entry[2][di]
  var body=recolored(cell(entry,di),appearance,profile,chest,helmet!="None")
  body=equip_body(body,gear,meta,di,helmet,court,horns)
  for pose in FRAMES:
   var equipped=equip_hands(body,gear,meta,di,pose,weapon_hidden)
   var result=pose_image(equipped,pose,di,meta)
   atlas.blit_rect(result,Rect2i(Vector2i.ZERO,Vector2i(CELL,CELL)),Vector2i(pose*CELL,di*CELL))
 var texture=ImageTexture.create_from_image(atlas)
 if textures.size()>=32:textures.erase(textures.keys()[0])
 textures[signature]=texture
 return texture
static func has_icon(item:String)->bool:
 return catalog.weapons.has(item) or catalog.wearables.has(item) or str(State.equipment_data.get(item,{}).get("slot",""))=="Accessory"
static func icon_for(item:String)->Texture2D:
 if icons.has(item):return icons[item]
 var image:Image
 if catalog.weapons.has(item):image=cell(catalog.weapons[item],3)
 elif catalog.wearables.has(item):image=wearable(item,0)
 else:
  var entry:Dictionary=State.equipment_data.get(item,{})
  image=wearable("Moonleaf Charm" if str(entry.get("style",""))=="leaf" else "Sunstone Pendant",0)
  image=tone_piece(image,Color(str(entry.get("color","b8c4c3"))),.45)
 image=crop(image)
 var texture=ImageTexture.create_from_image(image)
 if icons.size()>=40:icons.erase(icons.keys()[0])
 icons[item]=texture
 return texture
