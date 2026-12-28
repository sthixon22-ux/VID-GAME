extends Node3D
## Real walkable courtyard plus sheltered stalls rather than an abrupt
## companion selection screen. First bonding is always free and permanent.
const EXIT=Vector3(0,0,9.5)
const MIRA=Vector3(0,0,-7.8)
const STALLS=[
 ["dire_wolf",Vector3(-6.9,0,-5.5),Vector3(-3.75,0,-5.5),"A quiet hunter with keen eyes. A swift ally who strikes where the opening is smallest."],
 ["warhorse",Vector3(-6.9,0,0),Vector3(-3.75,0,0),"Steady among the clamor, brave on unfamiliar roads. Its strength can turn the tide of a fight."],
 ["spirit_fox",Vector3(-6.9,0,5.5),Vector3(-3.75,0,5.5),"A bright little wanderer who senses what others miss. Skilled at sustaining a partner."],
 ["griffin",Vector3(6.9,0,-5.5),Vector3(3.75,0,-5.5),"Sharp-eyed and proud, happiest beneath open sky. A nimble ally for quick encounters."],
 ["dragon",Vector3(6.9,0,0),Vector3(3.75,0,0),"A young ember-breathing guardian. Ancient-looking, curious, and full of elemental potential."],
 ["golem",Vector3(6.9,0,5.5),Vector3(3.75,0,5.5),"An old stone friend with a patient heart. A resolute protector who will stand beside you under pressure."]
]
var hero:Node3D
var companion:Node3D
var mira:Node3D
var animals:Dictionary={}
var plaques:Dictionary={}
var follower=CompanionFollow.new()
var camera:ExplorationCamera
var hud:ExplorationHUD
var dialogue:Dialogue
var options:OptionsPanel
var selection:VBoxContainer
var pending=""
var confirming=false
var companion_name_input:LineEdit
var leaving=false
var yaw=0.0
var pitch=-.52
var clock=0.0
var message="Moonleaf Bondyard"
func _ready():
 if not State.hero.journey.finished:
  State.hero.journey.region="forest";State.remember_position(Vector3.ZERO)
  get_tree().change_scene_to_file.call_deferred("res://scenes/world.tscn");return
 State.hero.journey.region="stable"
 build()
 hero=Art.actor("Hero",State.hero.equipment);add_child(hero);hero.position=State.return_position if walkable(State.return_position) else Vector3(0,0,8.7)
 companion=CompanionVisual.build(State.hero.companion.current);add_child(companion);companion.position=hero.position+Vector3(1.2,0,.4)
 mira=Art.actor("Mira");add_child(mira);mira.position=MIRA;mira.rotation.y=PI
 Art.sign_(mira,Vector3(0,2.6,0),"Mira · Bondkeeper")
 camera=ExplorationCamera.new();add_child(camera);camera.current=true
 hud=ExplorationHUD.new();add_child(hud);hud.map.hide()
 dialogue=Dialogue.new();add_child(dialogue)
 options=OptionsPanel.new();add_child(options)
 selection=UI.panel(self,Vector2(370,162),Vector2(540,355));selection.get_parent().get_parent().hide()
 Sound.theme_("town")
 if State.hero.companion.owned.is_empty() and not State.hero.story.stable_welcomed:
  dialogue.show_id("stable_welcome",func():
   State.hero.story.stable_welcomed=true;State.save_game())
 elif not State.hero.companion.owned.is_empty() and not State.hero.story.bond_explained:
  bond_exchange()
