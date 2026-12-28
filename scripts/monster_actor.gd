class_name MonsterActor
extends Node3D
## Small native articulated original monsters (spirits, arthropods, plants
## and the opening goblin). Parts have meaningful pivots; attack / reaction
## animation is visual only. Combat statistics remain in data and Combat.
var kind=""
var body:Node3D
var limbs:Array[Node3D]=[]
var appendages:Array[Node3D]=[]
var moving=false
var sprint=false
var battle=false
var locked_pose=false
var elapsed=0.
var action_time=0.
var action_length=.8
var action=""
var flying=false
var height_offset=0.
var color_=Color("578d81")
var accent=Color("ddc37c")
var dark=Color("314a47")
var retro_sprite:RetroActorSprite
func _init(id:String="GlassWisp"):kind=id

func joint(parent:Node3D,point:Vector3)->Node3D:
 var node=Node3D.new();parent.add_child(node);node.position=point
 return node

func _ready():
 body=Node3D.new();body.name="Body";add_child(body)
 set_meta("original_monster",kind)
 if kind in ["Goblin"]:goblin()
 elif kind in ["Mossling","VerdantWarden"]:plant(kind=="VerdantWarden")
 elif kind in ["Scarab","TideCrawler"]:arthropod(kind=="TideCrawler")
 elif kind=="Bristleback":boar()
 elif kind=="Thorncat":thorncat()
 elif kind=="MireLeech":leech()
 else:spirit()
 retro_sprite=RetroActorSprite.new();add_child(retro_sprite);retro_sprite.use_creature(kind)
 body.hide()
func goblin():
 color_=Color("759657");dark=Color("405f45")
 CreatureSculpt.loft(body,[[Vector3(0,.39,.03),.20,.15],[Vector3(0,.61,.02),.25,.18],[Vector3(0,.82,.025),.20,.15],[Vector3(0,.98,.03),.13,.11]],Color("73553d"))
 CreatureSculpt.form(body,Vector3(0,.60,-.135),Vector3(.31,.27,.07),Color("a98252"))
 GearForge.plate(body,[[-.21,.48],[-.20,.57],[.20,.57],[.21,.48]],.045,CreatureSculpt.clay(Color("4b3730")),CreatureSculpt.clay(Color("b49a66")),.16,-.16)
 CreatureSculpt.form(body,Vector3(0,1.09,-.02),Vector3(.56,.49,.45),color_,14,.06)
 CreatureSculpt.form(body,Vector3(0,1.055,-.225),Vector3(.25,.14,.18),Color("8bac60"))
 CreatureSculpt.form(body,Vector3(0,1.155,-.25),Vector3(.12,.12,.14),color_)
 CreatureSculpt.eyes(body,Vector3(0,1.19,-.235),.125,.075,Color("d7a34b"),true)
 for side in [-1,1]:
  CreatureSculpt.branch(body,Vector3(side*.22,1.13,0),Vector3(side*.43,1.30,.065),.105,.005,color_,Vector3(side*.045,.025,.02))
  CreatureSculpt.branch(body,Vector3(side*.07,1.02,-.29),Vector3(side*.10,1.09,-.315),.024,.007,Color("efe3be"))
  var arm=joint(body,Vector3(side*.22,.88,.02));limbs.append(arm)
  CreatureSculpt.branch(arm,Vector3.ZERO,Vector3(side*.09,-.29,0),.082,.061,color_,Vector3(side*.025,0,.02))
  CreatureSculpt.form(arm,Vector3(side*.09,-.32,-.015),Vector3(.15,.14,.15),Color("63844c"))
  if side>0:
   CreatureSculpt.branch(arm,Vector3(.09,-.33,0),Vector3(.10,-.32,-.46),.034,.075,Color("624638"))
   CreatureSculpt.form(arm,Vector3(.10,-.30,-.41),Vector3(.16,.18,.27),Color("7f6e51"),8,.08,.0,.9,false)
  var leg=joint(body,Vector3(side*.13,.42,.03));limbs.append(leg)
  CreatureSculpt.branch(leg,Vector3.ZERO,Vector3(side*.02,-.30,.01),.10,.074,Color("536a42"))
  CreatureSculpt.form(leg,Vector3(side*.02,-.34,-.045),Vector3(.19,.13,.28),Color("493e30"))

