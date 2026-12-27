class_name WildCreatureDesign
extends RefCounted
## Original bone-bound enemy meshes. Each guardian has a characteristic
## silhouette, body construction and face. The existing tested native
## animations drive the new rigid parts; no static disconnected hammers,
## free-floating claws or armor that remains behind while the actor attacks.
static func rest(actor:Node3D,bone:String)->Vector3:
 var i=actor.skeleton.find_bone(bone)
 if i<0:return Vector3.ZERO
 return actor.to_local(actor.skeleton.to_global(actor.skeleton.get_bone_global_rest(i).origin))

static func mount(actor:Node3D,bone:String,offset:Vector3=Vector3.ZERO)->Node3D:
 if actor.skeleton.find_bone(bone)<0:return null
 var part=CompanionDesign.mount(actor,bone,rest(actor,bone)+offset)
 if part:
  part.get_parent().name="Wild_"+bone.replace(".","_")
  part.name="CreatureSculpture"
 return part

static func source_palette(actor:Node3D,main:Color,light_:Color,accent:Color):
 for mesh in actor.model.find_children("*","MeshInstance3D",true,false):
  if not mesh.mesh:continue
  for i in mesh.mesh.get_surface_count():
   var source=mesh.get_active_material(i)
   if not source is StandardMaterial3D:continue
   var mat:StandardMaterial3D=source.duplicate()
   var key=String(source.resource_name).to_lower()
   if "eye" in key:
    mat.albedo_color=accent
   elif "light" in key or "ivory" in key or "horn" in key or "secondary" in key:
    mat.albedo_color=light_
   elif "main" in key or "scale" in key or "tips" in key:
    mat.albedo_color=main
   else:continue
   mat.roughness=.75
   mesh.set_surface_override_material(i,mat)

static func hound(actor:Node3D,kind:String):
 var body=Color("708f83");var accent=Color("bbc47c");var dark=Color("4b6658")
 match kind:
  "ReedStalker":body=Color("697d59");accent=Color("bbc18b");dark=Color("52694b")
  "CragHound":body=Color("758282");accent=Color("ca935e");dark=Color("4d5d62")
  "Thorncat":body=Color("b0a364");accent=Color("b9dc79");dark=Color("516d57")
  "RimeHound":body=Color("93bdd6");accent=Color("d6f3fc");dark=Color("50659a")
  "EmberHound":body=Color("a66c55");accent=Color("ffc476");dark=Color("613e3a")
  "MournHound":body=Color("8080a2");accent=Color("c8cfee");dark=Color("574d73")
  "ObsidianHound":body=Color("65617c");accent=Color("c3a5e9");dark=Color("3f3e54")
 source_palette(actor,body,body.lightened(.34),accent)
 var head=mount(actor,"Head")
 var neck=mount(actor,"Neck1")
 if kind=="Thorncat":
  # Rounded feline muzzle, large cheeks and tall swept leaf ears; the
  # quadruped gait still comes from the verified native animal skeleton.
  CreatureSculpt.form(head,Vector3(0,.01,-.08),Vector3(.38,.30,.40),body,12,.06)
  CreatureSculpt.form(head,Vector3(0,-.035,-.24),Vector3(.23,.145,.17),Color("e1bc83"))
  CreatureSculpt.eyes(head,Vector3(0,.075,-.26),.106,.045,accent,true)
  for side in [-1,1]:
   CompanionDesign.plume(head,Vector3(side*.1,.09,.04),Vector3(side*.16,.28,.14),.09,.038,Vector3(side*.04,.07,.02),dark,accent)
   for j in 3:CompanionDesign.plume(neck,Vector3(side*.12,.08-j*.055,.02),Vector3(side*.25,-.04-j*.08,.29),.077,.04,Vector3(side*.07,.04,0),dark,accent)
 else:
  for side in [-1,1]:
   if kind in ["CragHound","ObsidianHound"]:
    GearForge.plate(head,[[side*.06,.10],[side*.14,.15],[side*.165,.06],[side*.11,-.09],[side*.04,-.14]],.07,CreatureSculpt.clay(dark,.22,.55),CreatureSculpt.clay(accent,.30,.36),.2,-.105)
   elif kind in ["RimeHound","EmberHound"]:
    CompanionDesign.plume(head,Vector3(side*.09,.10,.04),Vector3(side*.23,.29,.15),.074,.048,Vector3(side*.03,.08,.015),dark,accent,.08)
   else:
    CompanionDesign.plume(head,Vector3(side*.13,.02,.05),Vector3(side*.24,.08,.29),.08,.03,Vector3(side*.06,.06,0),body,accent)
  for i in range(3):
   var bone=["Torso3","Torso2","Torso"][i]
   var spike=mount(actor,bone,Vector3(0,.14,.015))
   for side in [-1,1]:
    var w=.08 if kind!="CragHound" else .11
    CompanionDesign.plume(spike,Vector3(side*.08,0,0),Vector3(side*.12,.14+.045*i,.20),w,.04,Vector3(side*.03,.04,0),dark,accent,.13 if kind=="CragHound" else 0.)
 if kind=="ReedStalker":
  for side in [-1,1]:CompanionDesign.plume(neck,Vector3(side*.11,.02,.02),Vector3(side*.22,-.14,.27),.09,.035,Vector3(side*.08,0,.06),dark,accent)
 if kind=="MournHound":CompanionDesign.gem(head,Vector3(0,.12,-.095),Vector3(.057,.085,.036),accent,.27)

