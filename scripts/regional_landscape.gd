class_name RegionalLandscape
extends RefCounted
## Actual geographical landmarks and traversable ground cover. Site pieces
## reserve their exact collidable footprints; flowers, gravel and ground
## mats are explicitly low, traversable dressing. No new story barriers.
static var ground_meshes:Dictionary={}
static func organic_rock(root:Node3D,p:Vector3,size_:Vector3,stone:Color,kind:String):
 var holder=Node3D.new();root.add_child(holder);holder.position=p
 var base=CreatureSculpt.loft(holder,[[Vector3(0,-.08,0),size_.x*.49,size_.z*.45],[Vector3(.04,size_.y*.25,.02),size_.x*.48,size_.z*.45],[Vector3(-size_.x*.09,size_.y*.66,.09),size_.x*.39,size_.z*.33],[Vector3(-size_.x*.17,size_.y*.96,.08),size_.x*.13,size_.z*.16]],stone,9,.13,0.,.91,false)
 if kind in ["glacier","obsidian","volcanic","archive"]:
  var accent=stone.lightened(.27)
  if kind=="glacier":accent=Color("c5e0e9")
  if kind=="volcanic":accent=Color("bf724e")
  if kind=="archive":accent=Color("8d9bb8")
  for i in 3:
   CompanionDesign.gem(holder,Vector3(-size_.x*.15+i*.22,size_.y*(.45+i*.11),size_.z*.36-i*.07),Vector3(.14*size_.x,.15*size_.y,.08*size_.z),accent,.06 if kind=="volcanic" else 0.)
 elif kind in ["sandstone","porphyry","limestone"]:
  # Flat layered erosion follows the silhouette, unlike spherical props.
  CreatureSculpt.loft(holder,[[Vector3(0,size_.y*.34,0),size_.x*.43,size_.z*.43],[Vector3(.01,size_.y*.38,.01),size_.x*.43,size_.z*.43],[Vector3(-.01,size_.y*.45,0),size_.x*.39,size_.z*.40]],stone.lightened(.10),9,.08,0.,.92,false)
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

static func ground_mesh(region:String)->ArrayMesh:
 if ground_meshes.has(region):return ground_meshes[region]
 var t=RegionalArt.theme(region)
 var tier=String(t.land)
 var color=Color(t.accent).lerp(Color(t.roof),.42)
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 # Small stylized blades with actual triangular facets. Low sufficiently
 # that the player can traverse them, like grass rather than barriers.
 for i in 5:
  var a=i*2.399
  var x=cos(a)*.10;var z=sin(a)*.10
  var height=.32+sin(i*1.5)*.07
  if tier in ["sandstone","volcanic","obsidian","glacier","archive"]:height*=.56
  var side=Vector3(cos(a)*.044,0,sin(a)*.044)
  var base=Vector3(x,0,z)
  var mid=base+Vector3(sin(a)*.06,height*.60,cos(a)*.06)
  var tip=base+Vector3(sin(a)*.12,height,cos(a)*.12)
  for j in range(3):
   var pts=[base-side,base+side,mid+side*.5,mid-side*.5,tip]
   for index in [0,1,2,0,2,3,3,2,4]:
    st.set_color(color.darkened(.22) if index<2 else color.lightened(.10 if index==4 else 0.0))
    st.add_vertex(pts[index])
   break
 st.generate_normals()
 var mesh=st.commit();ground_meshes[region]=mesh;return mesh

static func cover(root:Node3D,region:String,min_x:float,max_x:float,min_z:float,max_z:float,walkable:Callable,quiet:Callable,count:int=780):
 var rng=RandomNumberGenerator.new();rng.seed=abs(hash(region))+1707
 var points:Array[Transform3D]=[]
 for i in count:
  var p=Vector3(rng.randf_range(min_x,max_x),0,rng.randf_range(min_z,max_z))
  if not walkable.call(p) or quiet.call(p):continue
  var density=.26+.19*sin(p.x*.27)+.19*cos(p.z*.32)
  if rng.randf()>density+.26:continue
  var scale_=rng.randf_range(.68,1.22)
  points.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*scale_),p))
 var mesh=MultiMeshInstance3D.new()
 var multi=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D
 multi.mesh=ground_mesh(region);multi.instance_count=points.size()
 for i in points.size():multi.set_instance_transform(i,points[i])
 multi.custom_aabb=AABB(Vector3(min_x-1,-1,min_z-1),Vector3(max_x-min_x+2,3,max_z-min_z+2))
 mesh.multimesh=multi
 var mat=CreatureSculpt.clay(Color.WHITE,0.,.95);mat.vertex_color_use_as_albedo=true;mesh.material_override=mat
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 mesh.name="RegionalGroundCover";root.add_child(mesh)