func plant(boss:bool):
 var k=2.0 if boss else .84
 body.scale=Vector3.ONE*k
 color_=Color("54744e");dark=Color("604b36")
 CreatureSculpt.loft(body,[[Vector3(0,.20,0),.29,.25],[Vector3(0,.54,0),.44,.32],[Vector3(0,.99,0),.38,.30],[Vector3(0,1.28,.02),.22,.22]],dark,10,.13,0.,.95,false)
 CreatureSculpt.form(body,Vector3(0,.94,-.23),Vector3(.58,.64,.19),Color("8e9c62"),12,.09)
 if boss:
  # Glowing inset wooden face, carved brow, distinct ancient guardian.
  for side in [-1,1]:
   GearForge.plate(body,[[side*.042,1.09],[side*.20,1.16],[side*.24,1.11],[side*.17,1.04],[side*.06,1.02]],.04,CreatureSculpt.clay(Color("d2c47c"),.15,.54,.2),CreatureSculpt.clay(dark),.19,-.35)
   CreatureSculpt.branch(body,Vector3(side*.06,1.17,-.35),Vector3(side*.25,1.20,-.33),.035,.025,dark)
  for j in 4:
   CreatureSculpt.branch(body,Vector3(-.23+j*.14,.32,-.24),Vector3(-.22+j*.14,.79,-.30),.022,.016,Color("91a66d"),Vector3(sin(j)*.04,.02,0),false)
 else:CreatureSculpt.eyes(body,Vector3(0,1.07,-.36),.133,.088,Color("d4ba58"))
 for side in [-1,1]:
  var arm=joint(body,Vector3(side*.34,.97,0));limbs.append(arm)
  CreatureSculpt.branch(arm,Vector3.ZERO,Vector3(side*.28,-.46,.01),.13,.07,dark,Vector3(side*.07,0,.04),false)
  for i in 3:
   CreatureSculpt.branch(arm,Vector3(side*.23,-.31,-.025),Vector3(side*(.22+i*.06),-.56,-.03-i*.04),.048,.008,Color("829154"),Vector3(side*.07,0,0))
  var leg=joint(body,Vector3(side*.22,.31,0));limbs.append(leg)
  CreatureSculpt.branch(leg,Vector3.ZERO,Vector3(side*.08,-.25,-.07),.16,.10,dark,Vector3(side*.06,-.01,0),false)
  CreatureSculpt.form(leg,Vector3(side*.08,-.24,-.13),Vector3(.27,.16,.38),dark,9,.12,0.,.95,false)
  var top=joint(body,Vector3(side*.15,1.22,.03))
  appendages.append(top)
  for i in 4:
   var tip=Vector3(side*(.17+i*.07),.21+i*.07,.08+i*.028)
   CreatureSculpt.branch(top,Vector3.ZERO,tip,.07-i*.01,.005,Color("67533a"),Vector3(side*.04,.04,0))
   CompanionDesign.plume(top,tip*.8,tip+Vector3(side*.10,.17,.03),.095,.025,Vector3(0,.04,.02),Color("527949"),Color("a3ba63"))
  if boss:
   var horn=joint(body,Vector3(side*.17,1.20,.05))
   CreatureSculpt.branch(horn,Vector3.ZERO,Vector3(side*.39,.54,.06),.09,.015,dark,Vector3(side*.08,.08,0),false)
   for i in 3:
    CreatureSculpt.branch(horn,Vector3(side*(.16+i*.08),.22+i*.09,.025),Vector3(side*(.26+i*.11),.31+i*.14,-.03),.045,.006,dark)
    CompanionDesign.gem(horn,Vector3(side*(.20+i*.08),.19+i*.10,.02),Vector3(.036,.075,.035),Color("d5b66c"),.10)
 for i in 5:
  var a=i*TAU/5
  CompanionDesign.plume(body,Vector3(cos(a)*.13,1.18,sin(a)*.13),Vector3(cos(a)*.4,1.44+(i%2)*.1,sin(a)*.35),.13,.045,Vector3(0,.08,0),Color("597d4e"),Color("a9bf62"))
 if boss:CompanionDesign.gem(body,Vector3(0,.71,-.34),Vector3(.105,.145,.08),Color("d1c47b"),.25)

