extends Node3D
var follower=CompanionFollow.new()
var mount=MountTravel.new()
var treasures:TreasureField
@export var river_area:=false
const RELIQUARY_GATE=MirefenLayout.RELIQUARY_GATE
const SLUICE_LEVER=MirefenLayout.SLUICE_LEVER
const RIVER_GATE=MirefenLayout.RIVER_GATE
const RIVER_RETURN=MirefenLayout.RIVER_RETURN
const RETURN_GATE:=Vector3(0,0,8)
const SAHIR_GATE:=Vector3(16,0,-16)
const SHOP_POS:=Vector3(-5,0,-8)
const ARMOR_POS:=Vector3(5,0,-8)
const INN_POS:=Vector3(0,0,-11)
const ENCOUNTER_POS=MirefenLayout.ENCOUNTERS
const ROYAL:=Vector3(-2,0,1)
const IONA:=Vector3(0,0,-16)
const SELLA:=Vector3(-3,0,-11)
const JORY:=Vector3(3,0,-15)
const SURVEYS=MirefenLayout.SURVEYS
const REEDS=MirefenLayout.REEDS
const SPECIES:=["mire_leech","bog_wisp","reed_stalker","reed_stalker","reed_stalker"]
var region_id="mirefen"
var auto_panel:AutoBattlePanel
var pending_index:=0
var reeds:Array[Node3D]=[]
var hero:Node3D
var companion:Node3D
var camera:ExplorationCamera
var hud:ExplorationHUD
var dialogue:Dialogue
var options:OptionsPanel
var menu:VBoxContainer
var message:="Reedcross — the royal relief camp"
var yaw:=0.0
var pitch:=-0.45
var active_enemies:Array[Node3D]=[]
var grace:=2.0
var clock:=0.0
var portcullis:Node3D
var lever_handle:Node3D
var transitioning:=false
func _ready()->void:
 MirefenRules.campaign(State.hero)
 # Both scenes retain Mirefen's regional architecture and battle palette.
 Art.environment_(self)
 # Replace the stock lawn rather than layering almost coplanar meshes.
 var stock_ground=get_child(get_child_count()-1)
 if stock_ground is MeshInstance3D:
  remove_child(stock_ground);stock_ground.queue_free()
 MarshArt.atmosphere(self)
 if river_area:
  _build_river()
  message="Mirefen River — cross the old ferry bridges to the survey stones."
 else:_build_town()
 State.hero.journey.region=current_region()
 hero=Art.actor("Hero",State.hero.equipment)
 add_child(hero)
 hero.position=State.return_position
 if not walkable(hero.position):hero.position=MirefenLayout.safe_river_position(hero.position) if river_area else Vector3(0,0,4)
 companion=CompanionVisual.build(State.hero.companion.current)
 add_child(companion)
 if river_area:
  var registry:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
  for i in ENCOUNTER_POS.size():
   var mob=Art.actor(str(registry[SPECIES[i]].model))
   add_child(mob);mob.position=ENCOUNTER_POS[i]
   Art.sign_(mob,Vector3(0,2.8,0),str(registry[SPECIES[i]].name))
   active_enemies.append(mob)
 camera=ExplorationCamera.new();add_child(camera);camera.current=true
 hud=ExplorationHUD.new();add_child(hud)
 hud.map.routes=MirefenLayout.RIVER_ROUTES if river_area else MirefenLayout.TOWN_ROUTES
 if river_area:
  for pos in SURVEYS:hud.map.markers.append({"position":pos,"color":Color("7ad9d3")})
  for pos in [RIVER_RETURN,SLUICE_LEVER,RELIQUARY_GATE]:hud.map.markers.append({"position":pos,"color":Color("e8cf83")})
 else:
  hud.map.houses=MirefenLayout.HOUSES
  for pos in [ROYAL,IONA,SELLA,JORY,RETURN_GATE,RIVER_GATE,SAHIR_GATE]:hud.map.markers.append({"position":pos,"color":Color("e8cf83")})
 dialogue=Dialogue.new();add_child(dialogue)
 var extra:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/mirefen_dialogue.json"))
 dialogue.database.merge(extra,true)
 options=OptionsPanel.new();add_child(options)
 menu=UI.panel(self,Vector2(430,150),Vector2(430,350));menu.get_parent().get_parent().hide()
 auto_panel=AutoBattlePanel.new();add_child(auto_panel)
 auto_panel.fight_requested.connect(func():_normal_battle(pending_index))
 auto_panel.closed.connect(func():
  grace=3.0
  if auto_panel.defeated:get_tree().change_scene_to_file.call_deferred(State.travel_scene()))
 treasures=TreasureField.new(current_region());add_child(treasures)
 Sound.theme_("woodland")
 MarshArt.ambience(self)
