class_name Forest
extends RefCounted
const SHRINE=Vector3(64,0,-60)
const MIRA_HOME=Vector3(-2.6,0,-.8)
const STABLE_GATE=Vector3(-18,0,6)
const STABLE_CENTER=Vector3(-18,0,1)
const MIRA_AT_STABLE=Vector3(-19.5,0,7.1)
const ELIAN_POS=Vector3(1.8,0,10.2)
const ESCORT_ROUTE=[Vector3(-4,0,2.5),Vector3(-4,0,9),Vector3(-13.4,0,9),Vector3(-16,0,9),MIRA_AT_STABLE]
const ROUTE=[Vector3(0,0,5),Vector3(0,0,-20),Vector3(-5,0,-40),Vector3(8,0,-54),Vector3(40,0,-54),SHRINE]
const CRYSTALS=[Vector3(28,0,-47),Vector3(44,0,-66),Vector3(57,0,-46)]
# Nessa stands clear of the newly visible armor-shop entrance.
const QUEST_NPCS=[Vector3(-5,0,8),Vector3(11,0,8),Vector3(-11,0,0)]
var mira:Node3D
var elian:Node3D
var stable_leaves:Array[Node3D]=[]
var shrine_leaves:Array[Node3D]=[]
var shrine_leaf_origins:Array[Vector3]=[]
var obstacles:Array[Vector3]=[]
var houses:Array[Vector3]=[]
var fences:Array[Vector3]=[]
var herbs:Array[Node3D]=[]
var crystals:Array[Node3D]=[]
var herb_positions=[Vector3(-7,0,-25),Vector3(-9,0,-43),Vector3(35,0,-57)]
func near_route(pos:Vector3,radius:float)->bool:
 for i in range(ROUTE.size()-1):
  var a:Vector3=ROUTE[i]
  var b:Vector3=ROUTE[i+1]
  if pos.distance_to(Geometry3D.get_closest_point_to_segment(pos,a,b))<radius: return true
 return false