static func wyvern(actor:Node3D,kind:String):
 if kind!="SandDrake":WyvernDesign.apply(actor,kind)
 var main=Color("579ca3") if kind=="GlassSovereign" else Color("608a67") if kind=="FangKeeper" else Color("b89066")
 var accent=Color("bcefe9") if kind=="GlassSovereign" else Color("d9d27f") if kind=="FangKeeper" else Color("edd5a4")
 var dark=main.darkened(.25)
 source_palette(actor,main,accent,Color("e7b575"))
 var head=mount(actor,"Head")
 if kind=="GlassSovereign":
  # Crystal queen: a broad angular crown and glass-facet breast armor,
  # attached to the four-limbed dragon's actual head and torso.
  for side in [-1,1]:
   for j in range(3):
    CompanionDesign.gem(head,Vector3(side*(.12+j*.075),.21+j*.06,.09+j*.075),Vector3(.075,.20+j*.05,.07),accent,.18)
  var torso=mount(actor,"Torso")
  GearForge.plate(torso,[[-.23,.10],[-.12,.28],[0,.18],[.12,.28],[.23,.10],[.16,-.18],[0,-.25],[-.16,-.18]],.13,CreatureSculpt.clay(main,.35,.38),CreatureSculpt.clay(accent,.45,.24),.21,-.31)
  CompanionDesign.gem(torso,Vector3(0,.03,-.40),Vector3(.10,.14,.065),accent,.32)
 elif kind=="FangKeeper":
  for side in [-1,1]:
   for j in range(3):
    CompanionDesign.plume(head,Vector3(side*.12,.12,.02),Vector3(side*(.28+.08*j),.29+j*.11,.28+j*.075),.11,.045,Vector3(side*.05,.10,0),dark,accent)
  var torso=mount(actor,"Torso")
  for side in [-1,1]:
   CompanionDesign.plume(torso,Vector3(side*.10,.12,.01),Vector3(side*.41,.38,.32),.15,.055,Vector3(side*.08,.08,.04),dark,accent)
 else:
  for side in [-1,1]:
   CompanionDesign.plume(head,Vector3(side*.11,.12,.03),Vector3(side*.24,.35,.20),.08,.052,Vector3(side*.03,.06,0),dark,accent)
  return
 for i in range(4):
  var tail=mount(actor,"Tail"+str(i+1))
  if tail:CompanionDesign.plume(tail,Vector3(0,.055,.02),Vector3(0,.23-i*.025,.20),.095,.05,Vector3(0,.03,.018),main,accent,.06,.10 if kind=="GlassSovereign" else 0.)

