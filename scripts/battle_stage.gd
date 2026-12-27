class_name BattleStage
extends RefCounted
## Region-aware stages. The player, companion and enemy keep precisely
## the original combat positions/logic; only the real environment changes.
static func build(root:Node3D,region:String,dungeon:bool,boss:bool):
 var t=RegionalArt.theme(region)
 var wall=Color(t.wall);var trim=Color(t.trim);var accent=Color(t.accent);var roof=Color(t.roof)
 if not dungeon:
  Art.environment_(root)
  var prior=root.get_child(root.get_child_count()-1);root.remove_child(prior);prior.free()
 else:
  var env=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR
  env.environment.background_color=trim.darkened(.60)
  env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
  env.environment.ambient_light_color=accent.lightened(.30)
  env.environment.ambient_light_energy=.48;root.add_child(env)
  var key=DirectionalLight3D.new();key.rotation_degrees=Vector3(-48,-32,0);key.light_color=Color("fff2dc");key.light_energy=.92;key.shadow_enabled=true;root.add_child(key)
 var palette=Color("819d6b") if region=="forest" else Color("83967b") if region=="mirefen" else Color(ExpeditionRules.regions.get(region,{}).get("color","87917a"))
 var base=Art.box(root,Vector3(0,-.22,-2),Vector3(35,.42,32),Color.WHITE)
 if dungeon:base.material_override=DungeonArt.floor_material(region,wall.darkened(.23))
 else:base.material_override=Art.surface(palette,"dirt" if region in ["sahir","cinderfall","nivehold","black_march"] else "grass",7)
 if boss:
  var platform=Art.shape(root,Vector3(0,.012,0),Vector3(11,.065,8.6),wall,"cylinder")
  platform.material_override=DungeonArt.floor_material(region,wall.darkened(.18))
  platform.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  for i in range(12):
   var a=i*TAU/12
   var mark=Art.box(root,Vector3(cos(a)*5.0,.051,sin(a)*3.8),Vector3(.20,.021,.53),accent)
   mark.rotation.y=a
 # Background stays behind actors and does not obstruct cinematic camera
 # at positive Z. Side silhouettes vary strongly by region.
 match region:
  "forest":
   for i in 9:
    var p=Vector3(-12+i*3.1,0,-8.-sin(i*2.)*.85)
    LandscapeFlora.tree(root,p,1.20)
   if dungeon:
    for s in [-1,1]:
     CreatureSculpt.branch(root,Vector3(s*7,0,-7),Vector3(s*2,5.7,-9),.66,.20,trim,Vector3(s*1.0,.7,0),false)
     for j in 3:CompanionDesign.gem(root,Vector3(s*(6-j),1.2+j*.6,-7.4),Vector3(.21,.64,.20),Color("88d9bc"),.25)
  "mirefen":
   var water=Art.box(root,Vector3(0,-.015,-7.8),Vector3(25,.05,5.2),Color("477a78"))
   var m=ShaderMaterial.new();m.shader=load("res://assets/shaders/water.gdshader");m.set_shader_parameter("deep_color",Color("1d5057"));m.set_shader_parameter("shallow_color",Color("689b89"));water.material_override=m
   for i in 7:
    var p=Vector3(-10+i*3.3,0,-10)
    RegionalArt.column(root,p,3.4,.34,wall,trim)
    CompanionDesign.gem(root,p+Vector3(0,3.6,0),Vector3(.15,.27,.16),accent,.22)
  "sahir":
   for side in [-1,1]:
    RegionalLandscape.organic_rock(root,Vector3(side*10,0,-8),Vector3(4.6,7.6,4.2),wall,"sandstone")
    for j in 2:RegionalArt.column(root,Vector3(side*(4.7+j*2.4),0,-7.6),4.8,.44,wall,trim)
   if boss:
    CompanionDesign.band(root,Vector3(0,4.2,-8.2),1.8,.095,accent,Vector3(PI/2,0,0))
    CompanionDesign.gem(root,Vector3(0,4.2,-8.1),Vector3(.32,.46,.25),accent,.30)
  "canopy":
   for i in 7:
    var p=Vector3(-11+i*3.7,0,-8.5)
    LandscapeFlora.tree(root,p,1.7)
    for j in 4:CompanionDesign.plume(root,p+Vector3(j*.2,1.0,.3),p+Vector3(j*.48,2.1,.95),.31,.045,Vector3(0,.35,0),roof,accent)
  "nivehold":
   for i in 8:
    var p=Vector3(-12+i*3.2,0,-9)
    RegionalLandscape.organic_rock(root,p,Vector3(2.3,4.7+sin(i)*1.8,2.5),Color("87afc6"),"glacier")
    CompanionDesign.gem(root,p+Vector3(0,2.0,1.0),Vector3(.42,1.12,.30),Color("c1e7ef"),.19)
  "galecrest":
   var sea=Art.box(root,Vector3(0,-.03,-11),Vector3(28,.07,8),Color("4c879e"))
   var m=ShaderMaterial.new();m.shader=load("res://assets/shaders/water.gdshader");m.set_shader_parameter("deep_color",Color("214d74"));m.set_shader_parameter("shallow_color",Color("6bb2bc"));sea.material_override=m
   for s in [-1,1]:
    RegionalArt.column(root,Vector3(s*6.6,0,-8),5.8,.55,wall,trim)
    RegionalArt.plain(root,Vector3(s*6.6,5.5,-8),Vector3(1.6,.25,1.35),accent)
    var sail=GearForge.plate(root,[[s*4.8,2.2],[s*4.8,5.3],[s*7.7,2.9]],.045,CreatureSculpt.clay(Color("d8e4df")),CreatureSculpt.clay(accent),.07,-7.2)
  "cinderfall","kharholt":
   for i in 7:
    var p=Vector3(-10+i*3.3,0,-9)
    RegionalLandscape.organic_rock(root,p,Vector3(2.5,4.2+sin(i)*1.2,2.7),WallTint(wall,region),String(t.land))
   if region=="cinderfall":
    var molten=Art.box(root,Vector3(0,-.025,-6.5),Vector3(26,.07,2.1),Color("ba613d"))
    molten.material_override=CreatureSculpt.clay(Color("e18b43"),.18,.65,.50)
   else:
    for s in [-1,1]:
     RegionalArt.column(root,Vector3(s*5.1,0,-6.8),4.1,.5,wall,trim)
     var brazier=CreatureSculpt.form(root,Vector3(s*5.1,4.25,-6.8),Vector3(.65,.45,.65),accent)
     brazier.material_override=CreatureSculpt.clay(accent,.24,.45,.45)
  _:
   # Ancient archive, refuge, border ward or either distinct royal finale.
   for i in range(7):
    var x=-10+i*3.4
    RegionalArt.column(root,Vector3(x,0,-8.5),4.4+(1.0 if boss else 0.),.44,wall,trim)
    for s in [-1,1]:
     var ornament=GearForge.plate(root,[[x-.25,1.55],[x,2.35],[x+.25,1.55],[x,1.1]],.035,CreatureSculpt.clay(accent,.25,.48,.15),CreatureSculpt.clay(trim),.1,-7.95)
     break
   if region in ["demon_citadel","aurel"]:
    for side in [-1,1]:
     var banner=Art.box(root,Vector3(side*3.9,2.95,-7.95),Vector3(1.3,3.1,.07),roof)
     banner.material_override=Art.surface(roof,"fabric",2)
    RegionalArt.arch(root,Vector3(0,0,-8.0),3.5,5.3,.6,trim,wall,true)
   elif region=="underdeep":
    for i in 11:CompanionDesign.gem(root,Vector3((i-5)*.98,3.55+sin(i)*.37,-8),Vector3(.16,.38,.15),accent,.20)
   elif region=="mournglen":
    for i in 7:CompanionDesign.gem(root,Vector3(-7+i*2.3,.48,-6.9),Vector3(.12,.23,.11),accent,.18)
 for side in [-1,1]:
  var light=OmniLight3D.new();root.add_child(light)
  light.position=Vector3(side*6,4.2,-5)
  light.light_color=accent.lightened(.22);light.light_energy=1.8 if boss else .7;light.omni_range=10
 root.set_meta("regional_battle_stage",region+(":dungeon" if dungeon else ":wilds")+(":guardian" if boss else ""))

static func WallTint(wall:Color,region:String)->Color:
 return wall.darkened(.30 if region=="cinderfall" else .16)