func build(root:Node3D):
 Art.environment_(root)
 # Broad meadow and woodland floors, with winding dirt rather than bright disc paths.
 var plains=Art.box(root,Vector3(48,-0.12,-54),Vector3(62,0.2,53),Color("84905e"))
 plains.material_override=RetroWorld.ground("forest")
 LandscapeEdge.trail(root,ROUTE,3.1,Art.surface(Color("b3a480"),"dirt",1.5))
 var water=Art.box(root,Vector3(18,0.04,-32),Vector3(3.6,0.06,98),Color("446b76"))
 var water_material=ShaderMaterial.new()
 water_material.shader=load("res://assets/shaders/water.gdshader")
 water.material_override=water_material
 for i in range(13):
  Art.box(root,Vector3(15.8+i*0.37,0.18,-54),Vector3(0.33,0.24,3.4),Color("8b7255")).material_override=Art.surface(Color("ad9876"),"wood",2)
 for z in [-55.6,-52.4]:
  Art.box(root,Vector3(18,0.9,z),Vector3(5.2,0.12,0.13),Color("6f5945"))
  for x in [15.5,18,20.5]: Art.box(root,Vector3(x,0.55,z),Vector3(0.16,1.1,0.16),Color("6f5945"))
 var homes=[Vector3(-8,0,5),Vector3(7,0,5),Vector3(-9,0,-4),Vector3(8,0,-5),Vector3(-11,0,12),Vector3(12,0,12)]
 for pos in homes:
  VillageArt.cottage(root,pos)
  houses.append(pos)
 # A road opens into a proper camp square rather than a single giant
 # pavement slab. Each doorstep links to a cross-lane in the town.
 RetroWorld.cobbles(root,Vector3(0,.052,1),Vector2(4.6,23.1))
 RetroWorld.cobbles(root,Vector3(0,.056,2),Vector2(8.6,6.8))
 RetroWorld.cobbles(root,Vector3(0,.056,-7.2),Vector2(7.6,3.8))
 RetroWorld.ground_sprite(root,"plaza_forest",Vector3(0,.085,-7.2),2.55,2.55)
 RetroWorld.town_dressing(root,homes,"forest")
 # Flowerbeds, lamp posts and colored plaza mosaic fill the village
 # without creating any new route or collision obstacles.
 for side in [-1,1]:
  for z in [-9.8,-5.6,4.5,11.]:
   RetroWorld.ground_sprite(root,"flowerbed_"+str(abs(int(z))%3),Vector3(side*5.82,.083,z),1.8,1.1)
   MarshArt.lantern(root,Vector3(side*5.5,0,z))
 Art.sign_(root,Vector3(0,3,-14),"WILLOWBROOK\nWoodland road · north")
 for x in [-3.2,3.2]:
  Art.shape(root,Vector3(x,1.7,-14),Vector3(0.5,3.4,0.5),Color("60675c"),"cylinder").material_override=Art.surface(Color("a5aa96"),"stone",2)
 for x in [-15,-11,-7,7,11,15]:
  fences.append(Vector3(x,0,-13))
  Art.box(root,Vector3(x,0.65,-13),Vector3(3.6,1.3,0.25),Color("75624b")).material_override=Art.surface(Color("ab9778"),"wood",3)
 TownServices.signs(root,"forest")
 Art.sign_(root,Vector3(3.5,2.8,1),"TOWN SERVICES\nWeapons · west house\nArmor · east house\nItems & inn · north lane")
 Art.box(root,Vector3(0,1.2,5),Vector3(1.8,1.3,0.15),Color("856341"))
 Art.sign_(root,Vector3(0,2.6,5),"Village board")
 mira=Art.actor("Mira")
 root.add_child(mira)
 mira.position=MIRA_HOME
 Art.sign_(mira,Vector3(0,2.6,0),"Mira · Herbalist")
 build_stable_exterior(root)
 # Elian's arrival is a story event, not a permanent obstacle.
 elian=HeroVisual.new({"Chest":"Leather Vest","Weapon":"None","Shield":"None"},{"class":"Ranger","sex":"Male"})
 NarrativeArt.bind_speaker(elian,"Messenger Elian","forest")
 root.add_child(elian);elian.position=ELIAN_POS;elian.rotation.y=PI
 Art.sign_(elian,Vector3(0,2.6,0),"Elian · Reedcross messenger")
 elian.visible=State.hero.journey.finished and not State.hero.companion.owned.is_empty()
 # Willowbrook's original camp stays at the same rest/interact point.
 RetroWorld.ground_sprite(root,"plaza_forest",Vector3(0,.088,2),3.85,3.85)
 RetroWorld.sprite(root,"campfire",Vector3(0,0,2.32),1.55)
 for index in range(3):
  var profile=[["Warrior","Male"],["Wizard","Female"],["Druid","Male"]][index]
  var npc=HeroVisual.new({"Chest":"Leather Vest","Weapon":"None","Shield":"None"},{"class":profile[0],"sex":profile[1]})
  var id: String=QuestBook.data.keys()[index]
  NarrativeArt.bind_speaker(npc,QuestBook.data[id].giver,"forest")
  root.add_child(npc)
  npc.position=QUEST_NPCS[index]
  Art.sign_(npc,Vector3(0,2.6,0),QuestBook.data[id].giver)
 # Shrine sits beyond the meadow, backed by ruined stone terraces.
 Art.shape(root,SHRINE+Vector3(0,0.12,0),Vector3(9,0.24,9),Color("91988a"),"cylinder").material_override=Art.surface(Color("b0b5a4"),"stone",3)
 for x in [-3,3]:
  for z in [-3,3]:
   Art.shape(root,SHRINE+Vector3(x,1.8,z),Vector3(0.7,3.6,0.7),Color("a9afa0"),"cylinder").material_override=Art.surface(Color("bec0ac"),"stone",2)
 Art.box(root,SHRINE+Vector3(0,3.7,-3),Vector3(7.2,0.5,1),Color("a4ac99")).material_override=Art.surface(Color("b4bba6"),"stone",2)
 build_shrine_gate(root)
 for pos in herb_positions:
  var herb=Node3D.new()
  root.add_child(herb)
  herb.position=pos
  RetroWorld.sprite(herb,"moonleaf",Vector3.ZERO,.85)
  Art.sign_(herb,Vector3(0,1.3,0),"Moonleaf")
  herbs.append(herb)
 for pos in CRYSTALS:
  var crystal=Node3D.new()
  root.add_child(crystal)
  crystal.position=pos
  RetroWorld.sprite(crystal,"crystal_blue",Vector3.ZERO,1.05)
  Art.sign_(crystal,Vector3(0,1.5,0),"Skyglass")
  crystals.append(crystal)
 var rng=RandomNumberGenerator.new()
 rng.seed=821
 for i in range(210):
  var pos=Vector3(rng.randf_range(-26,76),0,rng.randf_range(-80,17))
  if pos.z> -16 and pos.x<20: continue
  if pos.x>20 and i%6!=0: continue
  if near_route(pos,4) or absf(pos.x-18)<3: continue
  if pos.distance_to(SHRINE)<8: continue
  var safe=true
  var reserved=herb_positions+CRYSTALS
  for id in TreasureField.table:
   var entry:Dictionary=TreasureField.table[id]
   if entry.region=="forest":reserved.append(Vector3(entry.position[0],0,entry.position[2]))
  for plant in reserved:
   if pos.distance_to(plant)<3.2: safe=false
  if not safe: continue
  Art.tree(root,pos,rng.randf_range(0.8,1.65))
  obstacles.append(Vector3(pos.x,0.6,pos.z))
 for i in range(180):
  var pos=Vector3(rng.randf_range(-26,76),0,rng.randf_range(-80,-17))
  if near_route(pos,2) or absf(pos.x-18)<2: continue
  if i%4==0:
   RetroWorld.sprite(root,"rock_limestone_"+str(i%3),pos+Vector3(0,0,.08),.70)
  elif can_walk(pos):
   RetroWorld.ground_sprite(root,"detail_forest",pos+Vector3.UP*.060,.75)
 # Continuous, layered ridgelines replace the old round backdrop hills.
 for layer in range(3):
  var surface=SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  var points:Array[Vector3]=[]
  for index in range(129):
   var angle=index*TAU/128
   var radius=102.0+layer*24
   var height=12+layer*5+sin(angle*5+.7)*5+sin(angle*11+layer)*2.5
   points.append(Vector3(25+sin(angle)*radius,height,-32+cos(angle)*radius))
  for index in range(128):
   var a:Vector3=points[index]
   var b:Vector3=points[index+1]
   for vertex in [Vector3(a.x,-8,a.z),a,b,Vector3(a.x,-8,a.z),b,Vector3(b.x,-8,b.z)]:surface.add_vertex(vertex)
  surface.generate_normals()
  var ridge=MeshInstance3D.new()
  ridge.mesh=surface.commit()
  var material=StandardMaterial3D.new()
  material.albedo_color=[Color("647b72"),Color("82978a"),Color("a1b2a0")][layer]
  material.cull_mode=BaseMaterial3D.CULL_DISABLED
  material.roughness=1
  ridge.material_override=material
  root.add_child(ridge)
 # Optional ruins clearly communicate exploration destinations.
 for site in [[Vector3(-20,0,-7),Color("a69a80")],[Vector3(70,0,-73),Color("929c88")]]:
  var p:Vector3=site[0]
  for side in [-1,1]:
   var marker=p+Vector3(side*1.7,0,-1.9)
   Art.box(root,marker+Vector3(0,.7,0),Vector3(.65,1.4,.65),site[1])
   obstacles.append(Vector3(marker.x,.48,marker.z))
  Art.box(root,p+Vector3(0,.32,-2.2),Vector3(4,.64,.55),site[1])
  for x in [-1.5,-.5,.5,1.5]:obstacles.append(Vector3(p.x+x,.33,p.z-2.2))
 RegionalLandscape.cover(root,"forest",-26,77,-80,16,can_walk,func(p):return near_route(p,2.25) or p.z> -16 and absf(p.x)<16,1150)
 LandscapeEdge.woodland(root)
 NarrativeArt.populate_town(root,"forest",can_walk,[MIRA_HOME,ELIAN_POS,STABLE_GATE,Vector3(0,0,2),Vector3(0,0,5)]+QUEST_NPCS,[Vector3(-14,0,8),Vector3(-12,0,0),Vector3(-6,0,-8),Vector3(11,0,-8),Vector3(10,0,3),Vector3(14,0,5),Vector3(-14,0,-5),Vector3(14,0,0),Vector3(-13,0,11),Vector3(6,0,-10)])
