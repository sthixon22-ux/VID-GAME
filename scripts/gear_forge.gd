class_name GearForge
extends RefCounted
## Original collectible JRPG gear. Designed in the legacy prop coordinate system:
## +Y is the weapon direction; hand centers stay at -.08 (single hand),
## -.25 (two hand), and zero for bows. No art is allowed to alter combat.
static func paint(c:Color,metal:float=.0,shine:float=.5,light_:float=0.)->StandardMaterial3D:
 var mat=StandardMaterial3D.new()
 mat.albedo_color=c;mat.metallic=metal;mat.roughness=shine
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 if light_>0:
  mat.emission_enabled=true;mat.emission=c;mat.emission_energy_multiplier=light_
 return mat

static func palette(e:Dictionary)->Dictionary:
 var id=str(e.id);var theme=str(e.get("theme",""))
 var tier=clampi(int(float(e.get("attack",0))/12),0,4)
 var main=Color("819ba9");var edge=Color("dbe5e4");var accent=Color("c5a66e");var grip=Color("583c32")
 if id.begins_with("reed") or id.begins_with("marsh") or id.begins_with("willowheart") or id.begins_with("ferryman"):
  main=Color("477f83");edge=Color("c3e3d6");accent=Color("bba66f")
 if id.begins_with("sahir"):
  main=Color("b48f66");edge=Color("f3ddaf");accent=Color("587e80");grip=Color("714832")
 if id.begins_with("kharholt"):
  main=Color("65798a");edge=Color("d0e2ef");accent=Color("b3cbd5");grip=Color("453d4c")
 match theme:
  "sun":main=Color("c89642");edge=Color("ffebad");accent=Color("ec6d36")
  "fire":main=Color("b95a40");edge=Color("ffce82");accent=Color("e79342");grip=Color("50313a")
  "nature":main=Color("4b8672");edge=Color("b5dfbd");accent=Color("d4ad68");grip=Color("514334")
  "bone":main=Color("b9a178");edge=Color("f6e9cf");accent=Color("436d6a");grip=Color("463c38")
  "storm":main=Color("4e839f");edge=Color("ccecf3");accent=Color("9bc8f2");grip=Color("354858")
  "shadow":main=Color("4f3b69");edge=Color("bca5d8");accent=Color("a358b1");grip=Color("352b40")
  "moon":main=Color("6d75a4");edge=Color("e1e5f9");accent=Color("bcb2fa");grip=Color("454061")
  "star","rune":main=Color("5d729b");edge=Color("d9e9ff");accent=Color(e.get("color","8bc4d2"));grip=Color("3b3a59")
  "steel":main=Color("546e80");edge=Color("cadbe3");accent=Color("cfb17d")
  "tiger":main=Color("ad7644");edge=Color("f3dfb2");accent=Color("473b36")
 if id.begins_with("oathforged"):
  main=main.darkened(.18);edge=edge.lightened(.12);accent=Color("f2ce83");tier=4
 return {"id":id,"family":str(e.get("weapon_type","accessory")),"theme":theme,"tier":tier,"variant":abs(hash(id))%5,"main":main,"edge":edge,"accent":accent,"grip":grip,
 "metal":paint(main,.68,.36),"bright":paint(edge,.67,.26),"trim":paint(accent,.56,.40),
 "dark":paint(grip.darkened(.15),.08,.78),"leather":paint(grip,.04,.84),"crystal":paint(accent,.35,.24,.22 if not theme.is_empty() else 0.0)}

