class_name CompanionDesign
extends RefCounted
## Verdant Oath's original bonded-creature silhouettes. These pieces are
## authored in normalized actor-space, then attached to the actual bind
## bone. They follow the licensed gait/attack clips, never float in place.
static func mount(actor:Node3D,bone:String,point:Vector3)->Node3D:
 var rig:Skeleton3D=actor.skeleton
 var index=rig.find_bone(bone)
 if index<0:return null
 var attachment=BoneAttachment3D.new()
 attachment.name="Bond_"+bone.replace(".","_")
 attachment.bone_name=bone
 rig.add_child(attachment)
 var detail=Node3D.new()
 detail.name="BondedDesign"
 attachment.add_child(detail)
 var rest=rig.global_transform*rig.get_bone_global_rest(index)
 detail.transform=rest.affine_inverse()*actor.global_transform*Transform3D(Basis.IDENTITY,point)
 return detail

static func material(color:Color,metal:float=0.,glow:float=0.)->StandardMaterial3D:
 var mat=StandardMaterial3D.new()
 mat.albedo_color=color
 mat.metallic=metal
 mat.roughness=.46 if metal>.2 else .83
 if glow>0.:
  mat.emission_enabled=true
  mat.emission=color
  mat.emission_energy_multiplier=glow
 return mat

## Tapered swept leaf/fur/horn mesh with a raised central ridge, not a cone.
static func plume(parent:Node3D,a:Vector3,b:Vector3,width:float,depth:float,curve:Vector3,color:Color,tip:Color,metal:float=0.,glow:float=0.):
 if parent==null:return
 var axis=(b-a).normalized()
 var across=axis.cross(Vector3.UP).normalized()
 if across.length()<.1:across=Vector3.RIGHT
 var cross=axis.cross(across).normalized()
 var rings:Array=[]
 for i in range(9):
  var t=float(i)/8.
  var center=a.lerp(b,t)+curve*sin(t*PI)
  var w=maxf(.008,width*sin(PI*(.16+.84*t))*(1.-.28*t))
  var h=maxf(.004,depth*sin(PI*(.12+.88*t)))
  var row=[]
  for k in range(8):
   var angle=k*TAU/8.
   row.append(center+across*cos(angle)*w+cross*sin(angle)*h)
  rings.append(row)
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in range(8):
  for j in range(8):
   var next=(j+1)%8
   for pair in [[i,j],[i+1,j],[i+1,next],[i,j],[i+1,next],[i,next]]:
    st.set_color(color.lerp(tip,float(pair[0])/8.))
    st.add_vertex(rings[pair[0]][pair[1]])
 st.generate_normals()
 var mesh=MeshInstance3D.new();mesh.mesh=st.commit()
 var mat=material(Color.WHITE,metal,glow)
 mat.vertex_color_use_as_albedo=true
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mesh.material_override=mat;parent.add_child(mesh)
 return mesh

static func gem(parent:Node3D,point:Vector3,size_:Vector3,color:Color,glow:float=.2):
 if parent==null:return
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in range(6):
  var a=i*TAU/6.;var b=(i+1)*TAU/6.
  var p=Vector3(cos(a)*size_.x,0,sin(a)*size_.z)
  var q=Vector3(cos(b)*size_.x,0,sin(b)*size_.z)
  for v in [Vector3.UP*size_.y,p,q,Vector3.DOWN*size_.y,q,p]:
   st.set_color(color.lightened(.08*sin(a)))
   st.add_vertex(v)
 st.generate_normals()
 var m=MeshInstance3D.new();m.mesh=st.commit();m.position=point
 var mat=material(Color.WHITE,.3,glow)
 mat.vertex_color_use_as_albedo=true
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.material_override=mat;parent.add_child(m)
 return m

