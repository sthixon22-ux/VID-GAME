class_name ExplorationHUD
extends CanvasLayer
var status:Label
var objective:Label
var prompt:Label
var notification:Label
var map:TrailMap
var companion_name:Label
var control_hint:Label
var gold_hint:Label
var hp_meter:Dictionary={}
var mp_meter:Dictionary={}
var companion_meter:Dictionary={}
var elapsed=0.0
var last_notice=""
var interaction_mark:Sprite3D
func _ready():
 layer=2
 var root=Control.new()
 root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(root)
 # Classic overhead adventure HUD: three small ornate cards at the top,
 # leaving the entire central field clear. The objective hugs the lower
 # edge; the minimap has its own corner. The numbers remain actual vitals.
 UI.dark_panel(root,Vector2(20,16),Vector2(332,80))
 UI.dark_panel(root,Vector2(362,16),Vector2(305,80))
 UI.dark_panel(root,Vector2(677,16),Vector2(158,46))
 UI.dark_panel(root,Vector2(20,654),Vector2(1010,50))
 UI.dark_panel(root,Vector2(20,617),Vector2(1010,33))
 status=make_label(root,Vector2(34,22),Vector2(302,28),20)
 companion_name=make_label(root,Vector2(376,22),Vector2(277,28),18)
 gold_hint=make_label(root,Vector2(691,24),Vector2(130,28),18)
 gold_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 gold_hint.add_theme_color_override("font_color",Color("f7d27f"))
 hp_meter=UI.vital_meter(root,148,27,Color("a53d42"));hp_meter.bar.position=Vector2(34,55)
 mp_meter=UI.vital_meter(root,148,27,Color("365e92"));mp_meter.bar.position=Vector2(190,55)
 companion_meter=UI.vital_meter(root,277,27,Color("407a66"));companion_meter.bar.position=Vector2(376,55)
 control_hint=make_label(root,Vector2(34,620),Vector2(980,26),17)
 objective=make_label(root,Vector2(34,655),Vector2(980,48),18)
 objective.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 objective.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 prompt=make_label(root,Vector2(20,578),Vector2(1010,34),18)
 prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 notification=make_label(root,Vector2(210,108),Vector2(860,56),20)
 notification.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 notification.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 interaction_mark=FieldCue.icon(Color("ffd34e"))
 add_child(interaction_mark);interaction_mark.hide()
 map=TrailMap.new()
 map.position=Vector2(1050,510)
 map.size=Vector2(210,190)
 root.add_child(map)
func _process(_delta):
 if is_instance_valid(interaction_mark) and FieldCue.blocked(get_parent()):interaction_mark.hide()
func make_label(root:Node,pos:Vector2,size_:Vector2,font_size:int)->Label:
 var label=Label.new()
 label.position=pos
 label.size=size_
 UI.readable_label(label,font_size)
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 root.add_child(label)
 return label
func update_view(hero_pos:Vector3,goal:String,context:String,notice:String,delta:float):
 var stats=State.stats()
 var pet=UI.companion_vitals(State.hero)
 status.text="%s · Lv %s" % [State.hero.profile.name,State.hero.level]
 gold_hint.text="%s gold"%State.hero.gold
 var pet_state=" · Resting" if not pet.active else (" · Down" if pet.hp<=0 else "")
 companion_name.text=pet.name+(" · Bond Lv %s"%pet.level if not pet.loan else "")+pet_state
 UI.set_meter(hp_meter,"HP",int(State.hero.hp),int(stats.max_hp),true)
 UI.set_meter(mp_meter,"MP",int(State.hero.mp),int(stats.max_mp))
 # Companions in Verdant Oath use HP and ability cooldowns, not a mana
 # pool. Display true companion health; don't invent an MP resource.
 UI.set_meter(companion_meter,"HP",int(pet.hp),int(pet.max_hp),true)
 companion_meter.bar.modulate=Color(1,1,1,.72) if not pet.active else Color.WHITE
 objective.text=goal
 control_hint.text="[E] Interact   [Esc] Menu   [Tab] Inventory   [J] Journal"+("   [M] Mount / dismount" if MountTravel.outdoor(str(State.hero.journey.region)) and MountTravel.eligible(State.hero) else "")
 var scene=get_parent()
 var target=FieldCue.point(scene,hero_pos,context)
 interaction_mark.visible=target!=Vector3.INF
 if interaction_mark.visible:
  interaction_mark.global_position=target+Vector3.UP*(2.8+.09*sin(Time.get_ticks_msec()*.005))
  prompt.text="!  "+context.replace("[E] ","").replace(" · [Esc] Menu","") if context.begins_with("[E]") else "!  Interact"
  prompt.modulate=Color("ffd34e")
 else:
  prompt.text=context.replace("[E] Interact · [Esc] Menu","")
  prompt.modulate=Color.WHITE
 if notice!=last_notice:
  last_notice=notice
  notification.text=notice
  elapsed=7.0 if notice.begins_with("Gate attendant:") else 4.0
 elapsed=maxf(0,elapsed-delta)
 notification.modulate.a=clampf(elapsed,0,1)
 map.hero_position=hero_pos
 map.queue_redraw()