## Bevelled solid sheet with a crisp, wide, collectible silhouette. Outline
## is actual mesh in XY plane, not a sprite or empty placeholder.
static func plate(root:Node3D,outline:Array,depth:float,face:Material,edge:Material,bevel:float=.16,z:float=0.)->Node3D:
 var poly=PackedVector2Array()
 var center=Vector2.ZERO
 for p in outline:
  poly.append(Vector2(p[0],p[1]));center+=Vector2(p[0],p[1])
 center/=float(poly.size())
 var inner=PackedVector2Array()
 for p in poly:inner.append(p.lerp(center,bevel))
 var faces=Geometry2D.triangulate_polygon(inner)
 var holder=Node3D.new();root.add_child(holder);holder.position.z=z
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in [-1.,1.]:
  for i in range(0,faces.size(),3):
   for j in ([faces[i],faces[i+1],faces[i+2]] if side>0 else [faces[i],faces[i+2],faces[i+1]]):
    surface.add_vertex(Vector3(inner[j].x,inner[j].y,side*depth*.5))
 surface.generate_normals()
 var panel=MeshInstance3D.new();panel.mesh=surface.commit();panel.material_override=face;holder.add_child(panel)
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in range(poly.size()):
  var next=(i+1)%poly.size()
  for side in [-1.,1.]:
   var a=Vector3(inner[i].x,inner[i].y,side*depth*.5)
   var b=Vector3(inner[next].x,inner[next].y,side*depth*.5)
   var c=Vector3(poly[next].x,poly[next].y,side*depth*.12)
   var d=Vector3(poly[i].x,poly[i].y,side*depth*.12)
   for v in [a,b,c,a,c,d]:st.add_vertex(v)
  var a=Vector3(poly[i].x,poly[i].y,-depth*.12)
  var b=Vector3(poly[next].x,poly[next].y,-depth*.12)
  var c=Vector3(poly[next].x,poly[next].y,depth*.12)
  var d=Vector3(poly[i].x,poly[i].y,depth*.12)
  for v in [a,b,c,a,c,d]:st.add_vertex(v)
 st.generate_normals()
 var rim=MeshInstance3D.new();rim.mesh=st.commit();rim.material_override=edge;holder.add_child(rim)
 return holder

static func tube(root:Node3D,a:Vector3,b:Vector3,r0:float,r1:float,mat:Material,sides:int=12):
 var mesh=MeshInstance3D.new()
 var cylinder=CylinderMesh.new();cylinder.top_radius=r1;cylinder.bottom_radius=r0;cylinder.height=a.distance_to(b);cylinder.radial_segments=sides;cylinder.rings=1
 mesh.mesh=cylinder;mesh.position=(a+b)*.5;mesh.basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()));mesh.material_override=mat
 root.add_child(mesh)
 return mesh

static func shaft(root:Node3D,p:Dictionary,bottom:float,top:float,radius:float,grip_bottom:float,grip_top:float):
 tube(root,Vector3(0,bottom,0),Vector3(0,top,0),radius,radius*.83,p.leather,12)
 tube(root,Vector3(0,grip_bottom,0),Vector3(0,grip_top,0),radius*1.14,radius*1.09,p.dark,12)
 # Inlaid alternating leather wrap seam deliberately avoids oversized rings
 # in the actual palm zone so fingers can close around the grip.
 var count=maxi(1,ceili((grip_top-grip_bottom)/.055))
 for i in range(count):
  var y=lerpf(grip_bottom,grip_top,(i+.5)/count)
  tube(root,Vector3(0,y-.009,0),Vector3(0,y+.009,0),radius*1.19,radius*1.19,p.leather,12)
 for y in [bottom,top-.04]:
  tube(root,Vector3(0,y-.035,0),Vector3(0,y+.035,0),radius*1.46,radius*1.46,p.trim,10)

static func crystal(root:Node3D,p:Dictionary,point:Vector3,w:float,h:float,depth:float):
 var crystal_root=plate(root,[[-w*.65,-h*.78],[-w,0],[-w*.55,h*.70],[0,h],[w*.55,h*.70],[w,0],[w*.65,-h*.78],[0,-h]],depth,p.crystal,p.bright,.22)
 crystal_root.position+=point
 return crystal_root

