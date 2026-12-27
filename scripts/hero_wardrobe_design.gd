class_name HeroWardrobeDesign
extends RefCounted
## Named armor uses existing hero body, face and skeletal clips. Added
## articulated trims are in normalized bind-space, fitted separately to
## each sex's actual skeleton instead of mirrored legacy paired props.
static func anchor(hero:HeroVisual,bone:String,offset:Vector3=Vector3.ZERO)->Node3D:
 var idx=hero.skeleton.find_bone(bone)
 if idx<0:return null
 var rest=hero.skeleton.global_transform*hero.skeleton.get_bone_global_rest(idx)
 var point=hero.to_local(rest.origin)+offset
 var holder=Node3D.new()
 holder.name="Wardrobe_"+bone
 var socket=hero.socket(bone);socket.add_child(holder)
 holder.transform=rest.affine_inverse()*hero.global_transform*Transform3D(Basis.IDENTITY,point)
 return holder

static func tones(entry:Dictionary,style:String)->Dictionary:
 var main=Color(entry.get("color","90a6b2"))
 var theme=str(entry.get("theme",""))
 var trim=Color("c4a569") if style=="plate" else Color("b6a27c")
 match theme:
  "knight":main=Color("7898aa");trim=Color("e4c486")
  "rune":trim=Color("b2bee4")
  "nature":trim=Color("c9b880")
  "shadow":trim=Color("a889bf")
  "sun":trim=Color("f2c76d")
  "storm":trim=Color("9bc4d5")
 return {"main":GearForge.paint(main,.65 if style=="plate" else .02,.39 if style=="plate" else .8),
 "bright":GearForge.paint(main.lightened(.36),.62 if style=="plate" else .02,.36),
 "trim":GearForge.paint(trim,.55 if style=="plate" else .15,.44),
 "dark":GearForge.paint(main.darkened(.40),.26,.70),"gem":GearForge.paint(trim.lightened(.1),.42,.35,.12 if theme in ["rune","storm","sun"] else 0.)}

