extends Node3D
var follower=CompanionFollow.new()
var mount=MountTravel.new()
@export var region_id="sahir"
@export var dungeon=false
var MECHANISMS=[Vector3(-18,0,0),Vector3(18,0,-18),Vector3(-18,0,-36)]
const BOSS=Vector3(0,0,-37)
const TOMB=Vector3(0,0,-49)
const GUIDE=Vector3(0,0,-8)
const BACK=Vector3(0,0,13)
const ONWARD=Vector3(36,0,-43)
var info:Dictionary
var area=""
var hero:Node3D
var companion:Node3D
var camera:ExplorationCamera
var hud:ExplorationHUD
var dialogue:Dialogue
var options:OptionsPanel
var auto_panel:AutoBattlePanel
var menu:VBoxContainer
var puzzle:VBoxContainer
var treasures:TreasureField
var mobs:Array=[]
var points:Array=[]
var cells:Dictionary={}
var rock_footprints:Array=[]
var boss:Node3D
var gate:Node3D
var mechanism_models:Array=[]
var vine_bridges:Array=[]
var ice_gates:Array=[]
var wind_bridges:Array=[]
var seal_gates:Array=[]
var magma_channels:Array=[]
var echo_barriers:Array=[]
var ward_gates:Array=[]
var final_gates:Array=[]
var pending_allegiance=""
var echo_feedback=""
const SEREN_POS=Vector3(3.5,0,7)
const HEAT_SHELTERS=[Vector3(-18,0,4),Vector3(18,0,-14),Vector3(-18,0,-40)]
var yaw=0.0
var pitch=-.5
var clock=0.0
var grace=2.5
var message=""
var pending=0
var transitioning=false
var threshold:RegionThreshold
var exit_threshold:RegionThreshold
var road_barrier:Node3D
var captive:Node3D
func progress()->Dictionary:return ExpeditionRules.progress(State.hero)
func encounter_base()->int:return int(info.get("encounter_base",int(info.number)*1000))
func _ready():
 TravelRules.breadcrumb(region_id,"enter dungeon" if dungeon else "enter wilderness")
 info=ExpeditionRules.regions[region_id]
 if info.has("mechanisms"):
  MECHANISMS=[]
  for xy in info.mechanisms:MECHANISMS.append(Vector3(xy[0],0,xy[1]))
 area=info.dungeon if dungeon else region_id
 State.hero.journey.region=area
 progress()
 Art.environment_(self)
 # The shared woodland environment supplies a grass plane; these biomes supply their own ground.
 var shared_floor=get_child(get_child_count()-1)
 if shared_floor is MeshInstance3D:remove_child(shared_floor);shared_floor.free()
 for child in get_children():
  if child is WorldEnvironment:
   if dungeon:
    child.environment.background_mode=Environment.BG_COLOR;child.environment.background_color=Color("15202c");child.environment.fog_enabled=false
   elif region_id=="sahir":child.environment.fog_light_color=Color("d1b68b");child.environment.ambient_light_color=Color("e2cfae")
   elif info.mechanic=="heat":child.environment.fog_light_color=Color("d9e5ed");child.environment.ambient_light_color=Color("c4dae6")
   elif info.mechanic=="wind":child.environment.fog_light_color=Color("9cbdcb");child.environment.ambient_light_color=Color("91aabc")
   elif info.mechanic=="anchors":
    child.environment.fog_light_color=Color("aa849a");child.environment.ambient_light_color=Color("c3a0af")
   elif info.mechanic=="decrees":
    child.environment.fog_light_color=Color("d8d1b8");child.environment.ambient_light_color=Color("dcd4b7")
   elif info.mechanic=="wards":
    child.environment.fog_light_color=Color("87728e");child.environment.ambient_light_color=Color("a795bb")
   elif info.mechanic=="echoes":
    child.environment.fog_light_color=Color("b4a9c7");child.environment.ambient_light_color=Color("b1a4c5")
   elif info.mechanic=="coolant":
    child.environment.fog_light_color=Color("a87967");child.environment.ambient_light_color=Color("d4a08b")
   elif info.mechanic=="ancestral":
    child.environment.background_mode=Environment.BG_COLOR;child.environment.background_color=Color("191827");child.environment.fog_light_color=Color("635a80");child.environment.ambient_light_color=Color("9b8daf")
 if dungeon:build_dungeon()
 else:build_region()
 hero=Art.actor("Hero",State.hero.equipment);add_child(hero)
 hero.position=State.return_position
 if not walkable(hero.position):hero.position=Vector3(0,0,3)
 companion=CompanionVisual.build(State.hero.companion.current);add_child(companion);companion.position=hero.position+Vector3(1,0,1)
 camera=ExplorationCamera.new();add_child(camera);camera.current=true
 hud=ExplorationHUD.new();add_child(hud);hud.map.dungeon=dungeon;hud.map.floor_cells=cells
 if not dungeon:
  hud.map.routes=region_trails()
  hud.map.houses=[Vector3(-8,0,5),Vector3(8,0,5),Vector3(-8,0,-3),Vector3(8,0,-3)]
 for pos in (MECHANISMS if dungeon else targets()):hud.map.markers.append({"position":pos,"color":Color("e9cf88")})
 if region_id=="canopy":
  if dungeon and not State.hero.respec.rescued:hud.map.markers.append({"position":State.RESPEC_RESCUE_POS,"color":Color("a4d8bd")})
  elif not dungeon and State.hero.respec.rescued:hud.map.markers.append({"position":State.RESPEC_MENTOR_POS,"color":Color("a4d8bd")})
 if not dungeon:
  hud.map.markers.append({"position":GUIDE,"color":Color("f6e4a8")})
  hud.map.markers.append({"position":RoadStory.GREETER,"color":Color("f6e4a8")})
  hud.map.markers.append({"position":TOMB,"color":Color("86cad0")})
  hud.map.markers.append({"position":BACK,"color":Color("d7b77a")})
  if not str(info.next).is_empty() or region_id=="black_march":hud.map.markers.append({"position":ONWARD,"color":Color("d7b77a")})
 dialogue=Dialogue.new();add_child(dialogue)
 options=OptionsPanel.new();add_child(options)
 auto_panel=AutoBattlePanel.new();add_child(auto_panel)
 auto_panel.fight_requested.connect(func():start_battle(pending,true))
 auto_panel.closed.connect(func():
  grace=3
  if auto_panel.defeated:get_tree().change_scene_to_file.call_deferred(State.travel_scene()))
 menu=UI.panel(self,Vector2(410,100),Vector2(470,490));menu.get_parent().get_parent().hide()
 UI.label(menu,info.title if dungeon else info.town)
 for pair in [["Inventory & healing","inventory"],["Equipment","equipment"],["Class skill trees","skills"],["Weapon skill trees","weapons"],["Companion","companions"],["Journal","journal"]]:
  var page=pair[1];UI.button(menu,pair[0],func():character(page))
 UI.button(menu,"Settings",options.open)
 UI.button(menu,"Save",func():State.save_game();message="Saved.")
 UI.button(menu,"Return to title",func():State.save_game();get_tree().change_scene_to_file.call_deferred("res://scenes/title.tscn"))
 UI.button(menu,"Close",func():menu.get_parent().get_parent().hide())
 puzzle=UI.panel(self,Vector2(330,110),Vector2(620,470));puzzle.get_parent().get_parent().hide()
 treasures=TreasureField.new(area);add_child(treasures)
 Sound.theme_("sanctuary" if dungeon else "woodland")
 if dungeon and region_id=="canopy" and progress().cleared.has(region_id) and not State.hero.respec.rescued:
  State.notice="A traveler calls from the roots beside Silvana’s chamber. Free him if you wish before leaving."
 elif not dungeon and region_id=="canopy" and progress().cleared.has(region_id) and not State.hero.respec.rescued:
  State.notice="Optional: return to the Temple of Verdant Fangs. A traveler waits in the roots beside the restored guardian."
 if not accessible():
  message="This road is not yet open. Return along the marked road."
 elif not dungeon and hero.position.distance_to(Vector3(0,0,10))<6 and not progress().arrivals.has(region_id):
  progress().arrivals.append(region_id)
  State.notice=""
  message="Gate attendant: "+RoadStory.arrival(region_id)
  State.save_game()
func accessible()->bool:return ExpeditionRules.accessible(State.hero,region_id)
func targets()->Array:
 var result=[]
 for p in info.targets:result.append(Vector3(p[0],0,p[1]))
 return result
func optional_landmark()->Array:
 for location in info.locations:
  var p=Vector3(location[0],0,location[1])
  if not targets().has(p):return [p,location[2]]
 return []
func discover_landmark():
 var landmark=optional_landmark()
 if landmark.is_empty():return
 if progress().discoveries.has(region_id):
  message=str(landmark[1])+" · already recorded in your travel journal.";return
 var reward=20+int(info.number)*8
 progress().discoveries.append(region_id)
 var paid=State.award_gold(reward,"Wayfarer discovery")
 State.hero.potions+=1
 State.save_game()
 var details={"sahir":"Wind-polished stone reveals an abandoned caravan trail.","kharholt":"Old trail marks point toward a miner's lost camp.","canopy":"The roots shelter a hollow where orchid seeds once rested.","nivehold":"A snow-covered traveler mark keeps the sheltered pass visible.","galecrest":"The cliff marker remembers sailing routes before the storms.","underdeep":"A weathered arch preserves a forgotten passage in the treaty records.","cinderfall":"The old crossing marks a safe place used by displaced travelers.","mournglen":"The cairn remembers those who chose to keep the refuge open.","black_march":"The cliffs preserve marks of the travelers who crossed before the toll.","demon_citadel":"The bridge bears the names of those who sought a free crossing.","aurel":"The palace road bears an old seal of the common petitioners."}
 message=str(landmark[1])+": "+str(details.get(region_id,"A distant marker tells of an old road."))+" +%s gold, 1 potion." % paid.total
 State.notice=message
 Sound.cue("confirm")
func terrain(color_:Color)->ShaderMaterial:
 var material=ShaderMaterial.new();material.shader=load("res://assets/shaders/frontier_ground.gdshader")
 var type_="dirt" if region_id=="sahir" or info.mechanic in ["heat","coolant"] else "grass"
 material.set_shader_parameter("detail",load("res://assets/textures/rpg/"+type_+"_albedo.png"))
 material.set_shader_parameter("normal_detail",load("res://assets/textures/rpg/"+type_+"_normal.png"))
 material.set_shader_parameter("tint",color_)
 return material