func arthropod(crab:bool):
 color_=Color("496b83") if crab else Color("387b64")
 dark=Color("283b47") if crab else Color("5b4f37")
 accent=Color("90c7db") if crab else Color("dbb46b")
 var width=.76 if crab else .59
 CreatureSculpt.loft(body,[[Vector3(0,.21,0),width*.60,.47],[Vector3(0,.39,0),width,.65],[Vector3(0,.65,.04),width*.87,.59],[Vector3(0,.77,.10),width*.44,.40]],color_,12,.07,.18,.52,false)
 CreatureSculpt.form(body,Vector3(0,.39,-.57),Vector3(.53,.32,.45),dark,12,.06,.16,.55)
 CreatureSculpt.eyes(body,Vector3(0,.48,-.78),.145,.078,accent,true)
 # Two overlapping chitin ridges on each flank.
 for sign_ in [-1,1]:
  for j in 3:
   var shell=CreatureSculpt.form(body,Vector3(sign_*(width*.42+j*.055),.61-j*.075,.04+j*.12),Vector3(width*.83,.17,.55),color_.lightened(.07*j),10,.06,.18,.46,false)
   shell.rotation.z=sign_*.28
  for j in 3:
   var leg=joint(body,Vector3(sign_*width*.78,.32,-.34+j*.36));limbs.append(leg)
   CreatureSculpt.branch(leg,Vector3.ZERO,Vector3(sign_*.31,.07,.05),.075,.059,dark)
   CreatureSculpt.branch(leg,Vector3(sign_*.31,.07,.05),Vector3(sign_*.51,-.32,.10),.059,.018,dark,Vector3(sign_*.08,.02,0))
  var claw=joint(body,Vector3(sign_*.34,.35,-.55));appendages.append(claw)
  CreatureSculpt.branch(claw,Vector3.ZERO,Vector3(sign_*.23,-.03,-.30),.065,.096,dark)
  var claw_size=.41 if crab else .24
  CreatureSculpt.form(claw,Vector3(sign_*.23,0,-.36),Vector3(claw_size,.19,claw_size*.9),color_,10,.05,.15,.52,false)
  for i in [-1,1]:
   CreatureSculpt.branch(claw,Vector3(sign_*.23+i*.055,0,-.43),Vector3(sign_*.23+i*.125,.01,-.60),.095 if crab else .052,.006,color_,Vector3(i*.045,0,-.04))
 if not crab:
  for j in range(1,5):
   CompanionDesign.gem(body,Vector3(0,.72-j*.005,.34-j*.13),Vector3(.035,.04,.035),accent,0.)

func boar():
 color_=Color("87644c");dark=Color("453c37")
 CreatureSculpt.form(body,Vector3(0,.67,.10),Vector3(.80,.86,1.32),color_,14,.05)
 CreatureSculpt.form(body,Vector3(0,.59,-.57),Vector3(.54,.55,.56),Color("a07857"))
 CreatureSculpt.form(body,Vector3(0,.52,-.87),Vector3(.35,.28,.25),Color("b9987b"))
 CreatureSculpt.eyes(body,Vector3(0,.73,-.75),.13,.062,Color("ba9a4e"),true)
 for side in [-1,1]:
  CreatureSculpt.branch(body,Vector3(side*.18,.69,-.42),Vector3(side*.32,1.05,-.36),.105,.009,dark)
  CreatureSculpt.branch(body,Vector3(side*.16,.43,-.80),Vector3(side*.28,.69,-.93),.068,.008,Color("e6d6ad"),Vector3(side*.08,-.025,-.05))
  for z in [-.36,.48]:
   var leg=joint(body,Vector3(side*.27,.43,z));limbs.append(leg)
   CreatureSculpt.branch(leg,Vector3.ZERO,Vector3(0,-.35,0),.105,.085,color_)
   CreatureSculpt.form(leg,Vector3(0,-.35,-.03),Vector3(.18,.14,.23),dark,9,.05)
 for i in 8:
  CompanionDesign.plume(body,Vector3(0,.99,.50-i*.11),Vector3(0,1.20+.05*sin(i),.65-i*.11),.08,.04,Vector3(0,.03,.025),dark,Color("ad8261"))