static func civic(root:Node3D,region:String,info:Dictionary,reserved:Array,footprints:Array):
 var t=RegionalArt.theme(region)
 var wall=Color(t.wall);var trim=Color(t.trim);var accent=Color(t.accent)
 var p=Vector3(-15,0,13)
 if not valid_site(p,2.7,reserved):p=Vector3(15,0,13)
 if not valid_site(p,2.7,reserved):return
 var feature=Node3D.new();feature.name="CivicLandmark_"+region;root.add_child(feature);feature.position=p
 var r=2.1
 # Broad, traversable courtyard around a truly solid central monument.
 var plaza=Art.shape(feature,Vector3(0,.028,0),Vector3(6.8,.055,6.8),Color.WHITE,"cylinder")
 plaza.material_override=DungeonArt.floor_material(region,wall.darkened(.13))
 match region:
  "sahir":
   # Caravanserai water basin, bright mosaic coping and real deep water.
   var ring=Art.shape(feature,Vector3(0,.32,0),Vector3(4.0,.64,4.0),trim,"cylinder")
   ring.material_override=Art.surface(wall,"stone",1)
   var pool=Art.shape(feature,Vector3(0,.66,0),Vector3(3.42,.035,3.42),accent,"cylinder")
   var water=ShaderMaterial.new();water.shader=load("res://assets/shaders/water.gdshader");water.set_shader_parameter("deep_color",Color("27696d"));water.set_shader_parameter("shallow_color",Color("75b9bb"));pool.material_override=water
   RegionalArt.column(feature,Vector3.ZERO,2.5,.34,wall,trim)
   var spout=Art.shape(feature,Vector3(0,2.45,0),Vector3(1.15,.20,1.15),accent,"cylinder")
  "kharholt":
   RegionalArt.solid(feature,Vector3(0,.42,0),Vector3(3.4,.84,3.3),wall)
   CreatureSculpt.loft(feature,[[Vector3(0,.80,0),1.48,1.29],[Vector3(0,2.45,0),1.10,.93],[Vector3(0,3.2,0),.68,.66],[Vector3(0,5.4,0),.39,.40]],trim,8,.045,.15,.7,false)
   var hearth=Art.box(feature,Vector3(0,1.45,1.09),Vector3(.98,.76,.22),accent);hearth.material_override=CreatureSculpt.clay(Color("f0a865"),.25,.45,.42)
  "canopy":
   LandscapeFlora.tree(feature,Vector3.ZERO,1.65)
   for j in 6:
    var a=j*TAU/6
    CreatureSculpt.branch(feature,Vector3.ZERO,Vector3(cos(a)*1.8,.38,sin(a)*1.8),.30,.08,trim,Vector3(0,.24,0))
    CompanionDesign.gem(feature,Vector3(cos(a)*1.1,.69,sin(a)*1.1),Vector3(.15,.24,.14),accent,.10)
  "nivehold":
   CreatureSculpt.loft(feature,[[Vector3(0,0,0),1.8,1.5],[Vector3(0,.5,0),1.47,1.37],[Vector3(0,2.0,0),.90,.80],[Vector3(0,4.3,0),.05,.05]],Color("adcfe0"),7,.07,.25,.42,false)
   for j in 4:
    var a=j*TAU/4
    CompanionDesign.gem(feature,Vector3(sin(a)*1.15,1.25,cos(a)*1.15),Vector3(.30,.85,.28),Color("d1eff4"),.20)
  "galecrest":
   CreatureSculpt.loft(feature,[[Vector3(0,0,0),1.65,1.65],[Vector3(0,.4,0),1.40,1.4],[Vector3(0,3.8,0),.76,.76],[Vector3(0,4.9,0),.82,.82]],wall,12,.01,.1,.8)
   Art.shape(feature,Vector3(0,5.0,0),Vector3(2.0,.28,2.0),trim,"cylinder")
   CompanionDesign.gem(feature,Vector3(0,5.5,0),Vector3(.32,.55,.32),Color("fff1b5"),.36)
   RegionalArt.roof_profile(feature,2.35,2.20,5.93,.72,Color(t.roof),trim,"gable")
  "underdeep":
   RegionalArt.solid(feature,Vector3(0,.45,0),Vector3(3.4,.9,3.4),wall)
   for j in 5:
    var a=j*TAU/5;CompanionDesign.gem(feature,Vector3(cos(a)*.79,1.58,sin(a)*.79),Vector3(.40,.9,.37),accent,.2)
   CompanionDesign.gem(feature,Vector3(0,2.65,0),Vector3(.52,1.05,.48),accent.lightened(.12),.35)
  "cinderfall":
   RegionalLandscape.organic_rock(feature,Vector3.ZERO,Vector3(4.0,3.7,3.6),trim,"volcanic")
   for j in 4:CompanionDesign.gem(feature,Vector3((j-1.5)*.68,1.0+j*.42,1.15),Vector3(.19,.52,.14),Color("ec9f61"),.30)
  "mournglen":
   RegionalArt.solid(feature,Vector3.ZERO+Vector3.UP*.22,Vector3(3.8,.44,3.7),trim)
   for j in [-1,0,1]:
    RegionalArt.column(feature,Vector3(j*1.05,.44,0),2.25+(.58 if j==0 else 0.),.29,wall,accent)
    CompanionDesign.gem(feature,Vector3(j*1.05,2.65+(.58 if j==0 else 0.),0),Vector3(.16,.22,.15),accent,.12)
  _:
   RegionalArt.solid(feature,Vector3(0,.34,0),Vector3(3.85,.68,3.70),trim)
   RegionalArt.arch(feature,Vector3(0,.68,0),2.18,3.50,.72,wall,trim,true)
   var emblem=CompanionDesign.gem(feature,Vector3(0,3.75,0),Vector3(.34,.49,.23),accent,.23)
   for s in [-1,1]:
    RegionalArt.column(feature,Vector3(s*1.38,.68,0),3.1,.22,wall,accent)
 Art.sign_(feature,Vector3(0,5.1,0),str(info.town))
 footprints.append({"center":p,"radius":Vector2(r,r)})
 CameraObstacles.box(feature,Vector3(0,1.5,0),Vector3(r*1.7,3.0,r*1.7))
