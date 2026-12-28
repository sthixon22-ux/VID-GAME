extends Node
var checks=0
var failures=0
func check(value:bool,label:String):
 checks+=1
 if value:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle():
 for i in range(8):await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path);await settle()
 return get_tree().current_scene
func assert_button(button:Button,label:String):
 var idle=button.get_theme_stylebox("normal")
 var over=button.get_theme_stylebox("hover")
 var down=button.get_theme_stylebox("pressed")
 var focus=button.get_theme_stylebox("focus")
 check(idle is StyleBoxTexture and idle.texture!=null,label+" is real authored textured button")
 check(over is StyleBoxTexture and down is StyleBoxTexture and focus is StyleBoxTexture,label+" has distinct texture-backed interaction states")
 check(over!=idle and down!=idle and focus!=idle,label+" interaction states are distinct")
func run():
 UserSettings.set_option("muted",true)
 UserSettings.set_option("minimal_animations",true)
 var theme=UI.retro_theme()
 check(UI.retro_theme()==theme and theme.default_font==UI.readable_font(),"One shared readable theme avoids rebuilding resources")
 for key in ["normal","hover","pressed","disabled","focus"]:
  var box=theme.get_stylebox(key,"Button")
  check(box is StyleBoxTexture and box.texture.get_width()==96 and box.texture.get_height()==40,"Button "+key+" has actual 96×40 art")
  check(box.texture_margin_left==20 and box.texture_margin_right==20,"Button "+key+" preserves faceted metal clasps at wide menu sizes")
 var normal=theme.get_stylebox("normal","Button") as StyleBoxTexture
 var image=normal.texture.get_image()
 if image!=null and not image.is_empty():
  var body=image.get_pixel(48,14)
  var rim=image.get_pixel(48,3)
  check(body.r>body.g*1.4 and body.r>body.b,"Classic red button face")
  check(rim.r>rim.b and rim.g>rim.b*1.2,"Classic warm brass edging")
  check(image.get_pixel(7,4).a>.8 and image.get_pixel(0,0).a<.2,"Clipped bevel corners, not a pill-shaped silhouette")
  var clasp=image.get_pixel(10,20)
  check(clasp.g>body.g and clasp.r>body.r,"Original leaf-shaped brass clasp")
 check(theme.get_stylebox("panel","PanelContainer") is StyleBoxTexture,"Menu frames use original gold-corner art")
 check(theme.get_stylebox("panel","PanelContainer")==UI.frame_style(),"HUD and menu share the same ornamented frame")
 for who in ["Mira","The Hollow Warden","Wolf"]:
  var portrait=DialoguePortrait.texture_for(who)
  if who=="Mira":check(portrait!=null and portrait==NarrativeArt.portrait("Mira") and portrait.get_height()>48,"Mira portrait matches her new authored story sprite")
  else:check(portrait!=null and portrait.get_width()==48 and portrait.get_height()==48,"Original creature pixel portrait for "+who)
 State.new_adventure();State.save_game();State.save_notice=""
 var title=await scene("res://scenes/title.tscn")
 var title_buttons=title.menu.get_children().filter(func(child):return child is Button)
 check(title_buttons.size()>=4,"Real title controls")
 for b in title_buttons:assert_button(b,b.text)
 title.options.open();await settle()
 check(title.options.speed_control.get_theme_stylebox("normal") is StyleBoxTexture,"Real settings dropdown uses classic theme")
 check(title.options.speed_control.get_theme_icon("arrow")!=null,"Dropdown has a matching arrow")
 var sliders=title.options.content.find_children("*","HSlider",true,false)
 var toggles=title.options.content.find_children("*","CheckButton",true,false)
 check(sliders.size()==2 and toggles.size()==3,"Actual remaining settings have appropriate controls")
 for slider in sliders:check(slider.get_theme_icon("grabber").get_width()==16,"Custom gilt slider handle")
 for toggle in toggles:check(toggle.get_theme_icon("checked").get_width()==40,"Custom classic toggle")
 title.options.close()
 var create=await scene("res://scenes/create.tscn")
 check(create.name_field.get_theme_stylebox("normal") is StyleBoxTexture,"Character creation uses themed text input")
 check(create.class_picker.get_theme_stylebox("normal") is StyleBoxTexture,"Character creation uses themed selection")
 State.create_hero("Classic Tester","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.story.intro_seen=true
 State.hero.story.intro_pending=false
 State.menu_page="skills"
 var menu=await scene("res://scenes/character.tscn")
 menu.show_page("skills");await settle()
 var graph=menu.graph
 check(graph!=null and graph.buttons.size()>0,"Real skill graph built")
 for id in graph.buttons:
  var b=graph.buttons[id] as Button
  var style=b.get_theme_stylebox("normal")
  check(style is StyleBoxTexture,"Skill node art for "+id)
  if b.theme_type_variation=="SkillLocked":
   check(style==theme.get_stylebox("normal","SkillLocked") and not b.disabled,"Locked skill remains inspectable with distinct dark art")
  elif b.theme_type_variation=="SkillLearned":
   check(style==theme.get_stylebox("normal","SkillLearned"),"Learned skill has moss-green and brass art")
 State.hero.journey.region="dungeon";State.enemy_id="warden";State.encounter_id=301
 State.hero.companion.active=true
 State.hero.companion.intro_hp=0
 State.hero.items.treat=1
 var battle=await scene("res://scenes/battle.tscn")
 check(battle.sim.wolf_hp==0 and battle.status.text.contains("Companion down"),"Actual battle starts with the downed companion state")
 check(battle.actors.Wolf.locked_pose,"Actual downed companion visual begins in defeated pose")
 check(battle.sim.legal("Companion Ration"),"Ration is legal for the downed active companion")
 await battle.act("Companion Ration");await settle()
 check(battle.sim.wolf_hp>0 and battle.sim.h.items.treat==0,"Actual battle ration revives and consumes its item")
 check(battle.status.text.contains("Companion active") and battle.companion_hp_meter.bar.value==battle.sim.wolf_hp,"Revived companion status and gauge reflect real current HP")
 check(not battle.actors.Wolf.locked_pose and not battle.actors.Wolf.retro_sprite.defeated,"A real ration revives both the companion rig and its pixel sprite")
 for b in battle.commands.get_children():
  if b is Button:assert_button(b,"Battle "+b.text)
 var party=battle.companion_hp_meter.bar.get_parent()
 var party_frame=party.get_parent() as PanelContainer
 var enemy_frame=battle.enemy_hp_meter.bar.get_parent().get_parent() as PanelContainer
 check(party_frame!=null and enemy_frame!=null,"Battle gauges in direct fixed cards instead of scrolling panels")
 check(party_frame.find_children("*","ScrollContainer",true,false).is_empty(),"No party scrollbar gutter")
 check(enemy_frame.find_children("*","ScrollContainer",true,false).is_empty(),"No enemy scrollbar gutter")
 for meter in [battle.hero_hp_meter,battle.hero_mp_meter,battle.companion_hp_meter,battle.enemy_hp_meter]:
  var frame=party_frame if meter!=battle.enemy_hp_meter else enemy_frame
  var inside=frame.get_global_rect().grow(-6)
  check(inside.encloses(meter.bar.get_global_rect()),"Complete gauge stays inside card and border")
  check(inside.encloses(meter.label.get_global_rect()),"Complete gauge label stays inside card and border")
 battle.refresh({"wolf_hp":0})
 check(battle.status.text.contains("Companion down") and not battle.status.text.contains("Companion active"),"Zero HP companion no longer falsely active")
 check(battle.companion_hp_meter.bar.value==0 and battle.companion_hp_meter.label.text.begins_with("HP  0"),"Zero HP gauge is legible")
 battle.refresh({"wolf_hp":1})
 check(battle.status.text.contains("Companion active"),"Alive companion resumes active status")
 battle.sim.h.companion.active=false
 battle.refresh({"wolf_hp":1})
 check(battle.status.text.contains("Companion resting"),"Inactive companion distinctly resting")
 battle.sim.h.companion.active=true
 battle.dialogue.show_lines([["Mira","A clear path awaits."]]);await settle()
 assert_button(battle.dialogue.next,"Actual dialogue continue")
 check(battle.dialogue.portrait.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"Pixel portrait stays nearest sampled")
 check(battle.dialogue.panel.get_theme_stylebox("panel")==UI.frame_style(),"Dialogue uses gold-corner navy plate")
 battle.dialogue.advance();await settle()
 print("Retro UI checks: %s failures %s"%[checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
