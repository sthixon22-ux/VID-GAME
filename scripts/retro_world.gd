class_name RetroWorld
extends RefCounted
## Original pixel-painted world textures and camera-facing scenery.
## Visuals never implement collision: legacy authored walkability remains
## the source of truth and the actual sprites anchor at those footprints.
static var textures:Dictionary={}
static var mats:Dictionary={}
static var png_bank:Dictionary={}
static var banks_loaded=false
static func texture(key:String)->Texture2D:
 if textures.has(key):return textures[key]
 if not banks_loaded:
  banks_loaded=true
  for prefix in ["bank_","battle_bank_","lush_bank_","lush_tree_bank_","lush_battle_bank_"]:
   for i in 32:
    var path="res://assets/retro/world/"+prefix+("%02d.json" % i)
    if not FileAccess.file_exists(path):break
    var data=JSON.parse_string(FileAccess.get_file_as_string(path))
    if data is Dictionary:png_bank.merge(data,true)
 var raw=Marshalls.base64_to_raw(str(png_bank.get(key,"")))
 var image=Image.new()
 if raw.is_empty() or image.load_png_from_buffer(raw)!=OK:
  push_error("Missing retro world artwork: "+key)
  image=Image.create(1,1,false,Image.FORMAT_RGBA8)
  image.fill(Color.MAGENTA)
 var tex=ImageTexture.create_from_image(image);textures[key]=tex
 return tex
static func region_key(region:String)->String:
 return "mirefen" if region in ["mirefen_river","reliquary"] else "forest" if region in ["","whisperwood","sanctuary","stable"] else region
static func sprite(root:Node3D,key:String,foot:Vector3,width:float)->Sprite3D:
 var tex=texture(key)
 var art=Sprite3D.new()
 art.name="Retro_"+key;art.texture=tex
 art.pixel_size=width/maxf(1.,float(tex.get_width()))
 art.centered=true
 art.offset=Vector2(0,tex.get_height()*.5)
 art.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 art.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 art.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 art.alpha_scissor_threshold=.5
 art.shaded=false
 art.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(art);art.position=foot
 art.set_meta("retro_asset",key)
 return art
static func ground_sprite(root:Node3D,key:String,point:Vector3,width:float,height:float=-1.,blend:bool=false)->Sprite3D:
 var tex=texture(key)
 var art=Sprite3D.new();art.name="RetroGround_"+key;art.texture=tex
 art.pixel_size=width/maxf(1.,float(tex.get_width()))
 art.axis=Vector3.AXIS_Y
 art.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED if blend else SpriteBase3D.ALPHA_CUT_DISCARD
 art.alpha_scissor_threshold=.5;art.shaded=false
 art.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 art.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(art);art.position=point
 if height>0:art.scale.z=height/(tex.get_height()*art.pixel_size)
 art.set_meta("retro_asset",key)
 return art
static func shadow(root:Node3D,p:Vector3,width:float,depth:float):
 # Pixel-dithered contact shadow does not cast real dynamic light and
 # remains correctly underneath scenery with the new fixed-view camera.
 return ground_sprite(root,"shadow",p+Vector3.UP*.014,width,depth,true)
static func ground(region:String,path:bool=false)->ShaderMaterial:
 var r=region_key(region)
 if not RegionalArt.THEMES.has(r):r="forest"
 var key="ground_"+r+("_path" if path else "")
 if mats.has(key):return mats[key]
 var mat=ShaderMaterial.new();mat.shader=load("res://assets/shaders/frontier_ground.gdshader")
 mat.set_shader_parameter("detail",texture("dirt" if path else "ground_"+r))
 # Desert and ice paths retain their individual regional dust hue.
 var tint=Color.WHITE
 if path:
  tint={"sahir":Color("f9e4b0"),"nivehold":Color("d4e9ec"),"underdeep":Color("b8b3d1"),"black_march":Color("b5a0be"),"cinderfall":Color("d7b294"),"demon_citadel":Color("e5b5b1")}.get(r,Color.WHITE)
 mat.set_shader_parameter("tint",tint)
 mats[key]=mat;return mat
