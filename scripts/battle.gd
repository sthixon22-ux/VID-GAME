extends Node3D
var options: OptionsPanel
var sim: Combat
var actors: Dictionary={}
var camera: Camera3D
var status: Label
var log_label: Label
var commands: VBoxContainer
var busy=false
var settled=false
var leaving=false
var dialogue: Dialogue
var hero_bar: ProgressBar
var enemy_bar: ProgressBar
var hero_hp_meter:Dictionary={}
var hero_mp_meter:Dictionary={}
var companion_hp_meter:Dictionary={}
var enemy_hp_meter:Dictionary={}
var breath=0.0
var camera_home=Vector3(0,9.3,16.0)
var classic_battle_size=7.7
func _ready():
 TravelRules.breadcrumb(str(State.hero.journey.region),"battle load "+State.enemy_id)
 options=OptionsPanel.new()
 add_child(options)
 var area=str(State.hero.journey.region)
 var region=ExpeditionRules.region_for(area)
 if region in ["dungeon","forest"]:region="forest"
 if region in ["mirefen","mirefen_river","reliquary"]:region="mirefen"
 var enemy_data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json")).get(State.enemy_id,{})
 var underground=ExpeditionRules.is_dungeon(area) or area in ["dungeon","reliquary"]
 BattleStage.build(self,region,underground,bool(enemy_data.get("boss",false)))
 sim=Combat.new(State.hero,State.stats(),State.enemy_id)
 var opening_damage=FieldEncounter.consume(sim)
 dialogue=Dialogue.new()
 add_child(dialogue)
 Sound.theme_("boss" if sim.enemy.get("boss",false) else "battle")
 for entry in [["Hero",Vector3(-2,0,1)],["Wolf",Vector3(-3,0,-1)],["Goblin",Vector3(2,0,0)]]:
  var model=CompanionVisual.build(State.hero.companion.current) if entry[0]=="Wolf" else Art.actor(str(sim.enemy.model) if entry[0]=="Goblin" else entry[0],State.hero.equipment)
  if entry[0]=="Wolf": model.visible=State.hero.companion.active
  add_child(model)
  model.position=entry[1]
  actors[entry[0]]=model
  if model.has_method("play_action"): model.battle=true
  model.look_at(Vector3(2,0,0) if entry[0]!="Goblin" else Vector3(-2,0,1))
 camera=Camera3D.new()
 camera.near=.10
 camera.far=100.0
 add_child(camera)
 camera.projection=Camera3D.PROJECTION_ORTHOGONAL
 classic_battle_size=9.7 if sim.enemy.get("boss",false) else 7.7
 camera.size=classic_battle_size
 camera.position=camera_home
 camera.look_at(Vector3(0,1.6,0))
 camera.current=true
 # Four short corner gauges leave the entire central battle stage clear.
 var party=UI.panel(self,Vector2(20,16),Vector2(342,140),false)
 var hero_heading=UI.label(party,State.hero.profile.name+" · Lv "+str(State.hero.level))
 UI.readable_label(hero_heading,18)
 hero_heading.autowrap_mode=TextServer.AUTOWRAP_OFF
 hero_heading.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 var hero_row=HBoxContainer.new();party.add_child(hero_row)
 hero_hp_meter=UI.vital_meter(hero_row,149,26,Color("347a56"))
 hero_mp_meter=UI.vital_meter(hero_row,149,26,Color("365e92"))
 var companion_heading=UI.label(party,UI.companion_vitals(State.hero).name)
 UI.readable_label(companion_heading,18)
 companion_heading.autowrap_mode=TextServer.AUTOWRAP_OFF
 companion_heading.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 companion_hp_meter=UI.vital_meter(party,300,26,Color("407a66"))
 var enemy=UI.panel(self,Vector2(918,16),Vector2(342,108),false)
 var enemy_heading=UI.label(enemy,str(sim.enemy.name))
 UI.readable_label(enemy_heading,18)
 enemy_heading.autowrap_mode=TextServer.AUTOWRAP_OFF
 enemy_heading.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 enemy_hp_meter=UI.vital_meter(enemy,300,26,Color("8a4145"))
 hero_bar=hero_hp_meter.bar
 enemy_bar=enemy_hp_meter.bar
 enemy_bar.mouse_filter=Control.MOUSE_FILTER_PASS
 var matchups=[]
 for element in sim.enemy.get("affinities",{}):matchups.append(element.capitalize()+" x"+str(sim.enemy.affinities[element]))
 enemy_bar.tooltip_text="Families: "+", ".join(sim.enemy.get("tags",[]))+"\nDamage multipliers: "+(", ".join(matchups) if not matchups.is_empty() else "All neutral")
 var family_label=UI.label(enemy,"Family: "+", ".join(sim.enemy.get("tags",[])))
 UI.readable_label(family_label,17)
 family_label.autowrap_mode=TextServer.AUTOWRAP_OFF
 family_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 UI.button(UI.panel(self,Vector2(1110,134),Vector2(150,60),false),"Settings",func():
  if not busy and not dialogue.active: options.open())
 var report=UI.panel(self,Vector2(762,548),Vector2(498,154))
 log_label=UI.label(report,("FIRST STRIKE! Caught unaware · %s damage."%opening_damage) if opening_damage>0 else "%s approaches!" % sim.enemy.name)
 log_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 UI.readable_label(log_label,18)
 status=UI.label(report,"")
 UI.readable_label(status,17)
 commands=UI.panel(self,Vector2(20,418),Vector2(300,284))
 main_menu()
 refresh()
 if opening_damage>0 and not UserSettings.minimal_animations:
  if actors.Hero.has_method("play_action"):actors.Hero.play_action("Attack")
  if actors.Goblin.has_method("play_reaction"):actors.Goblin.play_reaction()
  Sound.cue("hit")
