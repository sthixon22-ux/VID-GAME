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

static func tree(root:Node3D,pos:Vector3,size_:float=1.0):
 var species="oak"
 if root.scene_file_path.ends_with("mirefen.tscn") or root.scene_file_path.ends_with("mirefen_river.tscn"):species="willow"
 if root.scene_file_path.ends_with("kharholt.tscn") or root.scene_file_path.ends_with("nivehold.tscn"):species="pine"
 if root.scene_file_path.ends_with("canopy.tscn"):species="canopy"
 var actor=Node3D.new();root.add_child(actor);actor.position=pos;actor.scale=Vector3.ONE*size_
 var rng=RandomNumberGenerator.new();rng.seed=int(absf(pos.x*137+pos.z*331))+55
 var tilt=Vector3(rng.randf_range(-.45,.45),0,rng.randf_range(-.45,.45))
 var bark=Art.surface(Color("70533d") if species!="willow" else Color("686353"),"wood",1.3)
 limb(actor,Vector3(0,-.17,0),Vector3(0,1.4,0),.38,.23,bark)
 limb(actor,Vector3(0,1.4,0),Vector3.UP*3.05+tilt,.23,.18,bark)
 limb(actor,Vector3.UP*3.05+tilt,Vector3.UP*4.45+tilt*1.5,.18,.075,bark)
 for j in 5:
  var a=j*TAU/5
  limb(actor,Vector3(cos(a)*.65,-.04,sin(a)*.65),Vector3(0,.43,0),.07,.19,bark)
 CameraObstacles.box(actor,Vector3(0,2,0),Vector3(.8,4,.8))
 var clusters=MultiMeshInstance3D.new()
 var multi=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D;multi.use_colors=true
 multi.mesh=crown_mesh(species)
 var count=14 if species!="pine" else 8
 multi.instance_count=count
 for i in count:
  var a=i*2.39996+rng.randf_range(-.23,.23)
  var spread=1.35 if i<9 else .72
  var y=4.2+float(i%4)*.42
  if species=="pine":spread=(1.-float(i)/count)*.38;y=3.+i*.45
  var p=Vector3(cos(a)*spread,y,sin(a)*spread)+tilt
  var scale_=Vector3(1.18,.85,1.14)*rng.randf_range(.8,1.13)
  if species=="willow":scale_=Vector3(.78,1.50,.8);p.y-=.55
  elif species=="pine":scale_=Vector3(1.65-float(i)*.13,1.1,1.65-float(i)*.13)
  elif species=="canopy":scale_*=1.24
  if species!="pine" and i<7:
   limb(actor,Vector3.UP*(2.5+float(i%3)*.26)+tilt,p-Vector3.UP*.45,.12,.055,bark)
  multi.set_instance_transform(i,Transform3D(Basis(Vector3.UP,a).scaled(scale_),p))
  var tone=rng.randf_range(.83,1.0);multi.set_instance_color(i,Color(tone,tone,lerpf(tone,1,.35)))
 # Merge all branches and roots of a tree into one draw call. The
 # existing world-space bark material preserves its grain.
 var trunk=SurfaceTool.new();trunk.begin(Mesh.PRIMITIVE_TRIANGLES)
 for child in actor.get_children():
  if child is MeshInstance3D and child.mesh:
   trunk.append_from(child.mesh,0,child.transform)
   actor.remove_child(child);child.queue_free()
 var trunk_mesh=MeshInstance3D.new();trunk_mesh.mesh=trunk.commit()
 trunk_mesh.material_override=bark;actor.add_child(trunk_mesh)
 multi.custom_aabb=AABB(Vector3(-4,1,-4),Vector3(8,8,8))
 clusters.multimesh=multi;clusters.material_override=paint()
 actor.add_child(clusters)
 return actor
