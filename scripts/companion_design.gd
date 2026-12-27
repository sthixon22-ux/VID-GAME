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
  var w=maxf(.0015,width*pow(1.-t,.73)*(.66+.34*sin(PI*minf(1.,t*2.4))))
  var h=maxf(.001,depth*pow(1.-t,.9)*(.60+.40*sin(PI*minf(1.,t*2.4))))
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
    st.set_color(Color.WHITE.lerp(Color(.75,.81,.87),1.-float(pair[0])/8.))
    st.add_vertex(rings[pair[0]][pair[1]])
 st.generate_normals()
 var mesh=MeshInstance3D.new();mesh.mesh=st.commit()
 var mat=material(color.lerp(tip,.48),metal,glow)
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
   st.set_color(Color.WHITE.darkened(.12-.08*sin(a)))
   st.add_vertex(v)
 st.generate_normals()
 var m=MeshInstance3D.new();m.mesh=st.commit();m.position=point
 var mat=material(color,.3,glow)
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
 recolor(actor,id)
 if id in ["dire_wolf","griffin","dragon"]:
  var bone="Torso" if id=="dragon" else "Torso2"
  var point=actor.to_local(actor.skeleton.to_global(actor.skeleton.get_bone_global_rest(actor.skeleton.find_bone(bone)).origin))
  var saddle=mount(actor,bone,point)
  var raise=.25 if id=="dragon" else .12 if id=="griffin" else .08
  var shift=.30 if id=="dragon" else .20 if id=="griffin" else .14
  var pad=CreatureSculpt.form(saddle,Vector3(0,raise,shift),Vector3(.39,.12,.43),Color("5a493e"),12,.03)
  pad.material_override=material(Color("624c40"))
  for side in [-1,1]:
   var cloth=GearForge.plate(saddle,[[-.20,raise+.025],[.20,raise+.025],[.15,raise-.15],[-.15,raise-.15]],.025,material(Color("305c63")),material(Color("d3b57a"),.34),.14)
   cloth.rotation.y=PI/2;cloth.position=Vector3(side*.185,0,shift)
 match id:
  "dire_wolf":
   # Moonward: dark blue body, sweeping silvery mantle and moonstone clasp.
   var ruff=mount(actor,"Neck1",Vector3(0,.83,-.60))
   for side in [-1,1]:
    for i in range(5):
     plume(ruff,Vector3(side*.10,.17-i*.057,.045+i*.033),Vector3(side*(.23-i*.012),.03-i*.087,.25+i*.049),.11,.047,Vector3(side*.06,.03,.03),Color("365568"),Color("d1e3de"))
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
    plume(fan,Vector3(side*.055,0,0),Vector3(side*.45,.43,.81),.16,.10,Vector3(side*.25,.25,.04),Color("a2bcdc"),Color("b2fcf1"))
    plume(fan,Vector3(side*.08,.018,.045),Vector3(side*.57,.56,.84),.061,.030,Vector3(side*.25,.22,.02),Color("6d9abf"),Color("d7fdee"),.06,.12)
   var brow=mount(actor,"Head",Vector3(0,.985,-.945))
   gem(brow,Vector3(0,0,-.035),Vector3(.033,.061,.019),Color("7ef3dc"),.48)
   var neck=mount(actor,"Neck1",Vector3(0,.75,-.55))
   for side in [-1,1]:
    for j in 3:plume(neck,Vector3(side*.10,.065-j*.055,.02),Vector3(side*.24,.03-j*.07,.25),.065,.042,Vector3(side*.06,.04,0),Color("c6d4ec"),Color("f3fff5"))
  "warhorse":
   # Dawnrunner: real saddle, embroidered caparison, bronze browplate.
   var cloth=mount(actor,"Torso2",Vector3(0,1.15,.20))
   for side in [-1,1]:
    var panel=GearForge.plate(cloth,[[-.36,.12],[-.31,-.22],[-.17,-.40],[.20,-.39],[.38,-.23],[.40,.11]],.052,material(Color("205771")),material(Color("d6b36b"),.36),.12)
    panel.rotation.y=PI/2;panel.position.x=side*.245
    var emblem=GearForge.plate(panel,[[0,-.05],[-.07,-.16],[0,-.28],[.07,-.16]],.015,material(Color("d3bb7a"),.32),material(Color("e7ce8a"),.5),.18,side*.033)
    var strap=Art.box(cloth,Vector3(side*.19,.025,.15),Vector3(.08,.35,.08),Color("694837"))
    strap.material_override=material(Color("694837"))
   var saddle=Art.shape(cloth,Vector3(0,.125,.025),Vector3(.41,.15,.48),Color("4f352a"))
   saddle.material_override=material(Color("4f352a"))
   for z in [-.20,.24]:
    var pommel=Art.shape(cloth,Vector3(0,.18,z),Vector3(.38,.12,.11),Color("79563e"))
    pommel.material_override=material(Color("79563e"))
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
    if not actor.has_meta("wyvern_sculpted"):plume(crown,Vector3(side*.17,.16,.07),Vector3(side*.37,.41,.38),.105,.065,Vector3(side*.05,.15,0),Color("a57843"),Color("f8d9a3"),.17)
    plume(crown,Vector3(side*.18,-.03,.06),Vector3(side*.34,-.09,.24),.085,.035,Vector3(side*.04,.05,.04),Color("1f7274"),Color("e2af70"),.2)
   gem(crown,Vector3(0,.19,-.20),Vector3(.055,.09,.04),Color("e0a34e"),.23)
   for i in range(4):
    var tail=mount(actor,"Tail"+str(i+1),Vector3(0,.63,float(i)*.261))
    plume(tail,Vector3(0,.06,.01),Vector3(0,.22-i*.025,.20),.076,.043,Vector3(0,.02,.035),Color("436d6c"),Color("e8b46c"),.2)
  "golem":
   # Heartroot: an ancient basalt-and-jade guardian with a physically
   # massive stone silhouette. Individually articulated armor stones sit
   # upon each original bone, creating a new construct rather than ears.
   var stone=GearForge.paint(Color("355c57"),.10,.78)
   var edge=GearForge.paint(Color("8d9e86"),.15,.65)
   var jade=GearForge.paint(Color("65b69e"),.35,.34,.18)
   var brass=GearForge.paint(Color("c4a66b"),.56,.4)
   var chest=mount(actor,"UpperChest",Vector3(0,1.47,.118))
   GearForge.plate(chest,[[-.34,.15],[-.21,.28],[0,.17],[.21,.28],[.34,.15],[.25,-.20],[0,-.33],[-.25,-.20]],.16,stone,edge,.19,-.18)
   GearForge.plate(chest,[[-.23,.08],[0,.15],[.23,.08],[.15,-.09],[0,-.22],[-.15,-.09]],.055,jade,brass,.18,-.278)
   gem(chest,Vector3(0,-.07,-.34),Vector3(.081,.11,.05),Color("72f0b6"),.38)
   for side in [-1,1]:
    var shoulder=mount(actor,"LeftUpperArm" if side<0 else "RightUpperArm",Vector3(side*.27,1.67,.094))
    var stoneblock=GearForge.plate(shoulder,[[side*-.08,-.12],[side*-.07,.15],[side*.08,.27],[side*.23,.20],[side*.29,.03],[side*.21,-.13]],.28,stone,edge,.25,-.015)
    GearForge.plate(stoneblock,[[side*.02,.12],[side*.12,.19],[side*.21,.08],[side*.13,-.035]],.03,jade,brass,.22,-.17)
    var forearm=mount(actor,"LeftLowerArm" if side<0 else "RightLowerArm",Vector3(side*.543,1.675,.094))
    GearForge.plate(forearm,[[side*-.04,-.09],[side*.045,.12],[side*.21,.145],[side*.30,.04],[side*.24,-.13],[side*.04,-.15]],.25,stone,edge,.22)
    GearForge.plate(forearm,[[side*.07,-.06],[side*.16,.05],[side*.25,-.015],[side*.17,-.10]],.035,jade,brass,.16,-.14)
    var shin=mount(actor,"LeftLowerLeg" if side<0 else "RightLowerLeg",Vector3(side*.126,.619,.096))
    GearForge.plate(shin,[[-.095,.05],[-.13,-.08],[-.14,-.35],[-.06,-.42],[.095,-.34],[.13,-.07],[.085,.05]],.22,stone,edge,.20,-.065)
    gem(shin,Vector3(0,-.115,-.195),Vector3(.045,.075,.025),Color("8fd4ab"),.2)
   var crown=mount(actor,"Head",Vector3(0,1.79,.177))
   GearForge.plate(crown,[[-.145,.035],[-.16,.14],[-.11,.25],[0,.19],[.11,.25],[.16,.14],[.145,.035],[0,.08]],.14,stone,brass,.15,-.06)
  _:actor.remove_meta("bonded_design")