func reserved_terrain_points()->Array:
 # Keep procedural scenery out of all authored interactions and arrivals.
 # Stable seed and keep-out checks make a saved route reproducible.
 var reserved:Array=[GUIDE,BACK,TOMB,ONWARD,ONWARD+Vector3(0,0,3),SEREN_POS]
 if region_id=="canopy":reserved.append(State.RESPEC_MENTOR_POS)
 reserved.append_array(targets())
 for location in info.locations:reserved.append(Vector3(location[0],0,location[1]))
 for encounter in info.mobs:reserved.append(Vector3(encounter[0],0,encounter[1]))
 for id in TreasureField.table:
  var entry:Dictionary=TreasureField.table[id]
  if entry.region==region_id:reserved.append(Vector3(entry.position[0],0,entry.position[2]))
 for waypoint in TravelRules.waypoints(State.hero):reserved.append(waypoint[1])
 return reserved
func region_trails()->Array:
 var locations:Array=[]
 for location in info.locations:locations.append(Vector3(location[0],0,location[1]))
 var trails:Array=[
  [BACK,Vector3(0,0,5),GUIDE,Vector3(-1,0,-24),Vector3(1,0,-39),TOMB],
  [GUIDE,Vector3(-13,0,-10),locations[0],Vector3(-30,0,-26),locations[2],Vector3(-14,0,-44),TOMB],
  [Vector3(0,0,-12),Vector3(13,0,-16),locations[1],locations[3],TOMB]]
 if not str(info.next).is_empty() or region_id=="black_march":trails.append([locations[3],Vector3(31,0,-46),ONWARD])
 return trails

func near_trail(p:Vector3)->bool:
 for trail in region_trails():
  for i in range(trail.size()-1):
   if p.distance_to(Geometry3D.get_closest_point_to_segment(p,trail[i],trail[i+1]))<3.2:return true
 return false

func build_region():
 Art.box(self,Vector3(0,-.18,-19),Vector3(240,.3,240),Color.WHITE).material_override=terrain(Color(info.color))
 # Roads terminate at actual towns, monuments, dungeon approaches and exits.
 for trail in region_trails():
  LandscapeEdge.trail(self,trail,3.25 if trail.size()>4 else 2.35,terrain(Color(info.color).lightened(.20)))
 for pos in [Vector3(-8,0,5),Vector3(8,0,5),Vector3(-8,0,-3),Vector3(8,0,-3)]:VillageArt.cottage(self,pos)
 TownServices.signs(self,region_id)
 MarshArt.npc(self,GUIDE,info.quest_npc,info.npc_class,info.npc_sex,info.get("npc_demonic",false))
 MarshArt.npc(self,RoadStory.GREETER,"Gate attendant","Ranger","Male")
 var sign_post=Art.box(self,RoadStory.GREETER+Vector3(1.3,1.45,0),Vector3(.15,2.9,.16),Color("79634c"))
 var sign_board=Art.box(self,RoadStory.GREETER+Vector3(1.3,2.35,.04),Vector3(2.75,.52,.12),Color("8a7354"))
 var sign_label=Label3D.new();add_child(sign_label);sign_label.position=RoadStory.GREETER+Vector3(1.3,2.35,.12);sign_label.pixel_size=.0045;sign_label.font_size=24;sign_label.text=str(info.town)+" · North square";sign_label.modulate=Color("f6e7c6")
 MarshArt.npc(self,Vector3(4,0,-8),info.side_npc,"Ranger",info.get("side_sex","Female"),info.get("side_demonic",false))
 if region_id=="mournglen" and progress().cleared.has(region_id):
  MarshArt.npc(self,SEREN_POS,"Seren","Druid","Female")
 if region_id=="canopy" and State.hero.respec.rescued:MarshArt.npc(self,State.RESPEC_MENTOR_POS,"Mentor Taran","Monk","Male")
 var reserved=reserved_terrain_points()
 RegionalLandscape.civic(self,region_id,info,reserved,rock_footprints)
 for i in 52:
  var rng=RandomNumberGenerator.new();rng.seed=1330+i*31+(int(info.number)-3)*500
  var p=Vector3(rng.randf_range(-43,43),0,rng.randf_range(-62,22))
  if absf(p.x)<13 or near_trail(p) or reserved.any(func(t):return t.distance_to(p)<5) or rock_footprints.any(func(f):return p.distance_to(f.center)<5):continue
  var size_=Vector3(rng.randf_range(2,5),rng.randf_range(2,6),rng.randf_range(2,5))
  RegionalLandscape.obstacle(self,p,size_,Color(info.rock),rock_footprints,RegionalArt.theme(region_id).land)
  if region_id=="kharholt" and i%3==0:Art.tree(self,p,1.0)
  if info.mechanic=="heat":
   Art.shape(self,p+Vector3(0,size_.y*.82,0),Vector3(size_.x*.86,.5,size_.z*.84),Color("e5eef0"))
   if i%3==0:
    for j in 3:
     Art.shape(self,p+Vector3(2.2+j*.5,1.4+j*.4,.2),Vector3(.65,2.5+j*.5,.55),Color("b8dbe8"),"cone")
  if info.mechanic=="vines":
   Art.tree(self,p,1.3+rng.randf()*.65)
   for j in 4:
    var leaf=Art.shape(self,p+Vector3(cos(j*1.6)*1.8,.6,sin(j*1.6)*1.8),Vector3(1.4,.25,.45),Color("89b162"))
    leaf.rotation.y=j*1.6
 for i in info.locations.size():
  var location=info.locations[i]
  var point=Vector3(location[0],0,location[1])
  Art.sign_(self,point+Vector3(0,3,0),location[2]+(" · [E] Discover" if not targets().has(point) else ""))
  RegionalLandscape.site(self,point,region_id,i,reserved,rock_footprints)
 for id in TreasureField.table:
  var entry:Dictionary=TreasureField.table[id]
  if entry.region==region_id:
   RegionalLandscape.cache_site(self,Vector3(entry.position[0],0,entry.position[2]),region_id,rock_footprints,reserved)
 RegionalLandscape.cover(self,region_id,-42,42,-64,24,walkable,func(p):return near_trail(p) or absf(p.x)<12 and p.z> -12 or reserved.any(func(q):return q.distance_to(p)<2.0))
 build_landmarks()
 LandscapeEdge.frontier(self,info)
 for i in 3:
  var p=targets()[i]
  var tablet=Art.shape(self,p+Vector3(0,.7,0),Vector3(1.3,1.4,1.3),Color("bfb59a"),"cylinder")
  Art.sign_(self,p+Vector3(0,2.4,0),str(info.inscription)+" %s [E]" % (i+1))
 Art.sign_(self,BACK+Vector3(0,2.4,0),"Return to "+str(info.back_label)+" [E]")
 threshold=RegionThreshold.new(region_id,TOMB);add_child(threshold)
 if not str(info.next).is_empty() or region_id=="black_march":
  Art.sign_(self,ONWARD+Vector3(0,3.6,0),info.onward_label)
  road_barrier=Node3D.new();road_barrier.name="ClosedRoadBarrier";add_child(road_barrier);road_barrier.position=ONWARD+Vector3(0,0,-1.35)
  var color=Color(RegionalArt.theme(region_id).trim)
  for side in [-1,1]:
   Art.box(road_barrier,Vector3(side*2.25,.70,0),Vector3(.22,1.4,.32),color)
  for height in [.43,.92]:
   Art.box(road_barrier,Vector3(0,height,0),Vector3(4.7,.22,.23),color)
  road_barrier.visible=not onward_open()
 for i in info.mobs.size():
  var m=info.mobs[i];spawn(Vector3(m[0],0,m[1]),m[2],encounter_base()+i)
