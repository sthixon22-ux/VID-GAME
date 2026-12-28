class_name LandscapeFlora
extends RefCounted
## Original sculptural, painterly scenery. Shared meshes keep a forest
## economical: no billboards slicing through the canopy at close range.
static var crowns:Dictionary={}
static var leaves:Dictionary={}
static func paint()->StandardMaterial3D:
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.roughness=.95
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 return mat

static func crown_mesh(kind:String)->ArrayMesh:
 if crowns.has(kind):return crowns[kind]
 var palette=[Color("304e39"),Color("567b43"),Color("9db45a")]
 if kind=="willow":palette=[Color("254d47"),Color("537d60"),Color("a9bd73")]
 if kind=="pine":palette=[Color("27463f"),Color("3e6a58"),Color("81a582")]
 if kind=="canopy":palette=[Color("205247"),Color("39875b"),Color("b1c75d")]
 var grid:Array=[]
 const RINGS=9
 const SIDES=14
 for r in range(RINGS+1):
  var v=float(r)/RINGS
  var theta=v*PI
  var row=[]
  for j in range(SIDES+1):
   var a=float(j)*TAU/SIDES
   var lobes=1.+.12*sin(a*5.+theta*2.)+.09*cos(a*3.-theta*6.)+.045*sin(a*9.+theta*4.)
   var radius=sin(theta)*lobes
   var y=cos(theta)
   if kind=="pine":
    radius=pow(v,.83)*(.74+.19*sin(theta*3.5))*lobes
    if r==0 or r==RINGS:radius=0
    y=1.0-2.0*v
   if kind=="willow":y-=.13*sin(theta)*sin(a*5.)
   row.append(Vector3(cos(a)*radius,y,sin(a)*radius))
  grid.append(row)
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for r in RINGS:
  for j in SIDES:
   var points=[grid[r][j],grid[r][j+1],grid[r+1][j+1],grid[r+1][j]]
   for i in [0,2,1,0,3,2]:
    var p:Vector3=points[i]
    var t=clampf(p.y*.55+.5,0,1)
    var color:Color=palette[0].lerp(palette[1],t*2) if t<.5 else palette[1].lerp(palette[2],(t-.5)*2)
    st.set_color(color.lightened(.035*sin(p.x*11+p.z*17)))
    st.add_vertex(p)
 st.generate_normals()
 var mesh=st.commit();crowns[kind]=mesh;return mesh

static func limb(parent:Node3D,a:Vector3,b:Vector3,r0:float,r1:float,material:Material):
 var delta=b-a
 var mesh=MeshInstance3D.new()
 var cylinder=CylinderMesh.new()
 cylinder.top_radius=r1;cylinder.bottom_radius=r0
 cylinder.height=delta.length();cylinder.radial_segments=10;cylinder.rings=1
 mesh.mesh=cylinder
 mesh.position=(a+b)*.5
 mesh.basis=Basis(Quaternion(Vector3.UP,delta.normalized()))
 mesh.material_override=material
 parent.add_child(mesh)
 return mesh

static func tree(root:Node3D,pos:Vector3,size_:float=1.0,species_override:String=""):
 var species="oak"
 var region=RegionalArt.region_of(root)
 var path=root.scene_file_path
 if region=="mirefen" or path.ends_with("mirefen_river.tscn"):species="willow"
 if region=="kharholt":species="pine"
 if region=="nivehold":species="snowpine"
 if region=="canopy":species="canopy"
 if species_override!="":species=species_override
 var actor=Node3D.new();actor.name="RetroTree";root.add_child(actor);actor.position=pos;actor.scale=Vector3.ONE*size_
 var variant=abs(hash(Vector2(roundf(pos.x*2),roundf(pos.z*2))))%4
 RetroWorld.shadow(actor,Vector3(0,.048,0),3.7,2.2)
 RetroWorld.sprite(actor,"tree_"+species+"_"+str(variant),Vector3(0,-.18,.10),4.38 if species not in ["pine","snowpine"] else 3.65)
 # Original solid trunk and camera collision at exactly the same
 # location as the navigation footprint.
 CameraObstacles.box(actor,Vector3(0,2,0),Vector3(.8,4,.8))
 return actor