static func avian(actor:Node3D,kind:String):
 var body=Color("7b99a5") if kind=="StormRoc" else Color("638aa0") if kind=="StormHarpy" else Color("4d708e")
 var accent=Color("e4d5a0") if kind=="StormRoc" else Color("9ed8dc") if kind=="StormHarpy" else Color("b9f0fc")
 source_palette(actor,body,accent,Color("ddbb65"))
 var head=mount(actor,"Head")
 for side in [-1,1]:
  for i in range(3):
   CompanionDesign.plume(head,Vector3(side*.07,.08,.02),Vector3(side*(.10+i*.05),.30+i*.09,.23),.062,.027,Vector3(0,.065,.025),body,accent)
  var wing=mount(actor,"Wing.L" if side>0 else "Wing.R")
  for j in range(5):
   CompanionDesign.plume(wing,Vector3(side*(.16+j*.11),.04,.02+j*.06),Vector3(side*(.63+j*.12),.07,.48+j*.04),.073,.03,Vector3(0,.08,.05),body,accent,.12)
 if kind=="StormWarden":
  var breast=mount(actor,"Neck1")
  GearForge.plate(breast,[[-.20,.08],[-.12,.20],[0,.10],[.12,.20],[.20,.08],[.16,-.20],[0,-.32],[-.16,-.20]],.09,CreatureSculpt.clay(body,.35,.46),CreatureSculpt.clay(accent,.38,.32),.17,-.24)
  CompanionDesign.gem(breast,Vector3(0,-.02,-.32),Vector3(.087,.12,.045),accent,.3)