static func blade(root:Node3D,p:Dictionary,family:String):
 var short=family=="dagger";var heavy=family=="greatsword"
 var start=.12;var top=.80 if short else (1.62 if heavy else 1.30)
 var width=.11 if short else (.145 if heavy else .10)
 width+=.008*p.tier
 var curve=.09 if short or p.theme in ["nature","shadow","moon"] else .0
 curve+=.018*p.variant if p.theme!="" else 0.
 var waist=width*(.80 if p.variant%2==0 else 1.0)
 var outline=[[-width*.58,start],[-width*1.04,start+.15],[-waist,lerpf(start,top,.45)],[-width*.72+curve*.35,lerpf(start,top,.82)],[curve,top],[width*.74+curve*.35,lerpf(start,top,.82)],[width,lerpf(start,top,.42)],[width*.96,start+.15],[width*.58,start]]
 if p.theme=="bone":
  outline=[[-width*.46,start],[-width*1.12,start+.22],[-width*.58,start+.43],[-width*1.1,lerpf(start,top,.57)],[-width*.64,lerpf(start,top,.80)],[curve,top],[width*.74+curve,lerpf(start,top,.79)],[width*1.12,lerpf(start,top,.52)],[width*.66,start+.22],[width*.46,start]]
 if p.theme in ["fire","storm","nature","shadow","moon","rune","star","sun"] and not short:
  var y1=lerpf(start,top,.23);var y2=lerpf(start,top,.50);var y3=lerpf(start,top,.73)
  match p.theme:
   "fire":outline=[[-width*.5,start],[-width*.91,y1],[-width*.56,y2],[-width*1.12,y3],[curve,top],[width*.7+curve,y3],[width*.80,y2],[width*1.15,y1],[width*.5,start]]
   "storm":outline=[[-width*.5,start],[-width*1.12,y1],[-width*.61,y2],[-width*.97,y3],[curve,top],[width*.73,y3],[width*1.10,y2],[width*.65,y1],[width*.5,start]]
   "nature","moon":outline=[[-width*.35,start],[-width*.90,y1],[-width*1.18,y2],[-width*.65+curve,y3],[curve,top],[width*.88+curve,y3],[width*1.10,y2],[width*.68,y1],[width*.35,start]]
   "shadow":outline=[[-width*.44,start],[-width*.87,y1],[-width*.68,y2],[-width*1.1+curve,y3],[curve+.03,top],[width*.52+curve,y3],[width*.89,y2],[width*.96,y1],[width*.44,start]]
   "rune","star","sun":outline=[[-width*.42,start],[-width*.82,y1-.05],[-width*.96,y1],[-width*.91,y2],[-width*.72,y3],[0,top],[width*.72,y3],[width*.91,y2],[width*.96,y1],[width*.82,y1-.05],[width*.42,start]]
 if str(p.id).begins_with("oathforged") and not short and not heavy:
  outline=[[-width*.4,start],[-width*1.25,start+.20],[-width*.76,start+.32],[-width*.91,top-.28],[-width*.41,top-.12],[0,top],[width*.41,top-.12],[width*.91,top-.28],[width*.76,start+.32],[width*1.25,start+.20],[width*.4,start]]
 plate(root,outline,.076 if heavy else .058,p.metal,p.bright,.19)
 # Face-inlaid narrow central channel and inset gems, kept on the blade.
 if p.tier>0 or p.theme!="":
  for side in [-1,1]:
   var surface_z=side*(.040 if heavy else .032)
   plate(root,[[-.014,start+.15],[-.018,top-.22],[curve*.5,top-.12],[.018,top-.22],[.014,start+.15]],.005,p.trim,p.trim,.05,surface_z)
   if p.tier>1:
    for i in range(2+p.tier):
     var y=lerpf(start+.27,top-.23,float(i)/float(2+p.tier))
     var r=.042 if heavy else .026
     plate(root,[[0,y+r],[-r,y],[0,y-r],[r,y]],.007,p.crystal,p.trim,.12,surface_z)
 shaft(root,p,-.36,.12,.048 if short else .052,-.29,.075)
 var wing=.21 if short else (.28 if heavy else .245)
 var flare=.12 if p.tier>=2 or p.theme!="" else .055
 plate(root,[[-wing,-.025+flare],[-wing*.68,.07+flare*.45],[-.08,.095],[0,.12],[.08,.095],[wing*.68,.07+flare*.45],[wing,-.025+flare],[wing*.8,-.06],[0,-.02],[-wing*.8,-.06]],.085,p.trim,p.bright,.20)
 crystal(root,p,Vector3(0,.045,-.064),.044,.062,.045)
 crystal(root,p,Vector3(0,-.335,0),.066,.07,.10)

static func axe(root:Node3D,p:Dictionary):
 shaft(root,p,-.35,.88,.044,-.26,.29)
 var curve=.04*float(p.variant)
 var outline=[[-.07,.88],[.19,.98],[.42+curve,1.05],[.57+curve,.84],[.55+curve,.60],[.38+curve,.37],[.16,.51],[-.06,.61]]
 plate(root,outline,.115,p.metal,p.bright,.19)
 if p.tier>1:
  plate(root,[[.04,.84],[-.14,.96],[-.28,.90],[-.22,.63],[.04,.63]],.10,p.metal,p.bright,.18)
 tube(root,Vector3(0,.61,0),Vector3(0,.94,0),.085,.078,p.trim,10)
 crystal(root,p,Vector3(.15,.76,-.078),.053,.091,.045)