static func arena_ground(region:String)->ShaderMaterial:
 var r=region_key(region)
 var key="arena_"+r
 if mats.has(key):return mats[key]
 var mat=ShaderMaterial.new()
 mat.shader=load("res://assets/shaders/arena_ground.gdshader")
 mat.set_shader_parameter("ground_art",texture("ground_"+r))
 mat.set_shader_parameter("sand_art",texture("dirt"))
 var soil={"forest":Color("d2b28a"),"mirefen":Color("b6a184"),"sahir":Color("e2c08e"),"kharholt":Color("b6b3a0"),"canopy":Color("baa377"),"nivehold":Color("d4e5ed"),"galecrest":Color("c3c5ad"),"underdeep":Color("9b92b1"),"cinderfall":Color("a18b82"),"mournglen":Color("b1afa3"),"black_march":Color("79758a"),"demon_citadel":Color("a58a8e"),"aurel":Color("d9c599")}.get(r,Color("d2b28a"))
 mat.set_shader_parameter("soil_color",soil)
 mats[key]=mat;return mat
static func material(color:Color,kind:String,full:bool=false,texels:float=18.)->ShaderMaterial:
 var key="surface_"+kind+"_"+color.to_html()+"_"+str(full)+"_"+str(texels)
 if mats.has(key):return mats[key]
 var mat=ShaderMaterial.new()
 mat.shader=load("res://assets/shaders/retro_surface.gdshader")
 mat.set_shader_parameter("art",texture(kind))
 mat.set_shader_parameter("tint",color)
 mat.set_shader_parameter("full_color",full)
 mat.set_shader_parameter("texels",texels)
 mats[key]=mat
 return mat
static func cobbles(root:Node3D,p:Vector3,size_:Vector2):
 var floor_=Art.box(root,p,Vector3(size_.x,.025,size_.y),Color.WHITE)
 floor_.material_override=material(Color.WHITE,"paving",true)
 floor_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return floor_
static func town_dressing(root:Node3D,positions:Array,region:String):
 var r=region_key(region)
 # Garden beds outside every cottage side and a doorstep path that
 # explicitly marks the interacting doorway. All are flat ground art.
 for i in positions.size():
  var p:Vector3=positions[i]
  for side in [-1,1]:
   var patch=p+Vector3(side*1.66,.078,2.53)
   if r in ["forest","mirefen","canopy","aurel","galecrest","kharholt","mournglen"]:
    ground_sprite(root,"flowerbed_"+str((i+(1 if side>0 else 0))%3),patch,1.55,1.02)
   else:
    ground_sprite(root,"detail_"+r,patch,.85)
  var doorstep=p+Vector3(0,.059,2.65)
  cobbles(root,doorstep,Vector2(1.55,2.10))
  # Town services never have a floating tile disconnected from the road.
  # Link each standard row to the central street; in Reedcross use the
  # nearest authored lane, respecting its distinct extended town layout.
  if r!="mirefen" or absf(p.x)<=10:
   var edge=signf(p.x)*2.15
   if absf(p.x)>2.15:
    var connection=Vector3((p.x+edge)*.5,.053,p.z+2.75)
    cobbles(root,connection,Vector2(absf(p.x-edge)+.80,1.34))
  elif p.z<0:
   var ahead=-17. if p.z<-17. else 0.
   if ahead>p.z+2.75:
    cobbles(root,Vector3(p.x,.053,(p.z+2.75+ahead)*.5),Vector2(1.34,ahead-(p.z+2.75)+.65))
static func soften_environment(root:Node3D):
 for child in root.get_children():
  if child is WorldEnvironment:
   child.environment.fog_enabled=false
   child.environment.tonemap_mode=Environment.TONE_MAPPER_LINEAR
   child.environment.adjustment_enabled=false
   child.environment.ambient_light_energy=.85
  if child is DirectionalLight3D:
   child.shadow_enabled=false;child.light_energy=.65