func build_landmarks():
 if region_id=="sahir":
  var pond=Art.shape(self,Vector3(-34,.025,-12),Vector3(8,.05,6),Color("5ba6ae"),"cylinder")
  var water=ShaderMaterial.new();water.shader=load("res://assets/shaders/water.gdshader")
  water.set_shader_parameter("deep_color",Color("286b77"));water.set_shader_parameter("shallow_color",Color("80bdc0"));pond.material_override=water
  rock_footprints.append({"center":Vector3(-34,0,-12),"radius":Vector2(4.0,3.0)})
  for offset in [Vector3(-4,0,-1),Vector3(3,0,-3),Vector3(4,0,3)]:
   var origin=Vector3(-34,0,-12)+offset
   Art.shape(self,origin+Vector3(0,1.9,0),Vector3(.35,3.8,.35),Color("8c7150"),"cylinder")
   for i in 7:
    var angle=i*TAU/7
    var leaf=Art.shape(self,origin+Vector3(sin(angle)*.9,3.8,cos(angle)*.9),Vector3(.4,.14,2.6),Color("6f9b5b"))
    leaf.rotation.y=angle;leaf.rotation.z=.1
  for i in 4:
   var plank=Art.box(self,Vector3(29+i*.3,.4+i*.12,-30),Vector3(2,.16,.25),Color.WHITE)
   plank.rotation.z=.4;plank.material_override=Art.surface(Color("b0926d"),"wood",1)
  VillageArt.piece(self,"Prop_Crate",Vector3(30,0,-32),Vector3(1.2,1.1,1.2))
 elif info.mechanic in ["anchors","decrees"]:
  var royal=info.mechanic=="decrees"
  for i in 10:
   var x=-49 if i%2==0 else 49
   var tower=Art.box(self,Vector3(x,7,-62+i*9),Vector3(7,16+i%3*3,7),Color("b1aa91") if royal else Color("514050"))
   tower.material_override=Art.surface(Color("b1aa91") if royal else Color("514050"),"stone",3)
   Art.shape(self,Vector3(x,16,-62+i*9),Vector3(8,6,8),Color("8d856f") if royal else Color("805368"),"cone")
  for point in targets():
   for side in [-1,1]:
    Art.shape(self,point+Vector3(side*2.1,2.1,-1.8),Vector3(.5,4.2,.5),Color("d1c5a3") if royal else Color("a581a4"),"cylinder")
   Art.box(self,point+Vector3(0,4.2,-1.8),Vector3(4.5,.42,1),Color("c8bea2") if royal else Color("8b687c"))
 elif info.mechanic=="wards":
  for i in 11:
   var x=-49 if i%2==0 else 49
   Art.shape(self,Vector3(x,7,-62+i*8),Vector3(17,23+sin(i)*6,17),Color("504359"),"cone")
  for point in targets():
   for side in [-1,1]:
    Art.shape(self,point+Vector3(side*2,1.4,-1.6),Vector3(.65,2.8,.65),Color("796486"),"cone")
   var ward=Art.shape(self,point+Vector3(0,2.8,-1.6),Vector3(.9,.9,.4),Color("d1b8e4"))
   ward.material_override=BattleMotion.effect_material(Color("c2a1dc"),.6)
 elif info.mechanic=="echoes":
  for i in 10:
   var x=-49 if i%2==0 else 49
   Art.shape(self,Vector3(x,4,-62+i*9),Vector3(16,21+sin(i)*5,17),Color("696477"))
  for point in targets():
   for j in 3:
    Art.box(self,point+Vector3(-2.4+j*2.4,.8,-2),Vector3(.55,1.6,.55),Color("a79fb9")).material_override=Art.surface(Color("9f99b0"),"stone",1)
   var memory=Art.shape(self,point+Vector3(0,2.5,-2),Vector3(1.2,1.2,.4),Color("bcb1de"))
   memory.material_override=BattleMotion.effect_material(Color("b7a8dd"),.6)
 elif info.mechanic=="coolant":
  for i in 10:
   var x=-52 if i%2==0 else 52
   Art.shape(self,Vector3(x,6,-62+i*9),Vector3(19,24+sin(i)*7,19),Color("554952"),"cone")
  for i in 7:
   var pos=Vector3(-44-i*.7,-.05,-45+i*9)
   var magma=Art.shape(self,pos,Vector3(5,.15,7),Color("d96939"),"cylinder")
   magma.material_override=BattleMotion.effect_material(Color("e17a42"),.7)
   rock_footprints.append({"center":pos,"radius":Vector2(2.5,3.5)})
  for point in targets():
   VillageArt.piece(self,"Prop_Crate",point+Vector3(2.2,0,2),Vector3(1.15,1,1.12))
   Art.box(self,point+Vector3(0,2.7,-1.8),Vector3(3,.2,1.3),Color("ac9380"))
 elif info.mechanic=="ancestral":
  for i in 11:
   var x=-50 if i%2==0 else 50
   Art.shape(self,Vector3(x,9,-62+i*9),Vector3(19,25+sin(i)*5,19),Color("42445e"))
  for point in targets():
   for side in [-1,1]:
    var pillar=Art.shape(self,point+Vector3(side*2,2.4,0),Vector3(.45,4.8,.45),Color("8d82a9"),"cylinder")
    pillar.material_override=Art.surface(Color("8d82a9"),"stone",1)
   var rune=Art.shape(self,point+Vector3(0,3.1,-.3),Vector3(.9,.9,.28),Color("c4b1e8"))
   rune.material_override=BattleMotion.effect_material(Color("b9a0ef"))
 elif info.mechanic=="wind":
  var sea=Art.box(self,Vector3(-57,-.04,-17),Vector3(29,.08,105),Color("43708c"))
  var water=ShaderMaterial.new();water.shader=load("res://assets/shaders/water.gdshader")
  water.set_shader_parameter("deep_color",Color("244960"));water.set_shader_parameter("shallow_color",Color("6295ad"));sea.material_override=water
  for i in 9:
   var pier=Art.box(self,Vector3(-41-i*.95,.12,-5),Vector3(1,.25,5),Color("ac9172"))
   pier.material_override=Art.surface(Color("907352"),"wood",1)
  for i in 9:
   Art.shape(self,Vector3(50,3,-62+i*10),Vector3(15,17+sin(i)*4,15),Color("5d7883"))
  for point in targets():
   Art.shape(self,point+Vector3(2.2,1.7,-1.5),Vector3(.32,3.4,.32),Color("c2ced6"),"cylinder")
   var lantern=Art.shape(self,point+Vector3(2.2,3.7,-1.5),Vector3(.65,.65,.65),Color("c1e6ff"))
   lantern.material_override=BattleMotion.effect_material(Color("82d4ff"))
 elif info.mechanic=="heat":
  for i in 11:
   var x=-54 if i%2==0 else 54
   Art.shape(self,Vector3(x,6,-62+i*8),Vector3(23,28+sin(i)*6,20),Color("d1e1e8"),"cone")
  for pos in targets():
   Art.box(self,pos+Vector3(2.2,.1,2),Vector3(2.1,.2,2.1),Color("a8c8db"))
   for side in [-1,1]:Art.shape(self,pos+Vector3(side*1.7,1.5,-1.8),Vector3(.45,3,.5),Color("c0dfe8"),"cone")
 elif info.mechanic=="vines":
  # Tall canopies outside the walkable boundary frame the tropical valley.
  for i in 14:
   var x=-48 if i%2==0 else 48
   Art.tree(self,Vector3(x,0,-60+i*6),2.3)
  for point in targets():
   for i in 6:
    var a=i*TAU/6
    var flower=Art.shape(self,point+Vector3(cos(a)*2.5,.35,sin(a)*2.5),Vector3(.55,.3,.55),Color("dfb476"))
    Art.shape(self,flower.position+Vector3(0,.2,0),Vector3(.23,.18,.23),Color("f0d4aa"))
 else:
  for i in 9:
   var x=-56 if i%2==0 else 56
   var mass=Art.shape(self,Vector3(x,5,-62+i*10),Vector3(25,28+sin(i)*8,22),Color(info.rock))
   mass.material_override=Art.surface(Color(info.rock),"stone",9)
  for point in [Vector3(-25,0,-37),Vector3(-21,0,-40)]:
   VillageArt.piece(self,"Prop_Crate",point,Vector3(1.1,.9,1.1))
   Art.box(self,point+Vector3(0,.9,0),Vector3(2,.1,1.3),Color("8e8b75"))
