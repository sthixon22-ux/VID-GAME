extends Node3D
var checks=0
var failures=0
func _ready():call_deferred("run")
func check(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error(label)
func frame(texture:Texture2D,di:int=0,pose:int=0)->Image:
 return texture.get_image().get_region(Rect2i(pose*128,di*128,128,128))
func digest(image:Image)->String:return image.get_data().hex_encode().sha256_text()
func run():
 State.reset()
 var gear={"Chest":"Knight’s Harness","Weapon":"Dragonbone Greatsword","Helmet":"Steel Helm","Pants":"Steel Greaves","Boots":"Steel Sabatons","Accessory":"Sunstone Pendant","Gauntlets":"None","Shield":"None"}
 var preview=Image.create_empty(128*4,128*5,false,Image.FORMAT_RGBA8)
 preview.fill(Color("26384c"))
 var appearance={"class":"Paladin","sex":"Male","skin":1,"hair":1,"dye":0}
 var exact=RetroActorSprite.humanoid_texture(gear,appearance)
 check(exact.get_width()==1024 and exact.get_height()==512,"Actual game humanoid frame atlas is 128px")
 var meta:Array=HumanArt.catalog.bodies["Knight’s Harness|Male"][2]
 var seen={}
 for di in 4:
  var data:Dictionary=meta[di]
  var head:Array=data.head
  check(int(head[3])<=23 and int(head[2])<=25,"True compact head proportions for direction "+str(di))
  var image=frame(exact,di)
  var bounds=image.get_used_rect()
  check(bounds.end.y>=118 and bounds.end.y<=122,"Exact costume touches actual actor floor "+str(di))
  check(bounds.position.x>=1 and bounds.end.x<=128,"Held Dragonbone silhouette stays inside sprite "+str(di))
  var key=digest(image);check(not seen.has(key),"Distinct rotating view "+str(di));seen[key]=true
  var angle=frame(exact,di,4)
  check(digest(angle)!=key,"Distinct attack ready/lunge equipment frame "+str(di))
  var attack_bounds=angle.get_used_rect()
  check(attack_bounds.position.x>=1 and attack_bounds.end.x<=127,"Complete weapon tip stays visible during attack "+str(di))
  var dead=frame(exact,di,6).get_used_rect()
  check(dead.size.x>dead.size.y*1.5 and dead.end.y>=118,"Hero defeat is genuinely grounded "+str(di))
  preview.blend_rect(image,Rect2i(0,0,128,128),Vector2i(di*128,0))
  preview.blend_rect(frame(exact,di,4),Rect2i(0,0,128,128),Vector2i(di*128,128))
 var no_helm=gear.duplicate();no_helm.Helmet="None"
 var no_helm_art=RetroActorSprite.humanoid_texture(no_helm,appearance)
 for di in 4:preview.blend_rect(frame(no_helm_art,di),Rect2i(0,0,128,128),Vector2i(di*128,256))
 var female=appearance.duplicate();female.sex="Female";female.skin=2;female.hair=2
 var fem_art=RetroActorSprite.humanoid_texture(gear,female)
 for di in 4:preview.blend_rect(frame(fem_art,di),Rect2i(0,0,128,128),Vector2i(di*128,384))
 var fem_no_helm=RetroActorSprite.humanoid_texture(no_helm,female)
 for di in 4:preview.blend_rect(frame(fem_no_helm,di),Rect2i(0,0,128,128),Vector2i(di*128,512))
 check(digest(frame(fem_art))!=digest(frame(exact)),"Female appearance and skin selection alter actual costume")
 for slot in ["Helmet","Pants","Boots","Accessory","Weapon","Chest"]:
  var copy=gear.duplicate();copy[slot]="None"
  check(digest(frame(RetroActorSprite.humanoid_texture(copy,appearance)))!=digest(frame(exact)),"Visible individual gear removal: "+slot)
 var glove=gear.duplicate();glove.Gauntlets="Steel Gauntlets"
 check(digest(frame(RetroActorSprite.humanoid_texture(glove,appearance)))!=digest(frame(exact)),"Visible fitted gauntlet change")
 var base=gear.duplicate();base.Helmet="None"
 var looks=[]
 for sex in ["Male","Female"]:
  for skin in [0,2]:
   for hair in [0,2]:
    var app={"class":"Paladin","sex":sex,"skin":skin,"hair":hair}
    var face=frame(RetroActorSprite.humanoid_texture(base,app))
    var key=digest(face);check(not looks.has(key),"Distinct full-body customization "+str(app));looks.append(key)
 var all_armors={}
 for name in State.equipment_data:
  if State.equipment_data[name].slot!="Chest":continue
  for sex in ["Male","Female"]:
   var key=name+"|"+sex
   check(HumanArt.catalog.bodies.has(key),"Authored complete armor anatomy "+key)
   var texture=RetroActorSprite.humanoid_texture({"Chest":name},{"class":"Paladin","sex":sex})
   var hash=digest(frame(texture))
   check(not all_armors.has(hash),"Independent actual armor image "+key);all_armors[hash]=true
 check(all_armors.size()==60,"All thirty complete armor designs and both sexes")
 for name in HumanArt.catalog.weapons:
  # Test unusually wide weapons at all practical grip extremes, ensuring
  # frame-preserving scale rather than relying on the old image clip.
  var prop=HumanArt.held_weapon(name,2,false)
  var target=HumanArt.blank()
  HumanArt.place_weapon(target,prop,Vector2i(87,62))
  var weapon_box=target.get_used_rect()
  check(weapon_box.has_area() and weapon_box.position.x>=3 and weapon_box.end.x<=125 and weapon_box.position.y>=3 and weapon_box.end.y<=125,"Unclipped attack weapon "+name)
 var icon=RetroActorSprite.item_texture("Dragonbone Greatsword")
 check(icon.get_width()>65 and icon.get_height()>65,"Actual detailed Dragonbone source item art")
 var path=OS.get_environment("HUMAN_PREVIEW_PATH")
 if not path.is_empty():
  preview.save_png(path)
 print("Human art checks: %d Failures: %d"%[checks,failures])
 get_tree().quit(1 if failures else 0)