func current_region()->String:return "mirefen_river" if river_area else "mirefen"

func _build_town():
 var stone=Color("9b9781")
 var grass=Color("80936e")
 var floor_mesh=Art.box(self,Vector3(0,-.11,-5),Vector3(56,.18,40),grass)
 floor_mesh.material_override=Art.surface(Color("9eaa83"),"grass",15)
 LandscapeEdge.mirefen(self,false)
 for path in MirefenLayout.TOWN_ROUTES:LandscapeEdge.trail(self,path,4.0,Art.surface(Color("beae82"),"dirt",2))
 for p in MirefenLayout.HOUSES:VillageArt.cottage(self,p)
 TownServices.signs(self,"mirefen")
 MarshArt.settlement(self)
 # Raised civic plaza and walkable covered market, rather than four
 # cottages strung along a corridor. All original services retain positions.
 var plaza=Art.box(self,Vector3(0,.015,-1),Vector3(13,.07,10),stone)
 plaza.material_override=Art.surface(Color("a8a58e"),"stone",3)
 for side in [-1,1]:
  var p=Vector3(side*25,0,0)
  for z in [-1.8,1.8]:
   Art.box(self,p+Vector3(0,1.35,z),Vector3(.20,2.7,.20),Color("6e5740"))
  var awning=Art.box(self,p+Vector3(0,2.65,0),Vector3(2.8,.16,4.1),Color("809da0") if side>0 else Color("b38357"))
  awning.material_override=Art.surface(Color("809da0") if side>0 else Color("b38357"),"fabric",3)
  Art.box(self,p+Vector3(0,.62,0),Vector3(1.5,1.24,3.2),Color("9e8052"))
  for k in 3:Art.box(self,p+Vector3(0,1.48,-1+k),Vector3(.65,.48,.65),Color("ac9268"))
 # Stone walls make the caravan road a real guarded portal.
 LandscapeEdge.road_gate(self,SAHIR_GATE,Color("8b826d"),Color("9f9971"))
 Art.sign_(self,SAHIR_GATE+Vector3(0,3.9,0),"Sahir caravan road")
 Art.sign_(self,RIVER_GATE+Vector3(0,3.9,0),"North sluice road · Mirefen River")
 Art.sign_(self,RETURN_GATE+Vector3(0,3.9,0),"Willowbrook road")
 for entry in [[ROYAL,"King Aldren","Paladin","Male"],[IONA,"Warden Iona","Druid","Female"],[SELLA,"Healer Sella","Healer","Female"],[JORY,"Ferryman Jory","Ranger","Male"]]:
  MarshArt.npc(self,entry[0],entry[1],entry[2],entry[3])
 for i in 4:
  Art.tree(self,Vector3(-26,0,-10+i*6),.75)
  Art.tree(self,Vector3(26,0,-10+i*6),.75)
 RegionalLandscape.cover(self,"mirefen",-27,27,-24,14,walkable,func(p):return absf(p.x)<10 or absf(p.z+17)<3 or absf(p.z)<3,350)

