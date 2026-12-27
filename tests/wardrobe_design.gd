extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+label)
func _ready():call_deferred("run")
func run():
 for sex in ["Male","Female"]:
  for name_ in ["Steel Cuirass","Knight’s Harness","Oathforged Plate","Runewoven Robe","Wildheart Mantle","Shadowstalker Leathers","Sunpriest Vestments","Wayfarer’s Wraps"]:
   var hero=HeroVisual.new({"Chest":name_,"Weapon":"Iron Sword","Shield":"Oak Shield","Helmet":"Steel Helm","Gauntlets":"Steel Gauntlets","Pants":"Steel Greaves","Boots":"Steel Sabatons"},{"class":"Warrior","sex":sex})
   add_child(hero)
   for i in 3:await get_tree().process_frame
   check(hero.find_child("Wardrobe_UpperChest",true,false)!=null,"Fitted armor chest decoration "+name_+" "+sex)
   for side in ["Left","Right"]:
    for slot in ["Gauntlets","Pants","Boots"]:
     var prop=hero.find_child("Equipped"+slot+side,true,false)
     check(prop!=null and prop.get_parent() is BoneAttachment3D,"Articulated limb armor "+slot+side)
   if WardrobeVisual.profile(name_).style=="robe":
    var skirt=hero.find_child("EquippedChestRobeSkirt",true,false)
    check(skirt!=null,"Robe has actual skinned skirt")
    if skirt:
     var weights=skirt.mesh.surface_get_arrays(0)[Mesh.ARRAY_WEIGHTS]
     check(Array(weights).any(func(w):return w>0.01 and w<.99),"Robe hem uses blended hip and leg skin weights")
   hero.play_action("Attack")
   for i in 3:await get_tree().process_frame
   hero.queue_free()
   await get_tree().process_frame
 print("Fitted wardrobe checks: %s Failures: %s" % [checks,failures])
 get_tree().quit(1 if failures else 0)