static func construct(actor:Node3D,kind:String):
 # Hide the repetitive old stone humanoid visual, not its skeleton or
 # motion library. Build an original full-body creature around the rig.
 for mesh in actor.model.find_children("*","MeshInstance3D",true,false):mesh.hide()
 var main=Color("566878");var dark=Color("394650");var accent=Color("c5b383");var mode="forge";var broad=1.0
 match kind:
  "DrownedSentinel":main=Color("5c807d");dark=Color("3d535b");accent=Color("a9d1bd");mode="tide"
  "ReliquaryKeeper":main=Color("477d77");dark=Color("324f56");accent=Color("c1d9c1");mode="tide";broad=1.2
  "ForgeSentinel":main=Color("58646c");accent=Color("e8a05c")
  "IronrootColossus":main=Color("4f5964");dark=Color("313e49");accent=Color("f2ae69");broad=1.28
  "VenomIdol":main=Color("657d4b");dark=Color("5b503b");accent=Color("bdc66c");mode="wood"
  "IceSentinel":main=Color("82afc9");dark=Color("51738c");accent=Color("e2f3fb");mode="ice"
  "FrostWarden":main=Color("759ebc");dark=Color("4d6f92");accent=Color("d8f3ff");mode="ice";broad=1.17
  "VaultSentinel":main=Color("85829a");dark=Color("535b77");accent=Color("ddcaa1");mode="archive"
  "MemoryKeeper":main=Color("85839e");dark=Color("4e526f");accent=Color("e4d4b8");mode="archive";broad=1.16
  "SlagConstruct":main=Color("795950");dark=Color("473d45");accent=Color("ef953f");mode="magma"
  "AshboundGeneral":main=Color("76584e");dark=Color("3e3b47");accent=Color("ffb96a");mode="magma";broad=1.2
  "VowSentinel":main=Color("92919a");dark=Color("5e576e");accent=Color("e0d1c2");mode="marble"
  "VoidWatcher":main=Color("5a526e");dark=Color("342e47");accent=Color("c6a6eb");mode="void"
  "GateChampion":main=Color("4c475f");dark=Color("30293f");accent=Color("cbace2");mode="void";broad=1.22
  "GateEngine":main=Color("6b5964");dark=Color("423746");accent=Color("d1977d");mode="engine"
  "SiegeSentinel":main=Color("b4ab97");dark=Color("777a78");accent=Color("d8b979");mode="siege"
 var metal=.48 if mode in ["forge","engine","siege"] else .12
 var clay=CreatureSculpt.clay(main,metal,.62)
 var trim=CreatureSculpt.clay(accent,.46,.4)
 var shadow=CreatureSculpt.clay(dark,metal,.75)
 var core=CreatureSculpt.clay(accent,.22,.32,.30)
 var hips=mount(actor,"Hips")
 CreatureSculpt.form(hips,Vector3(0,-.04,-.035),Vector3(.49,.34,.35),dark,8,.1,metal,.65,false)
 var chest=mount(actor,"Chest",Vector3(0,.05,-.025))
 CreatureSculpt.loft(chest,[[Vector3(0,-.20,0),.23*broad,.17],[Vector3(0,-.09,0),.32*broad,.21],[Vector3(0,.18,.01),.38*broad,.23],[Vector3(0,.27,.02),.30*broad,.18]],main,8,.075,metal,.60,false)
 GearForge.plate(chest,[[-.27*broad,.18],[-.13,.25],[0,.17],[.13,.25],[.27*broad,.18],[.22,-.17],[0,-.24],[-.22,-.17]],.075,shadow,trim,.19,-.20)
 if mode in ["forge","magma","engine"]:
  for i in 4:
   GearForge.plate(chest,[[-.20,-.13+i*.085],[-.15,-.105+i*.085],[.15,-.105+i*.085],[.20,-.13+i*.085],[.17,-.158+i*.085],[-.17,-.158+i*.085]],.032,core,trim,.10,-.26)
 else:
  CompanionDesign.gem(chest,Vector3(0,-.015,-.275),Vector3(.105,.155,.065),accent,.30)
  for side in [-1,1]:
   GearForge.plate(chest,[[side*.05,.03],[side*.20,.155],[side*.23,.08],[side*.13,-.10],[side*.06,-.11]],.036,clay,trim,.18,-.25)
 var skull=mount(actor,"Head")
 CreatureSculpt.loft(skull,[[Vector3(0,-.06,0),.13,.12],[Vector3(0,.015,0),.18,.15],[Vector3(0,.18,.02),.19*broad,.16],[Vector3(0,.25,.03),.135,.11]],main,8,.065,metal,.56,false)
 GearForge.plate(skull,[[-.15,.17],[0,.21],[.15,.17],[.14,.02],[.05,-.04],[-.05,-.04],[-.14,.02]],.06,shadow,trim,.15,-.14)
 if mode=="void" or mode=="engine":
  CompanionDesign.gem(skull,Vector3(0,.10,-.195),Vector3(.09,.06,.04),accent,.42)
 else:
  for side in [-1,1]:
   GearForge.plate(skull,[[side*.035,.10],[side*.12,.13],[side*.12,.075],[side*.035,.064]],.022,core,trim,.12,-.185)
 for side in [-1,1]:
  var side_name="Left" if side<0 else "Right"
  var upper=mount(actor,side_name+"UpperArm")
  var elbow=rest(actor,side_name+"LowerArm")-rest(actor,side_name+"UpperArm")
  CreatureSculpt.branch(upper,Vector3.ZERO,elbow,.11,.09,dark)
  CreatureSculpt.form(upper,Vector3(side*.08,.045,0),Vector3(.36*broad,.31*broad,.37*broad),main,8,.10,metal,.62,false)
  var forearm=mount(actor,side_name+"LowerArm")
  var wrist=rest(actor,side_name+"Hand")-rest(actor,side_name+"LowerArm")
  CreatureSculpt.branch(forearm,Vector3.ZERO,wrist,.12,.09,main,Vector3(0,.01,0),false)
  GearForge.plate(forearm,[[side*.01,.07],[side*.11,.14],[side*.25,.07],[side*.28,-.05],[side*.13,-.11],[side*.03,-.07]],.21,clay,trim,.22,-.025)
  var fist=mount(actor,side_name+"Hand")
  CreatureSculpt.form(fist,Vector3(side*.05,0,-.02),Vector3(.23*broad,.19*broad,.22*broad),main,8,.10,metal,.54,false)
  var thigh=mount(actor,side_name+"UpperLeg")
  var knee=rest(actor,side_name+"LowerLeg")-rest(actor,side_name+"UpperLeg")
  CreatureSculpt.branch(thigh,Vector3.ZERO,knee,.14,.09,dark,Vector3(side*.01,0,0),false)
  var shin=mount(actor,side_name+"LowerLeg")
  var ankle=rest(actor,side_name+"Foot")-rest(actor,side_name+"LowerLeg")
  CreatureSculpt.branch(shin,Vector3.ZERO,ankle,.13,.10,main,Vector3(0,0,.025),false)
  GearForge.plate(shin,[[-.095,.04],[-.14,-.17],[-.11,-.42],[.09,-.42],[.13,-.15],[.08,.04]],.18,clay,trim,.22,-.045)
  var foot=mount(actor,side_name+"Foot")
  CreatureSculpt.form(foot,Vector3(0,-.02,-.09),Vector3(.28,.18,.39),main,8,.08,metal,.65,false)
  match mode:
   "wood":
    for i in 3:
     CompanionDesign.plume(upper,Vector3(side*.035,.06,0),Vector3(side*(.20+i*.04),.21+i*.04,.03),.095,.037,Vector3(side*.05,.07,0),dark,accent)
    CreatureSculpt.branch(skull,Vector3(side*.12,.18,.05),Vector3(side*.24,.41,.10),.05,.008,dark,Vector3(side*.045,.02,0))
   "ice":
    CompanionDesign.gem(upper,Vector3(side*.06,.18,0),Vector3(.11,.25,.095),accent,.13)
    CompanionDesign.gem(skull,Vector3(side*.13,.20,.04),Vector3(.06,.18,.05),accent,.12)
   "archive","marble":
    GearForge.plate(upper,[[side*-.025,-.06],[side*.01,.18],[side*.10,.23],[side*.25,.10],[side*.20,-.065]],.22,clay,trim,.18)
    GearForge.plate(skull,[[side*.13,.05],[side*.21,.23],[side*.16,.30],[side*.11,.17]],.07,trim,clay,.19)
   "tide":
    CompanionDesign.plume(upper,Vector3(side*.00,.04,0),Vector3(side*.23,.24,.08),.11,.07,Vector3(side*.04,.045,0),main,accent,.20)
    GearForge.plate(skull,[[side*.09,.15],[side*.17,.29],[side*.22,.33],[side*.14,.17]],.06,trim,clay,.16)
   "void":
    CompanionDesign.gem(upper,Vector3(side*.06,.15,.01),Vector3(.13,.22,.12),dark,0.)
    CompanionDesign.plume(skull,Vector3(side*.09,.14,.05),Vector3(side*.25,.37,.10),.085,.045,Vector3(side*.035,.06,0),dark,accent,.14)
   _:
    GearForge.plate(upper,[[side*-.06,-.10],[side*-.04,.08],[side*.10,.19],[side*.25,.12],[side*.25,-.075]],.24,clay,trim,.2)
    GearForge.plate(skull,[[side*.07,.19],[side*.16,.29],[side*.22,.22],[side*.13,.13]],.07,trim,clay,.20)
 if kind=="IronrootColossus":
  # Actual hand-bound massive furnace hammer; follows attack clip.
  var right=mount(actor,"RightHand")
  CreatureSculpt.branch(right,Vector3(-.12,0,0),Vector3(.42,0,0),.045,.055,dark)
  CreatureSculpt.form(right,Vector3(.42,0,0),Vector3(.27,.45,.35),main,8,.1,.55,.4,false)
 if kind=="MemoryKeeper":
  var crown=mount(actor,"Head",Vector3(0,.23,.02))
  CompanionDesign.band(crown,Vector3.ZERO,.22,.03,accent)
  for j in 5:CompanionDesign.gem(crown,Vector3((j-2)*.07,.04+float(j%2)*.07,0),Vector3(.035,.07,.025),accent,.2)
 if kind=="GateChampion" or kind=="GateEngine":
  var rings=mount(actor,"Chest",Vector3(0,.05,-.29))
  CompanionDesign.band(rings,Vector3.ZERO,.19,.03,accent,Vector3(PI/2,0,0))
 if kind=="ReliquaryKeeper":
  var crown=mount(actor,"Head",Vector3(0,.25,.03))
  CompanionDesign.band(crown,Vector3.ZERO,.21,.042,accent)
  for j in 5:CompanionDesign.gem(crown,Vector3((j-2)*.075,.05,.015),Vector3(.033,.084,.027),accent,.12)