func _build_river():
 Art.box(self,Vector3(0,-.13,-29),Vector3(60,.22,78),Color("7d8b65")).material_override=Art.surface(Color("9baa82"),"grass",20)
 LandscapeEdge.mirefen(self,true)
 var water=ShaderMaterial.new();water.shader=load("res://assets/shaders/water.gdshader")
 water.set_shader_parameter("deep_color",Color("244b58"));water.set_shader_parameter("shallow_color",Color("719ca3"))
 for channel in MirefenLayout.WATER:
  Art.box(self,Vector3(channel.get_center().x,.025,channel.get_center().y),Vector3(channel.size.x,.045,channel.size.y),Color.WHITE).material_override=water
  for bank in [channel.position.y,channel.end.y]:
   Art.box(self,Vector3(0,.015,bank+(-.38 if bank==channel.position.y else .38)),Vector3(channel.size.x,.07,.42),Color("8d9372"))
   for x in range(-28,29,3):
    if MirefenLayout.river_walkable(Vector3(x,0,bank)):
     continue # no reeds across bridge decks
    for k in 3:
     var stem=Vector3(x+k*.24,.38,bank+.12 if bank==channel.position.y else bank-.12)
     Art.shape(self,stem,Vector3(.10,.76,.10),Color("788d62"),"cylinder")
     Art.shape(self,stem+Vector3(0,.42,0),Vector3(.17,.29,.17),Color("6f5b42"),"cylinder")
 for bridge in MirefenLayout.BRIDGES:
  var center=bridge.get_center()
  var deck=Art.box(self,Vector3(center.x,.055,center.y),Vector3(bridge.size.x,.14,bridge.size.y),Color("a58c61"))
  deck.material_override=Art.surface(Color("b39b72"),"wood",4)
  for z in range(int(bridge.position.y),int(bridge.end.y),2):
   Art.box(self,Vector3(center.x,.137,z),Vector3(bridge.size.x,.025,.07),Color("6f5b46"))
   for x in [bridge.position.x+.07,bridge.end.x-.07]:
    Art.box(self,Vector3(x,.45,z+.5),Vector3(.15,.9,.15),Color("65513d"))
  for x in [bridge.position.x+.07,bridge.end.x-.07]:
   Art.box(self,Vector3(x,.84,center.y),Vector3(.13,.13,bridge.size.y),Color("765b44"))
  for z in [bridge.position.y,bridge.end.y]:
   Art.box(self,Vector3(center.x,.035,z),Vector3(bridge.size.x,.10,.7),Color("9e8b66"))
 # Meandering, branching paths across the three broad land islands.
 for path in MirefenLayout.RIVER_ROUTES:
  # Stone dust strips are laid along dry bank segments only; no grass ribbon
  # spans open water or hides wooden bridge decking.
  for i in range(path.size()-1):
   var a:Vector3=path[i];var b:Vector3=path[i+1]
   if _same_dry_bank(a,b):LandscapeEdge.trail(self,[a,b],2.4,Art.surface(Color("b4aa7f"),"dirt",2))
 for p in SURVEYS:MarshArt.survey_stone(self,p)
 for i in REEDS.size():
  var clump=Node3D.new();add_child(clump);clump.position=REEDS[i]
  for n in 5:
   var sprig=Art.shape(clump,Vector3((n-2)*.13,.55,0),Vector3(.11,1.1,.11),Color("b8cfa7"),"cone")
   sprig.rotation.z=(n-2)*.12
  reeds.append(clump)
 # Frames on the actual terrain, not a map-wide scatter of decorations.
 for p in [Vector3(-26,0,-7),Vector3(27,0,-10),Vector3(-27,0,-34),Vector3(27,0,-33),Vector3(-27,0,-60),Vector3(24,0,-58)]:
  Art.tree(self,p,.9)
 for p in [Vector3(-26,0,-14),Vector3(24,0,-40),Vector3(-24,0,-56),Vector3(24,0,-54)]:
  RegionalLandscape.organic_rock(self,p,Vector3(1.2,.9,1.1),Color("738078"),"wetland")
 # Two actual old-ferry remnants mark the optional cache sites.
 MarshArt.ferry_remnant(self,Vector3(-2.6,0,-29),false)
 MarshArt.ferry_remnant(self,Vector3(13.6,0,-39),true)
 Art.sign_(self,RIVER_RETURN+Vector3(0,3.9,0),"Reedcross · town road")
 _build_reliquary_gate()
 RegionalLandscape.cover(self,"mirefen",-29,29,-67,9,walkable,func(p):return _near_reserved(p),700)

