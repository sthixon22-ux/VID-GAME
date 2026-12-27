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
 var wall=Color(t.wall);var trim=Color(t.trim);var roof=Color(t.roof);var accent=Color(t.accent)
 var mode=String(t.model)
 if service=="inn":roof=roof.lightened(.08)
 elif service=="armor":roof=roof.darkened(.09)
 var house_=Node3D.new();house_.name="RegionalHouse_"+region+"_"+service;root.add_child(house_);house_.position=point
 house_.set_meta("regional_architecture",region)
 # Same actual 4.9 x 4.7 occupied footprint as navigation; front steps
 # communicate the door interaction beyond its solid threshold.
 solid(house_,Vector3(0,.05,0),Vector3(4.96,.10,4.76),trim)
 var h=2.45
 if mode in ["royal","citadel","vault","ward"]:h=2.9
 var facade=solid(house_,Vector3(0,h*.5,0),Vector3(3.85,h,3.18),wall,"plaster" if mode in ["tudor","harbor","memorial","snow","dome","royal"] else "stone")
 for x in [-1.82,1.82]:
  solid(house_,Vector3(x,.23,0),Vector3(.32,.46,3.2),trim)
 for z in [-1.56,1.56]:
  solid(house_,Vector3(0,.23,z),Vector3(3.92,.46,.30),trim)
 var door_height=1.86 if h<2.8 else 2.15
 if mode in ["dome","vault","royal","citadel","ward","memorial"]:
  arch(house_,Vector3(0,0,1.68),1.05,door_height,.27,trim,trim.darkened(.40))
  plain(house_,Vector3(0,.58,1.79),Vector3(.66,.025,.06),accent)
 else:
  VillageArt.piece(house_,"Door_1_Flat",Vector3(0,0,1.69),Vector3(1.0,door_height,.08))
  for x in [-.56,.56]:solid(house_,Vector3(x,door_height*.5,1.69),Vector3(.14,door_height,.22),trim,"wood")
  solid(house_,Vector3(0,door_height,1.69),Vector3(1.30,.16,.23),trim,"wood")
 for side in [-1,1]:
  window(house_,Vector3(side*1.22,.91,1.725),wall,trim,accent.lightened(.30),mode in ["royal","citadel","dome","vault","ward","memorial"])
  # Decorative framing within solid footprint; no new walk-blocking prop.
  solid(house_,Vector3(side*1.78,h*.53,1.66),Vector3(.19,h*.91,.20),trim,"wood" if mode in ["tudor","reed","alpine","snow","harbor","leaf"] else "stone")
 match mode:
  "dome":
   solid(house_,Vector3(0,h,0),Vector3(4.42,.26,3.75),trim)
   var dome=CreatureSculpt.loft(house_,[[Vector3(0,h+.12,0),1.62,1.30],[Vector3(0,h+.47,0),1.53,1.24],[Vector3(0,h+.85,0),1.12,.94],[Vector3(0,h+1.10,0),.55,.47],[Vector3(0,h+1.22,0),.01,.01]],roof,20,.02,.08,.6)
   for s in [-1,1]:
    plain(house_,Vector3(s*1.62,h-.17,1.79),Vector3(.19,.28,.22),accent)
   CompanionDesign.gem(house_,Vector3(0,h+1.30,0),Vector3(.10,.16,.08),accent,.05)
   var canopy=plain(house_,Vector3(0,1.95,1.96),Vector3(1.5,.12,.68),accent);canopy.rotation.x=.14
  "leaf":
   roof_profile(house_,4.40,3.85,h,.90,roof,trim,"leaf")
   for s in [-1,1]:
    for j in 4:CompanionDesign.plume(house_,Vector3(s*.17,h+.53,-1.50+j*.95),Vector3(s*2.19,h+.14,-1.26+j*.95),.31,.055,Vector3(0,.22,.08),roof,accent)
   CreatureSculpt.branch(house_,Vector3(-1.9,.30,1.60),Vector3(-1.9,h+.30,1.60),.12,.06,trim,Vector3(-.12,.14,.03))
  "vault","memorial":
   roof_profile(house_,4.42,3.76,h,.95,roof,trim,"vault")
   for s in [-1,1]:
    column(house_,Vector3(s*1.86,0,1.62),h-.05,.12,wall,trim)
    CompanionDesign.gem(house_,Vector3(s*1.8,h+.22,1.8),Vector3(.105,.19,.08),accent,.16)
  "ward","citadel":
   roof_profile(house_,4.42,3.80,h,1.26,roof,trim,"ward")
   for s in [-1,1]:
    var tall=CreatureSculpt.loft(house_,[[Vector3(s*1.87,h-.1,1.48),.22,.22],[Vector3(s*1.87,h+.40,1.48),.17,.17],[Vector3(s*1.87,h+.83,1.48),.01,.01]],trim,6,.07,.18,.55,false)
    GearForge.plate(house_,[[s*1.51,1.75],[s*1.70,2.05],[s*1.53,2.32],[s*1.43,2.02]],.03,CreatureSculpt.clay(accent,.20,.38,.1),CreatureSculpt.clay(trim),.12,1.81)
  "royal":
   roof_profile(house_,4.45,3.80,h,.74,roof,trim,"gable")
   solid(house_,Vector3(0,h-.11,1.74),Vector3(3.9,.23,.26),accent)
   for s in [-1,1]:column(house_,Vector3(s*1.77,0,1.69),h-.04,.15,wall,trim)
  "forge":
   roof_profile(house_,4.48,3.80,h,.50,roof,trim,"gable")
   for j in range(3):
    solid(house_,Vector3(1.21,h+.32+j*.14,-.82),Vector3(.40,.52,.40),trim)
   solid(house_,Vector3(1.21,h+.81,-.82),Vector3(.56,.15,.56),accent)
   var vent=plain(house_,Vector3(-1.18,1.2,1.81),Vector3(.54,.32,.07),accent);vent.material_override=CreatureSculpt.clay(accent,.25,.50,.28)
  _:
   var rise=1.35 if mode in ["snow","alpine"] else .94
   roof_profile(house_,4.55,3.88,h,rise,roof,trim,"gable")
   for s in [-1,1]:
    var beam=solid(house_,Vector3(s*.86,2.19,1.70),Vector3(.17,.63,.15),trim,"wood")
    beam.rotation.z=s*.65
   if mode=="snow":
    for s in [-1,1]:
     var snow=plain(house_,Vector3(s*1.14,h+rise*.5+.10,0),Vector3(2.63,.11,3.97),Color("e2ebed"));snow.rotation.z=-s*atan2(rise,2.275)
     for j in 5:CreatureSculpt.branch(house_,Vector3(s*2.18,h+.03,-1.54+j*.77),Vector3(s*2.18,h-.12-(j%2)*.10,-1.54+j*.77),.045,.002,Color("bbdce7"))
   elif mode=="reed":
    for side in [-1,1]:
     for i in 5:
      var reed=plain(house_,Vector3(side*(.27+i*.42),h+rise*(1.-(.27+i*.42)/2.27)+.09,0),Vector3(.18,.10,3.86),accent.darkened(.32))
      reed.rotation.z=-side*atan2(rise,2.27)
   elif mode=="harbor":
    plain(house_,Vector3(0,2.15,1.94),Vector3(1.44,.12,.55),accent)
 # Handcrafted sidewalls and roofline details enrich the silhouette and
 # make individual shops recognizable. Decorative pieces stay inside
 # the foundation footprint and outside the doorway.
 if mode in ["tudor","reed","alpine","snow","harbor","leaf"]:
  for side in [-1,1]:
   for z in [-1.36,0,1.36]:
    solid(house_,Vector3(side*1.94,h*.55,z),Vector3(.11,h*.88,.15),trim,"wood")
   var diagonal=solid(house_,Vector3(side*1.96,1.67,0),Vector3(.11,.13,2.7),trim,"wood")
   diagonal.rotation.x=.30*side
   var sill=solid(house_,Vector3(side*1.23,.68,1.84),Vector3(.78,.28,.32),trim,"wood")
   for j in 4:
    CreatureSculpt.form(house_,Vector3(side*1.23-.25+j*.16,.85,1.87),Vector3(.18,.20,.16),roof.lightened(.25),9,.04)
 if mode in ["tudor","alpine","snow","harbor","memorial"]:
  var chimney=Vector3(1.05,h+.40,-.62)
  solid(house_,chimney,Vector3(.53,1.18,.56),trim)
  solid(house_,chimney+Vector3.UP*.58,Vector3(.72,.18,.72),wall)
 if mode in ["dome","royal","vault","ward","citadel","memorial"]:
  for side in [-1,1]:
   for j in 3:
    var tile=plain(house_,Vector3(side*1.32,.49+j*.17,1.75),Vector3(.13,.13,.037),accent)
    tile.rotation.z=PI/4
 if service!="":service_sign(house_,service,accent,trim)
 CameraObstacles.box(house_,Vector3(0,h*.5,0),Vector3(4.65,h+1.12,4.1))
 return house_
