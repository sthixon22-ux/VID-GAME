extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path);await settle()
 return get_tree().current_scene
func overlays(root:Node,except:Node)->Array:
 if root==except:return []
 var results=[]
 if root is CanvasLayer:results.append(root)
 for child in root.get_children():results.append_array(overlays(child,except))
 return results
func assert_hidden(box:Dialogue,world:Node):
 for layer in overlays(world,box):check(not layer.visible,"Unrelated canvas hidden: "+str(layer.name))
 for label in box.hidden_labels:check(not label.visible,"Floating label hidden: "+str(label.name))
 check(not box.speaker.text.is_empty() and box.speaker.get_theme_font_size("font_size")>=20,"Speaker name remains readable")
 check(box.panel.visible and box.speaker.visible and box.words.visible and box.next.visible,"Dialogue controls remain visible")
func assert_dialogue_fit(box:Dialogue):
 var rect=box.panel.get_global_rect()
 check(rect.size.y<=(138 if is_instance_valid(box.cinematic) else 160) and rect.position.y>=550 and rect.end.y<=720 and rect.end.x<=1280,"Dialogue stays in compact lower band: "+str(rect))
 check(box.speaker.get_global_rect().end.y<=box.words.get_global_rect().position.y,"Speaker above body")
 check(box.words.get_global_rect().end.y<=rect.end.y-8 and box.next.get_global_rect().end.y<=rect.end.y-8,"Body and continue fit inside panel")
func run():
 UserSettings.set_option("muted",true);UserSettings.set_option("minimal_animations",true)
 State.new_adventure();State.create_hero("Readable Hero","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.story.intro_seen=true;State.hero.story.intro_pending=false
 State.hero.journey.region="dungeon";State.enemy_id="warden";State.encounter_id=101
 var battle=await scene("res://scenes/battle.tscn")
 for meter in [battle.hero_hp_meter,battle.hero_mp_meter,battle.companion_hp_meter,battle.enemy_hp_meter]:
  var rect=meter.bar.get_global_rect()
  check(rect.size.x<=342 and rect.size.y<=30 and rect.end.y<=148,"Compact meter: "+str(rect))
  check(rect.end.x<=380 or rect.position.x>=910,"Meter leaves central stage open")
  check(meter.label.get_theme_font_size("font_size")>=18,"Numeric gauge readable")
 var before={}
 for layer in overlays(battle,battle.dialogue):before[layer]=layer.visible
 battle.dialogue.show_id("boss_win")
 await settle()
 check(is_instance_valid(battle.dialogue.cinematic),"Actual guardian cinematic started")
 assert_hidden(battle.dialogue,battle)
 assert_dialogue_fit(battle.dialogue)
 check(not battle.dialogue.portrait.visible,"Cinematic uses actual actor instead of portrait overlay")
 # Exercise the longest authored story lines against the real cinematic layout.
 var original=battle.dialogue.lines.duplicate(true)
 for id in battle.dialogue.database:
  for line in battle.dialogue.database[id]+RoadStory.extra(id)+CinematicBeat.extra(id):
   if str(line[1]).length()>=180:
    battle.dialogue.lines=[line];battle.dialogue.index=0;battle.dialogue.render_line();await settle()
    assert_dialogue_fit(battle.dialogue)
 battle.dialogue.lines=original;battle.dialogue.index=0;battle.dialogue.render_line()
 while battle.dialogue.active:battle.dialogue.advance()
 await settle()
 for layer in before:check(layer.visible==before[layer],"Exact previous layer visibility restored")
 State.hero.journey.region="mirefen";State.remember_position(Vector3(0,0,4))
 var town=await scene("res://scenes/mirefen.tscn")
 var marker_layer=CanvasLayer.new();town.add_child(marker_layer)
 town.dialogue.show_id("marsh_royal")
 await settle()
 check(is_instance_valid(town.dialogue.cinematic),"Royal audience cinematic active")
 assert_hidden(town.dialogue,town)
 assert_dialogue_fit(town.dialogue)
 town.dialogue.skip_scene();await settle()
 check(town.hud.visible and marker_layer.visible,"Royal audience restores exploration HUD, minimap and independent marker layer")
 town.dialogue.show_lines([["Hero","Some were. Others were trying to save their homes. You are not a key, and neither crown owns you. The sealed registry shows your father’s crossing plans in Cinderfall. Read them before you decide whom to trust."]])
 await settle()
 assert_hidden(town.dialogue,town);assert_dialogue_fit(town.dialogue)
 town.dialogue.advance();await settle()
 check(town.hud.visible,"Ordinary dialogue restores exploration HUD")
 town.dialogue.show_lines([["Mira","A familiar face."],["Unknown traveler","No fabricated portrait."]]);await settle()
 check(town.dialogue.portrait.visible and town.dialogue.portrait.texture!=null,"Known ordinary speaker uses a real static portrait")
 town.dialogue.advance();await settle()
 check(not town.dialogue.portrait.visible and town.dialogue.speaker.text=="Unknown traveler","Unknown speaker has name without white placeholder")
 town.dialogue.advance();await settle()
 print("Compact HUD checks: %s failures %s"%[checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
