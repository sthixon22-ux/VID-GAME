class_name RegionalArt
extends RefCounted
## Visible regional architecture and set dressing: every town's buildings
## share the same safe footprint, but the architecture, finish and roof
## silhouettes reflect place and purpose. Original geometry with existing
## freely licensed surface samples. No new external asset dependencies.
const THEMES={
 "forest":{"wall":"dfc897","trim":"76503b","roof":"a65b44","accent":"5d8b69","model":"tudor","land":"limestone"},
 "mirefen":{"wall":"ab9e77","trim":"645344","roof":"768452","accent":"80bad0","model":"reed","land":"wetland"},
 "sahir":{"wall":"d1a66f","trim":"9f7047","roof":"b56547","accent":"4e9e9a","model":"dome","land":"sandstone"},
 "kharholt":{"wall":"8d9694","trim":"4d4142","roof":"7c6254","accent":"d2a26c","model":"alpine","land":"basalt"},
 "canopy":{"wall":"97875c","trim":"685844","roof":"668f4e","accent":"d0bc74","model":"leaf","land":"rootstone"},
 "nivehold":{"wall":"c1cbd0","trim":"61798c","roof":"4b6e95","accent":"dfbc81","model":"snow","land":"glacier"},
 "galecrest":{"wall":"d3d9cc","trim":"52788b","roof":"617b91","accent":"bd825c","model":"harbor","land":"seacliff"},
 "underdeep":{"wall":"797d91","trim":"4c526c","roof":"54596e","accent":"c1acdc","model":"vault","land":"archive"},
 "cinderfall":{"wall":"826960","trim":"4e4347","roof":"aa6c54","accent":"e5a268","model":"forge","land":"volcanic"},
 "mournglen":{"wall":"9b959b","trim":"656075","roof":"746781","accent":"c9a9be","model":"memorial","land":"marble"},
 "black_march":{"wall":"6b657a","trim":"443e55","roof":"53506a","accent":"b4a0cf","model":"ward","land":"obsidian"},
 "demon_citadel":{"wall":"906f73","trim":"574151","roof":"77515e","accent":"d19a82","model":"citadel","land":"porphyry"},
 "aurel":{"wall":"cabf9e","trim":"8c826d","roof":"b08d62","accent":"648e85","model":"royal","land":"limestone"}}
static func theme(region:String)->Dictionary:
 return THEMES.get(region,THEMES.forest)
static func region_of(root:Node3D)->String:
 if "region_id" in root:return str(root.region_id)
 if "town" in root:return str(root.town)
 var path=root.scene_file_path
 if path.ends_with("mirefen.tscn") or path.ends_with("reliquary.tscn"):return "mirefen"
 return "forest"

static func solid(root:Node3D,pos:Vector3,size_:Vector3,color:Color,surface:String="stone")->MeshInstance3D:
 var mesh=Art.box(root,pos,size_,color)
 mesh.material_override=Art.surface(color,surface,1.6)
 return mesh
static func plain(root:Node3D,pos:Vector3,size_:Vector3,color:Color)->MeshInstance3D:
 return Art.box(root,pos,size_,color)
static func column(root:Node3D,point:Vector3,height:float,radius:float,main:Color,trim:Color):
 solid(root,point+Vector3(0,.13,0),Vector3(radius*2.5,.26,radius*2.5),trim)
 var pillar=Art.shape(root,point+Vector3(0,height*.5,0),Vector3(radius*2,height,radius*2),main,"cylinder")
 pillar.material_override=Art.surface(main,"stone",1)
 solid(root,point+Vector3(0,height-.12,0),Vector3(radius*2.6,.24,radius*2.6),trim)
 return pillar

