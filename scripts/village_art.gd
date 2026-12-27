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
 var asset=load("res://assets/vendor/quaternius_village/%s.gltf" % model).instantiate()
 for mesh in asset.find_children("*","MeshInstance3D",true,false):
  for i in mesh.mesh.get_surface_count():
   var material=mesh.get_active_material(i)
   if material is StandardMaterial3D:
    var surface:StandardMaterial3D=material.duplicate()
    surface.normal_scale=.3
    surface.roughness=.85
    surface.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    mesh.set_surface_override_material(i,surface)
 var box=bounds(asset)
 var scale_=dimensions/Vector3(maxf(box.size.x,0.01),maxf(box.size.y,0.01),maxf(box.size.z,0.01))
 holder.add_child(asset)
 asset.scale=scale_
 asset.position=-Vector3(box.get_center().x,box.position.y,box.get_center().z)*scale_
 return holder
static func cottage(root:Node3D,point:Vector3):
 var region=RegionalArt.region_of(root)
 var service=""
 for entry in TownServices.DOORS.get(region,[]):
  if entry[0].distance_to(point+Vector3(0,0,3))<.3:service=entry[1];break
 return RegionalArt.house(root,point,region,service)