func build_dungeon():
 match str(info.mechanic):
  "wind","wards":cells=RoomLayout.storm_spire()
  "ancestral":cells=RoomLayout.crown_vault()
  "coolant":cells=RoomLayout.crucible()
  "anchors":cells=RoomLayout.citadel_keep()
  "decrees":cells=RoomLayout.royal_keep()
  _:cells=RoomLayout.expedition()
 if info.mechanic=="wind":
  var gaps:Array=[[],[],[]]
  for x in [-6,-5,-4]:
   for z in [-10,-9,-8]:gaps[0].append(Vector2i(x,z))
  for x in [8,9,10]:
   for z in [-10,-9,-8]:gaps[1].append(Vector2i(x,z))
  for x in [-1,0,1]:
   for z in [-14,-13]:gaps[2].append(Vector2i(x,z))
  RoomLayout.build(self,cells,Color(info.dungeon_color),gaps[0]+gaps[1]+gaps[2])
  for i in 3:
   var bridge=Node3D.new();add_child(bridge)
   for cell in gaps[i]:
    cells.erase(cell)
    var pos=Vector3(cell.x*2,0,cell.y*2)
    Art.box(bridge,pos+Vector3(0,-.12,0),Vector3(1.97,.24,1.97),Color("80705b")).material_override=Art.surface(Color("99836a"),"wood",1)
    Art.box(bridge,pos+Vector3(0,.08,0),Vector3(1.94,.08,.16),Color("9fbdc9"))
   wind_bridges.append({"model":bridge,"cells":gaps[i]})
  refresh_wind()
 elif info.mechanic=="vines":
  # Three actual gaps in the chamber floor: each grown root bridge adds
  # navigation cells. Walls are built against the full plan so they do
  # not accidentally block the bridges once the vines appear.
  var full=cells.duplicate()
  var gaps:Array=[[],[],[]]
  for x in [3,4,5]:
   for z in [-10,-9,-8]:gaps[0].append(Vector2i(x,z))
  for x in [-6,-5,-4]:
   for z in [-10,-9,-8]:gaps[1].append(Vector2i(x,z))
  for x in [-1,0,1]:
   for z in [-14,-13]:gaps[2].append(Vector2i(x,z))
  RoomLayout.build(self,full,Color(info.dungeon_color),gaps[0]+gaps[1]+gaps[2])
  for index in 3:
   var bridge=Node3D.new();add_child(bridge)
   for cell in gaps[index]:
    cells.erase(cell)
    var pos=Vector3(cell.x*2,0,cell.y*2)
    Art.box(bridge,pos+Vector3(0,-.15,0),Vector3(2,.3,2),Color("557741")).material_override=Art.surface(Color("6b9653"),"wood",1)
    for offset in [-.65,.65]:
     Art.shape(bridge,pos+Vector3(offset,.06,0),Vector3(.32,.24,2.1),Color("83ab55"))
   vine_bridges.append({"model":bridge,"cells":gaps[index]})
  refresh_vines()
 else:RoomLayout.build(self,cells,Color(info.dungeon_color))
 if info.mechanic in ["anchors","decrees"]:
  var gates:Array=[[],[],[]]
  if info.mechanic=="anchors":
   for x in [-2,-1,0,1,2]:gates[0].append(Vector2i(x,-4))
   for z in [-10,-9,-8]:gates[1].append(Vector2i(-5,z))
  else:
   for z in [-10,-9,-8]:gates[0].append(Vector2i(-5,z))
   for x in [8,9,10]:gates[1].append(Vector2i(x,-9))
  for x in [-1,0,1]:gates[2].append(Vector2i(x,-13))
  for i in 3:
   var barrier=Node3D.new();add_child(barrier)
   for cell in gates[i]:
    var pos=Vector3(cell.x*2,1.3,cell.y*2)
    var block=Art.box(barrier,pos,Vector3(1.94,2.6,1.94),Color("a69980") if info.mechanic=="decrees" else Color("936c9e"))
    if info.mechanic=="anchors":block.material_override=BattleMotion.effect_material(Color("ac78ba"),.55)
    else:block.material_override=Art.surface(Color("b2a58c"),"metal",1)
   final_gates.append({"model":barrier,"cells":gates[i]})
  refresh_final_gates()
 if info.mechanic=="wards":
  var gates:Array=[[],[],[]]
  for x in [-6,-5,-4]:
   for z in [-10,-9,-8]:gates[0].append(Vector2i(x,z))
  for x in [8,9,10]:
   for z in [-10,-9,-8]:gates[1].append(Vector2i(x,z))
  for x in [-1,0,1]:gates[2].append(Vector2i(x,-13))
  for i in 3:
   var old_ward=Node3D.new();add_child(old_ward)
   var repaired=Node3D.new();add_child(repaired)
   var broken=Node3D.new();add_child(broken)
   for cell in gates[i]:
    var pos=Vector3(cell.x*2,1.2,cell.y*2)
    Art.box(old_ward,pos,Vector3(1.96,2.4,1.97),Color("68546d")).material_override=BattleMotion.effect_material(Color("886c9b"),.5)
    var rune=Art.box(repaired,pos+Vector3(0,-1.12,0),Vector3(1.95,.1,1.95),Color("8fbb9f"))
    rune.material_override=BattleMotion.effect_material(Color("8fbb9f"),.42)
    Art.shape(broken,pos+Vector3(.65,-.8,.65),Vector3(.35,.55,.35),Color("68546d"),"cone")
   ward_gates.append({"old":old_ward,"repaired":repaired,"broken":broken,"cells":gates[i]})
  refresh_wards()
 if info.mechanic=="echoes":
  var gates:Array=[[],[],[]]
  for x in [-2,-1,0,1,2]:gates[0].append(Vector2i(x,-4))
  for z in [-10,-9,-8]:gates[1].append(Vector2i(-5,z))
  for x in [-1,0,1]:gates[2].append(Vector2i(x,-13))
  for i in 3:
   var echo=Node3D.new();add_child(echo)
   for cell in gates[i]:
    var pos=Vector3(cell.x*2,1.2,cell.y*2)
    var barrier=Art.box(echo,pos,Vector3(1.97,2.4,1.97),Color("8b829f"))
    barrier.material_override=BattleMotion.effect_material(Color("a89cc4"),.36)
   echo_barriers.append({"model":echo,"cells":gates[i]})
  refresh_echoes()
 if info.mechanic=="coolant":
  var channels:Array=[[],[],[]]
  for x in [4,5,6]:
   for z in [-10,-9,-8]:channels[0].append(Vector2i(x,z))
  for x in [-10,-9,-8]:
   for z in [-10,-9,-8]:channels[1].append(Vector2i(x,z))
  for x in [-1,0,1]:
   for z in [-14,-13]:channels[2].append(Vector2i(x,z))
  for i in 3:
   var hot=Node3D.new();add_child(hot)
   var cooled=Node3D.new();add_child(cooled)
   for cell in channels[i]:
    var pos=Vector3(cell.x*2,0,cell.y*2)
    var lava=Art.box(hot,pos+Vector3(0,.035,0),Vector3(1.98,.05,1.98),Color("e87940"))
    lava.material_override=BattleMotion.effect_material(Color("e87940"),.78)
    Art.box(cooled,pos+Vector3(0,.035,0),Vector3(1.98,.06,1.98),Color("4f4e58")).material_override=Art.surface(Color("4b4c55"),"stone",1)
   magma_channels.append({"hot":hot,"cooled":cooled,"cells":channels[i]})
  refresh_cooling()
 if info.mechanic=="ancestral":
  var gates:Array=[[],[],[]]
  for x in [-2,-1,0,1,2]:gates[0].append(Vector2i(x,-4))
  for x in [8,9,10]:gates[1].append(Vector2i(x,-13))
  for x in [-1,0,1]:gates[2].append(Vector2i(x,-13))
  for i in 3:
   var screen=Node3D.new();add_child(screen)
   for cell in gates[i]:
    var pos=Vector3(cell.x*2,1.35,cell.y*2)
    var glow=Art.box(screen,pos,Vector3(1.98,2.7,.22),Color("917ab8"))
    glow.material_override=BattleMotion.effect_material(Color("aa92db"),.55)
    Art.shape(screen,pos+Vector3(0,1.5,0),Vector3(.55,.65,.55),Color("cdbcf3"))
   seal_gates.append({"model":screen,"cells":gates[i]})
  refresh_seals()
 if info.mechanic=="heat":
  # Frozen portcullises seal the east, west, and final passage. Unlike
  # the jungle's floor gaps, these are solid ice on existing floor.
  var gates:Array=[[],[],[]]
  for z in [-10,-9,-8]:
   gates[0].append(Vector2i(4,z))
   gates[1].append(Vector2i(-5,z))
  for x in [-1,0,1]:gates[2].append(Vector2i(x,-13))
  for i in 3:
   var barrier=Node3D.new();add_child(barrier)
   for cell in gates[i]:
    var pos=Vector3(cell.x*2,1.35,cell.y*2)
    Art.box(barrier,pos,Vector3(1.98,2.7,1.98),Color("84bedc")).material_override=Art.surface(Color("a7d0e4"),"metal",1)
    Art.shape(barrier,pos+Vector3(0,1.5,0),Vector3(1.3,1.6,1.3),Color("c9e6ec"),"cone")
   ice_gates.append({"model":barrier,"cells":gates[i]})
   var shelter=HEAT_SHELTERS[i]
   Art.shape(self,shelter+Vector3(0,.55,0),Vector3(1.2,1.1,1.2),Color("6f675c"),"cylinder")
   var flame=Art.shape(self,shelter+Vector3(0,1.25,0),Vector3(.65,.9,.65),Color("f0ab66"),"cone")
   flame.material_override=BattleMotion.effect_material(Color("f6a060"))
   var light=OmniLight3D.new();add_child(light);light.position=shelter+Vector3(0,1.7,0);light.light_color=Color("efa060");light.omni_range=4.5;light.light_energy=2
   Art.sign_(self,shelter+Vector3(0,2.6,0),"Warming shelter [E]")
  refresh_ice()
 for pos in [Vector3.ZERO,Vector3(-18,0,0),Vector3(0,0,-18),Vector3(18,0,-18),Vector3(-18,0,-36),BOSS]:
  for x in [-4,4]:MarshArt.lantern(self,pos+Vector3(x,0,-3))
  var ring=Art.shape(self,pos+Vector3(0,.03,0),Vector3(5,.05,5),Color("b8a478"),"cylinder")
 for i in MECHANISMS.size():
  var p=MECHANISMS[i]
  DungeonArt.altar(self,p,region_id,i)
  Art.shape(self,p+Vector3(0,.75,0),Vector3(1.4,1.5,1.4),Color(info.rock),"cylinder")
  if region_id=="sahir":
   var mirror=Art.box(self,p+Vector3(0,1.7,0),Vector3(1.5,1.5,.12),Color("a4dfdf"));mirror.rotation.y=i*.5
   mirror.material_override=Art.surface(Color("a4dfdf"),"metal",1)
   var beam_root=Node3D.new();add_child(beam_root);beam_root.position=p+Vector3(0,1.7,0)
   var beam=Art.box(beam_root,Vector3(0,0,-2),Vector3(.045,.045,4),Color("f3d995"))
   beam.material_override=BattleMotion.effect_material(Color("f3d995"),.75)
   mechanism_models.append({"mirror":mirror,"beam":beam_root})
  elif info.mechanic in ["anchors","decrees"]:
   var altar=Art.shape(self,p+Vector3(0,1.6,0),Vector3(1.4,1.5,.4),Color("d4c59f") if info.mechanic=="decrees" else Color("c393d5"))
   altar.material_override=Art.surface(Color("d4c59f"),"metal",1) if info.mechanic=="decrees" else BattleMotion.effect_material(Color("c393d5"),.65)
   mechanism_models.append({"mirror":altar})
  elif info.mechanic=="wards":
   var seal=Art.shape(self,p+Vector3(0,1.6,0),Vector3(1.3,1.4,.32),Color("a692bd"))
   seal.material_override=BattleMotion.effect_material(Color("b3a0d6"),.65)
   mechanism_models.append({"mirror":seal})
  elif info.mechanic=="echoes":
   var memory=Art.shape(self,p+Vector3(0,1.65,0),Vector3(1.5,1.2,.35),Color("c4b5e3"))
   memory.material_override=BattleMotion.effect_material(Color("c4b5e3"),.6)
   mechanism_models.append({"mirror":memory})
  elif info.mechanic=="coolant":
   var valves=Node3D.new();add_child(valves);valves.position=p+Vector3(0,1.4,0)
   for side in [-1,1]:
    var wheel=Art.shape(valves,Vector3(side*.55,.25,0),Vector3(.85,.2,.85),Color("779eab" if side<0 else "b3a083"),"cylinder")
    wheel.rotation.x=PI/2
   mechanism_models.append({"mirror":valves})
  elif info.mechanic=="ancestral":
   var seal=Node3D.new();add_child(seal);seal.position=p+Vector3(0,1.4,0)
   for j in 4:
    var rune=Art.box(seal,Vector3(cos(j*PI/2)*.65,.25,sin(j*PI/2)*.65),Vector3(.25,.8,.4),Color("c9b4e3"))
    rune.material_override=BattleMotion.effect_material(Color("b39cea"))
   mechanism_models.append({"mirror":seal})
  elif info.mechanic=="wind":
   var compass=Node3D.new();add_child(compass);compass.position=p+Vector3(0,1.65,0)
   Art.box(compass,Vector3(0,0,-.55),Vector3(.22,.15,1.75),Color("7ed0ea"))
   var arrow=Art.shape(compass,Vector3(0,0,-1.35),Vector3(.45,.65,.45),Color("9de5ff"),"cone")
   arrow.rotation.x=-PI/2
   Art.shape(self,p+Vector3(1.1,1.75,0),Vector3(.19,2.3,.19),Color("b9b6a5"),"cylinder")
   mechanism_models.append({"mirror":compass})
  elif info.mechanic=="heat":
   var crystal=Art.shape(self,p+Vector3(0,1.45,0),Vector3(.9,1.8,.9),Color("a9d4e8"),"cone")
   mechanism_models.append({"mirror":crystal})
  elif info.mechanic=="vines":
   var bloom=Art.shape(self,p+Vector3(0,1.4,0),Vector3(1.35,1.3,1.35),Color("7dab4e"))
   for j in 6:
    var a=j*TAU/6
    Art.shape(self,p+Vector3(cos(a)*.8,1.6,sin(a)*.8),Vector3(.65,.25,.65),Color("c6b276"))
   mechanism_models.append({"mirror":bloom})
  else:
   var wheel=Art.shape(self,p+Vector3(0,1.6,0),Vector3(1.8,.25,1.8),Color("b78f60"),"cylinder")
   mechanism_models.append({"mirror":wheel})
  Art.sign_(self,p+Vector3(0,3,0),("Sun mirror" if region_id=="sahir" else ("Living root altar" if info.mechanic=="vines" else ("Ice switch" if info.mechanic=="heat" else ("Wind bridge & rod" if info.mechanic=="wind" else ("Witness seal" if info.mechanic=="ancestral" else ("Coolant valves" if info.mechanic=="coolant" else ("Historical echo" if info.mechanic=="echoes" else ("Obsidian ward" if info.mechanic=="wards" else ("Tether anchor" if info.mechanic=="anchors" else ("Court decree" if info.mechanic=="decrees" else "Steam lift"))))))))))+" %s [E]" % (i+1))
 Art.sign_(self,Vector3(0,2.4,3),"[E] Return to "+info.name)
 Art.sign_(self,Vector3(0,2.4,-18),"DAWN faces EAST · DUSK faces WEST · MOON faces SOUTH" if region_id=="sahir" else ("Water first · Light next · Join the roots" if info.mechanic=="vines" else ("Warm at a shelter before touching the frozen switches." if info.mechanic=="heat" else ("Face east · south · north; ground each lightning rod." if info.mechanic=="wind" else ("Read the three witness phrases in sequence." if info.mechanic=="ancestral" else ("Balance coolant pressure and flow before release." if info.mechanic=="coolant" else ("Compare testimony. Reconcile the evidence, not a crown’s demand." if info.mechanic=="echoes" else ("Repair or break the wards. No crown is chosen by a ward setting." if info.mechanic=="wards" else ("Release forced tethers, then bind voluntary wards." if info.mechanic=="anchors" else ("Present the evidence demanded by each royal decree." if info.mechanic=="decrees" else "Cool the west anvil, then vent the east. Watchers carry the valve keys."))))))))))
 gate=Art.box(self,Vector3(0,1.5,-28),Vector3(6.0,3,.5),Color("a38d67"));gate.material_override=Art.surface(Color("a38d67"),"metal",2)
 exit_threshold=RegionThreshold.new(region_id,Vector3(0,0,3),true);add_child(exit_threshold)
 boss=Art.actor(info.boss_model)
 add_child(boss);boss.position=BOSS
 Art.sign_(self,BOSS+Vector3(0,5,0),info.boss_title)
 if region_id=="canopy" and not State.hero.respec.rescued:build_captive()
 var foes:Array=info.dungeon_mobs
 var homes=[Vector3(-12,0,0),Vector3(12,0,-18),Vector3(0,0,-16),Vector3(-18,0,-29),Vector3(-18,0,-38)]
 if info.mechanic in ["vines","heat"]:homes[2]=Vector3(-18,0,-29);homes[3]=Vector3(0,0,-16)
 if info.has("room_homes"):
  homes=[]
  for xy in info.room_homes:homes.append(Vector3(xy[0],0,xy[1]))
 for i in foes.size():spawn(homes[i],foes[i],encounter_base()+100+i)