func can_walk(pos:Vector3)->bool:
 if pos.x< -27 or pos.x>78 or pos.z< -81 or pos.z>17: return false
 if not LandscapeEdge.gate_clear(pos,Vector3(0,0,13)):return false
 # Building walls and the sanctuary facade are actual solid footprints.
 if absf(pos.x-STABLE_CENTER.x)<4.25 and absf(pos.z-STABLE_CENTER.z)<3.75:return false
 var shrine_offset=pos-SHRINE
 if absf(shrine_offset.x)<3.55 and absf(shrine_offset.z+2.2)<.50:
  if not State.hero.journey.entered or absf(shrine_offset.x)>1.25:return false
 if shrine_offset.z< -2.2 and shrine_offset.z> -4.1:
  if absf(absf(shrine_offset.x)-1.48)<.22:return false
 if absf(shrine_offset.x)<1.7 and absf(shrine_offset.z+4.1)<.28:return false
 if pos.z> -31 and pos.x>18: return false
 if absf(pos.x-18)<1.8 and absf(pos.z+54)>1.4: return false
 for fence in fences:
  if absf(pos.x-fence.x)<1.88 and absf(pos.z-fence.z)<.23:return false
 for house in houses:
  if absf(pos.x-house.x)<2.02 and absf(pos.z-house.z)<1.82:return false
 for obstacle in obstacles:
  if Vector2(pos.x-obstacle.x,pos.z-obstacle.z).length()<obstacle.y+0.3: return false
 return true
