class_name RoomLayout
extends RefCounted
static func rect(cells:Dictionary,x0:int,x1:int,z0:int,z1:int):
 for x in range(x0,x1+1):
  for z in range(z0,z1+1):cells[Vector2i(x,z)]=true
static func expedition()->Dictionary:
 var cells={}
 # Six rooms joined by offset halls; side rooms contain mandatory puzzles and optional vaults.
 rect(cells,-3,3,-3,3)
 rect(cells,-12,-6,-3,3)
 rect(cells,-9,-1,-1,1)
 rect(cells,-2,2,-10,-2)
 rect(cells,-3,3,-12,-6)
 rect(cells,1,9,-10,-8)
 rect(cells,6,12,-12,-6)
 rect(cells,-10,-2,-10,-8)
 rect(cells,-10,-8,-19,-8)
 rect(cells,-12,-6,-21,-15)
 rect(cells,-1,1,-16,-10)
 rect(cells,-4,4,-22,-15)
 return cells
static func storm_spire()->Dictionary:
 var cells={}
 # Asymmetric route: first east tower, west signal chamber, second east
 # tower reached along the cliff, then the central lightning sanctuary.
 rect(cells,-3,3,-3,3)
 rect(cells,1,9,-1,1)
 rect(cells,6,12,-3,3)
 rect(cells,-2,2,-10,-2)
 rect(cells,-3,3,-12,-6)
 rect(cells,-9,-1,-10,-8)
 rect(cells,-12,-6,-12,-6)
 rect(cells,8,10,-19,-2)
 rect(cells,6,12,-21,-15)
 rect(cells,-1,1,-16,-10)
 rect(cells,-4,4,-22,-15)
 return cells
static func crown_vault()->Dictionary:
 var cells={}
 # An enclosed archive: western reading room, eastern upper gallery,
 # eastern crypt below it, and the central witness chamber.
 rect(cells,-3,3,-3,3)
 rect(cells,-12,-6,-3,3)
 rect(cells,-9,-1,-1,1)
 rect(cells,-2,2,-10,-2)
 rect(cells,-3,3,-12,-6)
 rect(cells,1,9,-10,-8)
 rect(cells,6,12,-12,-6)
 rect(cells,8,10,-19,-10)
 rect(cells,6,12,-21,-15)
 rect(cells,-1,1,-16,-10)
 rect(cells,-4,4,-22,-15)
 return cells
static func crucible()->Dictionary:
 var cells={}
 for cell in storm_spire():cells[Vector2i(-cell.x,cell.y)]=true
 return cells
static func citadel_keep()->Dictionary:
 var cells=expedition()
 # Deep citadel gallery and western prison annex; those extra rooms do
 # not bypass any of the three anchor screens.
 rect(cells,-13,-12,-21,-15)
 rect(cells,-12,-11,-18,-16)
 return cells
static func royal_keep()->Dictionary:
 var cells=storm_spire()
 # Symmetric audience antechamber and eastern keep galleries.
 rect(cells,12,13,-21,-15)
 rect(cells,12,13,-3,3)
 return cells
static func contains(cells:Dictionary,p:Vector3)->bool:
 return cells.has(Vector2i(floori((p.x+1)/2),floori((p.z+1)/2)))
static func build(root:Node3D,cells:Dictionary,color_:Color,gaps:Array=[]):
 var floor_mat=Art.surface(color_,"stone",1)
 var wall_mat=Art.surface(color_.lightened(.12),"stone",1)
 for cell in cells:
  var point=Vector3(cell.x*2,0,cell.y*2)
  if not gaps.has(cell):Art.box(root,point+Vector3(0,-.15,0),Vector3(2,.3,2),Color.WHITE).material_override=floor_mat
  for edge in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   if cells.has(cell+edge):continue
   var height=1.25 if edge==Vector2i.DOWN else 2.8
   var size_=Vector3(.2 if edge.x else 2.1,height,.2 if edge.y else 2.1)
   var wall=Art.box(root,point+Vector3(edge.x,height/2,edge.y),size_,Color.WHITE)
   wall.material_override=wall_mat
   CameraObstacles.box(root,wall.position,size_)