func final_gate_open(index:int)->bool:
 var key=region_id+str(index)
 return int(progress().anchor_steps.get(key,0))==2 if info.mechanic=="anchors" else progress().court_decrees.has(key)
func refresh_final_gates():
 for i in final_gates.size():final_gates[i].model.visible=not final_gate_open(i)
 if is_instance_valid(hud):hud.map.queue_redraw()
func refresh_wards():
 for i in ward_gates.size():
  var choice=progress().ward_choices.get(region_id+str(i),"")
  ward_gates[i].old.visible=choice.is_empty()
  ward_gates[i].repaired.visible=choice=="repair"
  ward_gates[i].broken.visible=choice=="break"
 if is_instance_valid(hud):hud.map.queue_redraw()
func onward_open()->bool:
 var next=onward_region()
 return progress().cleared.has(region_id) and not next.is_empty() and ExpeditionRules.accessible(State.hero,next)
func onward_region()->String:
 return ExpeditionRules.final_destination(State.hero) if region_id=="black_march" else str(info.next)
func clear_puzzle():
 for child in puzzle.get_children():puzzle.remove_child(child);child.queue_free()
 puzzle.get_parent().get_parent().show()
func show_allegiance():
 clear_puzzle()
 var committed:String=progress().allegiance
 UI.label(puzzle,"THE FINAL OATH")
 if not committed.is_empty():
  UI.label(puzzle,"You chose to oppose "+("Vaelor" if committed=="human_crown" else "Aldren")+". This oath is committed for the current adventure.")
  UI.button(puzzle,"Return to outpost",func():puzzle.get_parent().get_parent().hide());return
 if pending_allegiance.is_empty():
  UI.label(puzzle,"Choose which ruler to oppose. Both roads have different strongholds and outcomes. No decision is made until you confirm.")
  UI.button(puzzle,"Accept Aldren's appeal — oppose Vaelor",func():pending_allegiance="human_crown";show_allegiance())
  UI.button(puzzle,"Accept Vaelor's appeal — oppose Aldren",func():pending_allegiance="demon_throne";show_allegiance())
  UI.button(puzzle,"Leave decision for later",func():puzzle.get_parent().get_parent().hide())
 else:
  if pending_allegiance=="human_crown":UI.label(puzzle,"Travel to Vaelor's citadel. Oppose the forced opening and confront your father. Aldren's policies remain subject to your demands for a just peace.")
  else:UI.label(puzzle,"Travel to Capital Aurel. Oppose Aldren's blockade and confront the human king. Vaelor's coercive plans remain subject to your rejection.")
  UI.label(puzzle,"Confirming is permanent for this adventure. You can reconsider now.")
  UI.button(puzzle,"Confirm allegiance",func():
   if ExpeditionRules.choose_allegiance(pending_allegiance):pending_allegiance="";puzzle.get_parent().get_parent().hide();State.notice="Your final oath is chosen."
   else:State.notice="The oath cannot be confirmed yet.")
  UI.button(puzzle,"Reconsider both roads",func():pending_allegiance="";show_allegiance())
  UI.button(puzzle,"Leave decision for later",func():pending_allegiance="";puzzle.get_parent().get_parent().hide())
func refresh_echoes():
 for i in echo_barriers.size():
  echo_barriers[i].model.visible=not progress().echoes_reconciled.has(region_id+str(i))
 if is_instance_valid(hud):hud.map.queue_redraw()
func refresh_cooling():
 for i in magma_channels.size():
  var cooled=progress().cooled_channels.has(region_id+str(i))
  magma_channels[i].hot.visible=not cooled
  magma_channels[i].cooled.visible=cooled
 if is_instance_valid(hud):hud.map.queue_redraw()
func refresh_seals():
 for i in seal_gates.size():
  seal_gates[i].model.visible=not progress().memory_seals.has(region_id+str(i))
 if is_instance_valid(hud):hud.map.queue_redraw()
func refresh_wind():
 for i in wind_bridges.size():
  var bridge=wind_bridges[i]
  var grounded=progress().wind_rods.has(region_id+str(i))
  bridge.model.visible=grounded
  for cell in bridge.cells:
   if grounded:cells[cell]=true
   else:cells.erase(cell)
 if is_instance_valid(hud):hud.map.floor_cells=cells;hud.map.queue_redraw()
func refresh_ice():
 for i in ice_gates.size():
  ice_gates[i].model.visible=not progress().ice_switches.has(region_id+str(i))
 if is_instance_valid(hud):hud.map.queue_redraw()
func warm_shelter():
 if not progress().warmth.has(region_id):progress().warmth.append(region_id)
 State.notice="Warm hands · enough heat to thaw one ice switch."
 State.save_game()
func refresh_vines():
 for i in vine_bridges.size():
  var bridge=vine_bridges[i]
  var grown=progress().vines.has(region_id+str(i))
  bridge.model.visible=grown
  for cell in bridge.cells:
   if grown:cells[cell]=true
   else:cells.erase(cell)
 if is_instance_valid(hud):hud.map.floor_cells=cells;hud.map.queue_redraw()
func spawn(point:Vector3,species:String,id:int):
 var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))[species]
 var model=Art.actor(data.model);add_child(model);model.position=point
 Art.sign_(model,Vector3(0,2.6,0),data.name)
 mobs.append({"model":model,"species":species,"id":id});points.append(point)
func modal()->bool:return transitioning or dialogue.active or options.active or auto_panel.active or menu.get_parent().get_parent().visible or puzzle.get_parent().get_parent().visible
func walkable(p:Vector3)->bool:
 if dungeon:
  if region_id=="canopy" and not State.hero.respec.rescued and absf(p.x-6.4)<1.4 and absf(p.z+38)<1.5:return false
  if info.mechanic in ["anchors","decrees"]:
   var cell=Vector2i(floori((p.x+1)/2),floori((p.z+1)/2))
   for i in final_gates.size():
    if not final_gate_open(i) and final_gates[i].cells.has(cell):return false
  if info.mechanic=="wards":
   var cell=Vector2i(floori((p.x+1)/2),floori((p.z+1)/2))
   for i in ward_gates.size():
    if not progress().ward_choices.has(region_id+str(i)) and ward_gates[i].cells.has(cell):return false
  if info.mechanic=="echoes":
   var cell=Vector2i(floori((p.x+1)/2),floori((p.z+1)/2))
   for i in echo_barriers.size():
    if not progress().echoes_reconciled.has(region_id+str(i)) and echo_barriers[i].cells.has(cell):return false
  if info.mechanic=="coolant":
   var cell=Vector2i(floori((p.x+1)/2),floori((p.z+1)/2))
   for i in magma_channels.size():
    if not progress().cooled_channels.has(region_id+str(i)) and magma_channels[i].cells.has(cell):return false
  if info.mechanic=="ancestral":
   var cell=Vector2i(floori((p.x+1)/2),floori((p.z+1)/2))
   for i in seal_gates.size():
    if not progress().memory_seals.has(region_id+str(i)) and seal_gates[i].cells.has(cell):return false
  if info.mechanic=="heat":
   var cell=Vector2i(floori((p.x+1)/2),floori((p.z+1)/2))
   for i in ice_gates.size():
    if not progress().ice_switches.has(region_id+str(i)) and ice_gates[i].cells.has(cell):return false
  if p.z< -28 and absf(p.x)<9 and not ExpeditionRules.can_open(State.hero,region_id):return false
  return RoomLayout.contains(cells,p)
 if absf(p.x)>43 or p.z< -65 or p.z>25:return false
 if not LandscapeEdge.gate_clear(p,BACK):return false
 if is_instance_valid(threshold) and threshold.blocks(p):return false
 if is_instance_valid(road_barrier) and road_barrier.visible and absf(p.x-ONWARD.x)<2.4 and absf(p.z-ONWARD.z+1.35)<.22:return false
 if (not str(info.next).is_empty() or region_id=="black_march") and not LandscapeEdge.gate_clear(p,ONWARD):return false
 for h in [Vector3(-8,0,5),Vector3(8,0,5),Vector3(-8,0,-3),Vector3(8,0,-3)]:
  if absf(p.x-h.x)<2.02 and absf(p.z-h.z)<1.82:return false
 for footprint in rock_footprints:
  var offset=Vector2(p.x-footprint.center.x,p.z-footprint.center.z)/footprint.radius
  if offset.length_squared()<1.0:return false
 return true
