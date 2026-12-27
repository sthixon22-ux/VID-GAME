extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+label)
func _ready():call_deferred("run")
func run():
 State.reset()
 var identities={}
 for name_ in State.equipment_data:
  var e:Dictionary=State.equipment_data[name_]
  if not e.slot in ["Weapon","Shield","Accessory"]:continue
  var item=GearVisual.item(name_)
  add_child(item)
  check(item.has_meta("forged_family"),"Forged mesh exists: "+name_)
  var mesh_count=0
  for mesh in item.find_children("*","MeshInstance3D",true,false):
   check(mesh.mesh!=null and mesh.mesh.get_surface_count()>0,"Valid mesh surface: "+name_)
   if mesh.mesh!=null and mesh.mesh.get_surface_count()>0:mesh_count+=1
  var bounds=GearVisual.bounds(item)
  check(mesh_count>=4 and bounds.size.length()>.2 and bounds.size.length()<3.4,"Readable grippable prop: "+name_)
  var family=str(e.get("weapon_type","accessory"))
  if family not in ["shield","accessory"]:
   var grip=0.0 if family=="bow" else (-.25 if family in ["greatsword","axe","hammer","spear","scythe","staff"] else -.08)
   if family!="claws":check(bounds.has_point(Vector3(0,grip,0)),"Weapon geometry contains grip anchor: "+name_)
   else:check(bounds.end.z<.035,"Claw silhouette leaves the palm open: "+name_)
  if family=="bow":
   check(item.find_children("Bowstring*","MeshInstance3D",true,false).size()==2,"Bow has two string segments: "+name_)
   check(bounds.position.y<=-.97 and bounds.end.y>=.97,"Bow spans original exact string anchors: "+name_)
  if e.has("theme"):check(item.has_meta("equipment_theme"),"Item retains lore theme: "+name_)
  item.queue_free()
 # Test the actual hero socket grip math for both body types and all families.
 for sex in ["Male","Female"]:
  for name_ in ["Iron Sword","Greatsword","Iron Axe","War Hammer","Training Spear","Field Scythe","Oak Staff","Woodland Bow","Twin Daggers","Bone Wand","Iron Mace","Traveler Claws"]:
   var hero=HeroVisual.new({"Chest":"Steel Cuirass","Weapon":name_,"Shield":"None"},{"class":"Warrior","sex":sex})
   add_child(hero)
   hero.player.advance(.1)
   for i in 3:await get_tree().process_frame
   var prop=hero.weapon_prop
   var anchor=Vector3(0,hero.weapon_grip_y,0) if hero.weapon_family!="bow" else Vector3.ZERO
   check((prop.transform*anchor).distance_to(hero.palm_offset)<.005,"Weapon grip coincides with palm: "+name_+" "+sex)
   check(prop.get_parent() is BoneAttachment3D,"Actual weapon socket: "+name_+" "+sex)
   hero.queue_free()
   await get_tree().process_frame
 print("Forged gear checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