## Pigment remap of licensed, authored source textures preserves their UV and
## shading while giving bonded creatures an original palette. Cached per
## source material; normal same-species encounters keep the original colors.
static var pigment_cache:Dictionary={}
static func recolor(actor:Node3D,id:String):
 var palettes={
  "dire_wolf":{"Main":Color("2d4358"),"Main_Light":Color("cbddd6")},
  "spirit_fox":{"Main":Color("d0dcea"),"Main_Light":Color("f3efe1"),"Grey":Color("687dab"),"Eyes":Color("70e6db")},
  "warhorse":{"Main":Color("4e3737"),"Main_Dark":Color("292e35"),"Main_Light":Color("79543c"),"Hair":Color("b69871")},
  "griffin":{"Main":Color("a7744d"),"Main_Light":Color("d2bd83"),"FeatherIvory":Color("e9dfbe"),"FeatherTips":Color("3a6175")},
  "dragon":{"Dragon_Main":Color("286e73"),"Dragon_Secondary":Color("8f5e43"),"Dragon_Horn":Color("e5c990"),"WingarmScale":Color("286e73"),"WingarmMembrane":Color("9a5c43")},
  "golem":{"Granite":Color("3f635c"),"Jade":Color("559b84"),"EyeLight":Color("83ecd1")}}
 var chosen:Dictionary=palettes.get(id,{})
 for mesh in actor.model.find_children("*","MeshInstance3D",true,false):
  if not mesh.mesh:continue
  for i in mesh.mesh.get_surface_count():
   var original=mesh.get_active_material(i)
   if not original is StandardMaterial3D:continue
   var key=String(original.resource_name).trim_prefix(id+"_")
   if not chosen.has(key):continue
   var cache_key=id+"_"+key
   var mat:StandardMaterial3D=original.duplicate()
   var pigment:Color=chosen[key]
   if original.albedo_texture:
    if not pigment_cache.has(cache_key):
     var image=original.albedo_texture.get_image()
     if image and not image.is_empty():
      if image.is_compressed():image.decompress()
      image.resize(96,96,Image.INTERPOLATE_BILINEAR)
      image.convert(Image.FORMAT_RGBA8)
      var low=1.0;var high=0.0
      for y in image.get_height():
       for x in image.get_width():
        var v=image.get_pixel(x,y).get_luminance();low=minf(low,v);high=maxf(high,v)
      for y in image.get_height():
       for x in image.get_width():
        var c=image.get_pixel(x,y)
        var shade=clampf((c.get_luminance()-low)/maxf(.001,high-low),0.,1.)
        var v=pigment.darkened(.23*(1.-shade)).lightened(.12*shade)
        v.a=c.a;image.set_pixel(x,y,v)
      pigment_cache[cache_key]=ImageTexture.create_from_image(image)
    if pigment_cache.has(cache_key):
     mat.albedo_texture=pigment_cache[cache_key];mat.albedo_color=Color.WHITE
   else:mat.albedo_color=pigment
   mat.roughness=.77
   mesh.set_surface_override_material(i,mat)