func _process(delta):
 if transitioning or (is_instance_valid(auto_panel) and auto_panel.defeated):return
 clock+=delta;grace=maxf(0,grace-delta)
 var direction=Vector3.ZERO
 var contact_from=hero.position
 if not modal():
  var orbit=CameraOrbit.step(yaw,pitch,delta);yaw=orbit.x;pitch=orbit.y
  direction=Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0,float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))).rotated(Vector3.UP,yaw).normalized()
  hero.position=ExplorationMotion.move(hero.position,direction*(7.5 if Input.is_physical_key_pressed(KEY_SHIFT) else 4.3)*State.travel_multiplier()*delta,walkable)
  if direction.length()>0:hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-direction.x,-direction.z),minf(1,delta*12))
 State.remember_position(hero.position);Art.animate(hero,clock,direction.length()>0)
 companion.visible=State.hero.companion.active
 if not mount.update(hero,companion,walkable,direction.length()>.01,Input.is_physical_key_pressed(KEY_SHIFT)):
  var moving=follower.follow(companion,hero,walkable,delta)
  Art.animate(companion,clock,moving)
 camera.update_view(hero.position+Vector3.UP*(1.70 if mount.mounted else 1.2),Vector3(sin(yaw)*cos(pitch)*8,-sin(pitch)*8+.3,cos(yaw)*cos(pitch)*8),delta)
 for i in mobs.size():
  var mob=mobs[i];mob.model.visible=not progress().rooms.has(str(mob.id)) if dungeon else Time.get_ticks_msec()>int(State.cleared_until.get(mob.id,0))
  if mob.model.visible and not modal():FieldEncounter.track(mob.model,hero.position)
  Art.animate(mob.model,clock,false)
  if not modal() and grace<=0 and mob.model.visible and hero.position.distance_to(mob.model.position)<1.4 and State.hero.hp>0 and State.starter_ready():
   FieldEncounter.arm(hero,mob.model,contact_from,mob.species,mob.id);start_battle(i);return
 if dungeon:
  for i in mechanism_models.size():
   if region_id=="sahir":
    mechanism_models[i].mirror.rotation.y=int(progress().mirrors[i])*PI/2
    mechanism_models[i].beam.rotation.y=int(progress().mirrors[i])*PI/2
   elif info.mechanic in ["anchors","decrees"]:
    mechanism_models[i].mirror.rotation.y=clock*.3 if final_gate_open(i) else 0
   elif info.mechanic=="wards":
    mechanism_models[i].mirror.rotation.z=PI/3 if progress().ward_choices.get(region_id+str(i),"")=="break" else 0
   elif info.mechanic=="echoes":
    mechanism_models[i].mirror.rotation.y=sin(clock*.6)*.35 if progress().echoes_reconciled.has(region_id+str(i)) else 0
   elif info.mechanic=="coolant":
    var pair:Array=progress().coolant_settings.get(region_id+str(i),[0,0])
    for j in 2:mechanism_models[i].mirror.get_child(j).rotation.z=pair[j]*PI/2
   elif info.mechanic=="ancestral":
    mechanism_models[i].mirror.rotation.y=clock*.3 if progress().memory_seals.has(region_id+str(i)) else 0
   elif info.mechanic=="wind":
    mechanism_models[i].mirror.rotation.y=-int(progress().wind_angles.get(region_id+str(i),0))*PI/2
   elif info.mechanic=="heat":
    mechanism_models[i].mirror.rotation.z=PI/2 if progress().ice_switches.has(region_id+str(i)) else 0
   elif info.mechanic=="vines":
    mechanism_models[i].mirror.scale=Vector3.ONE*(1.35 if progress().vines.has(region_id+str(i)) else .75)
   else:mechanism_models[i].mirror.rotation.y=PI/2 if progress().lifts.has("west" if i==0 else "east") else 0
  gate.visible=not ExpeditionRules.can_open(State.hero,region_id)
  boss.visible=not progress().cleared.has(region_id);Art.animate(boss,clock,false)
  if not modal() and grace<=0 and boss.visible and hero.position.distance_to(BOSS)<2.5:boss_intro();return
 if is_instance_valid(road_barrier):road_barrier.visible=not onward_open()
 hud.update_view(hero.position,ExpeditionRules.goal(State.hero,region_id),prompt(),State.notice if not State.notice.is_empty() else message,delta)
func prompt()->String:
 if not treasures.nearby(hero.position).is_empty():return "[E] Open treasure chest"
 if dungeon:
  if region_id=="canopy" and not State.hero.respec.rescued and hero.position.distance_to(State.RESPEC_RESCUE_POS)<2.0:return "[E] Free the trapped traveler"
  if hero.position.distance_to(Vector3(0,0,3))<2.5:return "[E] Return to "+info.name
  if info.mechanic=="heat":
   for shelter in HEAT_SHELTERS:
    if hero.position.distance_to(shelter)<2.5:return "[E] Warm hands at shelter"
  for p in MECHANISMS:
   if hero.position.distance_to(p)<2.4:return "[E] Inspect chamber mechanism"
  if hero.position.distance_to(BOSS)<4:return "[E] Speak with the guardian"
  return "Explore the side chambers · Supplies are limited · [Tab] Heal"
 if region_id=="canopy" and State.hero.respec.rescued and hero.position.distance_to(State.RESPEC_MENTOR_POS)<2.0:return "[E] Speak with Mentor Taran"
 if region_id=="mournglen" and progress().cleared.has(region_id) and hero.position.distance_to(SEREN_POS)<2.4:return "[E] Speak with Seren"
 if hero.position.distance_to(GUIDE)<2.5:return "[E] Speak with "+info.quest_npc
 if hero.position.distance_to(RoadStory.GREETER)<2.2:return "[E] Ask the gate attendant"
 if hero.position.distance_to(Vector3(4,0,-8))<2.5:return "[E] Optional bounty"
 var door=TownServices.nearby(region_id,hero.position)
 if not door.is_empty():return "[E] Enter "+door[2]
 if hero.position.distance_to(TOMB)<3:return "[E] "+RoadStory.action(region_id) if progress().briefed.has(region_id) else "[E] Inspect the sealed entrance"
 if hero.position.distance_to(BACK)<3:return "[E] Return along the road"
 if (not onward_region().is_empty() or region_id=="black_march") and hero.position.distance_to(ONWARD)<3:return "[E] "+info.onward_label
 for p in targets():
  if hero.position.distance_to(p)<2.5:return "[E] Read the ancient inscription"
 var landmark=optional_landmark()
 if not landmark.is_empty() and hero.position.distance_to(landmark[0])<2.5:return "[E] Record scenic discovery"
 return "Explore the paths, ruins and wilderness · Arrow keys / RMB orbit"
func interact():
 if modal():return
 State.notice=""
 if treasures.open_near(hero.position):return
 if dungeon:
  if region_id=="canopy" and not State.hero.respec.rescued and hero.position.distance_to(State.RESPEC_RESCUE_POS)<2.0:rescue_captive();return
  if hero.position.distance_to(Vector3(0,0,3))<2.5:enter_threshold(region_id,Vector3(0,0,-46),exit_threshold);return
  if info.mechanic=="heat":
   for shelter in HEAT_SHELTERS:
    if hero.position.distance_to(shelter)<2.5:warm_shelter();return
  for i in MECHANISMS.size():
   if hero.position.distance_to(MECHANISMS[i])<2.4:mechanism(i);return
  if hero.position.distance_to(BOSS)<4:boss_intro()
  return
 if region_id=="canopy" and State.hero.respec.rescued and hero.position.distance_to(State.RESPEC_MENTOR_POS)<2.0:mentor_interact();return
 if region_id=="mournglen" and progress().cleared.has(region_id) and hero.position.distance_to(SEREN_POS)<2.4:
  dialogue.show_id("mournglen_seren",ExpeditionRules.meet_seren);return
 var door=TownServices.nearby(region_id,hero.position)
 if not door.is_empty():TownServices.enter(get_tree(),region_id,door);return
 if hero.position.distance_to(RoadStory.GREETER)<2.2:
  dialogue.show_lines(RoadStory.guidance(region_id));return
 if hero.position.distance_to(GUIDE)<2.5:
  if region_id=="black_march" and progress().cleared.has(region_id):
   pending_allegiance=""
   dialogue.show_id("black_march_after",show_allegiance);return
  if ExpeditionRules.revelation_pending(State.hero,region_id):
   message="The guardian has a final record to show you. Return to the final chamber."
   return
  var ready=ExpeditionRules.count(State.hero,region_id)==3
  dialogue.show_id(region_id+("_after" if progress().cleared.has(region_id) else ("_key" if ready else "_intro")),func():
   if ready and not progress().briefed.has(region_id):
    progress().briefed.append(region_id);State.award_xp(int(info.reward_xp));State.award_gold(int(info.reward_gold),"Ancient route uncovered")
   if progress().cleared.has(region_id) and not progress().reports.has(region_id):progress().reports.append(region_id)
   State.save_game())
  return
 if hero.position.distance_to(Vector3(4,0,-8))<2.5:side_quest();return
 for i in 3:
  if hero.position.distance_to(targets()[i])<2.5:
   var id=region_id+str(i)
   if not progress().inscriptions.has(id):progress().inscriptions.append(id);State.save_game()
   dialogue.show_id(region_id+"_tablet_"+str(i));return
 var landmark=optional_landmark()
 if not landmark.is_empty() and hero.position.distance_to(landmark[0])<2.5:discover_landmark();return
 if hero.position.distance_to(TOMB)<3:
  if progress().briefed.has(region_id):
   enter_threshold(info.dungeon,Vector3(0,0,3),threshold)
  else:
   dialogue.show_lines([["Hero","The doorway is sealed. The markings match the nearby landmarks. I should gather the three records and show them to "+str(info.quest_npc)+"."]])
 elif hero.position.distance_to(BACK)<3:travel(info.prior,Vector3(14,0,-16) if region_id=="sahir" else ONWARD+Vector3(0,0,3))
 elif (not onward_region().is_empty() or region_id=="black_march") and hero.position.distance_to(ONWARD)<3:
  var next=onward_region()
  if progress().cleared.has(region_id) and not next.is_empty() and ExpeditionRules.accessible(State.hero,next):travel(next,Vector3(0,0,10))
  elif region_id=="black_march":message="Confirm your final oath with Avar before departing."
  else:message="The trail is closed until the guardian and story are restored."