func build():
 Art.environment_(self)
 var wall=Color("d6bf90");var wood=Color("775a41");var tile=Color("946951")
 # Ground under the barn is continuous; paths and plinths have small
 # explicit height offsets, no coplanar competing surfaces.
 RegionalArt.solid(self,Vector3(0,-.18,0),Vector3(24,.34,23),Color("b09c78"),"stone")
 for side in [-1,1]:
  var center=side*8.0
  RegionalArt.solid(self,Vector3(side*11.7,1.5,0),Vector3(.28,3.,22.9),wall,"plaster")
  CameraObstacles.box(self,Vector3(side*11.7,1.5,0),Vector3(.28,3.,22.9))
  for z in [-8.3,-2.75,2.75,8.3]:
   RegionalArt.solid(self,Vector3(center,.65,z),Vector3(6.85,1.30,.18),wood,"wood")
   for x in [side*4.6,side*8.0,side*11.3]:
    RegionalArt.solid(self,Vector3(x,.88,z),Vector3(.24,1.76,.26),wood,"wood")
  # Meet the creatures across sturdy low rails; navigation matches the
  # visible fence line all the way from back wall to entrance.
  for y in [.4,1.04]:
   RegionalArt.solid(self,Vector3(side*4.55,y,0),Vector3(.15,.16,22.4),wood,"wood")
  for z in [-10.9,-5.5,0.,5.5,10.9]:
   RegionalArt.solid(self,Vector3(side*4.55,.75,z),Vector3(.24,1.5,.25),wood,"wood")
  # Open-air court at center, long canopy roof over sheltered side stalls.
  var shelter=Node3D.new();add_child(shelter);shelter.position=Vector3(side*8.1,0,0)
  for z in [-8.4,0,8.4]:
   RegionalArt.solid(shelter,Vector3(-side*3.25,1.57,z),Vector3(.30,3.14,.30),wood,"wood")
  # Overhead cutaway keeps every adoptable creature visibly inside its
  # own stall. Only the rear edge of the stable has a narrow tiled roof.
  var roof_edge=Node3D.new();shelter.add_child(roof_edge);roof_edge.position.x=side*2.25
  RegionalArt.roof_profile(roof_edge,2.22,18.0,3.2,.48,tile,wood,"gabled")
  CameraObstacles.box(shelter,Vector3(0,3.60,0),Vector3(6.75,.8,18.0))
  for z in [-5.5,0.,5.5]:
   var platform=RegionalArt.solid(self,Vector3(side*8,.025,z),Vector3(6.35,.052,5.05),Color("c9b18b"),"dirt")
   platform.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   # A trough and hay bale at the rear of each stall, safely out of aisle.
   RegionalArt.solid(self,Vector3(side*10.6,.26,z-.9),Vector3(.88,.52,1.55),wood,"wood")
   RegionalArt.solid(self,Vector3(side*10.56,.45,z-.9),Vector3(.65,.07,1.29),Color("d4b966"),"fabric")
   RegionalArt.solid(self,Vector3(side*10.6,.40,z+1.13),Vector3(.85,.8,1.25),Color("bfa45f"),"fabric")
   RetroWorld.sprite(self,"lantern",Vector3(side*4.55,0,z+.75),.59)
   RetroWorld.sprite(self,"crate",Vector3(side*10.5,0,z+1.45),.83)
  # Walls at the front, with a wide real open entrance and wooden lintel.
  RegionalArt.solid(self,Vector3(side*7.2,1.4,11.25),Vector3(8.8,2.8,.28),wall,"plaster")
  CameraObstacles.box(self,Vector3(side*7.2,1.4,11.25),Vector3(8.8,2.8,.28))
 RegionalArt.solid(self,Vector3(0,1.5,-11.25),Vector3(24,3,.3),wall,"plaster")
 CameraObstacles.box(self,Vector3(0,1.5,-11.25),Vector3(24,3,.3))
 RegionalArt.solid(self,Vector3(0,3.05,11.25),Vector3(5.5,.35,.45),wood,"wood")
 for x in [-2.65,2.65]:
  RegionalArt.solid(self,Vector3(x,1.51,11.25),Vector3(.32,3.02,.55),wood,"wood")
 Art.sign_(self,Vector3(0,3.75,10.8),"WILLOWBROOK")
 LandscapeEdge.trail(self,[Vector3(0,0,10.5),Vector3(0,0,3.6),Vector3(0,0,-7.8)],2.8,Art.surface(Color("b3a480"),"dirt",1.5))
 RetroWorld.ground_sprite(self,"plaza_forest",Vector3(0,.072,0),4.8,4.8)
 for side in [-1,1]:RetroWorld.ground_sprite(self,"flowerbed_"+str(0 if side<0 else 1),Vector3(side*3.15,.067,9.0),1.55,1.05)
 # Companion pens use the actual bonded art (not previews or substitute mobs).
 for entry in STALLS:
  var id:String=entry[0]
  if State.hero.companion.owned.has(id):
   plaques[id]=Art.sign_(self,entry[2]+Vector3(0,2.05,0),CompanionRules.display_label(State.hero,id)+" · bonded")
   continue
  var animal=CompanionVisual.build(id);add_child(animal);animal.position=entry[1];animal.rotation.y=PI/2 if entry[1].x<0 else -PI/2
  animals[id]=animal
  plaques[id]=Art.sign_(self,entry[2]+Vector3(0,2.05,0),State.companions[id].name)
