class_name DungeonArt
extends RefCounted
## Regional dungeon language: continuous physically bounded rooms, carved
## masonry, region-specific mosaic flooring and trim, recessed light and
## distinct shrine/chamber architecture. Only nonblocking low relief or
## outer-wall ornament enters the render; puzzle cells are unchanged.
static var floors:Dictionary={}
static func floor_material(region:String,color:Color)->ShaderMaterial:
 var key=region+color.to_html()
 if floors.has(key):return floors[key]
 var t=RegionalArt.theme(region)
 var mat=ShaderMaterial.new();mat.shader=load("res://assets/shaders/dungeon_mosaic.gdshader")
 mat.set_shader_parameter("base_color",color.darkened(.10))
 mat.set_shader_parameter("inset_color",Color(t.accent))
 mat.set_shader_parameter("stone",load("res://assets/textures/rpg/stone_albedo.png") if ResourceLoader.exists("res://assets/textures/rpg/stone_albedo.png") else load("res://assets/vendor/quaternius_village/T_UnevenBrick_BaseColor.png"))
 mat.set_shader_parameter("motif",{"forest":2,"mirefen":5,"sahir":1,"kharholt":3,"canopy":4,"nivehold":4,"galecrest":3,"underdeep":5,"cinderfall":3,"mournglen":1,"black_march":4,"demon_citadel":2,"aurel":0}.get(region,0))
 floors[key]=mat;return mat

# Walls are static repeated boxes. Keep the exact original dimensions,
# material and coordinates, but batch repeated geometry instead of creating a
# mesh+material instance for every masonry tile. Camera-only blockers and
# moving puzzle doors are separate, so this does not change navigation.
static func collect_box(groups:Dictionary,pos:Vector3,size_:Vector3,material:Material):
 var key=str(size_)+"|"+str(material.get_instance_id())
 if not groups.has(key):groups[key]={"size":size_,"material":material,"positions":[]}
 groups[key].positions.append(pos)

static func build_boxes(root:Node3D,groups:Dictionary):
 for entry in groups.values():
  var shape=BoxMesh.new();shape.size=entry.size
  var multi=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D;multi.mesh=shape
  multi.instance_count=entry.positions.size()
  var bounds=AABB(Vector3(entry.positions[0])-entry.size*.5,entry.size)
  for i in entry.positions.size():
   var point:Vector3=entry.positions[i]
   multi.set_instance_transform(i,Transform3D(Basis.IDENTITY,point))
   bounds=bounds.merge(AABB(point-entry.size*.5,entry.size))
  multi.custom_aabb=bounds.grow(.08)
  var batch=MultiMeshInstance3D.new();batch.name="MasonryBatch";batch.multimesh=multi
  batch.material_override=entry.material;batch.set_meta("dungeon_masonry",true);root.add_child(batch)

