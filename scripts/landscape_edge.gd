class_name LandscapeEdge
extends RefCounted
## A continuous, walkable-side shoreline/cliff face. The toe is precisely the
## existing traversable boundary, so the visual never hides a second barrier.
## Pass the outward horizontal normal (away from the walkable world).
static func bluff(root:Node3D,a:Vector3,b:Vector3,outward:Vector3,stone:Color,cap:Color,height:float=5.0,reach:float=9.0):
 var container=Node3D.new()
 container.name="LandscapeBoundary"
 root.add_child(container)
 container.set_meta("edge_a",a)
 container.set_meta("edge_b",b)
 container.set_meta("outward",outward)
 var n=maxi(1,ceili(a.distance_to(b)/3.0))
 var tangent=(b-a).normalized()
 var points:Array=[]
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in range(n+1):
  var p=a.lerp(b,float(i)/n)
  var seed=sin(p.x*.37+p.z*.71)+sin(p.x*.19-p.z*.23)
  var h=height*(1+.18*seed)
  points.append([p,p+outward*(.75+.12*seed)+Vector3.UP*h*.30,p+outward*(2.5+.35*seed)+Vector3.UP*h*.78,p+outward*(4.1+.35*seed)+Vector3.UP*h,p+outward*reach+Vector3.UP*(h*.8)])
 for i in range(n):
  for j in range(4):
   var color=stone.lerp(cap, .75 if j>=2 else .08*j).lightened(.045*sin(i*2.4+j*1.8))
   var vertices=[points[i][j],points[i][j+1],points[i+1][j+1],points[i+1][j]]
   for idx in [0,1,2,0,2,3]:
    surface.set_color(color)
    surface.add_vertex(vertices[idx])
 surface.generate_normals()
 var mesh=MeshInstance3D.new()
 mesh.mesh=surface.commit()
 var material=StandardMaterial3D.new()
 material.vertex_color_use_as_albedo=true
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 material.roughness=.96
 mesh.material_override=material
 container.add_child(mesh)
 # Camera collision is out of the playable ground; the rendered rock foot
 # touches the same coordinates used by the navigation predicate.
 for i in range(n):
  var middle=a.lerp(b,(float(i)+.5)/n)+outward*2.4+Vector3.UP*height*.46
  var along=a.distance_to(b)/n
  var size_=Vector3(along+.1,height*.95,4.5) if absf(tangent.x)>.5 else Vector3(4.5,height*.95,along+.1)
  CameraObstacles.box(container,middle,size_)
 return container

static func woodland(root:Node3D):
 var rock=Color("777b65")
 var meadow=Color("627f48")
 bluff(root,Vector3(-27,0,17),Vector3(-27,0,-81),Vector3.LEFT,rock,meadow,4.4)
 bluff(root,Vector3(-27,0,-81),Vector3(78,0,-81),Vector3.FORWARD,rock,meadow,7.0)
 bluff(root,Vector3(78,0,-81),Vector3(78,0,-31),Vector3.RIGHT,rock,meadow,5.8)
 bluff(root,Vector3(78,0,-31),Vector3(18,0,-31),Vector3.BACK,rock,meadow,5.2)
 bluff(root,Vector3(18,0,-31),Vector3(18,0,17),Vector3.RIGHT,rock,meadow,3.6)
 bluff(root,Vector3(18,0,17),Vector3(-27,0,17),Vector3.BACK,rock,meadow,4.0)
 # A distinctive gatehouse is a real travel marker rather than a road to nowhere.
 road_gate(root,Vector3(0,0,13),Color("a8a18c"),Color("75523c"))

static func frontier(root:Node3D,info:Dictionary):
 var stone=Color(info.rock).lightened(.11)
 var cap=Color(info.color).darkened(.08)
 var height=5.0
 match str(info.mechanic):
  "mirrors":height=6.8
  "heat":height=8.2;cap=Color("d9e4ee")
  "wind":height=3.8
  "ancestral":height=10.5;cap=stone.lightened(.22)
  "wards","coolant","anchors":height=8.0
  "decrees":height=4.6
 bluff(root,Vector3(-43,0,25),Vector3(-43,0,-65),Vector3.LEFT,stone,cap,height)
 bluff(root,Vector3(-43,0,-65),Vector3(43,0,-65),Vector3.FORWARD,stone,cap,height*1.3)
 bluff(root,Vector3(43,0,-65),Vector3(43,0,25),Vector3.RIGHT,stone,cap,height)
 bluff(root,Vector3(43,0,25),Vector3(-43,0,25),Vector3.BACK,stone,cap,height*.85)
 road_gate(root,Vector3(0,0,13),stone,cap)
 if not str(info.next).is_empty() or str(info.mechanic)=="wards":
  road_gate(root,Vector3(36,0,-43),stone,cap)

static func gate_clear(pos:Vector3,point:Vector3)->bool:
 for side in [-1,1]:
  var delta=pos-(point+Vector3(side*3.2,0,0))
  if absf(delta.x)<.72 and absf(delta.z)<.67:return false
 return true