func _same_dry_bank(a:Vector3,b:Vector3)->bool:
 for river in MirefenLayout.WATER:
  if (a.z<river.position.y and b.z>river.position.y) or (b.z<river.position.y and a.z>river.position.y):return false
  if a.z>=river.position.y and a.z<=river.end.y:return false
  if b.z>=river.position.y and b.z<=river.end.y:return false
 return true
func _near_reserved(p:Vector3)->bool:
 for v in SURVEYS+REEDS+ENCOUNTER_POS+[RIVER_RETURN,RELIQUARY_GATE,SLUICE_LEVER]:
  if p.distance_to(v)<2.8:return true
 for bridge in MirefenLayout.BRIDGES:
  if bridge.grow(1.0).has_point(Vector2(p.x,p.z)):return true
 return false

func _build_reliquary_gate():
 var wall=Color("717d76")
 var trim=Color("a8aa8f")
 var arch=Vector3(3,0,-64)
 # Broad retaining stone wall embedded in the bluff. The portcullis is
 # a separate moving object. The player approaches its face from the south.
 for side in [-1,1]:
  var p=arch+Vector3(side*4.7,1.8,-.18)
  Art.box(self,p,Vector3(5.0,3.6,1.3),wall).material_override=Art.surface(wall,"stone",2)
  RegionalArt.column(self,arch+Vector3(side*2.25,0,.45),4.6,.48,trim,wall)
 Art.box(self,arch+Vector3(0,4.45,-.2),Vector3(5.4,.75,1.4),wall).material_override=Art.surface(wall,"stone",3)
 Art.box(self,arch+Vector3(0,2,-.8),Vector3(4.2,4,.25),Color("2a3f42"))
 var landing=Art.box(self,Vector3(3,.035,-62),Vector3(7,.10,4),trim)
 landing.material_override=Art.surface(trim,"stone",3)
 portcullis=Node3D.new();add_child(portcullis);portcullis.position=arch
 for x in range(-4,5):
  Art.box(portcullis,Vector3(x*.45,1.85,.3),Vector3(.16,3.7,.18),Color("555e57"))
 for h in [.3,1.9,3.5]:
  Art.box(portcullis,Vector3(0,h,.35),Vector3(3.8,.18,.23),Color("6c7465"))
 Art.box(self,SLUICE_LEVER+Vector3(0,.45,0),Vector3(.75,.9,.65),wall)
 lever_handle=Node3D.new();add_child(lever_handle);lever_handle.position=SLUICE_LEVER+Vector3(0,.95,0)
 Art.box(lever_handle,Vector3(0,.48,0),Vector3(.14,.96,.14),Color("7d5b38"))
 Art.shape(lever_handle,Vector3(0,.99,0),Vector3(.35,.25,.35),Color("bca46e"))
 Art.sign_(self,arch+Vector3(0,5.05,.6),"Sunken Reliquary")
 MarshArt.lantern(self,Vector3(.5,0,-61),"")
 MarshArt.lantern(self,Vector3(9,0,-61),"")
 _sync_gate(false)
func _sync_gate(animated:bool):
 if not is_instance_valid(portcullis):return
 var opened=bool(MirefenRules.campaign(State.hero).entrance_open)
 var target=4.4 if opened else 0.0
 if animated:create_tween().tween_property(portcullis,"position:y",target,.9)
 else:portcullis.position.y=target
 lever_handle.rotation.z=-.55 if opened else .55