func _process(delta):
 breath+=delta
 if not busy:
  for model in actors.values(): Art.animate(model,breath,false)
func refresh(snapshot: Dictionary={}):
 var hp=int(snapshot.get("hp",sim.h.hp))
 var mp=int(snapshot.get("mp",sim.h.mp))
 var wolf_hp=int(snapshot.get("wolf_hp",sim.wolf_hp))
 var pet=UI.companion_vitals(sim.h)
 if actors.has("Wolf") and actors.Wolf is CompanionActor:
  if wolf_hp<=0 and not actors.Wolf.locked_pose:
   actors.Wolf.play_action("Defeat")
  elif wolf_hp>0 and pet.active and actors.Wolf.locked_pose:
   # Combat snapshots can contain an actual revival from a ration even
   # when the companion started this encounter at zero HP.
   actors.Wolf.revive()
 var enemy_hp=int(snapshot.get("enemy_hp",sim.enemy_hp))
 UI.set_meter(hero_hp_meter,"HP",hp,int(sim.stats.max_hp),true)
 UI.set_meter(hero_mp_meter,"MP",mp,int(sim.stats.max_mp))
 UI.set_meter(companion_hp_meter,"HP",wolf_hp,int(pet.max_hp),true)
 UI.set_meter(enemy_hp_meter,"HP",enemy_hp,int(sim.enemy.hp))
 companion_hp_meter.bar.modulate=Color(1,1,1,.72) if not pet.active else Color.WHITE
 var pet_status="Companion resting" if not pet.active else ("Companion down" if wolf_hp<=0 else "Companion active")
 status.text="Round %s · %s" % [sim.turns,pet_status]
 if sim.demo_rules:
  status.text+="\n"+str(snapshot.get("statuses",sim.status_summary()))+"\nAgility: hero %s · companion %s · enemy %s" % [sim.current_stat("agility"),sim.companion_speed(),int(sim.enemy.agility)]
func clear_menu():
 for c in commands.get_children():
  commands.remove_child(c)
  c.queue_free()
func main_menu():
 commands.get_parent().get_parent().show()
 clear_menu()
 UI.button(commands,"Attack",func(): act("Attack"))
 UI.button(commands,"Weapon Skills",func(): submenu(AbilityBook.techniques(sim.h).map(func(id): return AbilityBook.name_for(id))))
 var spells=AbilityBook.spells(sim.h).map(func(id): return AbilityBook.name_for(id)) if sim.demo_rules else ["Sacred Strike","Hunter's Mark","Thornbind","Regrowth"]
 var primary: String=State.hero.primary
 if not sim.demo_rules and State.can_mythic(primary): spells.append(State.classes[primary].mythic)
 UI.button(commands,"Spells",func(): submenu(spells))
 UI.button(commands,"Items · Potions %s" % sim.h.potions,func(): submenu(["Items","Moon Ether","Royal Elixir","Companion Ration"] if sim.demo_rules else ["Items"]))
 UI.button(commands,"Defend",func(): act("Defend"))
 UI.button(commands,"Companion",func(): companion_menu())
