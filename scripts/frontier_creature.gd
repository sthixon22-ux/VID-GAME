class_name FrontierCreature
extends Node3D
# Authored, already credited creature meshes carry the silhouette and animation.
# Encounter-specific ornaments are separate, removable visuals.
var kind="SandDrake"
var battle=false
var native:Node3D
var ornaments:Node3D
var clock=0.0
var orrery:Node3D
func _init(value:String="SandDrake"):kind=value
func _ready():
 var base={"SandDrake":"dragon","GlassSovereign":"dragon","Scarab":"bristleback","GlassWisp":"spirit_fox","CragHound":"dire_wolf","StormRoc":"griffin","ForgeSentinel":"golem","IronrootColossus":"golem","Thorncat":"dire_wolf","VenomIdol":"golem","CanopyWisp":"spirit_fox","FangKeeper":"dragon","Frostling":"spirit_fox","RimeHound":"dire_wolf","IceSentinel":"golem","FrostWarden":"golem","StormHarpy":"griffin","TideCrawler":"bristleback","LightningWisp":"spirit_fox","StormWarden":"griffin","MemoryEcho":"spirit_fox","VaultSentinel":"golem","GlyphWisp":"spirit_fox","MemoryKeeper":"golem","AshFiend":"spirit_fox","EmberHound":"dire_wolf","SlagConstruct":"golem","AshboundGeneral":"golem","OathEcho":"spirit_fox","MournHound":"dire_wolf","VowSentinel":"golem","OathboundSpecter":"spirit_fox","GateRaider":"spirit_fox","ObsidianHound":"dire_wolf","VoidWatcher":"golem","GateChampion":"golem","TetherGuard":"dire_wolf","GateEngine":"golem","AshHerald":"spirit_fox","SiegeSentinel":"golem"}.get(kind,"golem")
 native=CompanionActor.new("drake",false) if kind=="SandDrake" else CompanionVisual.build(base,false)
 add_child(native)
 var big=kind in ["GlassSovereign","IronrootColossus","FangKeeper","FrostWarden","StormWarden","MemoryKeeper","AshboundGeneral","OathboundSpecter","GateChampion"]
 native.scale=Vector3.ONE*(2.0 if big else 1.0)
 ornaments=Node3D.new();add_child(ornaments)
 if kind=="GlassSovereign":
  for side in [-1,1]:
   for i in 6:
    var crystal=Art.shape(ornaments,Vector3(side*(.6+i*.22),1.8+i*.18,.3),Vector3(.18,.6+i*.09,.16),Color("93d9e5"),"cone")
    crystal.rotation.z=-side*.7
    crystal.material_override=BattleMotion.effect_material(Color("84c8df"),.8)
  orrery=Node3D.new();ornaments.add_child(orrery);orrery.position=Vector3(0,3.6,0)
  for i in 3:
   var ring=MeshInstance3D.new();var torus=TorusMesh.new();torus.inner_radius=.65+i*.13;torus.outer_radius=.7+i*.13;ring.mesh=torus
   ring.material_override=Art.surface(Color("c7a568"),"metal",1);ring.rotation_degrees=Vector3(55,i*60,0);orrery.add_child(ring)
 elif kind in ["IronrootColossus","ForgeSentinel"]:
  var factor=1.6 if big else .9
  for side in [-1,1]:
   var shoulder=Art.shape(ornaments,Vector3(side*.8,1.65,0)*factor,Vector3(.8,.65,.9)*factor,Color("64717a"))
   shoulder.rotation.z=side*.18;shoulder.material_override.metallic=.7;shoulder.material_override.roughness=.38
  var core=Art.shape(ornaments,Vector3(0,1.3,-.52)*factor,Vector3(.45,.65,.15)*factor,Color("ffad66"))
  core.material_override=BattleMotion.effect_material(Color("ed8956"))
  var light=OmniLight3D.new();ornaments.add_child(light);light.position=core.position;light.light_color=Color("ffad66");light.omni_range=5;light.light_energy=1.2
  if big:
   var hammer=GearVisual.item("War Hammer");ornaments.add_child(hammer);hammer.position=Vector3(-1.8,1.9,0);hammer.scale=Vector3.ONE*1.7;hammer.rotation.z=.12
 elif kind in ["Thorncat","VenomIdol","CanopyWisp","FangKeeper"]:
  var factor=1.8 if big else .8
  for i in 7:
   var offset=Vector3(sin(i*1.7)*.55,1.0+i*.08,cos(i*1.7)*.7)*factor
   var thorn=Art.shape(ornaments,offset,Vector3(.22,.55,.22)*factor,Color("91bf59") if kind!="VenomIdol" else Color("b7ce79"),"cone")
   thorn.rotation.z=sin(i)*.7
   thorn.material_override=Art.surface(Color("739f4a"),"wood",1)
  if kind=="FangKeeper":
   for side in [-1,1]:
    for i in 5:
     var petal=Art.shape(ornaments,Vector3(side*(.7+i*.28),2.4+i*.17,.1),Vector3(.48,.75,.19),Color("c3a168"))
     petal.rotation.z=side*(.3+i*.1)
  elif kind=="CanopyWisp":
   var light=OmniLight3D.new();ornaments.add_child(light);light.position=Vector3(0,1.3,0);light.light_color=Color("9cdf88");light.omni_range=3
 elif kind in ["Frostling","RimeHound","IceSentinel","FrostWarden"]:
  var factor=1.7 if big else .85
  for i in 7:
   var ice=Art.shape(ornaments,Vector3(sin(i*1.7)*.55,1.0+i*.14,cos(i*1.7)*.65)*factor,Vector3(.25,.75,.25)*factor,Color("b4dbef"),"cone")
   ice.rotation.z=sin(i)*.5
   ice.material_override=Art.surface(Color("9ecadb"),"metal",1)
  if big:
   for side in [-1,1]:
    Art.shape(ornaments,Vector3(side*1.5,2.7,0),Vector3(.9,1.2,.8),Color("c8e4ec"),"cone")
   var core=Art.shape(ornaments,Vector3(0,2.7,-.9),Vector3(.75,.75,.3),Color("d6f6ff"))
   core.material_override=BattleMotion.effect_material(Color("bbebff"))
 elif kind in ["StormHarpy","TideCrawler","LightningWisp","StormWarden"]:
  var factor=1.8 if big else .8
  for i in 6:
   var blade=Art.shape(ornaments,Vector3(sin(i*1.7)*.65,1.2+i*.12,cos(i*1.7)*.65)*factor,Vector3(.22,.68,.22)*factor,Color("86b7cc"),"cone")
   blade.rotation.z=sin(i)*.8
   blade.material_override=Art.surface(Color("82b9cf"),"metal",1)
  if big or kind=="LightningWisp":
   var core=Art.shape(ornaments,Vector3(0,2.3 if big else 1.3,-.65),Vector3(.45,.65,.35)*factor,Color("b4e6fa"))
   core.material_override=BattleMotion.effect_material(Color("a7ddff"))
   var light=OmniLight3D.new();ornaments.add_child(light);light.position=core.position;light.light_color=Color("89caff");light.omni_range=5
 elif kind in ["MemoryEcho","VaultSentinel","GlyphWisp","MemoryKeeper"]:
  var factor=1.75 if big else .8
  for i in 6:
   var rune=Art.box(ornaments,Vector3(sin(i*TAU/6)*.65,1.45+cos(i*1.5)*.28,cos(i*TAU/6)*.65)*factor,Vector3(.14,.46,.38)*factor,Color("cfbcec"))
   rune.rotation.y=i*TAU/6
   rune.material_override=BattleMotion.effect_material(Color("c4aceb"))
  if big:
   orrery=Node3D.new();ornaments.add_child(orrery);orrery.position=Vector3(0,3.8,0)
   for i in 3:
    var ring=MeshInstance3D.new();var torus=TorusMesh.new();torus.inner_radius=.6+i*.2;torus.outer_radius=.64+i*.2;ring.mesh=torus
    ring.material_override=Art.surface(Color("cbb8dc"),"metal",1);ring.rotation_degrees=Vector3(60,i*60,0);orrery.add_child(ring)
 elif kind in ["AshFiend","EmberHound","SlagConstruct","AshboundGeneral"]:
  var factor=1.7 if big else .85
  for i in 6:
   var slag=Art.shape(ornaments,Vector3(sin(i*TAU/6)*.6,1.1+i*.13,cos(i*TAU/6)*.6)*factor,Vector3(.3,.65,.3)*factor,Color("715348"),"cone")
   slag.material_override=Art.surface(Color("7d5948"),"stone",1)
  var ember=Art.shape(ornaments,Vector3(0,1.2*factor,-.65*factor),Vector3(.42,.52,.2)*factor,Color("e99161"))
  ember.material_override=BattleMotion.effect_material(Color("ff9e5e"))
  if big:
   var light=OmniLight3D.new();ornaments.add_child(light);light.position=ember.position;light.light_color=Color("ff8e51");light.omni_range=5
 elif kind in ["OathEcho","MournHound","VowSentinel","OathboundSpecter"]:
  var factor=1.7 if big else .8
  for i in 5:
   var echo=Art.shape(ornaments,Vector3(sin(i*TAU/5)*.7,1.25+i*.12,cos(i*TAU/5)*.7)*factor,Vector3(.25,.6,.25)*factor,Color("cbc7ec"))
   echo.material_override=BattleMotion.effect_material(Color("bbb4df"),.55)
  if big:
   orrery=Node3D.new();ornaments.add_child(orrery);orrery.position=Vector3(0,2.8,0)
   var ring=MeshInstance3D.new();var torus=TorusMesh.new();torus.inner_radius=.8;torus.outer_radius=.88;ring.mesh=torus;ring.rotation.x=PI/2
   ring.material_override=BattleMotion.effect_material(Color("d7c5ec"),.6);orrery.add_child(ring)
 elif kind in ["GateRaider","ObsidianHound","VoidWatcher","GateChampion"]:
  var factor=1.8 if big else .85
  for i in 6:
   var shard=Art.shape(ornaments,Vector3(sin(i*TAU/6)*.65,1.1+i*.13,cos(i*TAU/6)*.65)*factor,Vector3(.33,.8,.3)*factor,Color("59536e"),"cone")
   shard.material_override=Art.surface(Color("64516e"),"metal",1)
  var core=Art.shape(ornaments,Vector3(0,1.3*factor,-.6*factor),Vector3(.45,.65,.25)*factor,Color("b49bdc"))
  core.material_override=BattleMotion.effect_material(Color("a78fd2"))
 elif kind in ["TetherGuard","GateEngine","AshHerald","SiegeSentinel"]:
  for i in 6:
   var plate=Art.shape(ornaments,Vector3(sin(i*TAU/6)*.55,1.1+i*.1,cos(i*TAU/6)*.55),Vector3(.25,.6,.3),Color("9c8990" if kind=="SiegeSentinel" else "916476"),"cone")
   plate.material_override=Art.surface(Color("a28e81") if kind=="SiegeSentinel" else Color("855468"),"metal",1)
 elif kind=="StormRoc":native.scale=Vector3.ONE*1.3
func motion(moving:bool,sprint:bool=false):
 if native and native.has_method("motion"):native.motion(moving,sprint)
func play_action(label:String)->float:
 if native and native.has_method("play_action"):
  native.battle=battle
  return native.play_action(label)
 return .6
func _process(delta:float):
 clock+=delta
 if orrery:orrery.rotation.y=clock*.3;orrery.rotation.z=sin(clock*.5)*.18