func _input(event:InputEvent)->void:
 if not event is InputEventKey or not event.pressed or event.echo:return
 if event.keycode==KEY_ESCAPE and menu.get_parent().get_parent().visible:
  menu.get_parent().get_parent().hide();get_viewport().set_input_as_handled()
func _unhandled_input(event:InputEvent)->void:
 if dialogue.active or options.active or auto_panel.active or transitioning:return
 if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
  yaw-=event.relative.x*.005*UserSettings.camera_sensitivity
  pitch=clampf(pitch-event.relative.y*.004*UserSettings.camera_sensitivity,-1.1,-.15)
 if not event is InputEventKey or not event.pressed or event.echo:return
 match event.keycode:
  KEY_E:interact()
  KEY_M:
   if not menu.get_parent().get_parent().visible:message=mount.toggle(hero,companion,walkable)
  KEY_TAB:_character("inventory")
  KEY_I:_character("equipment")
  KEY_K:_character("skills")
  KEY_C:_character("companions")
  KEY_J:_character("journal")
  KEY_F5:State.save_game()
  KEY_F9:
   State.load_game();get_tree().change_scene_to_file(State.travel_scene())
  KEY_ESCAPE:
   menu.get_parent().get_parent().visible=not menu.get_parent().get_parent().visible
   _refresh_menu()
func _process(delta:float)->void:
 if transitioning or (is_instance_valid(auto_panel) and auto_panel.defeated):return
 var free=not dialogue.active and not options.active and not menu.get_parent().get_parent().visible and not auto_panel.active
 if free:
  var orbit=CameraOrbit.step(yaw,pitch,delta);yaw=orbit.x;pitch=orbit.y
 clock+=delta;grace=maxf(0,grace-delta)
 var direction:=Vector3.ZERO
 var contact_from=hero.position
 if free:
  var input:=Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0,float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
  direction=input.rotated(Vector3.UP,yaw).normalized()
  var speed=(7.5 if Input.is_physical_key_pressed(KEY_SHIFT) else 4.3)*State.travel_multiplier()
  hero.position=ExplorationMotion.move(hero.position,direction*speed*delta,walkable)
  if direction.length()>0:hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-direction.x,-direction.z),minf(1,delta*12))
 if river_area:hero.position.y=MirefenLayout.bridge_height(hero.position)
 State.remember_position(hero.position)
 Art.animate(hero,clock,direction.length()>0)
 companion.visible=State.hero.companion.active
 if not mount.update(hero,companion,walkable,direction.length()>.01,Input.is_physical_key_pressed(KEY_SHIFT)):
  var moving=follower.follow(companion,hero,walkable,delta)
  if river_area:companion.position.y=MirefenLayout.bridge_height(companion.position)
  Art.animate(companion,clock,moving)
 camera.update_view(hero.position+Vector3.UP*(1.70 if mount.mounted else 1.2),Vector3(sin(yaw)*cos(pitch)*8,-sin(pitch)*8+.3,cos(yaw)*cos(pitch)*8),delta)
 for i in reeds.size():reeds[i].visible=not State.hero.campaign.reeds.has(i)
 for i in active_enemies.size():
  active_enemies[i].visible=Time.get_ticks_msec()>int(State.cleared_until.get(2000+i,0))
  if active_enemies[i].visible and free:FieldEncounter.track(active_enemies[i],hero.position)
  Art.animate(active_enemies[i],clock,false)
  if active_enemies[i].visible and hero.position.distance_to(active_enemies[i].position)<1.5 and grace<=0 and free:
   if State.hero.hp>0 and State.starter_ready():
    FieldEncounter.arm(hero,active_enemies[i],contact_from,SPECIES[i],2000+i);_battle(i);return
 hud.update_view(hero.position,MirefenRules.goal(State.hero),_prompt(),message,delta)
func walkable(pos:Vector3)->bool:
 if river_area:return MirefenLayout.river_walkable(pos)
 return MirefenLayout.town_walkable(pos) and LandscapeEdge.gate_clear(pos,SAHIR_GATE)