func mechanism(index:int):
 if index<0 or index>=MECHANISMS.size():return
 TravelRules.breadcrumb(area,"mechanism "+str(index))
 for child in puzzle.get_children():puzzle.remove_child(child);child.queue_free()
 puzzle.get_parent().get_parent().show()
 if region_id=="sahir":
  UI.label(puzzle,"MIRROR %s — THE MEMORY OF THE SUN" % (index+1))
  UI.label(puzzle,["Dawn reaches for the eastern sky.","Dusk watches the western sand.","The moon looks south toward the living."][index])
  UI.label(puzzle,"Facing: "+["North","East","South","West"][progress().mirrors[index]])
  UI.button(puzzle,"Rotate mirror clockwise",func():progress().mirrors[index]=(int(progress().mirrors[index])+1)%4;State.save_game();mechanism(index))
  UI.label(puzzle,"All three beams align. The guardian chamber is open." if ExpeditionRules.can_open(State.hero,region_id) else "A beam waits for the other chambers.")
 elif info.mechanic=="anchors":
  var key=region_id+str(index)
  var step=int(progress().anchor_steps.get(key,0))
  var previous=index==0 or final_gate_open(index-1)
  var guarded=not progress().rooms.has(str(encounter_base()+100+index))
  UI.label(puzzle,"CROSSING ANCHOR "+str(index+1))
  UI.label(puzzle,["The old anchor is bound to Vaelor’s command.","The forced tether is released. Bind a freely chosen ward.","The anchor now serves travelers, not the crown."][step])
  UI.button(puzzle,"Release forced tether",func():
   progress().anchor_steps[key]=1;State.save_game();mechanism(index)).disabled=step!=0 or guarded or not previous
  UI.button(puzzle,"Bind voluntary ward",func():
   progress().anchor_steps[key]=2;refresh_final_gates();State.save_game();mechanism(index)).disabled=step!=1 or guarded or not previous
 elif info.mechanic=="decrees":
  var key=region_id+str(index)
  var resolved=progress().court_decrees.has(key)
  var previous=index==0 or final_gate_open(index-1)
  var guarded=not progress().rooms.has(str(encounter_base()+100+index))
  UI.label(puzzle,"ROYAL DECREE "+str(index+1))
  UI.label(puzzle,str(info.decree_clues[index]))
  if resolved:UI.label(puzzle,"The seal accepts the evidence and the door is open.")
  elif not echo_feedback.is_empty():UI.label(puzzle,echo_feedback)
  for j in info.decree_names.size():
   var evidence=j
   UI.button(puzzle,"Present "+str(info.decree_names[j]),func():
    if evidence==index:
     progress().court_decrees.append(key);refresh_final_gates();State.save_game();echo_feedback=""
    else:echo_feedback="The court requests a different record. Read the decree again."
    mechanism(index)).disabled=resolved or guarded or not previous
 elif info.mechanic=="wards":
  var key=region_id+str(index)
  var selected:String=progress().ward_choices.get(key,"")
  var previous=index==0 or progress().ward_choices.has(region_id+str(index-1))
  var guarded=not progress().rooms.has(str(encounter_base()+100+index))
  UI.label(puzzle,str(info.ward_names[index]).to_upper())
  UI.label(puzzle,str(info.ward_clues[index]))
  UI.label(puzzle,"Current ward: "+("Undecided" if selected.is_empty() else selected.capitalize()))
  if guarded:UI.label(puzzle,"Quiet the chamber protector first.")
  elif not previous:UI.label(puzzle,"Decide the previous ward first.")
  elif not progress().allegiance.is_empty():UI.label(puzzle,"Your oath is confirmed; the wards are now locked.")
  for option in ["repair","break"]:
   var choice:String=option
   UI.button(puzzle,"Repair ward" if choice=="repair" else "Break ward",func():
    progress().ward_choices[key]=choice;refresh_wards();State.save_game();mechanism(index)).disabled=guarded or not previous or not progress().allegiance.is_empty()
 elif info.mechanic=="echoes":
  var key=region_id+str(index)
  var resolved=progress().echoes_reconciled.has(key)
  var previous=index==0 or progress().echoes_reconciled.has(region_id+str(index-1))
  var guarded=not progress().rooms.has(str(encounter_base()+100+index))
  var question:Dictionary=info.echo_questions[index]
  UI.label(puzzle,"HISTORICAL ECHO "+str(index+1))
  UI.label(puzzle,str(question.claim))
  UI.label(puzzle,str(question.prompt))
  if resolved:UI.label(puzzle,"The records agree. The passage is open.")
  elif guarded:UI.label(puzzle,"Defeat the chamber protector first.")
  elif not previous:UI.label(puzzle,"Reconcile the previous echo first.")
  elif not echo_feedback.is_empty():UI.label(puzzle,echo_feedback)
  for j in question.choices.size():
   var option=j
   UI.label(puzzle,str(j+1)+". "+str(question.choices[j]))
   UI.button(puzzle,"Choose reconstruction "+str(j+1),func():
    if option==int(question.answer):
     progress().echoes_reconciled.append(key);refresh_echoes();State.save_game();echo_feedback=""
    else:echo_feedback="That account contradicts at least one witness. Compare the evidence again."
    mechanism(index)).disabled=resolved or guarded or not previous
 elif info.mechanic=="coolant":
  var key=region_id+str(index)
  var pair:Array=progress().coolant_settings.get(key,[0,0])
  var target:Array=info.coolant_targets[index]
  var cooled=progress().cooled_channels.has(key)
  var previous=index==0 or progress().cooled_channels.has(region_id+str(index-1))
  var guarded=not progress().rooms.has(str(encounter_base()+100+index))
  UI.label(puzzle,"COOLANT CHANNEL "+str(index+1))
  UI.label(puzzle,str(info.coolant_clues[index]))
  UI.label(puzzle,"Pressure: %s · Flow: %s" % [pair[0],pair[1]])
  if cooled:UI.label(puzzle,"The magma has cooled to solid stone.")
  elif guarded:UI.label(puzzle,"Defeat the chamber protector first.")
  elif not previous:UI.label(puzzle,"Cool the previous channel first.")
  for j in 2:
   var valve=j
   UI.button(puzzle,"Increase pressure" if j==0 else "Increase flow",func():
    var next:Array=progress().coolant_settings.get(key,[0,0]).duplicate()
    next[valve]=(int(next[valve])+1)%4;progress().coolant_settings[key]=next;State.save_game();mechanism(index)).disabled=cooled or guarded or not previous
  UI.button(puzzle,"Release coolant",func():
   progress().cooled_channels.append(key);refresh_cooling();State.save_game();mechanism(index)).disabled=cooled or guarded or not previous or int(pair[0])!=int(target[0]) or int(pair[1])!=int(target[1])
 elif info.mechanic=="ancestral":
  var key=region_id+str(index)
  var target:Array=info.seal_sequences[index]
  var entered:Array=progress().seal_inputs.get(key,[])
  var solved=progress().memory_seals.has(key)
  var previous=index==0 or progress().memory_seals.has(region_id+str(index-1))
  var guarded=not progress().rooms.has(str(encounter_base()+100+index))
  UI.label(puzzle,"WITNESS SEAL "+str(index+1))
  UI.label(puzzle,str(info.seal_clues[index]))
  UI.label(puzzle,"Phrase: "+(" · ".join(entered) if not entered.is_empty() else "Empty"))
  if solved:UI.label(puzzle,"The witness seal has opened.")
  elif guarded:UI.label(puzzle,"Defeat the chamber protector first.")
  elif not previous:UI.label(puzzle,"Open the previous witness seal first.")
  for glyph in ["Root","Lantern","Bell","Crown"]:
   var symbol:String=glyph
   UI.button(puzzle,"Glyph: "+symbol,func():
    var attempt:Array=progress().seal_inputs.get(key,[]).duplicate()
    if symbol==target[attempt.size()]:
     attempt.append(symbol)
     if attempt==target:progress().memory_seals.append(key);refresh_seals()
    else:attempt=[]
    progress().seal_inputs[key]=attempt;State.save_game();mechanism(index)).disabled=solved or guarded or not previous
 elif info.mechanic=="wind":
  var key=region_id+str(index)
  var angle=int(progress().wind_angles.get(key,0))
  var grounded=progress().wind_rods.has(key)
  var previous=index==0 or progress().wind_rods.has(region_id+str(index-1))
  var guarded=not progress().rooms.has(str(encounter_base()+100+index))
  UI.label(puzzle,"WIND BRIDGE "+str(index+1))
  UI.label(puzzle,str(info.wind_clues[index]))
  UI.label(puzzle,"Facing: "+["North","East","South","West"][angle])
  if guarded:UI.label(puzzle,"Defeat the chamber protector first.")
  elif grounded:UI.label(puzzle,"Lightning rod grounded. The bridge is locked safe.")
  elif not previous:UI.label(puzzle,"Ground the previous bridge first.")
  UI.button(puzzle,"Rotate wind bridge",func():
   progress().wind_angles[key]=(angle+1)%4;State.save_game();mechanism(index)).disabled=grounded or guarded or not previous
  UI.button(puzzle,"Ground lightning rod",func():
   progress().wind_rods.append(key);refresh_wind();State.save_game();mechanism(index)).disabled=grounded or guarded or not previous or angle!=int(info.wind_targets[index])
 elif info.mechanic=="heat":
  var thawed=progress().ice_switches.has(region_id+str(index))
  var previous=index==0 or progress().ice_switches.has(region_id+str(index-1))
  var guarded=not progress().rooms.has(str(encounter_base()+100+index))
  var warm=progress().warmth.has(region_id)
  UI.label(puzzle,"FROZEN SWITCH "+str(index+1))
  UI.label(puzzle,"The frozen passage has opened." if thawed else "Warm hands melt the ice that holds the switch. Heat is spent when the ice thaws.")
  if guarded:UI.label(puzzle,"Defeat the nearby protector first.")
  elif not previous:UI.label(puzzle,"Thaw the previous switch first.")
  elif not warm and not thawed:UI.label(puzzle,"Warm yourself at a shelter brazier.")
  UI.button(puzzle,"Thaw ice switch",func():
   if not thawed:
    progress().warmth.erase(region_id)
    progress().ice_switches.append(region_id+str(index));refresh_ice();State.save_game();mechanism(index)).disabled=thawed or guarded or not previous or not warm
 elif info.mechanic=="vines":
  var labels=["Water the nursery","Open the sunwell","Wake the heartroot"]
  var grown=progress().vines.has(region_id+str(index))
  var previous=index==0 or progress().vines.has(region_id+str(index-1))
  var guarded=not progress().rooms.has(str(encounter_base()+100+index))
  UI.label(puzzle,"LIVING WARDS — "+labels[index].to_upper())
  UI.label(puzzle,"A living bridge will grow across the next ravine." if not grown else "The bridge has grown and is safe to cross.")
  if guarded:UI.label(puzzle,"Quiet the nearby chamber protector first.")
  elif not previous:UI.label(puzzle,"Follow the wardstone sequence from the nursery.")
  UI.button(puzzle,labels[index],func():
   if not grown:
    progress().vines.append(region_id+str(index));refresh_vines();State.save_game();mechanism(index)).disabled=grown or guarded or not previous
 else:
  UI.label(puzzle,"STEAMWORKS — "+["Western anvil","Eastern vent","Miner’s memorial"][index])
  var key="west" if index==0 else "east"
  var guardian="4100" if index==0 else "4101"
  var ready=progress().rooms.has(guardian) and (index==0 or progress().lifts.has("west"))
  UI.label(puzzle,"Defeat the chamber watcher before using its valve. Cool west before opening east." if index<2 else "The miners wrote every name here. Vorr refuses to leave them behind. An optional vault lies nearby.")
  if index<2:
   UI.button(puzzle,"Cool west anvil" if index==0 else "Vent east pressure",func():
    if not progress().lifts.has(key):progress().lifts.append(key)
    State.save_game();mechanism(index)).disabled=not ready or progress().lifts.has(key)
 UI.button(puzzle,"Return to chamber",func():puzzle.get_parent().get_parent().hide())
