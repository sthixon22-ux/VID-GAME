class_name WyvernDesign
extends RefCounted
## Original dragon anatomy on the established four-limbed skeleton:
## shaped torso/head, separate bone-bound limb volumes, segmented tail,
## and a skin-weighted curved membrane. Companion and guardians have
## distinct anatomy/pigments instead of the previous vendor round face.
static func point(actor:Node3D,bone:String)->Vector3:
 return actor.to_local(actor.skeleton.to_global(actor.skeleton.get_bone_global_rest(actor.skeleton.find_bone(bone)).origin))
static func anchor(actor:Node3D,bone:String)->Node3D:
 var piece=CompanionDesign.mount(actor,bone,point(actor,bone))
 piece.get_parent().name="Wyvern_"+bone.replace(".","_")
 return piece
static func skinpoint(actor:Node3D,p:Vector3)->Vector3:
 return actor.skeleton.to_local(actor.to_global(p))
static func skin_vertex(st:SurfaceTool,actor:Node3D,p:Vector3,bones:PackedInt32Array,weights:PackedFloat32Array,color:Color):
 st.set_bones(bones);st.set_weights(weights);st.set_color(color)
 st.add_vertex(skinpoint(actor,p))

static func membrane(actor:Node3D,side:String,sign_:float,color:Color):
 var rig:Skeleton3D=actor.skeleton
 var shoulder=point(actor,"UpperWingArm."+side)
 var wrist=point(actor,"WingHand."+side)
 var torso=point(actor,"Torso")
 var elbow=point(actor,"LowerWingArm."+side)
 # Fan ribs curve backward and end in three scalloped points. The root
 # joins the torso; skin weights blend between wrist, upper arm and trunk.
 var tips=[Vector3(sign_*1.40,.61,.10),Vector3(sign_*1.25,.42,.55),Vector3(sign_*.85,.40,.82)]
 var root=torso+Vector3(sign_*.16,-.18,.36)
 var outline:Array[Vector3]=[shoulder,elbow,tips[0],tips[0].lerp(tips[1],.5).lerp(wrist,.24),tips[1],tips[1].lerp(tips[2],.5).lerp(wrist,.24),tips[2],tips[2].lerp(root,.52).lerp(wrist,.15),root]
 var wi=rig.find_bone("WingHand."+side);var ui=rig.find_bone("UpperWingArm."+side);var ei=rig.find_bone("LowerWingArm."+side);var ti=rig.find_bone("Torso")
 var blend:Array[Vector4]=[Vector4(0,1,0,0),Vector4(0,0,1,0),Vector4(1,0,0,0),Vector4(1,0,0,0),Vector4(1,0,0,0),Vector4(1,0,0,0),Vector4(1,0,0,0),Vector4(.48,0,0,.52),Vector4(0,0,0,1)]
 var bones=PackedInt32Array([wi,ui,ei,ti])
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 const SUB=5
 for sector in range(outline.size()-1):
  var a=outline[sector];var b=outline[sector+1]
  var aw:Vector4=blend[sector];var bw:Vector4=blend[sector+1]
  var rows=[]
  for row in range(SUB+1):
   var values=[]
   var u=float(row)/SUB
   for j in range(SUB+1):
    var v=float(j)/SUB
    var p=wrist.lerp(a.lerp(b,v),u)
    p.y+=.035*sin(u*PI)*sin(v*PI)
    var w=Vector4(1,0,0,0).lerp(aw.lerp(bw,v),u)
    values.append([p,PackedFloat32Array([w.x,w.y,w.z,w.w]),Color.WHITE.darkened(.20*(1.-sin(u*PI))+.05*absf(v-.5))])
   rows.append(values)
  for i in range(SUB):
   for j in range(SUB):
    for coords in [[i,j],[i+1,j],[i+1,j+1],[i,j],[i+1,j+1],[i,j+1]]:
     var value=rows[coords[0]][coords[1]]
     skin_vertex(st,actor,value[0],bones,value[1],value[2])
 st.generate_normals()
 var membrane_=MeshInstance3D.new();membrane_.name="CurvedWingMembrane_"+side
 membrane_.mesh=st.commit()
 var skin=Skin.new()
 for i in rig.get_bone_count():skin.add_bind(i,rig.get_bone_global_rest(i).affine_inverse())
 membrane_.skin=skin;rig.add_child(membrane_);membrane_.skeleton=membrane_.get_path_to(rig)
 var mat=CreatureSculpt.clay(color,0.08,.73);mat.vertex_color_use_as_albedo=true
 membrane_.material_override=mat
 # Three articulated support ribs follow the wrist with the membrane.
 var hand=anchor(actor,"WingHand."+side)
 for tip in tips:
  CreatureSculpt.branch(hand,Vector3.ZERO,tip-wrist,.047,.012,color.darkened(.33),Vector3(0,.035,.015))