func _prompt()->String:
 if river_area:
  if hero.position.distance_to(RIVER_RETURN)<3:return "[E] Follow the town road to Reedcross"
  if hero.position.distance_to(SLUICE_LEVER)<2.3:return "[E] Turn the sluice lever"
  if hero.position.distance_to(RELIQUARY_GATE)<2.8:return "[E] Enter the raised portcullis" if State.hero.campaign.entrance_open else "Locked portcullis · use the sluice lever"
  for i in SURVEYS.size():
   if hero.position.distance_to(SURVEYS[i])<2:return "[E] Read the survey stone" if not State.hero.campaign.readings.has(i) else "Survey recorded"
  for i in REEDS.size():
   if hero.position.distance_to(REEDS[i])<2 and not State.hero.campaign.reeds.has(i):return "[E] Gather silverreed"
  return "Follow the paths and ferry bridges across the river"
 if hero.position.distance_to(SAHIR_GATE)<3:return "[E] Follow the Sahir caravan road"
 if hero.position.distance_to(RIVER_GATE)<3:return "[E] Follow the north sluice road"
 var door=TownServices.nearby("mirefen",hero.position)
 if not door.is_empty():return "[E] Enter "+door[2]
 for entry in [[ROYAL,"Meet King Aldren"],[IONA,"Speak with Warden Iona"],[SELLA,"Healer Sella · silverreed"],[JORY,"Ferryman Jory · causeway patrol"]]:
  if hero.position.distance_to(entry[0])<2.5:return "[E] "+entry[1]
 if hero.position.distance_to(RETURN_GATE)<3:return "[E] Follow the Willowbrook road"
 return "Reedcross · shops and inn surround the relief square; river road north"
func interact()->void:
 if transitioning or dialogue.active or options.active or auto_panel.active or menu.get_parent().get_parent().visible:return
 if treasures.open_near(hero.position):message=State.notice;return
 var c=MirefenRules.campaign(State.hero)
 if river_area:
  if hero.position.distance_to(RIVER_RETURN)<3:
   _travel("mirefen","res://scenes/mirefen.tscn",MirefenLayout.TOWN_RETURN)
   return
  if hero.position.distance_to(SLUICE_LEVER)<2.3:
   if not c.sluice_key:message="The iron lever is locked. Bring your survey readings to Warden Iona in Reedcross."
   elif c.entrance_open:message="The raised portcullis is clear. Step through its doorway."
   else:
    c.entrance_open=true;_sync_gate(true);State.save_game()
    message="The sluice key turns; water drains beneath the ancient arch. The portcullis rises."
    Sound.cue("confirm")
   return
  if hero.position.distance_to(RELIQUARY_GATE)<2.8:
   if not c.sluice_key:message="The portcullis is locked. Iona can help after you have read the survey stones."
   elif not c.entrance_open:message="Use Iona’s key at the lever to the east of the doorway."
   else:_travel("reliquary","res://scenes/reliquary.tscn",Vector3(0,0,4))
   return
  for i in SURVEYS.size():
   if hero.position.distance_to(SURVEYS[i])<2:
    var values=["West ferry: water runs north against the ordinary current.","East bank: the seal pulses as water flows toward the old stone arch.","North ford: all channels converge beneath the Reliquary."]
    message=values[i] if MirefenRules.collect(State.hero,"readings",i) else "Speak to Iona before taking readings, or this reading is already recorded."
    if c.readings.size()==3:message+=" Return to Iona in Reedcross with all three readings."
    State.save_game();return
  for i in REEDS.size():
   if hero.position.distance_to(REEDS[i])<2 and MirefenRules.collect(State.hero,"reeds",i):
    State.hero.side_quests.silverreed=c.reeds.size();message="Silverreed collected · %s/4" % c.reeds.size();State.save_game();return
  return
 if hero.position.distance_to(SAHIR_GATE)<3:
  if c.reported:_travel("sahir","res://scenes/sahir.tscn",Vector3(0,0,10))
  else:message="Restore the Reliquary and report to Iona before joining the Sahir caravan."
  return
 if hero.position.distance_to(RIVER_GATE)<3:
  _travel("mirefen_river","res://scenes/mirefen_river.tscn",MirefenLayout.RIVER_START);return
 var door=TownServices.nearby("mirefen",hero.position)
 if not door.is_empty():TownServices.enter(get_tree(),"mirefen",door);return
 if hero.position.distance_to(ROYAL)<2.5:
  dialogue.show_id("marsh_royal",func():
   if not c.audience:
    c.audience=true;State.award_gold(90,"Royal travel purse");State.save_game())
  return
 if hero.position.distance_to(IONA)<2.5:
  if c.reliquary_cleared:
   dialogue.show_id("marsh_complete" if c.reported else "marsh_after",func():
    if not c.reported:
     c.reported=true;c.desert_clue=true;State.award_xp(260);State.award_gold(200,"The Drowned Oath");State.grant_item("Fenwarden Pendant");State.save_game())
  elif not c.audience:message="Meet the king and his messenger in the southern square first."
  elif c.readings.size()==3:
   dialogue.show_id("marsh_key",func():c.sluice_key=true;State.save_game())
  else:dialogue.show_id("marsh_iona",func():c.investigating=true;State.save_game())
  return
 for entry in [[SELLA,"silverreed","marsh_reeds"],[JORY,"causeway","marsh_patrol"]]:
  if hero.position.distance_to(entry[0])<2.5:
   if State.claim_side_quest(entry[1]):message="Thank you! Gold and experience received."
   elif State.hero.side_quests.claimed.has(entry[1]):message="Your help has made Reedcross safer."
   else:State.accept_side_quest(entry[1]);dialogue.show_id(entry[2])
   return
 if hero.position.distance_to(RETURN_GATE)<3:_travel("forest","res://scenes/world.tscn",Vector3(0,0,1))