## Extruded roof profile: real overhang, gables and distinct architectural
## roof types. No texture pasted over a generic box.
static func roof_profile(root:Node3D,width:float,depth:float,y:float,rise:float,roof:Color,trim:Color,form:String):
 var profile:Array=[]
 match form:
  "flat":profile=[[-width*.5,0],[width*.5,0],[width*.5,.20],[-width*.5,.20]]
  "vault":profile=[[-width*.5,0],[-width*.44,rise*.52],[-width*.25,rise*.85],[0,rise],[width*.25,rise*.85],[width*.44,rise*.52],[width*.5,0]]
  "leaf":profile=[[-width*.5,.05],[-width*.41,rise*.44],[-width*.2,rise*.73],[0,rise],[width*.18,rise*.58],[width*.38,rise*.18],[width*.5,-.04]]
  "ward":profile=[[-width*.5,.04],[-width*.37,rise*.35],[-width*.21,rise*.80],[0,rise*1.15],[width*.21,rise*.8],[width*.37,rise*.35],[width*.5,.04]]
  _:profile=[[-width*.5,0],[0,rise],[width*.5,0]]
 # Gable face constructed as a closed polygon. Roof slabs are beveled
 # continuous surface segments; actual color/material carries identity.
 for side in [-1,1]:
  var cap=GearForge.plate(root,profile,.11,CreatureSculpt.clay(trim),CreatureSculpt.clay(trim.darkened(.16)),.02,side*depth*.5)
  cap.position.y=y
 for i in range(profile.size()-1):
  var a=Vector2(profile[i][0],profile[i][1]);var b=Vector2(profile[i+1][0],profile[i+1][1])
  var strip=plain(root,Vector3((a.x+b.x)*.5,y+(a.y+b.y)*.5,0),Vector3(a.distance_to(b)+.05,.16,depth+.13),roof)
  strip.rotation.z=atan2(b.y-a.y,b.x-a.x)
  strip.material_override=Art.surface(roof,"tile",2)
 var max_y=0.0
 for q in profile:max_y=maxf(max_y,float(q[1]))
 solid(root,Vector3(0,y+max_y+.07,0),Vector3(.22,.18,depth+.16),roof,"tile")
 for side in [-1,1]:
  var board=plain(root,Vector3(side*width*.49,y+.025,0),Vector3(.12,.24,depth+.20),trim)
  board.material_override=Art.surface(trim,"wood",1)

static func arch(root:Node3D,center:Vector3,width:float,height:float,depth:float,stone:Color,inner:Color,open_:bool=false):
 var r=width*.5
 var spring=height-r
 if not open_:
  var outline=[[-r,0],[-r,spring]]
  for i in range(1,9):
   var a=PI-PI*i/8.;outline.append([cos(a)*r,spring+sin(a)*r])
  outline.append([r,0])
  var face=GearForge.plate(root,outline,.06,CreatureSculpt.clay(inner),CreatureSculpt.clay(inner.darkened(.1)),.02,center.z)
  face.position.x=center.x;face.position.y=center.y
 for side in [-1,1]:
  solid(root,center+Vector3(side*(r+.1),spring*.5,0),Vector3(.24,spring+.03,depth),stone)
 # Continuous annular stone band. The previous overlapping brick
 # blocks flickered at their coplanar faces from a grazing camera angle.
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var outer=r+.22
 for i in range(16):
  var a=PI-PI*i/16.;var b=PI-PI*(i+1)/16.
  var p=Vector2(cos(a)*r,spring+sin(a)*r)
  var q=Vector2(cos(a)*outer,spring+sin(a)*outer)
  var u=Vector2(cos(b)*outer,spring+sin(b)*outer)
  var v=Vector2(cos(b)*r,spring+sin(b)*r)
  for sign_ in [-1.,1.]:
   for e in [p,q,u,p,u,v]:
    st.add_vertex(center+Vector3(e.x,e.y,sign_*depth*.5))
  for pair in [[p,v],[q,u]]:
   var e:Vector2=pair[0];var f:Vector2=pair[1]
   for vertex in [Vector3(e.x,e.y,-depth*.5),Vector3(f.x,f.y,-depth*.5),Vector3(f.x,f.y,depth*.5),Vector3(e.x,e.y,-depth*.5),Vector3(f.x,f.y,depth*.5),Vector3(e.x,e.y,depth*.5)]:
    st.add_vertex(center+vertex)
 st.generate_normals()
 var mesh=MeshInstance3D.new();mesh.mesh=st.commit();mesh.material_override=CreatureSculpt.clay(stone,0.,.86)
 root.add_child(mesh)