static func apply(hero:HeroVisual):
 var chest_name=str(hero.gear.get("Chest","None"))
 var definition=WardrobeVisual.profile(chest_name)
 var entry=State.equipment_data.get(chest_name,{})
 if chest_name!="None":
  var p=tones(entry,definition.style)
  var theme=str(entry.get("theme",""))
  var female=hero.sex=="Female"
  var chest=anchor(hero,"UpperChest",Vector3(0,.025,-.15 if female else -.175))
  if definition.style=="plate":
   var w=.153 if female else .177
   GearForge.plate(chest,[[-w,.10],[-w*.78,.145],[0,.125],[w*.78,.145],[w,.10],[w*.87,-.08],[0,-.145],[-w*.87,-.08]],.047,p.main,p.bright,.17)
   GearForge.plate(chest,[[-w*.79,.055],[-.045,.09],[0,.04],[.045,.09],[w*.79,.055],[.08,.01],[0,-.115],[-.08,.01]],.019,p.trim,p.bright,.20,-.030)
   GearForge.plate(chest,[[0,.052],[-.032,.004],[0,-.060],[.032,.004]],.018,p.gem,p.trim,.15,-.046)
   for side in [-1,1]:
    var shoulder=anchor(hero,"LeftUpperArm" if side<0 else "RightUpperArm",Vector3(side*.015,.015,-.025))
    GearForge.plate(shoulder,[[side*-.047,-.049],[side*-.018,.065],[side*.07,.10],[side*.128,.06],[side*.141,-.025],[side*.09,-.085]],.11,p.main,p.trim,.25)
  else:
   # Embroidered collar clasp and a small stylized travel cloak brooch.
   # These details stand clear of arms; no rigid torso armor on cloth.
   for sign_ in [-1,1]:
    GearForge.plate(chest,[[sign_*.012,.082],[sign_*.10,.115],[sign_*.113,.085],[sign_*.052,.015]],.012,p.trim,p.bright,.13)
   var seal=GearForge.plate(chest,[[0,.047],[-.029,.006],[0,-.041],[.029,.006]],.028,p.gem,p.trim,.19,-.012)
   if theme in ["shadow","nature","storm","rune","sun","cloth"]:
    var sash=anchor(hero,"Hips",Vector3(0,.065,-.145))
    GearForge.plate(sash,[[-.12,.026],[-.08,.04],[.115,.036],[.125,-.027],[-.115,-.036]],.025,p.dark,p.trim,.15)
    GearForge.plate(sash,[[0,.034],[-.026,0],[0,-.034],[.026,0]],.016,p.trim,p.bright,.15,-.021)
 for slot in ["Gauntlets","Pants","Boots"]:
  var item=str(hero.gear.get(slot,"None"))
  if item=="None":continue
  var data:Dictionary=State.equipment_data[item]
  var p=tones(data,str(data.style))
  for side in [-1,1]:
   var name_="Left" if side<0 else "Right"
   var bone=name_+{"Gauntlets":"LowerArm","Pants":"LowerLeg","Boots":"Foot"}[slot]
   var node=anchor(hero,bone)
   node.name="Equipped"+slot+name_
   if slot=="Gauntlets":
    # Bind-space arm axis extends laterally from elbow to wrist.
    GearForge.plate(node,[[side*.045,-.039],[side*.025,.037],[side*.11,.052],[side*.18,.040],[side*.19,-.04],[side*.10,-.059]],.092,p.main,p.trim,.21,-.015)
    GearForge.plate(node,[[side*.075,.018],[side*.15,.025],[side*.16,-.012],[side*.08,-.023]],.015,p.dark,p.bright,.20,-.071)
   elif slot=="Pants":
    GearForge.plate(node,[[-.058,.02],[-.066,-.14],[-.052,-.31],[.054,-.31],[.067,-.14],[.058,.02],[0,.051]],.076,p.main,p.trim,.20,-.052)
    GearForge.plate(node,[[0,-.035],[-.031,-.13],[0,-.27],[.031,-.13]],.018,p.dark,p.bright,.20,-.10)
   else:
    var foot=Art.shape(node,Vector3(0,-.012,-.055),Vector3(.128,.10,.23),Color(data.color))
    foot.material_override=p.main
    for j in 3:
     var toe=Art.box(node,Vector3(0,.018,-.125+j*.045),Vector3(.112,.026,.039),Color(data.color))
     toe.material_override=p.trim if j==0 else p.bright

static func demon_head(hero:HeroVisual):
 if hero.has_meta("demon_head_applied"):return
 hero.set_meta("demon_head_applied",true)
 var head=anchor(hero,"Head",Vector3(0,.21,-.045))
 for side in [-1,1]:
  CreatureSculpt.branch(head,Vector3(side*.105,-.035,.03),Vector3(side*.19,.12,.10),.047,.004,Color("725349"),Vector3(side*.04,.055,0))
  CreatureSculpt.branch(head,Vector3(side*.108,-.024,.025),Vector3(side*.146,.045,.047),.031,.027,Color("ae8062"))

static func crown(hero:HeroVisual,court:String):
 var head=anchor(hero,"Head",Vector3(0,.21,-.043))
 var metal=Color("bea575") if court=="aldren" else Color("9d7866")
 var jewel=Color("538da7") if court=="aldren" else Color("d28f80")
 CompanionDesign.band(head,Vector3.ZERO,.133,.018,metal,Vector3.ZERO,Vector3(1.08,1.0,1.05))
 for i in 7:
  var a=i*TAU/7
  var tip=CompanionDesign.plume(head,Vector3(cos(a)*.133,0,sin(a)*.133),Vector3(cos(a)*.150,.10+(.04 if i==0 else .0),sin(a)*.150),.028,.016,Vector3(0,.02,0),metal,metal.lightened(.28),.55)
 CompanionDesign.gem(head,Vector3(0,.041,-.146),Vector3(.034,.057,.018),jewel,.21)