func side_quest():
 var species:String=info.side_species
 var n=int(State.hero.side_quests.get(species,0))
 if n>=int(info.side_count) and not progress().side_claimed.has(region_id):
  progress().side_claimed.append(region_id);State.award_gold(int(info.side_gold),"Trail bounty");State.award_xp(int(info.side_xp));State.hero.potions+=2;State.save_game()
  message="Bounty paid. Two potions, gold and experience received."
 else:message=("Bounty already paid. Safe travels." if progress().side_claimed.has(region_id) else "Trail bounty: defeat three "+str(JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))[species].name)+"s"+". Progress: %s/3. Return here for gold, XP and supplies." % n)
func start_battle(index:int,force=false):
 if modal() or State.hero.hp<=0:return
 pending=index
 State.enemy_id=mobs[index].species;State.encounter_id=mobs[index].id
 State.remember_position(hero.position);State.save_game()
 if State.species_wins(State.enemy_id)>=10 and not force:
  FieldEncounter.alert(mobs[index].model);auto_panel.open(State.enemy_id,true)
 else:
  transitioning=true
  FieldEncounter.launch(self,mobs[index].model)
func boss_intro():
 if progress().cleared.has(region_id):
  dialogue.show_id(region_id+"_boss_after",func():ExpeditionRules.complete_guardian_dialogue(region_id))
  return
 if not ExpeditionRules.can_open(State.hero,region_id):message="The guardian chamber is still sealed.";return
 dialogue.show_id(region_id+"_boss_before",func():
  transitioning=true
  State.enemy_id=info.boss;State.encounter_id=int(info.boss_id);State.remember_position(hero.position);State.save_game()
  FieldEncounter.launch(self,boss))
func destination_label(destination:String)->String:
 if ExpeditionRules.is_dungeon(destination):return str(ExpeditionRules.regions[ExpeditionRules.region_for(destination)].title)
 return str(TravelRules.TOWNS.get(destination,destination.replace("_"," ").capitalize()))
func enter_threshold(destination:String,pos:Vector3,doorway:RegionThreshold):
 if transitioning:return
 transitioning=true
 if not dungeon:
  State.notice=RoadStory.opened(region_id)
  Sound.cue("confirm")
 if is_instance_valid(doorway):doorway.animate_open(func():SceneCurtain.cross(self,destination_label(destination),func():commit_travel(destination,pos)))
 else:SceneCurtain.cross(self,destination_label(destination),func():commit_travel(destination,pos))
func travel(destination:String,pos:Vector3):
 if transitioning:return
 transitioning=true
 SceneCurtain.cross(self,destination_label(destination),func():commit_travel(destination,pos))
func commit_travel(destination:String,pos:Vector3):
 TravelRules.breadcrumb(area,"travel "+destination)
 State.hero.journey.region=destination;State.remember_position(pos);State.save_game()
 get_tree().change_scene_to_file.call_deferred(State.travel_scene())
func character(page:String):
 if transitioning:return
 transitioning=true
 State.menu_page=page;State.save_game();get_tree().change_scene_to_file.call_deferred("res://scenes/character.tscn")
func _unhandled_input(event):
 if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not modal():yaw-=event.relative.x*.005*UserSettings.camera_sensitivity;pitch=clampf(pitch-event.relative.y*.004*UserSettings.camera_sensitivity,-1.1,-.15)
 if not event is InputEventKey or not event.pressed or event.echo:return
 if dialogue.active or options.active or auto_panel.active:return
 if event.keycode==KEY_ESCAPE:
  if puzzle.get_parent().get_parent().visible:puzzle.get_parent().get_parent().hide()
  else:menu.get_parent().get_parent().visible=not menu.get_parent().get_parent().visible
  return
 if modal():return
 match event.keycode:
  KEY_E:interact()
  KEY_M:
   if not dungeon:message=mount.toggle(hero,companion,walkable)
  KEY_TAB:character("inventory")
  KEY_I:character("equipment")
  KEY_K:character("skills")
  KEY_C:character("companions")
  KEY_J:character("journal")
  KEY_F5:State.save_game();message="Saved."

func build_captive():
 captive=Node3D.new();captive.name="LivingRootCage";add_child(captive)
 captive.position=Vector3(6.4,0,-38)
 var roots=Color("786646")
 var leaves=Color("a3bd71")
 # Real root enclosure, openable west-facing latch at the reachable point.
 for x in [-1.25,1.25]:
  for z in [-1.35,1.35]:
   RegionalArt.solid(captive,Vector3(x,1.45,z),Vector3(.24,2.9,.24),roots,"wood")
 for x in [-1.25,1.25]:
  for z in [-1.05,-.55,0,.55,1.05]:
   RegionalArt.solid(captive,Vector3(x,1.20,z),Vector3(.12,2.4,.12),roots,"wood")
 for z in [-1.35,1.35]:
  for x in [-.9,-.45,0,.45,.9]:
   RegionalArt.solid(captive,Vector3(x,1.20,z),Vector3(.14,2.4,.14),roots,"wood")
 for y in [.30,2.35]:
  for x in [-1.25,1.25]:RegionalArt.solid(captive,Vector3(x,y,0),Vector3(.18,.20,2.8),roots,"wood")
  for z in [-1.35,1.35]:RegionalArt.solid(captive,Vector3(0,y,z),Vector3(2.7,.20,.18),roots,"wood")
 Art.shape(captive,Vector3(-1.36,1.15,0),Vector3(.25,.48,.28),leaves,"cylinder")
 MarshArt.npc(captive,Vector3.ZERO,"Mentor Taran","Monk","Male")
func rescue_captive():
 State.remember_position(hero.position)
 if not State.can_rescue_mentor():
  message="The living ward is still binding him. Restore the Fang Keeper first."
  return
 dialogue.show_lines([["Mentor Taran","You quieted the Fang Keeper! Those roots seized me while I was searching for the old ways. Pull the green latch; I can finally leave."],["Hero","You're safe now. Can you make it back to Leafhaven?"],["Mentor Taran","Yes. I'll wait by the southern square. I can't repay your courage in coin, but I can help you find a new path. Come speak with me whenever you're ready."]],func():
  if State.rescue_mentor():
   if is_instance_valid(captive):captive.queue_free()
   message="Taran is free. Speak to him in Leafhaven when you wish. Optional: continue your journey now.")
func mentor_interact():
 if State.hero.respec.used:
  dialogue.show_lines([["Mentor Taran","You've chosen your new path. Walk it bravely, my friend. The gift can only be given once."]]);return
 State.remember_position(hero.position)
 dialogue.show_lines([["Mentor Taran","A traveler can learn from every road, but sometimes the road leads somewhere new. In thanks for freeing me, I can help you begin your training anew."],["Mentor Taran","Your earned skill points, both class and weapon, will return to you. You may select any three distinct classes, but this is a single gift. Your belongings and companion remain yours."],["Mentor Taran","There is no need to decide today. Come back whenever you wish, even after the final oath."]],func():
  if State.can_change_class():character("respec"))
