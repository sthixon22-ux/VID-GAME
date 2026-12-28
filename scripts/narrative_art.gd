class_name NarrativeArt
extends RefCounted
## Named people have authored, fully directional sprite identities. Existing
## hero skeletons remain gameplay adapters. Citizen roles are drawn separately
## and receive a palette appropriate to their actual city.
const ROOT="res://assets/retro/npcs/"
const CELL=128
const BATTLE_CELL_WIDTH=192
const SHEETS=[
 ["mira","aldren_robe","elian","seren","taran","iona"],
 ["rowan","nessa","oren","sella","jory","safiya"],
 ["brann","elowen","eydis","maren","sable","vesra"],
 ["liora","avar","kaela","anwen","laleh","tova"],
 ["iri","oskar","finn","nerin","reth","dain"],
 ["tessel","ysolde","talia","gate_attendant","merchant","farmer"],
 ["innkeeper","scholar","blacksmith","armorer","apothecary","traveler"],
 ["aldren_battle","vaelor_battle","royal_guard","crown_magus"]
]
const SPEAKERS={
 "Mira":"mira","King Aldren":"aldren_robe","Aldren":"aldren_battle","Vaelor":"vaelor_battle","Demon King Vaelor":"vaelor_battle",
 "Messenger Elian":"elian","Elian":"elian","Seren":"seren","Mentor Taran":"taran","Taran":"taran","Warden Iona":"iona",
 "Captain Rowan":"rowan","Artisan Nessa":"nessa","Keeper Oren":"oren","Healer Sella":"sella","Ferryman Jory":"jory",
 "Archivist Safiya":"safiya","Forgekeeper Brann":"brann","Warden Elowen":"elowen","Archivist Eydis":"eydis","Lighthouse Keeper Maren":"maren","Archivist Sable":"sable",
 "Quartermaster Vesra":"vesra","Caretaker Liora":"liora","Gatekeeper Avar":"avar","Refuge Warden Kaela":"kaela","Captain Anwen":"anwen",
 "Scout Laleh":"laleh","Miner Tova":"tova","Herbalist Iri":"iri","Shelterkeeper Oskar":"oskar","Harbormaster Finn":"finn","Scribe Nerin":"nerin","Medic Reth":"reth","Keeper Dain":"dain",
 "Medic Tessel":"tessel","Scribe Ysolde":"ysolde","Medic Talia":"talia","Gate attendant":"gate_attendant"
}
const ROLES=["gate_attendant","merchant","farmer","innkeeper","scholar","blacksmith","armorer","apothecary","traveler"]
# Distinct dominant cloth hues: willow moss, wetland teal, saffron desert,
# copper mountain, deep jungle, icy blue, marine turquoise, arcane lavender,
# rust ash, memorial silver, obsidian plum, refuge crimson, royal cobalt.
const REGION_DYES={
 "forest":"758e4f","mirefen":"4b928f","sahir":"d4a658","kharholt":"ac7d54","canopy":"4a9c5c",
 "nivehold":"9bc0d3","galecrest":"5785ad","underdeep":"8e72bd","cinderfall":"ae6955",
 "mournglen":"a29aaf","black_march":"75698b","demon_citadel":"985470","aurel":"557cb8"
}
static var sheets:Dictionary={}
static var source_images:Dictionary={}
static var role_cache:Dictionary={}
static var battle_cache:Dictionary={}
static var portrait_cache:Dictionary={}
static var attack_source:Image
static func speaker_id(label:String)->String:return str(SPEAKERS.get(label,""))
static func has_speaker(label:String)->bool:return SPEAKERS.has(label)
static func bind(actor:Node3D,id:String,region:String="",speaker:String=""):
 actor.set_meta("npc_identity",id)
 actor.set_meta("npc_region",region)
 if not speaker.is_empty():actor.set_meta("story_speaker",speaker)
static func bind_speaker(actor:Node3D,label:String,region:String=""):
 var id=speaker_id(label)
 if id.is_empty():id="traveler"
 bind(actor,id,region,label)