static func road_gate(root:Node3D,point:Vector3,stone:Color,roof:Color):
 # Open arch with a low plinth and a distinct, readable silhouette. The
 # existing interaction is in its center; columns remain beyond its radius.
 for side in [-1,1]:
  var p=point+Vector3(side*3.2,0,0)
  Art.box(root,p+Vector3(0,.25,0),Vector3(1.25,.5,1.1),stone.darkened(.15))
  Art.box(root,p+Vector3(0,1.9,0),Vector3(.8,3.5,.75),stone)
  CameraObstacles.box(root,p+Vector3(0,1.75,0),Vector3(.85,3.5,.8))
  Art.box(root,p+Vector3(0,3.45,0),Vector3(1.1,.28,1.02),stone.lightened(.2))
  Art.shape(root,p+Vector3(0,3.98,0),Vector3(1.34,.95,1.25),roof,"cone")
 Art.box(root,point+Vector3(0,3.1,0),Vector3(6.4,.38,.68),stone.darkened(.06))
 Art.box(root,point+Vector3(0,3.4,0),Vector3(4.8,.18,.58),roof)

static func mirefen(root:Node3D):
 var stone=Color("535d51")
 var moss=Color("657c49")
 bluff(root,Vector3(-20,0,13),Vector3(-20,0,-67),Vector3.LEFT,stone,moss,3.0)
 bluff(root,Vector3(-20,0,-67),Vector3(20,0,-67),Vector3.FORWARD,stone,moss,4.0)
 bluff(root,Vector3(20,0,-67),Vector3(20,0,13),Vector3.RIGHT,stone,moss,3.0)
 bluff(root,Vector3(20,0,13),Vector3(-20,0,13),Vector3.BACK,stone,moss,3.5)
 road_gate(root,Vector3(0,0,8),stone,moss)
 ## Every forbidden marsh bay is deep water, with shoreline exactly on the
 ## walking polygon. No grass surface that looks safe on the wrong side.
 var water=ShaderMaterial.new()
 water.shader=load("res://assets/shaders/water.gdshader")
 water.set_shader_parameter("deep_color",Color("24464b"))
 water.set_shader_parameter("shallow_color",Color("64887f"))
 for side in [-1,1]:
  var low=-59.0 if side<0 else -49.0
  var high=-30.0 if side<0 else -23.0
  for bounds in [[-67.0,low,6.0,20.0],[low,high,15.0,20.0],[high,-18.0,6.0,20.0]]:
   var x0:float=bounds[2];var x1:float=bounds[3]
   var z0:float=bounds[0];var z1:float=bounds[1]
   Art.box(root,Vector3(side*(x0+x1)*.5,.018,(z0+z1)*.5),Vector3(x1-x0,.025,z1-z0),Color.WHITE).material_override=water
   # Dry bank has a low raised lip and reeds, rather than an unexplained stop.
   for j in range(ceili((z1-z0)/2.7)):
    var z=z0+(j+.5)*2.7
    if z>=z1:continue
    for k in 3:
     var reed=Art.shape(root,Vector3(side*(x0+.18+.12*k),.32+.12*k,z+.12*k),Vector3(.07,.65+.24*k,.07),Color("899569"),"cone")
     reed.rotation.z=side*(k-1)*.12

## Continuous tapered trail ribbons, no bright rectangular road stubs.
static func trail(root:Node3D,points:Array,width:float,material:Material):
 var samples:Array[Vector3]=[]
 for i in range(points.size()-1):
  var a:Vector3=points[maxi(0,i-1)]
  var b:Vector3=points[i]
  var c:Vector3=points[i+1]
  var d:Vector3=points[mini(points.size()-1,i+2)]
  var steps=maxi(3,ceili(b.distance_to(c)*1.2))
  for j in range(steps):
   samples.append(b.cubic_interpolate(c,a,d,float(j)/steps))
 samples.append(points[-1])
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var pairs:Array=[]
 for i in samples.size():
  var tangent=(samples[mini(i+1,samples.size()-1)]-samples[maxi(0,i-1)]).normalized()
  var side=Vector3(-tangent.z,0,tangent.x)
  var half=width*.5*(.93+.1*sin(i*.28)+.06*sin(i*.74))
  pairs.append([samples[i]+side*half+Vector3.UP*.025,samples[i]-side*half+Vector3.UP*.025])
 for i in range(pairs.size()-1):
  var corners=[pairs[i][0],pairs[i+1][0],pairs[i+1][1],pairs[i][1]]
  for index in [0,1,2,0,2,3]:
   st.set_uv(Vector2(0 if index<2 else 1,float(i+(1 if index in [1,2] else 0))))
   st.add_vertex(corners[index])
 st.generate_normals()
 var path=MeshInstance3D.new()
 path.mesh=st.commit()
 if material is ShaderMaterial and material.shader.resource_path.ends_with("fantasy_ground.gdshader"):
  var ribbon=material.duplicate()
  ribbon.set_shader_parameter("ribbon",true)
  path.material_override=ribbon
 else:path.material_override=material
 path.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(path)