static func region(pos:Vector3)->String:
 if pos.z> -16: return "Willowbrook Village"
 if pos.x<19: return "Whisperwood"
 return "Sunmeadow Plains" if pos.distance_to(SHRINE)>9 else "Verdant Shrine"

func build_stable_exterior(root:Node3D):
 # A broad half-timber barn with an open threshold at the trail's end.
 var hall=Node3D.new();hall.name="MoonleafBondyard";root.add_child(hall);hall.position=STABLE_CENTER
 var wall=Color("d7bd8b");var trim=Color("684b38");var roof=Color("8d6050")
 RegionalArt.solid(hall,Vector3(0,.13,0),Vector3(8.5,.26,7.5),Color("a59b7b"))
 for x in [-4.05,4.05]:
  RegionalArt.solid(hall,Vector3(x,1.55,0),Vector3(.36,3.1,7.3),wall,"plaster")
  CameraObstacles.box(hall,Vector3(x,1.55,0),Vector3(.36,3.1,7.3))
 RegionalArt.solid(hall,Vector3(0,1.55,-3.65),Vector3(8.4,3.1,.28),wall,"plaster")
 CameraObstacles.box(hall,Vector3(0,1.55,-3.65),Vector3(8.4,3.1,.28))
 for x in [-2.85,2.85]:
  RegionalArt.solid(hall,Vector3(x,1.55,3.65),Vector3(2.6,3.1,.28),wall,"plaster")
  RegionalArt.solid(hall,Vector3(x,1.55,3.82),Vector3(.15,3.1,.15),trim,"wood")
  CameraObstacles.box(hall,Vector3(x,1.55,3.65),Vector3(2.6,3.1,.28))
  RegionalArt.window(hall,Vector3(x,1.4,3.84),wall,trim,Color("e0c889"),false)
 RegionalArt.solid(hall,Vector3(0,2.92,3.66),Vector3(3.15,.36,.3),trim,"wood")
 RegionalArt.roof_profile(hall,8.85,7.8,3.10,2.0,roof,trim,"gabled")
 var entrance=RegionalArt.solid(hall,Vector3(0,.035,4.25),Vector3(3.1,.08,1.4),Color("a59b7b"))
 entrance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 # Hinged barn doors visibly mark the threshold, and swing open when
 # the invitation is accepted. Their collision footprint is the facade.
 for side in [-1,1]:
  var hinge=Node3D.new();hall.add_child(hinge);hinge.position=Vector3(side*1.52,0,3.80);stable_leaves.append(hinge)
  RegionalArt.solid(hinge,Vector3(-side*.76,1.30,0),Vector3(1.50,2.60,.15),Color("98744e"),"wood")
  for y in [.48,1.95]:
   RegionalArt.solid(hinge,Vector3(-side*.76,y,.10),Vector3(1.48,.13,.12),trim,"wood")
  RegionalArt.solid(hinge,Vector3(-side*1.32,1.28,.14),Vector3(.15,.22,.13),Color("c9b38a"),"metal")
 for i in 3:
  var rail=RegionalArt.solid(hall,Vector3(0,.06,4.75+float(i)*.3),Vector3(2.9,.08,.28),Color("b19f76"))
  rail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var plaque=Art.box(hall,Vector3(0,3.23,3.98),Vector3(2.6,.6,.14),trim)
 Art.sign_(plaque,Vector3(0,0,.09),"MOONLEAF BONDYARD").billboard=BaseMaterial3D.BILLBOARD_DISABLED
 for x in [-2.2,2.2]:
  MarshArt.lantern(hall,Vector3(x,0,4.2))
 LandscapeEdge.trail(root,[Vector3(-4,0,9),Vector3(-12,0,9),Vector3(-17.5,0,7.2),STABLE_GATE],2.0,Art.surface(Color("b3a480"),"dirt",1.5))