func _travel(region:String,path:String,pos:Vector3)->void:
 if transitioning:return
 transitioning=true
 var transfer=func():
  State.hero.journey.region=region;State.remember_position(pos);State.save_game()
  get_tree().change_scene_to_file(path)
 if region==current_region():transfer.call()
 else:
  var destination={"forest":"Willowbrook","mirefen":"Reedcross","mirefen_river":"Mirefen River","reliquary":"Sunken Reliquary","sahir":"Qasira Caravanserai"}.get(region,region.capitalize())
  SceneCurtain.cross(self,destination,transfer)
func _battle(index:int)->void:
 if not river_area or index<0 or index>=SPECIES.size() or transitioning:return
 pending_index=index;State.enemy_id=SPECIES[index];State.encounter_id=2000+index;State.remember_position(hero.position)
 if State.species_wins(State.enemy_id)>=10:FieldEncounter.alert(active_enemies[index]);auto_panel.open(State.enemy_id,true)
 else:_normal_battle(index)
func _normal_battle(index:int)->void:
 if transitioning:return
 State.enemy_id=SPECIES[index];State.encounter_id=2000+index
 transitioning=true
 State.remember_position(hero.position);State.save_game()
 FieldEncounter.launch(self,active_enemies[index])
func _character(page:String)->void:
 State.menu_page=page
 _travel(current_region(),"res://scenes/character.tscn",hero.position)
func _refresh_menu()->void:
 for child in menu.get_children():child.queue_free()
 UI.label(menu,"MIREFEN RIVER" if river_area else "REEDCROSS TRAVEL MENU")
 UI.button(menu,"Inventory [Tab]",func():_character("inventory"))
 UI.button(menu,"Equipment [I]",func():_character("equipment"))
 UI.button(menu,"Class skills [K]",func():_character("skills"))
 UI.button(menu,"Companion [C]",func():_character("companions"))
 UI.button(menu,"Quest journal [J]",func():_character("journal"))
 UI.button(menu,"Settings",options.open)
 UI.button(menu,"Save",func():State.save_game())
 UI.button(menu,"Close",func():menu.get_parent().get_parent().hide())
