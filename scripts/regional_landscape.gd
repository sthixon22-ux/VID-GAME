class_name RegionalLandscape
extends RefCounted
## Actual geographical landmarks and traversable ground cover. Site pieces
## reserve their exact collidable footprints; flowers, gravel and ground
## mats are explicitly low, traversable dressing. No new story barriers.
static var ground_meshes:Dictionary={}
static func organic_rock(root:Node3D,p:Vector3,size_:Vector3,stone:Color,kind:String):
 var holder=Node3D.new();holder.name="RetroRock_"+kind;root.add_child(holder);holder.position=p
 var variant=abs(hash(Vector2(roundf(p.x*2),roundf(p.z*2))))%3
 if not kind in ["limestone","wetland","sandstone","basalt","rootstone","glacier","seacliff","archive","volcanic","marble","obsidian","porphyry"]:kind="limestone"
 RetroWorld.shadow(holder,Vector3(0,.038,0),size_.x,size_.z*.98)
 var image=RetroWorld.sprite(holder,"rock_"+kind+"_"+str(variant),Vector3(0,0,size_.z*.16),size_.x)
 image.scale.y=maxf(.48,(size_.y*.72+size_.z*.32)/(size_.x*70./68.))
 return holder

static func valid_site(p:Vector3,r:float,reserved:Array)->bool:
 if absf(p.x)+r>42.8 or p.z-r< -64.8 or p.z+r>24.8:return false
 for q in reserved:
  if p.distance_to(q)<r+1.75:return false
 return true

static func obstacle(root:Node3D,p:Vector3,size_:Vector3,material:Color,footprints:Array,kind:String):
 var obj=organic_rock(root,p,size_,material,kind)
 footprints.append({"center":p,"radius":Vector2(size_.x*.50+.12,size_.z*.48+.12)})
 CameraObstacles.box(obj,Vector3(0,size_.y*.5,0),size_*.85)
 return obj

static func site(root:Node3D,p:Vector3,region:String,index:int,reserved:Array,footprints:Array):
 var t=RegionalArt.theme(region);var stone=Color(t.wall).darkened(.1);var trim=Color(t.trim);var accent=Color(t.accent)
 var kind=String(t.land)
 # A wide, open landmark approach, with individual physical colliders at
 # its posts. Never place a pillar on a puzzle inscription or cache.
 for side in [-1,1]:
  var q=p+Vector3(side*3.6,0,-1.65)
  if not valid_site(q,.60,reserved):continue
  var radius=.50
  if region in ["sahir","aurel","underdeep","mournglen","demon_citadel"]:
   RegionalArt.column(root,q,3.7+index*.27,.46,stone,trim)
   if region=="sahir":
    CompanionDesign.gem(root,q+Vector3(0,4.0+index*.27,0),Vector3(.21,.29,.18),accent,.04)
   elif region=="underdeep":CompanionDesign.gem(root,q+Vector3(0,4.05+index*.27,0),Vector3(.25,.42,.24),accent,.16)
   else:RegionalArt.plain(root,q+Vector3(0,4.0+index*.27,0),Vector3(1.25,.32,1.0),accent)
  elif region=="canopy":
   LandscapeFlora.tree(root,q,1.35)
   CreatureSculpt.branch(root,q+Vector3(0,2.4,0),q+Vector3(-side*1.55,3.4,.22),.13,.055,trim,Vector3(0,.19,.09))
   radius=.56
  elif region in ["nivehold","black_march","cinderfall"]:
   var tone=Color("b5d9e8") if region=="nivehold" else stone
   var b=organic_rock(root,q,Vector3(1.05,3.2+index*.4,1.0),tone,kind)
   radius=.55
  else:
   var pole=RegionalArt.column(root,q,3.3+index*.25,.36,stone,trim)
   if region=="galecrest":
    RegionalArt.plain(root,q+Vector3(0,3.2,.01),Vector3(.68,.32,.68),accent)
    CompanionDesign.gem(root,q+Vector3(0,3.55,0),Vector3(.21,.28,.21),Color("e0d6ad"),.2)
   elif region=="kharholt":
    RegionalArt.plain(root,q+Vector3(0,3.3,0),Vector3(.95,.22,.95),accent)
  footprints.append({"center":q,"radius":Vector2(radius,radius)})
  CameraObstacles.box(root,q+Vector3(0,1.6,0),Vector3(radius*1.8,3.5,radius*1.8))
 # Distinct site-type reliefs above the clearing, with a clear gap below.
 var left=p+Vector3(-3.6,0,-1.65);var right=p+Vector3(3.6,0,-1.65)
 if valid_site(left,.60,reserved) and valid_site(right,.60,reserved) and region not in ["canopy","nivehold","black_march","cinderfall"]:
  var h=3.48+index*.25
  if region in ["sahir","aurel","mournglen","underdeep","demon_citadel"]:
   for j in 7:
    var a=PI-PI*(j+.5)/7
    var block=RegionalArt.solid(root,p+Vector3(cos(a)*3.5,h+sin(a)*.8,-1.65),Vector3(1.56,.50,.6),stone)
    block.rotation.z=(a-PI/2)*.30
   var sigil=CompanionDesign.gem(root,p+Vector3(0,h+.9,-1.6),Vector3(.22,.30,.13),accent,.12)
  else:
   RegionalArt.solid(root,p+Vector3(0,h,-1.65),Vector3(7.5,.45,.7),trim,"wood")
 # Quiet scenic ground medallion indicates an authored destination, but
 # not a collision barrier. Actual optional loot lies away from the route.
 var glyph=Art.shape(root,p+Vector3(0,.035,0),Vector3(5.0,.055,5.0),Color.WHITE,"cylinder")
 glyph.material_override=DungeonArt.floor_material(region,Color(t.wall).darkened(.21))
 glyph.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func cache_site(root:Node3D,p:Vector3,region:String,footprints:Array,reserved:Array):
 var t=RegionalArt.theme(region);var trim=Color(t.trim)
 # Build a small scenic nook or ruined waymarker behind each optional
 # chest, no story gate, with a measured solid base.
 var q=p+Vector3(0,0,-2.75)
 if valid_site(q,.65,reserved):
  var marker=organic_rock(root,q,Vector3(1.23,1.22,1.15),Color(t.wall).darkened(.18),t.land)
  GearForge.plate(marker,[[-.23,.51],[0,.80],[.23,.51],[0,.20]],.03,CreatureSculpt.clay(Color(t.accent),.28),CreatureSculpt.clay(trim),.18,.53)
  footprints.append({"center":q,"radius":Vector2(.68,.65)})
  CameraObstacles.box(root,q+Vector3(0,.6,0),Vector3(1.2,1.2,1.1))