func walkable(pos:Vector3)->bool:
 # Outer courtyard and stall partitions are solid and visually modeled.
 return absf(pos.x)<4.40 and pos.z>=-10.7 and pos.z<=10.9
func modal()->bool:
 return leaving or dialogue.active or options.active or selection.get_parent().get_parent().visible
func _process(delta:float):
 if not is_instance_valid(hero) or leaving:return
 clock+=delta
 var direction=Vector3.ZERO
 if not modal():
  var orbit=CameraOrbit.step(yaw,pitch,delta);yaw=orbit.x;pitch=orbit.y
  direction=ExplorationMotion.input_direction()
  hero.position=ExplorationMotion.move(hero.position,direction*(6.7 if Input.is_physical_key_pressed(KEY_SHIFT) else 4.3)*delta,walkable)
  if direction.length()>.02:hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-direction.x,-direction.z),minf(1,delta*12))
 State.remember_position(hero.position)
 Art.animate(hero,clock,direction.length()>.0)
 companion.visible=State.hero.companion.active
 Art.animate(companion,clock,follower.follow(companion,hero,walkable,delta))
 for animal in animals.values():Art.animate(animal,clock,false)
 Art.animate(mira,clock,false)
 camera.update_view(hero.position+Vector3.UP*1.2,Vector3(sin(yaw)*cos(pitch)*7.3,-sin(pitch)*7.3+.3,cos(yaw)*cos(pitch)*7.3),delta)
 var goal="Meet the six companions. Choose one permanent bond when ready." if State.hero.companion.owned.is_empty() else "Return to Willowbrook · speak to Elian at the southern road"
 hud.update_view(hero.position,goal,context_prompt(),message,delta)
func context_prompt()->String:
 if hero.position.distance_to(EXIT)<1.65:return "[E] Leave the Bondyard"
 if hero.position.distance_to(MIRA)<2.0:return "[E] Speak with Mira"
 for entry in STALLS:
  if hero.position.distance_to(entry[2])<1.65:return "[E] Meet "+State.companion_name(str(entry[0]))
 return "Walk along the central aisle to meet each companion"
func _unhandled_input(event):
 if not event is InputEventKey or not event.pressed or event.echo:return
 if event.keycode==KEY_ESCAPE and selection.get_parent().get_parent().visible:
  close_selection();get_viewport().set_input_as_handled();return
 if modal():return
 match event.keycode:
  KEY_E:interact()
  KEY_ESCAPE:options.open()
  KEY_F5:State.save_game();message="Saved."
func interact():
 if modal():return
 if hero.position.distance_to(EXIT)<1.65:leave();return
 if hero.position.distance_to(MIRA)<2.0:
  dialogue.show_id("stable_reminder_inside" if State.hero.companion.owned.is_empty() else "stable_departure_reminder");return
 for entry in STALLS:
  if hero.position.distance_to(entry[2])<1.65:
   inspect_companion(str(entry[0]));return