func build_shrine_gate(root:Node3D):
 var gate=Node3D.new();gate.name="RootboundSanctuaryGate";root.add_child(gate);gate.position=SHRINE+Vector3(0,.25,-2.2)
 var stone=Color("a5aa96");var trim=Color("6d7868")
 RegionalArt.solid(gate,Vector3(-2.45,1.65,0),Vector3(2.1,3.3,.72),stone)
 RegionalArt.solid(gate,Vector3(2.45,1.65,0),Vector3(2.1,3.3,.72),stone)
 RegionalArt.solid(gate,Vector3(0,3.6,0),Vector3(7.1,.48,.92),stone)
 RegionalArt.arch(gate,Vector3(0,0,.40),2.7,3.24,.70,trim,Color("233d37"),true)
 CameraObstacles.box(gate,Vector3(-2.45,1.65,0),Vector3(2.1,3.3,.72))
 CameraObstacles.box(gate,Vector3(2.45,1.65,0),Vector3(2.1,3.3,.72))
 for side in [-1,1]:
  RegionalArt.solid(gate,Vector3(side*1.48,1.43,-.99),Vector3(.35,2.86,1.9),trim)
 var back=RegionalArt.solid(gate,Vector3(0,1.43,-1.90),Vector3(3.28,2.86,.30),Color("263c34"),"stone")
 back.material_override=CreatureSculpt.clay(Color("263c34"),.04,.92)
 RegionalArt.solid(gate,Vector3(0,.02,-.86),Vector3(2.6,.08,1.9),trim)
 for side in [-1,1]:
  var leaf=Node3D.new();gate.add_child(leaf);leaf.position=Vector3(side*.653,0,.48)
  shrine_leaves.append(leaf);shrine_leaf_origins.append(leaf.position)
  RegionalArt.solid(leaf,Vector3(0,1.48,0),Vector3(1.30,2.96,.22),Color("596958"),"stone")
  for y in [.58,1.56,2.40]:
   RegionalArt.solid(leaf,Vector3(0,y,.16),Vector3(1.24,.16,.14),Color("8d9b7c"),"wood")
  var gem=CreatureSculpt.form(leaf,Vector3(-side*.39,1.54,.21),Vector3(.26,.36,.12),Color("82c8b2"),10,.025)
  gem.material_override=CreatureSculpt.clay(Color("91d9c5"),.1,.42,.38)
  if State.hero.journey.entered:leaf.position.x+=side*1.34
 Art.sign_(root,SHRINE+Vector3(0,4.5,-1.6),"ROOTBOUND SANCTUARY")
func open_shrine_gate(root:Node3D):
 for i in shrine_leaves.size():
  var target=shrine_leaf_origins[i]+Vector3((-1 if i==0 else 1)*1.34,0,0)
  if UserSettings.minimal_animations:shrine_leaves[i].position=target
  else:root.create_tween().tween_property(shrine_leaves[i],"position",target,.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

static func shrine_near(pos:Vector3)->bool:
 var local=pos-SHRINE
 return absf(local.x)<1.85 and local.z>=-4.0 and local.z<=2.7
func open_stable_gate(root:Node3D):
 for i in stable_leaves.size():
  var angle=(1.2 if i==0 else -1.2)
  if UserSettings.minimal_animations:stable_leaves[i].rotation.y=angle
  else:root.create_tween().tween_property(stable_leaves[i],"rotation:y",angle,.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