static func sheet_info(id:String)->Vector3i:
 for i in SHEETS.size():
  var col=SHEETS[i].find(id)
  if col>=0:return Vector3i(i,col,4 if i==7 else 3)
 return Vector3i(6,5,3)
static func sheet_texture(index:int)->Texture2D:
 if not sheets.has(index):
  sheets[index]=load(ROOT+"sheet_%s.png"%index) as Texture2D
 return sheets[index]
static func source_image(index:int)->Image:
 if not source_images.has(index):
  var raw=sheet_texture(index).get_image()
  raw.convert(Image.FORMAT_RGBA8)
  source_images[index]=raw
 return source_images[index]
static func view_image(id:String,row:int)->Image:
 var entry=sheet_info(id)
 var img=source_image(entry.x)
 return img.get_region(Rect2i(entry.y*CELL,clampi(row,0,entry.z-1)*CELL,CELL,CELL))
static func role_color(id:String,region:String)->Texture2D:
 var key=id+":"+region
 if role_cache.has(key):return role_cache[key]
 var target=Color(REGION_DYES.get(region,REGION_DYES.forest))
 var composite=Image.create(CELL,CELL*3,false,Image.FORMAT_RGBA8)
 composite.fill(Color.TRANSPARENT)
 for row in 3:
  var part=view_image(id,row)
  # Recolor cloth below the face; preserve skin, exposed hands, hair,
  # brass jewelry and dark outlines. Original folds/lighting remain.
  for y in range(43,CELL-5):
   for x in CELL:
    var c=part.get_pixel(x,y)
    if c.a<.5 or c.s<.20 or c.v<.18:continue
    var warmth=c.h<.14 or c.h>.96
    if warmth and c.r>c.g*1.08 and c.g>c.b*.92 and y<89:continue
    if c.h>.095 and c.h<.16 and c.v>.70:continue
    var weight=.63 if c.s>.34 else .40
    var cloth=Color.from_hsv(target.h,lerpf(c.s,target.s,weight),clampf(c.v*(.92+target.v*.10),0,1),c.a)
    part.set_pixel(x,y,c.lerp(cloth,weight))
  composite.blit_rect(part,Rect2i(0,0,CELL,CELL),Vector2i(0,row*CELL))
 var tex=ImageTexture.create_from_image(composite)
 # Source atlases persist (only eight), but regional role variants are
 # bounded so a long journey through all thirteen towns stays economical.
 if role_cache.size()>=32:role_cache.erase(role_cache.keys()[0])
 role_cache[key]=tex;return tex
static func attack_view(id:String)->Image:
 if attack_source==null:
  attack_source=(load(ROOT+"royal_attacks.png") as Texture2D).get_image()
  attack_source.convert(Image.FORMAT_RGBA8)
 var col=sheet_info(id).y
 return attack_source.get_region(Rect2i(col*BATTLE_CELL_WIDTH,0,BATTLE_CELL_WIDTH,CELL))