func submenu(actions: Array):
 clear_menu()
 for action in actions:
  var selected: String=action
  var b=UI.button(commands,"%s · %s MP" % [action,sim.cost(action)],func(): act(selected))
  b.disabled=not sim.legal(selected)
  b.tooltip_text=SkillEffects.tooltip(selected)
 UI.button(commands,"Back",main_menu)
func companion_menu():
 clear_menu()
 if sim.h.companion.current!="intro_wolf":
  UI.label(commands,State.companions[sim.h.companion.current].role)
  for id in CompanionRules.learned_abilities(sim.h):
   var entry:Dictionary=State.companions[sim.h.companion.current].abilities[id]
   UI.label(commands,"%s · %s · cooldown %s" % [entry.name,entry.behavior,sim.companion_cooldowns.get(id,0)])
 for behavior in ["Attack","Support","Defend"]:
  var selected: String=behavior
  UI.button(commands,behavior,func():
   sim.h.companion.behavior=selected
   main_menu())
 UI.button(commands,"Back",main_menu)
func act(action: String):
 if busy or settled or leaving or options.active or dialogue.active or not sim.legal(action): return
 TravelRules.breadcrumb(str(State.hero.journey.region),"battle "+sim.species+" action "+action)
 busy=true
 commands.get_parent().get_parent().hide()
 clear_menu()
 if actors.Hero.has_method("play_action"): actors.Hero.guarding=false
 var events=sim.round_(action)
 for event in events:
  var display_name:String=sim.enemy.name if event.actor=="Goblin" else (State.companion_name() if event.actor=="Wolf" else event.actor)
  log_label.text="%s: %s" % [display_name,event.text]
  if event.amount!=0: Sound.cue("heal" if event.amount<0 else "hit")
  var actor: Node3D=actors[event.actor]
  var target: Node3D=actors[event.target]
  var duration=0.25
  if not UserSettings.minimal_animations:
   if event.text=="Dodged" and target.has_method("play_action"):
    duration=target.play_action("Dodge")
    await get_tree().create_timer(UserSettings.duration(duration*0.38)).timeout
   else: duration=await BattleMotion.present(self,actor,target,event.text)
  # A scene can be removed while a timer is in flight (editor stop, title
  # return, or a deferred transition). Never update detached actor/UI nodes.
  if leaving or not is_inside_tree():return
  refresh(event.state)
  if not UserSettings.minimal_animations and event.amount>0 and target.has_method("play_reaction"): target.play_reaction()
  var number=Label3D.new()
  add_child(number)
  number.position=target.position+Vector3(0,2.2,0)
  number.text=str(event.amount) if event.amount>0 else ("+%s" % -event.amount if event.amount<0 else event.text)
  number.font=UI.readable_font()
  number.font_size=48
  number.pixel_size=.0075
  number.outline_size=9
  number.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  number.no_depth_test=true
  number.modulate=Color.SALMON if event.amount>0 else Color.LIGHT_GREEN
  var float_tween=UserSettings.tween(self)
  float_tween.tween_property(number,"position:y",3.4,0.6)
  float_tween.tween_callback(number.queue_free)
  if not UserSettings.reduced_camera_motion and not UserSettings.minimal_animations:
   # A restrained JRPG hit accent never swings past or clips the sprites.
   # The whole party and enemy remain in frame.
   var cam_tween=UserSettings.tween(self)
   cam_tween.tween_property(camera,"size",classic_battle_size*.96,.18).set_trans(Tween.TRANS_SINE)
  await get_tree().create_timer(UserSettings.duration(duration*(.18 if actor is HeroVisual and actor.weapon_family=="bow" and actor.weapon_action else .62))).timeout
  if leaving or not is_inside_tree():return
 if not UserSettings.reduced_camera_motion and not UserSettings.minimal_animations:
  var reset_camera=UserSettings.tween(self)
  reset_camera.tween_property(camera,"size",classic_battle_size,.25)
 refresh()
 busy=false
 if sim.outcome!="": finish()
 else: main_menu()