func thorncat():
 color_=Color("8c9457");dark=Color("465b43");accent=Color("ccba72")
 CreatureSculpt.form(body,Vector3(0,.70,.07),Vector3(.63,.63,1.34),color_,16,.05)
 CreatureSculpt.form(body,Vector3(0,.76,-.40),Vector3(.72,.72,.63),dark.lightened(.20),14,.06)
 CreatureSculpt.form(body,Vector3(0,.88,-.68),Vector3(.53,.43,.50),color_,16,.035)
 CreatureSculpt.form(body,Vector3(0,.75,-.90),Vector3(.30,.20,.22),Color("c6b889"),12,.03)
 CreatureSculpt.eyes(body,Vector3(0,.92,-.91),.14,.074,Color("dce99e"),true)
 CreatureSculpt.form(body,Vector3(0,.82,-1.025),Vector3(.075,.05,.035),Color("41473a"),10,.01)
 for side in [-1,1]:
  CreatureSculpt.branch(body,Vector3(side*.18,1.01,-.65),Vector3(side*.26,1.25,-.59),.105,.009,dark,Vector3(side*.05,.05,0))
  for i in 3:
   CompanionDesign.plume(body,Vector3(side*.18,.96-i*.08,-.43),Vector3(side*.42,.86-i*.10,-.22),.10,.031,Vector3(side*.04,.07,0),dark,Color("b5bd70"))
  for z in [-.40,.52]:
   var leg=joint(body,Vector3(side*.23,.52,z));limbs.append(leg)
   CreatureSculpt.branch(leg,Vector3.ZERO,Vector3(side*.01,-.40,-.035),.12,.086,color_,Vector3(side*.025,.02,0))
   CreatureSculpt.form(leg,Vector3(side*.01,-.43,-.09),Vector3(.23,.17,.29),dark.lightened(.15),12,.04)
   for j in [-1,0,1]:CreatureSculpt.branch(leg,Vector3(side*.01+j*.05,-.43,-.17),Vector3(side*.01+j*.055,-.47,-.26),.024,.003,accent)
 var tail=joint(body,Vector3(0,.76,.62));appendages.append(tail)
 CreatureSculpt.branch(tail,Vector3.ZERO,Vector3(0,.11,.65),.10,.075,dark,Vector3(0,.10,.04))
 CreatureSculpt.branch(tail,Vector3(0,.11,.65),Vector3(.18,.32,1.04),.075,.025,color_,Vector3(.09,.12,.06))
 CompanionDesign.plume(tail,Vector3(.16,.30,.94),Vector3(.34,.47,1.13),.086,.036,Vector3(.04,.05,.02),dark,accent)

func leech():
 color_=Color("435e61")
 for i in range(7):
  var segment=joint(body,Vector3(0,.21+(6-i)*.026,-.68+i*.20))
  appendages.append(segment)
  CreatureSculpt.form(segment,Vector3.ZERO,Vector3(.46-i*.039,.44-i*.033,.33),color_.lightened(i*.035),12,.08)
 CreatureSculpt.form(body,Vector3(0,.37,-.79),Vector3(.43,.37,.32),Color("70867a"))
 CreatureSculpt.eyes(body,Vector3(0,.47,-.915),.10,.06,Color("e5b06b"),true)
 for side in [-1,1]:CreatureSculpt.branch(body,Vector3(side*.18,.24,-.85),Vector3(side*.29,.5,-.92),.055,.005,Color("d6c9a6"))