static func apply(actor:Node3D,design:String):
 if actor.companion_id!="dragon":return
 if actor.has_meta("wyvern_sculpted"):return
 actor.set_meta("wyvern_sculpted",design)
 for mesh in actor.model.find_children("*","MeshInstance3D",true,false):mesh.hide()
 var main=Color("286f70");var light_=Color("90b6a5");var accent=Color("d6a45e");var web=Color("a46b51")
 if design=="GlassSovereign":main=Color("396c91");light_=Color("9fc8ce");accent=Color("cde7ec");web=Color("7899ad")
 if design=="FangKeeper":main=Color("517b50");light_=Color("a2b47b");accent=Color("d8c27a");web=Color("8a9c66")
 var torso=anchor(actor,"Torso")
 CreatureSculpt.loft(torso,[[Vector3(0,-.38,.20),.19,.22],[Vector3(0,-.17,.18),.35,.43],[Vector3(0,.04,.07),.34,.45],[Vector3(0,.25,-.015),.25,.26],[Vector3(0,.35,-.03),.17,.18]],main,16,.04)
 for j in 5:
  var y=-.25+j*.103
  var belly=CreatureSculpt.form(torso,Vector3(0,y,-.27+(j%2)*.01),Vector3(.32-.02*j,.13,.12),light_,12,.025)
  belly.rotation.x=.18
 var neck=anchor(actor,"Neck")
 var head_pos=point(actor,"Head")
 CreatureSculpt.branch(neck,Vector3.ZERO,head_pos-point(actor,"Neck"),.19,.16,main,Vector3(0,.06,-.025))
 CreatureSculpt.form(neck,Vector3(0,-.05,-.07),Vector3(.28,.31,.25),light_,12,.03)
 var head=anchor(actor,"Head")
 # Compact reptilian skull with lower jaw, swept angular eyebrows,
 # shaped muzzle and an expression readable from the battle camera.
 CreatureSculpt.form(head,Vector3(0,.09,-.06),Vector3(.56,.39,.53),main,16,.035)
 CreatureSculpt.form(head,Vector3(0,-.02,-.275),Vector3(.36,.23,.40),main.lightened(.10),14,.035)
 CreatureSculpt.form(head,Vector3(0,-.12,-.18),Vector3(.35,.13,.36),light_,14,.025)
 CreatureSculpt.eyes(head,Vector3(0,.15,-.265),.155,.081,accent,true)
 for side in [-1,1]:
  CreatureSculpt.branch(head,Vector3(side*.17,.22,.06),Vector3(side*.34,.43,.24),.10,.005,accent,Vector3(side*.04,.10,.01))
  CreatureSculpt.branch(head,Vector3(side*.24,.15,-.14),Vector3(side*.08,.21,-.315),.038,.025,main.darkened(.21),Vector3(0,.02,0))
  CreatureSculpt.form(head,Vector3(side*.11,-.00,-.43),Vector3(.05,.032,.022),main.darkened(.44),10,.0)
  CreatureSculpt.branch(head,Vector3(side*.12,-.07,-.30),Vector3(side*.13,-.15,-.32),.025,.003,Color("f0dfba"))
  CompanionDesign.plume(head,Vector3(side*.23,.06,.02),Vector3(side*.35,.12,.22),.082,.037,Vector3(side*.04,.07,.03),main.darkened(.13),accent)
 for side in ["L","R"]:
  var sign_=-1. if side=="L" else 1.
  for pair in [["UpperWingArm","LowerWingArm",.125,.09],["LowerWingArm","WingHand",.103,.075],["HindThigh","HindShin",.164,.118],["HindShin","HindFoot",.105,.085]]:
   var bone=pair[0]+"."+side;var next=pair[1]+"."+side
   var part=anchor(actor,bone);var delta=point(actor,next)-point(actor,bone)
   CreatureSculpt.branch(part,Vector3.ZERO,delta,pair[2],pair[3],main,Vector3(sign_*.026,.015,0))
  var hind=anchor(actor,"HindFoot."+side)
  CreatureSculpt.form(hind,Vector3(sign_*.014,-.10,-.075),Vector3(.27,.16,.32),main,12,.05)
  for j in [-1,0,1]:CreatureSculpt.branch(hind,Vector3(j*.065,-.10,-.16),Vector3(j*.075,-.13,-.29),.034,.003,accent)
  var wrist=anchor(actor,"WingHand."+side)
  CreatureSculpt.form(wrist,Vector3(0,-.03,-.035),Vector3(.17,.17,.18),main,10,.04)
  CreatureSculpt.branch(wrist,Vector3(0,-.035,-.05),Vector3(sign_*.065,-.10,-.20),.055,.004,accent)
  membrane(actor,side,sign_,web)
 for i in range(4):
  var bone="Tail"+str(i+1);var tail=anchor(actor,bone)
  var next=point(actor,"Tail"+str(i+2))-point(actor,bone) if i<3 else Vector3(0,.05,.30)
  var r=.19-i*.044
  CreatureSculpt.branch(tail,Vector3.ZERO,next,r,maxf(.009,r-.044),main,Vector3(0,.022,0))
  CompanionDesign.plume(tail,Vector3(0,r*.74,.015),Vector3(0,r+.15,.19),.084-i*.012,.039,Vector3(0,.035,.025),main.darkened(.18),accent,.06)