func finish():
 if settled or leaving:return
 settled=true
 commands.get_parent().get_parent().show()
 if actors.Hero.has_method("play_action"): actors.Hero.play_action("Victory" if sim.outcome=="Victory" else "Defeat")
 if sim.wolf_hp>0 and actors.Wolf is CompanionActor:actors.Wolf.play_action("Victory" if sim.outcome=="Victory" else "Defeat")
 State.hero=sim.h
 var previous=int(State.hero.potions)
 if sim.outcome=="Victory":
  State.reward(true,sim.species)
  State.record_encounter_clear()
  ExpeditionRules.boss_win(sim.species)
  if State.encounter_id>=300 and State.encounter_id<=302 and not State.hero.demo.field_guards.has(State.encounter_id-300): State.hero.demo.field_guards.append(State.encounter_id-300)
  if State.encounter_id==1000:
   State.hero.demo.echo=true
   State.hero.companion.postgame_unlocked=true
  if sim.species=="mossling":
   var guardian=State.encounter_id-100
   if not State.hero.journey.guards.has(guardian): State.hero.journey.guards.append(guardian)
  if sim.species=="reliquary_keeper":
   if not State.hero.has("campaign"): State.hero.campaign={}
   State.hero.campaign.reliquary_cleared=true
   State.notice="The Sunken Reliquary is restored. An ancient treaty fragment points toward the desert."
  if sim.species=="warden":
   State.award_warden_reward()
   Sound.theme_("woodland")
  Sound.cue("victory")
  if sim.enemy.get("boss",false) and State.encounter_id!=1000:
   # The restored guardian remains a real actor for its authored conversation.
   # End its combat stance; ordinary defeated enemies still vanish.
   var subdued=actors.Goblin
   subdued.set_meta("story_subdued",true)
   if "battle" in subdued:subdued.battle=false
   if "guarding" in subdued:subdued.guarding=false
   if subdued.has_method("play_reaction"):subdued.play_reaction()
   for name_ in ["EquippedWeapon","EquippedShield"]:
    var prop=subdued.find_child(name_,true,false)
    if is_instance_valid(prop) and prop is Node3D:prop.hide()
  else:
   var fall=UserSettings.tween(self)
   fall.tween_property(actors.Goblin,"scale",Vector3.ONE*0.01,0.6)
 else:
  State.retreat_to_safety()
 State.save_game()
 clear_menu()
 if sim.outcome=="Victory":
  log_label.text="Victory! +%s XP · +%s gold · %s\n%s" % [sim.enemy.xp,State.last_reward.get("total",int(sim.enemy.gold)),"Potion found!" if State.hero.potions>previous else "No item drop.","The guardian is free. Bring the living ember to Mira." if sim.species=="warden" else ("The seal is now unguarded. Cleanse it with E." if sim.species=="mossling" else ("The water covenant is restored." if sim.species=="reliquary_keeper" else "%s normal victories: %s/10" % [sim.enemy.name,State.species_wins(sim.species)]))]
 else: log_label.text="Defeat. You will wake fully restored at your last rest checkpoint."
 if sim.outcome=="Victory" and not ExpeditionRules.boss_region(sim.species).is_empty():
  log_label.text="Victory! +%s XP · +%s gold\nGuardian restored. Return to %s." % [sim.enemy.xp,State.last_reward.get("total",int(sim.enemy.gold)),ExpeditionRules.regions[ExpeditionRules.boss_region(sim.species)].quest_npc]
 if sim.outcome=="Victory" and sim.species=="reliquary_keeper":log_label.text+="\nThe oath is quiet. Return to Iona in Reedcross."
 if sim.outcome=="Victory" and sim.species in ["mire_leech","bog_wisp","reed_stalker","drowned_sentinel"]:log_label.text+="\nSpecies mastery: %s/10" % State.species_wins(sim.species)
 if sim.outcome=="Victory" and int(State.last_reward.get("bonus",0))>0: log_label.text+="\nDexterity bonus: +%s extra gold!" % State.last_reward.bonus
 if State.encounter_id==1000 and sim.outcome=="Victory":
  log_label.text+="\nWarden echo overcome! Second and final bond unlocked. Return to camp and open Companion [C]."
  UI.button(commands,"Return to Willowbrook",return_to_adventure)
 elif sim.species=="warden" and sim.outcome=="Victory":
  UI.button(commands,"Speak to the guardian",func(): dialogue.show_id("boss_win",return_to_adventure))
 elif sim.outcome=="Victory" and (sim.species=="reliquary_keeper" or not ExpeditionRules.boss_region(sim.species).is_empty()):
  var key="marsh_boss_after" if sim.species=="reliquary_keeper" else ExpeditionRules.boss_region(sim.species)+"_boss_after"
  UI.button(commands,"Speak with the guardian",func():dialogue.show_id(key,func():
   ExpeditionRules.complete_guardian_dialogue(ExpeditionRules.boss_region(sim.species))
   return_to_adventure()))
 else: UI.button(commands,"Recover at checkpoint" if sim.outcome=="Defeat" else "Continue adventure",return_to_adventure)