func clear_selection():
 companion_name_input=null
 for child in selection.get_children():
  selection.remove_child(child);child.queue_free()
func inspect_companion(id:String):
 var flavor=""
 for entry in STALLS:
  if entry[0]==id:flavor=entry[3];break
 if flavor.is_empty():return
 pending=id;confirming=false
 clear_selection()
 UI.label(selection,CompanionRules.display_label(State.hero,id)).add_theme_font_size_override("font_size",25)
 UI.label(selection,flavor)
 UI.label(selection,"Bond bonus: "+State.companions[id].role+" · Travel speed +25%")
 UI.label(selection,"HP %s · Attack %s · Support %s" % [State.companions[id].hp,State.companions[id].attack,State.companions[id].support])
 if State.hero.companion.owned.is_empty():
  UI.label(selection,"Every companion can reach all main-story locations. Choose for the character and abilities you like.")
  UI.button(selection,"Consider this companion",func():confirm_selection(id))
 elif State.hero.companion.owned.has(id):UI.label(selection,"Already bonded with you.")
 else:UI.label(selection,"You already have a permanent companion. You cannot replace your first bond.")
 UI.button(selection,"Keep looking",close_selection)
 selection.get_parent().get_parent().show()
func confirm_selection(id:String):
 if pending!=id or not State.hero.companion.owned.is_empty():return
 confirming=true
 clear_selection()
 UI.label(selection,"PERMANENT BOND").add_theme_font_size_override("font_size",25)
 UI.label(selection,"Will you choose "+State.companions[id].name+" as your traveling companion? This first bond is permanent. Mira's borrowed wolf will remain here in Willowbrook.")
 companion_name_input=UI.companion_name_field(selection,id)
 UI.button(selection,"Confirm permanent bond",func():choose_bond(id))
 UI.button(selection,"Not yet",func():inspect_companion(id))
func close_selection():
 pending="";confirming=false
 selection.get_parent().get_parent().hide()
func choose_bond(id:String)->bool:
 if not confirming or pending!=id or not State.hero.companion.owned.is_empty():return false
 var nickname=companion_name_input.text if is_instance_valid(companion_name_input) else ""
 if not State.choose_companion(id,nickname):
  if not State.save_notice.is_empty():UI.label(selection,State.save_notice)
  return false
 close_selection()
 var old=companion;companion=animals.get(id)
 if not is_instance_valid(companion):
  companion=CompanionVisual.build(id);add_child(companion)
 animals.erase(id)
 plaques[id].text=CompanionRules.display_label(State.hero,id)+" · bonded"
 companion.position=hero.position+Vector3(0,0,1.15)
 follower=CompanionFollow.new()
 old.queue_free()
 State.hero.story.bond_explained=false
 State.save_game()
 bond_exchange()
 return true
func bond_exchange():
 dialogue.database["stable_after_bond"]=[
  ["Mira","Look at that! "+State.companion_name()+" has chosen the road beside you. My wolf can stay here with me at last."],
  ["Hero","I thought I would travel alone. I guess I won't be doing that anymore."],
  ["Mira","While you were with the guardian, a messenger from Reedcross came through our southern gate. Elian says the marsh waters are rising and families are losing their fields."],
  ["Mira","Take the road south when you're ready. Elian is waiting beside the gate. Speak with him; Warden Iona and the king are trying to help his people."],
  ["Hero","Then we should see what happened there. We'll come back to Willowbrook again."]
 ]
 dialogue.show_id("stable_after_bond",func():
  State.hero.story.bond_explained=true
  State.save_game()
  message="Elian waits near the southern gate of Willowbrook.")
func leave():
 if leaving:return
 leaving=true
 SceneCurtain.cross(self,"Willowbrook",func():
  State.hero.journey.region="forest"
  State.remember_position(Forest.STABLE_GATE+Vector3(0,0,1.2))
  State.save_game()
  get_tree().change_scene_to_file.call_deferred("res://scenes/world.tscn"))