static func band(parent:Node3D,center:Vector3,radius:float,half_width:float,color:Color,orientation:Vector3=Vector3.ZERO,ellipse:Vector3=Vector3.ONE):
 if parent==null:return
 var ring=MeshInstance3D.new()
 var torus=TorusMesh.new()
 torus.inner_radius=radius-half_width;torus.outer_radius=radius+half_width
 torus.rings=24;torus.ring_segments=10
 ring.mesh=torus;ring.position=center;ring.rotation=orientation;ring.scale=ellipse
 ring.material_override=material(color,.38)
 parent.add_child(ring)
 return ring

static func apply(actor:Node3D):
 var id:String=actor.companion_id
 actor.set_meta("bonded_design",id)
 match id:
  "dire_wolf":
   # Moonward: dark blue body, sweeping silvery mantle and moonstone clasp.
   var ruff=mount(actor,"Neck1",Vector3(0,.83,-.60))
   for side in [-1,1]:
    for i in range(5):
     plume(ruff,Vector3(side*.10,.17-i*.065,.06+i*.034),Vector3(side*(.27-i*.02),.19-i*.09,.29+i*.057),.09,.048,Vector3(side*.04,.10,.02),Color("365568"),Color("d1e3de"))
   var moon=mount(actor,"Neck2",Vector3(0,.72,-.75))
   band(moon,Vector3.ZERO,.16,.027,Color("b2a171"),Vector3(PI*.5,0,0),Vector3(1,1,.92))
   gem(moon,Vector3(0,-.09,-.08),Vector3(.055,.09,.04),Color("99d9ee"),.35)
   var tail=mount(actor,"Tail6",Vector3(0,.85,.88))
   plume(tail,Vector3.ZERO,Vector3(0,.08,.35),.10,.07,Vector3(0,.06,0),Color("456173"),Color("eef2e4"))
  "spirit_fox":
   # Lumen: pearlescent fox with three distinct wind-swept spirit tails,
   # an illuminated brow mark and real skeleton-following tail attachment.
   var fan=mount(actor,"Tail2",Vector3(0,.80,.32))
   for side in [-1,1]:
    plume(fan,Vector3(side*.055,0,0),Vector3(side*.49,.46,.77),.137,.092,Vector3(side*.19,.36,.04),Color("a2bcdc"),Color("b2fcf1"))
    plume(fan,Vector3(side*.08,.018,.045),Vector3(side*.61,.61,.72),.052,.029,Vector3(side*.19,.29,.02),Color("6d9abf"),Color("d7fdee"),.06,.12)
   var brow=mount(actor,"Head",Vector3(0,.985,-.945))
   gem(brow,Vector3(0,0,-.035),Vector3(.033,.061,.019),Color("7ef3dc"),.48)
   var neck=mount(actor,"Neck1",Vector3(0,.75,-.55))
   for side in [-1,1]:
    for j in 3:plume(neck,Vector3(side*.10,.065-j*.055,.02),Vector3(side*.24,.03-j*.07,.25),.065,.042,Vector3(side*.06,.04,0),Color("c6d4ec"),Color("f3fff5"))
  "warhorse":
   # Dawnrunner: real saddle, embroidered caparison, bronze browplate.
   var cloth=mount(actor,"Torso2",Vector3(0,1.15,.20))
   for side in [-1,1]:
    var panel=plume(cloth,Vector3(side*.21,.13,-.30),Vector3(side*.26,-.4,.30),.29,.022,Vector3(side*.09,0,.06),Color("234c70"),Color("2e7c86"))
    plume(cloth,Vector3(side*.255,.035,-.26),Vector3(side*.30,-.34,.33),.048,.02,Vector3(side*.06,.01,.03),Color("f1cf78"),Color("c1904f"),.3)
    gem(cloth,Vector3(side*.29,-.12,.11),Vector3(.035,.11,.055),Color("e5ca86"),0)
   var saddle=Art.shape(cloth,Vector3(0,.16,.05),Vector3(.47,.22,.49),Color("4f352a"))
   saddle.material_override=material(Color("4f352a"))
   for z in [-.20,.27]:
    Art.shape(cloth,Vector3(0,.23,z),Vector3(.41,.15,.14),Color("926946"))
   var brow=mount(actor,"Head",Vector3(0,1.60,-.78))
   plume(brow,Vector3(0,.04,-.02),Vector3(0,-.26,-.24),.105,.045,Vector3(0,.005,-.04),Color("917043"),Color("e9cd8e"),.65)
   gem(brow,Vector3(0,.02,-.07),Vector3(.045,.065,.022),Color("67bac8"),.15)
  "griffin":
   # Skyrune: indigo/cream raptor with a swept coronet and layered jade
   # secondary vanes moved by the existing authored wing animation.
   var crest=mount(actor,"Head",Vector3(0,1.16,-1.02))
   for i in 5:
    plume(crest,Vector3((i-2)*.045,.03,.08),Vector3((i-2)*.074,.29,.32),.068,.032,Vector3(0,.06,.1),Color("d2bd91"),Color("316778"))
   for side in [-1,1]:
    var wing=mount(actor,"Wing.L" if side>0 else "Wing.R",Vector3(side*.164,1.05,-.50))
    for i in range(5):
     plume(wing,Vector3(side*(.18+i*.11),.02,.04+i*.037),Vector3(side*(.62+i*.08),.10,.49+i*.08),.076,.023,Vector3(0,.09,.04),Color("36566a"),Color("8bd0bd"))
   var throat=mount(actor,"Neck1",Vector3(0,.98,-.65))
   for side in [-1,1]:
    plume(throat,Vector3(side*.06,.05,-.13),Vector3(side*.24,-.27,.09),.112,.035,Vector3(side*.05,0,.025),Color("f0e1b5"),Color("ab9067"))
  "dragon":
   # Copperleaf wyvern: swept ivory brow horns, copper dorsal scales and
   # tail fin. Existing four-limb wing-arm anatomy remains unchanged.
   var crown=mount(actor,"Head",Vector3(0,1.34,-.515))
   for side in [-1,1]:
    plume(crown,Vector3(side*.17,.16,.07),Vector3(side*.37,.41,.38),.105,.065,Vector3(side*.05,.15,0),Color("a57843"),Color("f8d9a3"),.17)
    plume(crown,Vector3(side*.18,-.03,.06),Vector3(side*.34,-.09,.24),.085,.035,Vector3(side*.04,.05,.04),Color("1f7274"),Color("e2af70"),.2)
   gem(crown,Vector3(0,.19,-.20),Vector3(.055,.09,.04),Color("e0a34e"),.23)
   for i in range(4):
    var tail=mount(actor,"Tail"+str(i+1),Vector3(0,.63,float(i)*.261))
    plume(tail,Vector3(0,.06,.01),Vector3(0,.22-i*.025,.20),.076,.043,Vector3(0,.02,.035),Color("436d6c"),Color("e8b46c"),.2)
  "golem":
   # Heartroot: weathered guardian, broad jade-inlaid shoulders, rootwood
   # brow and cut crystal core, distinct from military stone constructs.
   var chest=mount(actor,"UpperChest",Vector3(0,1.47,.118))
   for side in [-1,1]:
    plume(chest,Vector3(side*.10,-.13,-.18),Vector3(side*.33,.20,-.16),.11,.065,Vector3(side*.05,.02,-.045),Color("315b50"),Color("9dbd7d"),.13)
    var shoulder=mount(actor,"LeftUpperArm" if side<0 else "RightUpperArm",Vector3(side*.27,1.67,.094))
    for i in range(3):plume(shoulder,Vector3(side*.02,.035+i*.054,-.03),Vector3(side*.24,.19+i*.09,.03),.095,.072,Vector3(side*.03,.045,0),Color("3d655c"),Color("a6c885"),.16)
   gem(chest,Vector3(0,-.075,-.235),Vector3(.093,.13,.055),Color("73e5b6"),.46)
   var crown=mount(actor,"Head",Vector3(0,1.79,.177))
   for side in [-1,1]:
    plume(crown,Vector3(side*.105,.07,.03),Vector3(side*.20,.28,.13),.074,.044,Vector3(side*.04,.02,.02),Color("5d7157"),Color("e3cf97"))
  _:actor.remove_meta("bonded_design")
