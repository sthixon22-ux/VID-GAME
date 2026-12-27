class_name CreatureSculpt
extends RefCounted
## Original mesh primitives for hand-shaped fantasy creatures. Unlike bare
## spheres/cones, ring profiles describe crowns, cheeks, shells and tapering
## limbs with integrated surface facets and slightly irregular cross-sections.
static func clay(color:Color,metal:float=0.,roughness:float=.82,glow:float=0.)->StandardMaterial3D:
 return GearForge.paint(color,metal,roughness,glow)

static func loft(root:Node3D,levels:Array,color:Color,sides:int=12,irregular:float=.06,metal:float=0.,roughness:float=.8,smooth:bool=true):
 var rows:Array=[]
 for i in levels.size():
  # [center, radius X, radius Z]; center can curve along the Y profile.
  var item=levels[i]
  var center:Vector3=item[0];var rx:float=item[1];var rz:float=item[2]
  var row=[]
  for j in range(sides):
   var a=j*TAU/sides
   var k=1.+irregular*sin(j*2.399+i*.74)
   row.append(center+Vector3(cos(a)*rx*k,0,sin(a)*rz*k))
  rows.append(row)
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 if not smooth:st.set_smooth_group(-1)
 for i in range(rows.size()-1):
  for j in sides:
   var k=(j+1)%sides
   for v in [rows[i][j],rows[i+1][j],rows[i+1][k],rows[i][j],rows[i+1][k],rows[i][k]]:
    var shade=.82+.18*clampf(float(i)/float(maxi(1,rows.size()-2)),0.,1.)+.035*sin(j*2.4+i*.7)
    st.set_color(Color(shade,shade,shade))
    st.add_vertex(v)
 for i in [0,rows.size()-1]:
  var center:Vector3=levels[i][0]
  for j in sides:
   for v in [center,rows[i][(j+1)%sides],rows[i][j]]:
    st.set_color(Color.WHITE if i>0 else Color(.8,.8,.8));st.add_vertex(v)
 st.generate_normals()
 var mesh=MeshInstance3D.new();mesh.mesh=st.commit();var material=clay(color,metal,roughness);material.vertex_color_use_as_albedo=true;mesh.material_override=material
 root.add_child(mesh)
 return mesh

static func form(root:Node3D,center:Vector3,size_:Vector3,color:Color,facets:int=12,irregular:float=.045,metal:float=0.,roughness:float=.8,smooth:bool=true):
 var rows=[]
 for i in range(9):
  var t=float(i)/8.*PI
  rows.append([Vector3.UP*(-cos(t)*size_.y*.5),maxf(.001,sin(t)*size_.x*.5),maxf(.001,sin(t)*size_.z*.5)])
 var result=loft(root,rows,color,facets,irregular,metal,roughness,smooth)
 result.position=center
 return result

static func branch(root:Node3D,a:Vector3,b:Vector3,r0:float,r1:float,color:Color,curve:Vector3=Vector3.ZERO,smooth:bool=true):
 var delta=b-a
 var axis=delta.normalized()
 var normal=axis.cross(Vector3.FORWARD).normalized()
 if normal.length()<.1:normal=Vector3.RIGHT
 var across=axis.cross(normal).normalized()
 var rings=[]
 for i in range(6):
  var t=float(i)/5.
  var center=a.lerp(b,t)+curve*sin(t*PI)
  var radius=lerpf(r0,r1,t)
  var ring=[]
  for j in range(10):
   var angle=j*TAU/10
   var factor=1+.045*cos(j*2.4+i)
   ring.append(center+(normal*cos(angle)+across*sin(angle))*radius*factor)
  rings.append(ring)
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 if not smooth:st.set_smooth_group(-1)
 for i in range(5):
  for j in 10:
   var k=(j+1)%10
   for v in [rings[i][j],rings[i+1][j],rings[i+1][k],rings[i][j],rings[i+1][k],rings[i][k]]:st.add_vertex(v)
 for i in [0,5]:
  var c=a if i==0 else b
  for j in 10:
   for v in [c,rings[i][j],rings[i][(j+1)%10]]:st.add_vertex(v)
 st.generate_normals()
 var mesh=MeshInstance3D.new();mesh.mesh=st.commit();mesh.material_override=clay(color)
 root.add_child(mesh)
 return mesh

static func eyes(root:Node3D,center:Vector3,spacing:float,radius:float,iris:Color,angry:bool=false):
 for side in [-1,1]:
  var x=side*spacing
  var white=form(root,center+Vector3(x,0,0),Vector3(radius*2.0,radius*1.22,radius*.37),Color("eee6ca"),12,.02)
  white.rotation.z=side*(.20 if angry else -.10)
  form(root,center+Vector3(x,-.007,-radius*.18),Vector3(radius*.92,radius*.98,radius*.24),iris,12,.02)
  form(root,center+Vector3(x,-.007,-radius*.30),Vector3(radius*.40,radius*.64,radius*.15),Color("242931"),10)
  form(root,center+Vector3(x-radius*.10,radius*.18,-radius*.40),Vector3.ONE*radius*.22,Color.WHITE,8,0.)