static func shell(root:Node3D,cells:Dictionary,color:Color,gaps:Array=[]):
 var region=RegionalArt.region_of(root)
 var t=RegionalArt.theme(region)
 var masonry=Color(t.wall).lerp(color,.66)
 var trim=Color(t.trim).lerp(masonry,.35)
 var accent=Color(t.accent)
 var fill=Art.surface(masonry,"stone",1.15)
 var floor_=floor_material(region,color)
 # Depth under the dungeon makes the floor plan a physical location in the
 # world; bridges still span actual missing floor cells.
 var substrate=Art.box(root,Vector3(0,-5.7,-17),Vector3(86,.45,78),color.darkened(.55))
 substrate.material_override=Art.surface(color.darkened(.52),"stone",3)
 if region=="galecrest":
  var water=ShaderMaterial.new();water.shader=load("res://assets/shaders/water.gdshader")
  water.set_shader_parameter("deep_color",Color("153a51"));water.set_shader_parameter("shallow_color",Color("618c99"));substrate.material_override=water
 if region=="cinderfall":substrate.material_override=CreatureSculpt.clay(Color("a54a31"),.12,.85,.38)
 var solid_cells=[]
 for cell in cells:
  if not gaps.has(cell):solid_cells.append(cell)
 var tile_size=BoxMesh.new();tile_size.size=Vector3(2,.28,2)
 var multi=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D;multi.mesh=tile_size
 multi.instance_count=solid_cells.size()
 for i in solid_cells.size():
  multi.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(solid_cells[i].x*2,-.14,solid_cells[i].y*2)))
 if not solid_cells.is_empty():
  var bounds=AABB(Vector3(solid_cells[0].x*2-1,-.28,solid_cells[0].y*2-1),Vector3(2,.28,2))
  for c in solid_cells:bounds=bounds.merge(AABB(Vector3(c.x*2-1,-.28,c.y*2-1),Vector3(2,.28,2)))
  multi.custom_aabb=bounds.grow(.1)
 var tile_batch=MultiMeshInstance3D.new();tile_batch.multimesh=multi;tile_batch.material_override=floor_
 tile_batch.name="MosaicFloor";root.add_child(tile_batch)
 tile_batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var wall_groups:Dictionary={}
 var trim_material=StandardMaterial3D.new();trim_material.albedo_color=trim
 for cell in cells:
  var point=Vector3(cell.x*2,0,cell.y*2)
  for edge in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   if cells.has(cell+edge):continue
   var h=1.25 if edge==Vector2i.DOWN else 2.8
   var size_=Vector3(.25 if edge.x else 2.06,h,.25 if edge.y else 2.06)
   var location=point+Vector3(edge.x,h*.5,edge.y)
   collect_box(wall_groups,location,size_,fill)
   CameraObstacles.box(root,location,size_)
   var lip_size=Vector3(.33 if edge.x else 2.06,.13,.33 if edge.y else 2.06)
   collect_box(wall_groups,location+Vector3.UP*(h*.5-.05),lip_size,trim_material)
   collect_box(wall_groups,location-Vector3.UP*(h*.5-.08),lip_size,trim_material)
   if h>2.0 and (cell.x+cell.y)%3==0:
    collect_box(wall_groups,location,Vector3(.34 if edge.x else .23,h,.23 if edge.y else .34),fill)
    var inward=Vector3(-edge.x,0,-edge.y)
    var face=location+inward*.175+Vector3.UP*.45
    var jewel=CompanionDesign.gem(root,face,Vector3(.065,.12,.065),accent,.15)
    jewel.rotation.y=PI/2 if edge.x else 0.
   if region in ["canopy","forest"] and (cell.x-cell.y)%4==0 and h>2.0:
    var p=location+Vector3(edge.x*.12,-h*.5,edge.y*.12)
    CreatureSculpt.branch(root,p,p+Vector3(edge.y*.25,h-.12,edge.x*.25),.12,.045,trim,Vector3(-edge.x*.09,.12,-edge.y*.09))
   if region=="nivehold" and h>2.0 and (cell.x+cell.y)%5==0:
    var p=location+Vector3(edge.x*.15,h*.35,edge.y*.15)
    CompanionDesign.gem(root,p,Vector3(.11,.33,.11),Color("a7d3e4"),.08)
 build_boxes(root,wall_groups)
 # Larger decorative architecture outside the actual room envelope, never
 # on traversable cells. It creates depth beyond cutaway internal walls.
 for i in 10:
  var x=-30. if i%2==0 else 30.
  var z=-47.+i*5.6
  if cells.has(Vector2i(floori(x*.5),floori(z*.5))):continue
  if region in ["forest","canopy","mirefen","nivehold","cinderfall"]:
   CreatureSculpt.loft(root,[[Vector3(x,-5.45,z),2.8,2.6],[Vector3(x,-1.2,z),2.2,2.0],[Vector3(x,4.1+sin(i)*2.0,z),.7,.6]],trim,7,.13,0.,.95,false)
  else:RegionalArt.column(root,Vector3(x,-5.4,z),9.5,.60,masonry.darkened(.22),trim)

static func altar(root:Node3D,point:Vector3,region:String,index:int):
 var t=RegionalArt.theme(region)
 var trim=Color(t.trim);var accent=Color(t.accent);var wall=Color(t.wall)
 # The low circular foundation fits the existing interaction point;
 # unlike arbitrary physical blockers it is only a floor treatment.
 var pedestal=Art.shape(root,point+Vector3(0,.09,0),Vector3(2.55,.18,2.55),wall,"cylinder")
 pedestal.material_override=floor_material(region,wall)
 for i in 6:
  var a=i*TAU/6
  var rune=Art.box(root,point+Vector3(sin(a)*1.07,.197,cos(a)*1.07),Vector3(.10,.018,.30),accent)
  rune.rotation.y=a
 for side in [-1,1]:
  var stem=Art.shape(root,point+Vector3(side*.68,.42,.05),Vector3(.21,.75,.21),trim,"cylinder")
  stem.material_override=Art.surface(trim,"stone",1.0)
  CompanionDesign.gem(root,point+Vector3(side*.68,.87,.05),Vector3(.09,.12,.09),accent,.17)
 # Region-specific ornament (restrained and permanently fixed to the
 # altar, not the rotating interactive part).
 if region in ["sahir","underdeep","mournglen","aurel"]:
  for side in [-1,1]:GearForge.plate(root,[[point.x+side*.15,point.y+.14],[point.x+side*.42,point.y+.48],[point.x+side*.33,point.y+.70],[point.x+side*.12,point.y+.44]],.055,CreatureSculpt.clay(accent,.4,.4),CreatureSculpt.clay(trim),.18,point.z-.52)
 elif region in ["canopy","forest"]:
  for side in [-1,1]:CompanionDesign.plume(root,point+Vector3(side*.61,.18,.20),point+Vector3(side*.97,.42,.43),.14,.035,Vector3(0,.08,0),Color("5b7c49"),accent)
