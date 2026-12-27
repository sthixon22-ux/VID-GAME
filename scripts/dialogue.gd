class_name Dialogue
extends CanvasLayer
signal closed
var active=false
var lines: Array=[]
var index=0
var callback: Callable
var panel: PanelContainer
var portrait: TextureRect
var face_view:DialoguePortrait
var speaker: Label
var words: Label
var next: Button
var cinematic:CinematicBeat
var cinematic_id=""
var database: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
func _ready():
 layer=20
 var content=UI.panel(self,Vector2(100,430),Vector2(1080,260))
 # UI.panel owns an inner CanvasLayer; give it dialogue priority as well.
 content.get_parent().get_parent().get_parent().layer=20
 panel=content.get_parent().get_parent()
 var row=HBoxContainer.new()
 row.add_theme_constant_override("separation",22)
 content.add_child(row)
 face_view=DialoguePortrait.new();add_child(face_view)
 portrait=TextureRect.new()
 portrait.custom_minimum_size=Vector2(175,175)
 portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 row.add_child(portrait)
 var text=VBoxContainer.new()
 text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 row.add_child(text)
 speaker=UI.label(text,"")
 speaker.add_theme_font_size_override("font_size",24)
 words=UI.label(text,"")
 words.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 words.custom_minimum_size=Vector2(780,110)
 words.add_theme_font_size_override("font_size",21)
 next=UI.button(text,"Continue  [E / Space]",advance)
 panel.hide()
func show_id(id: String, on_finished: Callable=Callable()):
 lines=database.get(id,[]).duplicate(true)
 lines.append_array(RoadStory.extra(id))
 lines.append_array(CinematicBeat.extra(id))
 if id in ["demon_citadel_boss_after","aurel_boss_after"]:
  var wards=ExpeditionRules.progress(State.hero).ward_choices
  var repairs=0
  for value in wards.values():
   if value=="repair":repairs+=1
  var outcome="The repaired wards keep the passages stable. Some families must wait while the crossings reopen under supervision." if repairs>=2 else "The opened wards let displaced families cross sooner, but the wardkeepers must protect exposed roads while the gates are stabilized."
  lines.append(["Hero",outcome])
 show_lines(lines,on_finished)
 if active and get_parent() is Node3D and CinematicBeat.qualifies(id,State.hero):
  cinematic=CinematicBeat.new();add_child(cinematic)
  if cinematic.start(get_parent(),id,skip_scene):
   cinematic_id=id;cinematic.frame_line(index,str(lines[index][0]))
  else:cinematic.queue_free();cinematic=null
func show_lines(dialogue_lines:Array,on_finished:Callable=Callable()):
 if dialogue_lines.is_empty():return
 if is_instance_valid(cinematic):cinematic.stop();cinematic=null
 cinematic_id=""
 lines=dialogue_lines.duplicate(true)
 callback=on_finished
 index=0
 active=true
 panel.show()
 render_line()
func render_line():
 speaker.text=str(State.hero.profile.get("name","Hero")) if str(lines[index][0])=="Hero" else str(lines[index][0])
 words.text=str(lines[index][1])
 face_view.show_speaker(str(lines[index][0]))
 portrait.texture=face_view.get_texture()
 next.text="Continue  [E / Space]" if index<lines.size()-1 else "Close  [E / Space]"
 if is_instance_valid(cinematic):cinematic.frame_line(index,str(lines[index][0]))
func advance():
 if not active: return
 Sound.cue("confirm")
 index+=1
 if index<lines.size(): render_line()
 else:finish_lines()
func skip_scene():
 if active and is_instance_valid(cinematic):finish_lines()
func finish_lines():
 if not active:return
 active=false
 panel.hide()
 face_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
 face_view.identity=""
 var seen_id=cinematic_id
 cinematic_id=""
 if is_instance_valid(cinematic):cinematic.stop();cinematic=null
 if not seen_id.is_empty():
  var campaign=MirefenRules.campaign(State.hero)
  if not campaign.has("cinematics_seen"):campaign.cinematics_seen=[]
  if not campaign.cinematics_seen.has(seen_id):campaign.cinematics_seen.append(seen_id)
 var done=callback
 callback=Callable()
 closed.emit()
 if done.is_valid():done.call()
 # Callback already records story gates. This only persists the completed
 # presentation, never marks the gameplay objective or a battle as won.
 if not seen_id.is_empty():State.save_game()
func _input(event):
 if active and is_instance_valid(cinematic) and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
  get_viewport().set_input_as_handled();skip_scene();return
 if active and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_E,KEY_SPACE,KEY_ENTER]:
  # Advancing may change scenes and detach this node from its viewport.
  get_viewport().set_input_as_handled()
  advance()