static func ground_mesh(region:String)->QuadMesh:
 if ground_meshes.has(region):return ground_meshes[region]
 var mesh=QuadMesh.new();mesh.size=Vector2(.93,.93);ground_meshes[region]=mesh;return mesh

static func cover(root:Node3D,region:String,min_x:float,max_x:float,min_z:float,max_z:float,walkable:Callable,quiet:Callable,count:int=780):
 var rng=RandomNumberGenerator.new();rng.seed=abs(hash(region))+1707
 var clusters:Array=[[],[],[],[]]
 # Seeded natural patch placement. The same broad distribution survives
 # re-entry and deliberately avoids all authored trails and quest sites.
 for i in count*2:
  var p=Vector3(rng.randf_range(min_x,max_x),0,rng.randf_range(min_z,max_z))
  if not walkable.call(p) or quiet.call(p):continue
  var density=.23+.31*sin(p.x*.23+p.z*.16)+.17*cos(p.z*.29-p.x*.11)
  if rng.randf()>density+.25:continue
  var variant=rng.randi_range(0,3)
  var scale_=rng.randf_range(.42,.88)
  clusters[variant].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU)*Basis(Vector3.RIGHT,-PI*.5).scaled(Vector3.ONE*scale_),p+Vector3.UP*.057))
 for v in clusters.size():
  var points:Array=clusters[v]
  if points.is_empty():continue
  var mesh=MultiMeshInstance3D.new()
  var multi=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D
  multi.mesh=ground_mesh(region);multi.instance_count=points.size()
  for i in points.size():multi.set_instance_transform(i,points[i])
  multi.custom_aabb=AABB(Vector3(min_x-1,-1,min_z-1),Vector3(max_x-min_x+2,3,max_z-min_z+2))
  mesh.multimesh=multi
  var mat=StandardMaterial3D.new();mat.albedo_texture=RetroWorld.texture("detail_"+RetroWorld.region_key(region)+("_"+str(v) if v else ""));mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST;mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR;mat.alpha_scissor_threshold=.5
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED;mesh.material_override=mat
  mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  mesh.name="RegionalGroundCover_"+str(v);root.add_child(mesh)


static func civic(root:Node3D,region:String,info:Dictionary,reserved:Array,footprints:Array):
 var p=Vector3(-15,0,13)
 if not valid_site(p,2.7,reserved):p=Vector3(15,0,13)
 if not valid_site(p,2.7,reserved):return
 var feature=Node3D.new();feature.name="CivicLandmark_"+region;root.add_child(feature);feature.position=p
 # The mosaic is traversable exactly as its former circular foundation;
 # only the center remains blocked. Distinct original monument art.
 RetroWorld.ground_sprite(feature,"plaza_"+region,Vector3(0,.070,0),6.8,6.8)
 RetroWorld.shadow(feature,Vector3(0,.086,0),4.10,3.65)
 RetroWorld.sprite(feature,"monument_"+region,Vector3(0,0,1.28),4.45)
 Art.sign_(feature,Vector3(0,5.1,0),str(info.town))
 footprints.append({"center":p,"radius":Vector2(2.1,2.1)})
 CameraObstacles.box(feature,Vector3(0,1.5,0),Vector3(3.57,3.0,3.57))