static func great_hammer(root:Node3D,p:Dictionary,mace:bool):
 shaft(root,p,-.34,.84,.047,-.26,.20)
 if mace:
  tube(root,Vector3(0,.55,0),Vector3(0,.94,0),.11,.13,p.metal,8)
  for i in 5:
   var fin=plate(root,[[0,.57],[.17,.57],[.23,.78],[.15,.98],[0,.96]],.09,p.metal,p.bright,.15)
   fin.rotation.y=i*TAU/5
  crystal(root,p,Vector3(0,.99,0),.09,.08,.14)
 else:
  var h=.17+p.tier*.01
  plate(root,[[-.38,.75-h*.75],[-.30,.75-h], [.29,.75-h],[.40,.75-h*.66],[.40,.75+h*.66],[.29,.75+h],[-.30,.75+h],[-.38,.75+h*.75]],.25,p.metal,p.bright,.17)
  for side in [-1,1]:
   var a=plate(root,[[side*.25,.53],[side*.39,.54],[side*.43,.75],[side*.39,.96],[side*.25,.96]],.29,p.trim,p.bright,.18)
  for side in [-1,1]:
   plate(root,[[-.21,.69],[-.13,.80],[0,.87],[.13,.80],[.21,.69],[.12,.66],[0,.74],[-.12,.66]],.020,p.trim,p.bright,.12,side*.15)
  crystal(root,p,Vector3(0,.75,-.17),.075,.095,.07)

static func spear(root:Node3D,p:Dictionary):
 shaft(root,p,-.87,1.10,.039,-.53,.46)
 var w=.13+.015*p.tier
 plate(root,[[-.048,1.01],[-w,1.22],[-w*.65,1.42],[0,1.65],[w*.65,1.42],[w,1.22],[.048,1.01]],.074,p.metal,p.bright,.22)
 if p.tier>1:
  for side in [-1,1]:
   plate(root,[[side*.025,1.02],[side*.19,1.07],[side*.16,1.24],[side*.07,1.19]],.07,p.trim,p.bright,.22)
 crystal(root,p,Vector3(0,1.19,-.045),.034,.076,.038)

static func scythe(root:Node3D,p:Dictionary):
 shaft(root,p,-.87,1.05,.039,-.53,.38)
 var length=.78+.012*p.tier
 plate(root,[[0,.99],[.16,1.14],[.39,1.19],[.64,1.10],[length,.88],[.61,.99],[.37,1.04],[.19,.98],[.07,.83]],.064,p.metal,p.bright,.15)
 if p.tier>1:plate(root,[[.04,.98],[.10,1.14],[-.12,1.27],[-.14,1.04]],.07,p.trim,p.bright,.17)
 crystal(root,p,Vector3(.11,1.03,-.04),.055,.072,.035)

static func mystic(root:Node3D,p:Dictionary,wand:bool):
 var bottom=-.30 if wand else -.87
 var top=.36 if wand else 1.08
 shaft(root,p,bottom,top,.038,-.19 if wand else -.52,.085 if wand else .45)
 var mid=top+.14
 var w=.13 if wand else .20
 var height=.22 if wand else .35
 if p.theme in ["nature","bone"]:
  for side in [-1,1]:
   plate(root,[[0,top-.02],[side*w,mid-.08],[side*w*1.15,mid+height*.46],[side*w*.62,mid+height],[side*w*.48,mid+height*.28],[side*.035,mid+.06]],.06,p.metal,p.trim,.2)
 elif p.theme in ["star","sun","storm"]:
  for side in [-1,1]:
   plate(root,[[0,top-.02],[side*w,mid-.06],[side*w*.77,mid+height*.34],[side*w*.42,mid+height],[side*.05,mid+height*.48]],.058,p.trim,p.bright,.17)
 else:
  for side in [-1,1]:
   plate(root,[[0,top-.02],[side*w,mid-.07],[side*w*1.05,mid+height*.4],[side*w*.55,mid+height*.68],[side*w*.35,mid+.09],[side*.03,mid-.02]],.060,p.metal,p.trim,.18)
 crystal(root,p,Vector3(0,mid+height*.14,0),w*.46,height*.52,.13 if wand else .17)

static func bow(root:Node3D,p:Dictionary):
 # The real dynamic string in HeroVisual ends at (.18,+/-.98,0).
 # The designed limbs meet those exact positions in every tier.
 for side in [-1,1]:
  plate(root,[[ -.055,0],[.075,side*.19],[.23,side*.38],[.31,side*.66],[.26,side*.85],[.18,side*.98],[.125,side*.95],[.20,side*.79],[.20,side*.60],[.13,side*.39],[-.035,side*.21],[-.065,side*.13]],.086,p.leather,p.trim,.18)
  var line=tube(root,Vector3(.18,side*.98,0),Vector3(-.12,0,0),.005,.005,p.bright,5)
  line.name="Bowstring"
  if p.tier>0:
   plate(root,[[.13,side*.30],[.23,side*.48],[.29,side*.63],[.21,side*.75],[.17,side*.53]],.036,p.metal,p.bright,.2,-.054)
 shaft(root,p,-.14,.14,.052,-.135,.135)