func return_to_adventure():
 if leaving or not is_inside_tree():return
 leaving=true
 get_tree().change_scene_to_file.call_deferred(State.travel_scene())

func impact(target: Node3D, healing: bool, action: String):
 var color_=Color("91e8ac") if healing else (Color("ffe09a") if action in ["Sacred Strike","Dawn Avatar"] else Color("ffd0a3"))
 for i in range(7):
  var spark=Art.shape(self,target.position+Vector3(0,1,0),Vector3.ONE*0.13,color_)
  var angle=i*TAU/7
  var destination=spark.position+Vector3(sin(angle)*0.9,0.5+cos(angle)*0.5,cos(angle)*0.5)
  var tween=UserSettings.tween(self)
  tween.set_parallel(true)
  tween.tween_property(spark,"position",destination,0.4)
  tween.tween_property(spark,"scale",Vector3.ONE*0.01,0.4)
  tween.chain().tween_callback(spark.queue_free)

func sanctuary_arena():
 var env=WorldEnvironment.new()
 env.environment=Environment.new()
 env.environment.background_mode=Environment.BG_COLOR
 env.environment.background_color=Color("142336")
 env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.environment.ambient_light_color=Color("a7c9c3")
 env.environment.ambient_light_energy=0.5
 add_child(env)
 var light=DirectionalLight3D.new()
 light.rotation_degrees=Vector3(-55,-20,0)
 light.light_color=Color("bfd8d5")
 light.light_energy=0.75
 light.shadow_enabled=true
 add_child(light)
 var biome=ExpeditionRules.region_for(State.hero.journey.region)
 var floor_color=Color("8a9b8d")
 if State.enemy_id=="glass_sentinel":floor_color=Color("b29a76")
 elif State.enemy_id=="ironroot_colossus":floor_color=Color("626f78")
 elif ExpeditionRules.regions.has(biome) and biome not in ["sahir","kharholt"]:floor_color=Color(ExpeditionRules.regions[biome].dungeon_color if ExpeditionRules.is_dungeon(State.hero.journey.region) else ExpeditionRules.regions[biome].color)
 Art.box(self,Vector3(0,-0.2,0),Vector3(24,0.4,22),Color.WHITE).material_override=Art.surface(floor_color,"stone",10)
 for i in range(10):
  var angle=i*TAU/10
  var pos=Vector3(sin(angle)*9,0,cos(angle)*9)
  Art.shape(self,pos+Vector3(0,1.5,0),Vector3(1,3,1),Color("86957e"),"cylinder").material_override=Art.surface(Color("99a78e"),"stone",2)
  var crystal=Art.shape(self,pos+Vector3(0,3.3,0),Vector3(0.4,0.7,0.4),Color("83dec8"),"cone")
  var lamp=OmniLight3D.new()
  crystal.add_child(lamp)
  lamp.light_color=Color("9cddd5")
  lamp.omni_range=6
  lamp.light_energy=0.8
