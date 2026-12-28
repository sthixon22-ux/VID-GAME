class_name MarshArt
extends RefCounted
static func atmosphere(root:Node3D,interior:bool=false):
 RetroWorld.soften_environment(root)
static func npc(root:Node3D,pos:Vector3,label:String,class_:String,sex:String,demonic:bool=false):
 var actor=load("res://scripts/hero_visual.gd").new({"Chest":"Leather Vest","Weapon":"None","Shield":"None"},{"class":class_,"sex":sex})
 NarrativeArt.bind_speaker(actor,label,RegionalArt.region_of(root))
 root.add_child(actor)
 actor.position=pos
 actor.rotation.y=PI
 if demonic:decorate_demon(actor)
 Art.sign_(root,pos+Vector3(0,2.5,0),label+" [E]")
static func decorate_demon(actor:Node3D):
 if actor is HeroVisual:
  actor.set_meta("demon_horns",true)
  if actor.is_node_ready():HeroWardrobeDesign.demon_head(actor)
static func lantern(root:Node3D,pos:Vector3,label:String=""):
 RetroWorld.sprite(root,"lantern",pos,.59)
 if label!="":Art.sign_(root,pos+Vector3(0,2.4,0),label)
static func settlement(root:Node3D):
 npc(root,Vector3(-3.5,0,0),"Messenger Elian","Ranger","Male")
 # Market awnings, stock tables, ferry landing and gathered civic square.
 for z in [-1.0,-15.0,5.0,-21.0]:
  for x in [-3.4,3.4]:lantern(root,Vector3(x,0,z))
 Art.sign_(root,Vector3(0,3,4),"REEDCROSS\nRoyal relief camp · Inn north\nRiver road north · caravan road east")
 for i in 8:
  Art.box(root,Vector3(20+i*.55,.15,-22),Vector3(.5,.25,4),Color("867150"))
 Art.sign_(root,Vector3(23,2.7,-22),"Ferry warehouse · high water")
 for i in 4:
  Art.box(root,Vector3(10+i*.8,.35,-2),Vector3(.7,.7,.7),Color("a28b60"))
static func survey_stone(root:Node3D,point:Vector3):
 # The engraved stone and blue survey flame are offset from the player's
 # approach point so interacting with the reading does not sink into mesh.
 var p=point+Vector3(-.68,0,0)
 RetroWorld.sprite(root,"survey",p,1.03)
 Art.sign_(root,p+Vector3(0,2.2,0),"Blue survey stone")
static func ferry_remnant(root:Node3D,p:Vector3,covered:bool):
 var wood=Color("8e7552")
 for i in 4:
  var board=Art.box(root,p+Vector3(-.8+i*.42,.13,0),Vector3(.39,.2,2.15),wood)
  board.material_override=Art.surface(wood,"wood",2)
 for x in [-.8,.8]:
  for z in [-.9,.9]:
   Art.box(root,p+Vector3(x,.55,z),Vector3(.16,1.10,.16),wood.darkened(.15))
 if covered:
  for x in [-.8,.8]:
   Art.box(root,p+Vector3(x,1.9,-.9),Vector3(.15,2.7,.15),wood)
  Art.box(root,p+Vector3(0,2.8,-.65),Vector3(2.2,.14,.95),Color("819361"))
static func ambience(root:Node):
 var player=AudioStreamPlayer.new()
 player.stream=load("res://assets/audio/mirefen_ambience.wav")
 root.add_child(player)
 player.volume_db=UserSettings.effects_db-10
 player.finished.connect(player.play)
 var apply=func():
  if not is_instance_valid(player):return
  player.volume_db=UserSettings.effects_db-10
  player.stream_paused=UserSettings.muted
 UserSettings.changed.connect(apply)
 player.tree_exiting.connect(func():
  if UserSettings.changed.is_connected(apply):UserSettings.changed.disconnect(apply),CONNECT_ONE_SHOT)
 player.stream_paused=UserSettings.muted
 if DisplayServer.get_name()!="headless":player.play()