static func claws(root:Node3D,p:Dictionary):
 # Back of the fist, with three short swept talons. No extra mesh on palm.
 plate(root,[[-.15,-.10],[-.19,.045],[-.12,.135],[.12,.135],[.19,.045],[.15,-.10]],.09,p.leather,p.trim,.18,-.075)
 for i in [-1,0,1]:
  var x=float(i)*.115
  var length=.48-absf(i)*.06
  var talon=plate(root,[[x-.037,.065],[x-.036,.19],[x-.02,.40],[x+.018,length+.10],[x+.052,.39],[x+.06,.20],[x+.037,.065]],.048,p.metal,p.bright,.19,-.14)
  talon.rotation.x=-.15
 crystal(root,p,Vector3(0,.03,-.127),.042,.06,.036)

static func shield(root:Node3D,e:Dictionary,p:Dictionary):
 var style=str(e.style)
 var outline=[]
 if style=="round":
  for i in 16:
   var a=i*TAU/16.;outline.append([cos(a)*.46,sin(a)*.46])
 elif style=="leaf":
  outline=[[0,.56],[-.29,.33],[-.34,.05],[-.22,-.30],[0,-.55],[.22,-.30],[.34,.05],[.29,.33]]
 else:outline=[[-.39,.37],[-.29,.49],[0,.43],[.29,.49],[.39,.37],[.30,-.15],[0,-.56],[-.30,-.15]]
 plate(root,outline,.15,p.leather if style=="round" else p.metal,p.trim,.13)
 if style=="round":
  for x in [-.22,0,.22]:
   plate(root,[[x-.008,-.33],[x-.008,.33],[x+.008,.33],[x+.008,-.33]],.006,p.trim,p.trim,.10,-.077)
 var emblem=[[-.14,-.05],[-.045,.02],[0,.25],[.045,.02],[.14,-.05],[.06,-.10],[0,-.27],[-.06,-.10]]
 plate(root,emblem,.046,p.trim,p.bright,.18,-.098)
 crystal(root,p,Vector3(0,.0,-.15),.081,.095,.044)

static func accessory(root:Node3D,e:Dictionary,p:Dictionary):
 var style=str(e.get("style","gem"))
 var shape=[[-.125,.04],[-.07,.15],[.07,.15],[.125,.04],[.08,-.13],[0,-.20],[-.08,-.13]]
 if p.theme=="nature":shape=[[0,.20],[-.13,.09],[-.11,-.08],[0,-.23],[.11,-.08],[.13,.09]]
 elif p.theme in ["storm","rune","star"]:shape=[[0,.21],[-.145,.07],[-.125,-.11],[0,-.20],[.125,-.11],[.145,.07]]
 elif p.theme in ["moon","shadow"]:shape=[[-.12,.15],[.09,.14],[.03,.03],[.13,-.12],[0,-.20],[-.13,-.10],[-.06,.02]]
 plate(root,shape,.075,p.metal,p.trim,.15)
 crystal(root,p,Vector3(0,-.02,-.058),.073,.091,.045)
 var loop=MeshInstance3D.new();var torus=TorusMesh.new()
 torus.inner_radius=.034;torus.outer_radius=.052;loop.mesh=torus;loop.rotation.x=PI/2;loop.position.y=.20;loop.material_override=p.trim;root.add_child(loop)

static func build(e:Dictionary)->Node3D:
 var root=Node3D.new()
 root.name="Forged_"+str(e.id)
 var p=palette(e)
 root.set_meta("forged_family",p.family)
 if p.theme!="":
  root.set_meta("equipment_theme",p.theme)
  var motif=Node3D.new();motif.name="Theme_"+p.theme;root.add_child(motif)
 match p.family:
  "sword","dagger","greatsword":blade(root,p,p.family)
  "axe":axe(root,p)
  "hammer","mace":great_hammer(root,p,p.family=="mace")
  "spear":spear(root,p)
  "staff","wand":mystic(root,p,p.family=="wand")
  "bow":bow(root,p)
  "scythe":scythe(root,p)
  "claws":claws(root,p)
  "shield":shield(root,e,p)
  "accessory":accessory(root,e,p)
 return root