func spirit():
 flying=true
 var boss=kind=="OathboundSpecter"
 var scale_=1.72 if boss else 1.0
 body.scale=Vector3.ONE*scale_
 var variant="prism"
 match kind:
  "BogWisp":color_=Color("428b83");accent=Color("8df2b0");dark=Color("3e6352");variant="lantern"
  "CanopyWisp":color_=Color("47896a");accent=Color("dbc870");dark=Color("2f6954");variant="seed"
  "Frostling":color_=Color("679bbb");accent=Color("d3f6f8");dark=Color("45658b");variant="ice"
  "LightningWisp":color_=Color("b69644");accent=Color("fff0a1");dark=Color("526c8b");variant="bolt"
  "MemoryEcho":color_=Color("777f9c");accent=Color("e1d2b2");dark=Color("50576e");variant="echo"
  "GlyphWisp":color_=Color("8073ac");accent=Color("d9dcff");dark=Color("4c4d78");variant="glyph"
  "AshFiend":color_=Color("9e4f46");accent=Color("f4ac65");dark=Color("4f3b4c");variant="fiend"
  "OathEcho":color_=Color("877e9d");accent=Color("f0d8c6");dark=Color("504665");variant="echo"
  "OathboundSpecter":color_=Color("5b567e");accent=Color("d6b8ed");dark=Color("39374e");variant="specter"
  "GateRaider":color_=Color("565674");accent=Color("c19cde");dark=Color("33354a");variant="fiend"
  "TetherGuard":color_=Color("61566b");accent=Color("eeab8c");dark=Color("433642");variant="glyph"
  "AshHerald":color_=Color("76514e");accent=Color("f3b874");dark=Color("463647");variant="lantern"
  _:color_=Color("579eaa");accent=Color("afe5da");dark=Color("7d704b")
 height_offset=.78 if not boss else .95
 # Hovering animated stylized mask, shaped body, expression and distinct
 # elemental silhouette. Not a repainted land-animal template.
 var size_=Vector3(.64,.62,.46)
 if variant=="prism" or variant=="ice" or variant=="glyph":
  CreatureSculpt.loft(body,[[Vector3(0,-.46,0),.025,.03],[Vector3(0,-.22,0),.28,.24],[Vector3(0,.11,0),.36,.25],[Vector3(0,.35,0),.19,.16],[Vector3(0,.45,0),.008,.009]],color_,8,.04,.22,.38,false)
 elif variant=="echo" or variant=="specter":
  CreatureSculpt.loft(body,[[Vector3(.10,-.49,.02),.008,.01],[Vector3(-.06,-.22,.02),.34,.17],[Vector3(0,.01,.03),.30,.25],[Vector3(0,.30,.02),.34,.23],[Vector3(0,.40,.04),.09,.07]],dark,12,.10,.08,.72)
 elif variant=="seed":
  CreatureSculpt.loft(body,[[Vector3(0,-.35,0),.09,.07],[Vector3(0,-.10,0),.33,.25],[Vector3(0,.17,0),.25,.23],[Vector3(0,.35,0),.04,.05]],color_,12,.09)
 else:CreatureSculpt.form(body,Vector3.ZERO,size_,color_,12,.065)
 CreatureSculpt.form(body,Vector3(0,.04,-.23),Vector3(.42,.31,.12),dark,10,.04,.08,.67)
 CreatureSculpt.eyes(body,Vector3(0,.085,-.30),.104,.061,accent,variant in ["fiend","specter"])
 match variant:
  "prism","ice":
   for j in 5:
    var a=j*TAU/5
    var shard=joint(body,Vector3(sin(a)*.42,.08+sin(a*2)*.15,cos(a)*.22))
    appendages.append(shard)
    CompanionDesign.gem(shard,Vector3.ZERO,Vector3(.095,.23+float(j%2)*.09,.085),accent,.20)
  "lantern":
   CompanionDesign.band(body,Vector3(0,.31,0),.28,.038,dark)
   for side in [-1,1]:
    var wing=joint(body,Vector3(side*.28,.12,0));appendages.append(wing)
    CompanionDesign.plume(wing,Vector3.ZERO,Vector3(side*.30,.29,.02),.13,.045,Vector3(0,.15,.04),color_,accent)
   CompanionDesign.gem(body,Vector3(0,-.32,0),Vector3(.12,.14,.12),accent,.4)
  "seed":
   for j in 5:
    var a=j*TAU/5
    var leaf=joint(body,Vector3(cos(a)*.22,.20,sin(a)*.22));appendages.append(leaf)
    CompanionDesign.plume(leaf,Vector3.ZERO,Vector3(cos(a)*.39,.44,sin(a)*.39),.15,.025,Vector3(0,.08,0),dark,accent)
  "bolt","glyph":
   for side in [-1,1]:
    var spark=joint(body,Vector3(side*.30,.1,.02));appendages.append(spark)
    GearForge.plate(spark,[[0,.22],[side*.28,.09],[side*.12,-.06],[side*.36,-.18],[side*.05,-.30],[side*.10,-.10],[-side*.065,-.02]],.055,CreatureSculpt.clay(accent,.3,.4,.2),CreatureSculpt.clay(color_,.4),.15)
   CompanionDesign.band(body,Vector3(0,-.18,0),.37,.027,color_.lightened(.1),Vector3(0,0,.33))
  "fiend":
   for side in [-1,1]:
    CreatureSculpt.branch(body,Vector3(side*.18,.22,0),Vector3(side*.36,.47,.11),.095,.008,dark,Vector3(side*.07,.07,0))
    var flame=joint(body,Vector3(side*.26,-.12,.01));appendages.append(flame)
    CompanionDesign.plume(flame,Vector3.ZERO,Vector3(side*.28,-.29,.10),.14,.065,Vector3(side*.04,.15,.02),color_,accent)
  "echo","specter":
   for side in [-1,1]:
    var sleeve=joint(body,Vector3(side*.25,-.02,.04));appendages.append(sleeve)
    CompanionDesign.plume(sleeve,Vector3.ZERO,Vector3(side*.36,-.32,.09),.16,.055,Vector3(side*.065,.06,0),color_,accent)
   CompanionDesign.band(body,Vector3(0,.34,.02),.32,.028,accent,Vector3(0,0,.15))
   if boss:
    for j in 5:CompanionDesign.gem(body,Vector3((j-2)*.115,.36+sin(j*.8)*.13,.035),Vector3(.05,.11,.035),accent,.2)
 CompanionDesign.gem(body,Vector3(0,-.09,-.302),Vector3(.055,.07,.028),accent,.23)