static func window(root:Node3D,p:Vector3,wall:Color,trim:Color,light_:Color,tall:bool):
 var h=.88 if tall else .62
 var w=.48 if tall else .63
 if tall:arch(root,p,w,h,.15,trim,light_.darkened(.35))
 else:
  plain(root,p+Vector3(0,h*.5,0),Vector3(w+.13,h+.14,.14),trim)
  var glass=plain(root,p+Vector3(0,h*.5,.082),Vector3(w-.04,h-.03,.024),light_)
  glass.material_override=CreatureSculpt.clay(light_,0.,.58,.22)
  for a in [-1,1]:plain(root,p+Vector3(a*w*.25,h*.5,.107),Vector3(.035,h,.025),trim)
  plain(root,p+Vector3(0,h*.48,.107),Vector3(w,.04,.025),trim)
 plain(root,p+Vector3(0,-.055,.06),Vector3(w+.22,.15,.22),wall)

static func service_sign(root:Node3D,service:String,accent:Color,trim:Color):
 var mark=Node3D.new();root.add_child(mark);mark.position=Vector3(1.12,2.22,1.92)
 var board=GearForge.plate(mark,[[-.30,.18],[-.23,.27],[.23,.27],[.30,.18],[.30,-.19],[0,-.30],[-.30,-.19]],.09,CreatureSculpt.clay(trim),CreatureSculpt.clay(accent,.25),.12)
 var gold=CreatureSculpt.clay(accent,.40,.4)
 var ink=CreatureSculpt.clay(Color("f3dfae"),.18,.64)
 match service:
  "weapons":
   GearForge.plate(mark,[[0,.21],[-.055,.04],[-.035,-.12],[.035,-.12],[.055,.04]],.025,ink,gold,.15,.06)
   plain(mark,Vector3(0,-.11,.072),Vector3(.20,.04,.045),accent)
   plain(mark,Vector3(0,-.18,.072),Vector3(.055,.13,.045),Color("b79157"))
  "armor":GearForge.plate(mark,[[-.15,.105],[0,.17],[.15,.105],[.12,-.06],[0,-.20],[-.12,-.06]],.027,ink,gold,.16,.06)
  "items":
   CreatureSculpt.form(mark,Vector3(0,-.04,.08),Vector3(.18,.23,.075),Color("b4ddd1"),10,.02)
   plain(mark,Vector3(0,.10,.08),Vector3(.08,.13,.05),accent)
  "inn":
   plain(mark,Vector3(0,-.04,.08),Vector3(.30,.13,.05),Color("f1ddad"))
   plain(mark,Vector3(-.12,.045,.08),Vector3(.05,.23,.05),accent)
   plain(mark,Vector3(.12,-.08,.08),Vector3(.05,.10,.05),accent)
  _:CompanionDesign.gem(mark,Vector3(0,0,.08),Vector3(.08,.13,.04),accent,0.)

static func house(root:Node3D,point:Vector3,region:String,service:String):
 var t=theme(region)
 var house_=Node3D.new();house_.name="RegionalHouse_"+region+"_"+service;root.add_child(house_);house_.position=point
 house_.set_meta("regional_architecture",region)
 var variant=0
 if region=="forest":
  # Actual six addresses use distinct colored roof silhouettes rather
  # than sharing a tinted generic rectangle.
  variant={Vector2i(-8,5):0,Vector2i(8,-5):1,Vector2i(8,12):2,Vector2i(-9,-4):3,Vector2i(-11,12):4,Vector2i(7,5):2,Vector2i(12,12):5}.get(Vector2i(roundi(point.x),roundi(point.z)),abs(hash(point))%6)
 var key="house_"+region+"_"+("home" if service.is_empty() else service)+"_"+str(variant)
 # The authored art's visible front step is anchored at the actual door.
 # Naming retains the physical door facing contract used by old tests.
 var front=RetroWorld.sprite(house_,key,Vector3(0,.0,1.72),4.92)
 front.name="Door_1_Flat"
 front.set_meta("front_door_at",Vector3(0,0,1.72))
 RetroWorld.shadow(house_,Vector3(0,.065,0),4.82,3.95)
 var h=2.90 if t.model in ["royal","citadel","vault","ward"] else 2.45
 CameraObstacles.box(house_,Vector3(0,h*.5,0),Vector3(4.65,h+1.12,4.1))
 return house_