static func battle_texture(id:String)->Texture2D:
 if battle_cache.has(id):return battle_cache[id]
 var atlas=Image.create(BATTLE_CELL_WIDTH*8,CELL*4,false,Image.FORMAT_RGBA8);atlas.fill(Color.TRANSPARENT)
 for direction in 4:
  var source=view_image(id,[0,1,2,1][direction])
  if direction==3:source.flip_x()
  var attack=attack_view(id)
  if direction==3:attack.flip_x()
  for pose in 8:
   var part:Image=source.duplicate()
   var insertion=Vector2i((BATTLE_CELL_WIDTH-CELL)/2,0)
   match pose:
    1:insertion.y=-2
    2:insertion.y=-1
    3,4:
     # Real source attack/cast pose for the lateral fight. The wider
     # source canvas retains the weapon tip and adult figure's height.
     if direction in [1,3]:part=attack;insertion.x=0
    5:insertion.x+=-3 if direction==1 else 3 if direction==3 else 0
    6:
     part=source.duplicate();part.rotate_90(CLOCKWISE if direction!=3 else COUNTERCLOCKWISE)
     var used=part.get_used_rect()
     if used.has_area():
      var fallen=part.get_region(used)
      part=Image.create(BATTLE_CELL_WIDTH,CELL,false,Image.FORMAT_RGBA8);part.fill(Color.TRANSPARENT)
      var scale_=minf(1.,float(CELL-8)/maxf(fallen.get_width(),fallen.get_height()))
      fallen.resize(maxi(1,roundi(fallen.get_width()*scale_)),maxi(1,roundi(fallen.get_height()*scale_)),Image.INTERPOLATE_NEAREST)
      part.blit_rect(fallen,Rect2i(Vector2i.ZERO,fallen.get_size()),Vector2i((BATTLE_CELL_WIDTH-fallen.get_width())/2,CELL-6-fallen.get_height()))
      insertion=Vector2i.ZERO
    7:insertion.y=-1
   var cell=Image.create(BATTLE_CELL_WIDTH,CELL,false,Image.FORMAT_RGBA8);cell.fill(Color.TRANSPARENT)
   cell.blit_rect(part,Rect2i(Vector2i.ZERO,part.get_size()),insertion)
   atlas.blit_rect(cell,Rect2i(0,0,BATTLE_CELL_WIDTH,CELL),Vector2i(pose*BATTLE_CELL_WIDTH,direction*CELL))
 var result=ImageTexture.create_from_image(atlas)
 battle_cache[id]=result
 return result
static func portrait(label:String)->Texture2D:
 var id=speaker_id(label)
 if id.is_empty() or id in ROLES:return null
 if portrait_cache.has(id):return portrait_cache[id]
 var front=view_image(id,0)
 var used=front.get_used_rect()
 if not used.has_area():return null
 # Same actual face, hairstyle and costume as the character players meet.
 var width=mini(90,used.size.x+12)
 var height=mini(76,used.size.y*2/3)
 var x=clampi(used.position.x+(used.size.x-width)/2,0,CELL-width)
 var y=maxi(0,used.position.y-3)
 var picture=front.get_region(Rect2i(x,y,width,mini(height,CELL-y)))
 var tex=ImageTexture.create_from_image(picture)
 portrait_cache[id]=tex;return tex
static func spawn_role(root:Node3D,role:String,region:String,point:Vector3,yaw:float)->Node3D:
 var actor=Node3D.new()
 actor.name="Townsfolk_"+role
 actor.position=point;actor.rotation.y=yaw
 bind(actor,role,region)
 actor.set_meta("decorative_citizen",true)
 root.add_child(actor)
 var sprite=NarrativeActorSprite.new();actor.add_child(sprite);sprite.use_humanoid({}, {})
 return actor
static func populate_town(root:Node3D,region:String,walkable:Callable,reserved:Array,positions:Array):
 var blocked=reserved.duplicate()
 for door in TownServices.DOORS.get(region,[]):blocked.append(door[0])
 var roles=["merchant","farmer","traveler","scholar","blacksmith","innkeeper"]
 # For flavor a mining town swaps its farmer for an armorer, while a
 # relief settlement swaps a smith for an apothecary. Citizens have no
 # new quest triggers, collision, pathfinding, or interaction footprint.
 if region in ["kharholt","nivehold","cinderfall","black_march"]:roles[1]="armorer"
 if region in ["mirefen","mournglen","demon_citadel","aurel"]:roles[4]="apothecary"
 var index=0
 for p in positions:
  if index>=roles.size():break
  if not walkable.call(p):continue
  var clear=true
  for q in blocked:
   if q is Vector3 and p.distance_to(q)<2.6:clear=false;break
  if not clear:continue
  spawn_role(root,roles[index],region,p,PI if index%3==0 else PI/2 if index%3==1 else -PI/2)
  blocked.append(p);index+=1