func motion(moving_:bool,sprint_:bool=false):
 moving=moving_;sprint=sprint_
 if is_instance_valid(retro_sprite):retro_sprite.locomotion(moving_,sprint_)
func play_action(label:String)->float:
 action=label;action_time=0.;action_length=.85 if label!="Defeat" else 1.15
 if label=="Defeat":locked_pose=true
 if is_instance_valid(retro_sprite):retro_sprite.start_action(label,action_length/(UserSettings.battle_speed if battle else 1.0))
 return action_length
func play_reaction():
 if locked_pose:return
 action="Hit";action_time=0.;action_length=.40
 if is_instance_valid(retro_sprite):retro_sprite.react(action_length/(UserSettings.battle_speed if battle else 1.0))
func _process(delta:float):
 elapsed+=delta
 var rate=UserSettings.battle_speed if battle else 1.
 var attack_phase=0.0
 if not action.is_empty():
  action_time=minf(action_length,action_time+delta*rate)
  attack_phase=sin(action_time/action_length*PI)
  if action_time>=action_length and not locked_pose:action=""
 if locked_pose:
  body.rotation.z=lerpf(body.rotation.z,1.0,delta*4.)
  body.position.y=lerpf(body.position.y,0.,delta*4.)
  return
 var stride=elapsed*(10. if sprint else 6.)
 body.position.y=height_offset+(sin(elapsed*2.6)*.08 if flying else absf(sin(stride))*.045 if moving else sin(elapsed*2.)*.016)
 body.rotation.x=-attack_phase*.27 if action!="Hit" else attack_phase*.21
 body.rotation.z=sin(elapsed*2.)*.035+(attack_phase*.18 if action=="Hit" else 0.)
 for i in limbs.size():
  var limb=limbs[i]
  var swing=sin(stride+i*PI)*(.32 if moving else .035)
  limb.rotation.x=swing+(attack_phase*.55 if i%2==0 and not action.is_empty() else 0.)
 for i in appendages.size():
  appendages[i].rotation.z=sin(elapsed*3.+i)*.18+attack_phase*.19
