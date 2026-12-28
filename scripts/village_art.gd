class_name VillageArt
extends RefCounted
static func bounds(node: Node3D, parent: Transform3D=Transform3D.IDENTITY) -> AABB:
 var transform_=parent*node.transform
 var result=AABB()
 if node is MeshInstance3D: result=transform_*node.get_aabb()
 for child in node.get_children():
  if child is Node3D:
   var child_bounds=bounds(child,transform_)
   if child_bounds.size.length()>0:
    result=child_bounds if result.size.length()==0 else result.merge(child_bounds)
 return result
static func piece(root: Node3D, model: String, point: Vector3, dimensions: Vector3, yaw: float=0) -> Node3D:
 var holder=Node3D.new()
 holder.name=model
 root.add_child(holder)
 holder.position=point
 holder.rotation.y=yaw
 if model=="Floor_UnevenBrick":
  var floor_=Art.box(holder,Vector3(0,dimensions.y*.5,0),dimensions,Color.WHITE)
  floor_.material_override=RetroWorld.material(Color.WHITE,"paving",true)
 elif model=="Prop_Crate":
  RetroWorld.shadow(holder,Vector3(0,.042,0),dimensions.x,dimensions.z)
  RetroWorld.sprite(holder,"crate",Vector3(0,0,dimensions.z*.16),dimensions.x)
 elif model=="Window_Wide_Flat1":
  RegionalArt.window(holder,Vector3.ZERO,Color("e8c891"),Color("745448"),Color("6bafc9"),false)
 else:
  # Other physical scenery, if added in future, retains its original
  # footprint while using the new palette nearest texture.
  var block=Art.box(holder,Vector3(0,dimensions.y*.5,0),dimensions,Color("ad865b"))
  block.material_override=Art.surface(Color("ad865b"),"wood")

 return holder
static func cottage(root:Node3D,point:Vector3):
 var region=RegionalArt.region_of(root)
 var service=""
 for entry in TownServices.DOORS.get(region,[]):
  if entry[0].distance_to(point+Vector3(0,0,3))<.3:service=entry[1];break
 return RegionalArt.house(root,point,region,service)
