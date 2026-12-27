extends Node3D
## The opening is a brief, original in-engine scene. The hero you created
## appears in it; no pre-rendered video, foreign character or locked class.
## Nothing beyond the wanderer's origin is revealed here.
const SHOTS=[
 ["A ROAD WITHOUT A HOME","All your life, you have called the road your home. Of your early childhood, only a few half-remembered places remain.",6.6],
 ["THE BELL BENEATH THE WOODS","A trader brings news of Willowbrook: a bell has rung beneath its forest after a hundred years of silence. Drawn by curiosity, you turn toward the village.",7.8],
 ["A STRANGER AT THE GATE","Mira: You're a long way from the main road, traveler. Come and warm yourself. The woods haven't been safe since the bell woke.",7.6],
 ["A NEW BEGINNING","Mira: Rest here. My wolf will watch over you. When you're ready, come speak with me beside the fire. You may be just the help we need.",7.3]
]
const HERO_START=[Vector3(0,0,15),Vector3(0,0,9),Vector3(0,0,3),Vector3(0,0,.25)]
const HERO_END=[Vector3(0,0,9),Vector3(0,0,3),Vector3(0,0,.25),Vector3(0,0,.25)]
const CAM_START=[Vector3(9.5,6.2,18),Vector3(-7,3.0,12.5),Vector3(5,2.7,5.4),Vector3(3.7,2.5,1.5)]
const CAM_END=[Vector3(7.7,4.4,12),Vector3(-4.6,2.3,6.5),Vector3(3.2,2.1,3.6),Vector3(3.0,2.0,1.9)]
var hero:Node3D
var mira:Node3D
var wolf:Node3D
var camera:Camera3D
var subtitle:Label
var chapter:Label
var title:Label
var fade:ColorRect
var shot=0
var elapsed=0.0
var clock=0.0
var finished=false
func _ready():
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 build_stage()
 build_overlay()
 Sound.theme_("woodland")
 set_shot(0)
func build_stage():
 Art.environment_(self)
 for child in get_children():
  if child is DirectionalLight3D:
   child.rotation_degrees=Vector3(-25,-48,0)
   child.light_color=Color("ffe0a6")
   child.light_energy=.92
  elif child is WorldEnvironment:
   child.environment.ambient_light_energy=.62
   var sky=child.environment.sky.sky_material as ProceduralSkyMaterial
   if sky:
    sky.sky_top_color=Color("536779");sky.sky_horizon_color=Color("e7b886")
 LandscapeEdge.trail(self,[Vector3(0,0,22),Vector3(0,0,8),Vector3(0,0,-8)],3.2,Art.surface(Color("b3a480"),"dirt",1.5))
 for i in range(12):
  var side=-1 if i%2==0 else 1
  Art.tree(self,Vector3(side*(5.5+float(i%3)*2.6),0,13.0-float(i)*2.35),1.0+float(i%3)*.17)
 for x in [-5.8,5.8]:
  RegionalArt.house(self,Vector3(x,0,-4.8),"forest","")
 LandscapeEdge.road_gate(self,Vector3(0,0,8),Color("b5ad92"),Color("815940"))
 for i in range(8):
  var a=float(i)*TAU/8.0
  Art.shape(self,Vector3(cos(a)*.69+1.5,.12,sin(a)*.69-1.2),Vector3(.36,.24,.36),Color("777b70"))
 Art.shape(self,Vector3(1.5,.32,-1.2),Vector3(.44,.68,.44),Color("dda566"),"cone")
 var fire=OmniLight3D.new();fire.position=Vector3(1.5,1,-1.2);fire.light_color=Color("ffb76e");fire.omni_range=5;add_child(fire)
 # The gate silhouette and the camp physically establish where the player arrives.
 hero=Art.actor("Hero",State.hero.equipment);add_child(hero)
 mira=Art.actor("Mira");add_child(mira);mira.position=Vector3(-1.5,0,-.7);mira.rotation.y=PI
 wolf=CompanionVisual.build("intro_wolf");add_child(wolf);wolf.position=Vector3(1.4,0,.0);wolf.rotation.y=.7
 camera=Camera3D.new();add_child(camera);camera.current=true;camera.fov=55;camera.near=.12;camera.far=125
func build_overlay():
 var layer=CanvasLayer.new();layer.layer=30;add_child(layer)
 var root=Control.new();root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);root.mouse_filter=Control.MOUSE_FILTER_IGNORE;layer.add_child(root)
 var top=ColorRect.new();top.color=Color("101923");top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE);top.offset_bottom=74;top.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(top)
 chapter=Label.new();chapter.position=Vector2(40,16);chapter.size=Vector2(1000,42);chapter.add_theme_font_size_override("font_size",25);chapter.add_theme_color_override("font_color",Color("d8cda8"));root.add_child(chapter)
 var bottom=ColorRect.new();bottom.color=Color("101923");bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE);bottom.offset_top=-168;bottom.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(bottom)
 title=Label.new();title.text="VERDANT OATH  /  PROLOGUE";title.position=Vector2(40,550);title.add_theme_font_size_override("font_size",16);title.add_theme_color_override("font_color",Color("b5a77d"));root.add_child(title)
 subtitle=Label.new();subtitle.position=Vector2(40,579);subtitle.size=Vector2(1180,78);subtitle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;subtitle.add_theme_font_size_override("font_size",23);subtitle.add_theme_color_override("font_color",Color("f6ebd1"));root.add_child(subtitle)
 var next=Button.new();next.text="Continue  [Space]";next.position=Vector2(826,668);next.size=Vector2(200,42);next.pressed.connect(advance);root.add_child(next)
 var skip=Button.new();skip.text="Skip prologue  [Esc]";skip.position=Vector2(1040,668);skip.size=Vector2(200,42);skip.pressed.connect(finish);root.add_child(skip)
 var fade_layer=CanvasLayer.new();fade_layer.layer=31;add_child(fade_layer)
 fade=ColorRect.new();fade.color=Color.BLACK;fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);fade.mouse_filter=Control.MOUSE_FILTER_IGNORE;fade_layer.add_child(fade)
func set_shot(index:int):
 shot=index
 elapsed=0.0
 chapter.text="CHAPTER I  ·  "+str(SHOTS[index][0])
 subtitle.text=str(SHOTS[index][1])
 hero.position=HERO_START[index]
 hero.rotation.y=0.0
 fade.modulate.a=1.0
func _process(delta:float):
 if finished:return
 elapsed+=delta;clock+=delta
 var t=clampf(elapsed/float(SHOTS[shot][2]),0.0,1.0)
 hero.position=HERO_START[shot].lerp(HERO_END[shot],t)
 Art.animate(hero,clock,shot<3)
 Art.animate(mira,clock,false);Art.animate(wolf,clock,false)
 camera.position=CAM_START[shot].lerp(CAM_END[shot],t)
 var focus=hero.position+Vector3.UP*1.05 if shot<2 else Vector3(-.35,1.0,-.25)
 camera.look_at(focus)
 fade.modulate.a=maxf(1.0-elapsed/.65,clampf((t-.93)/.07,0.0,1.0)*.82)
 if elapsed>=float(SHOTS[shot][2]):advance()
func _unhandled_input(event):
 if event is InputEventKey and event.pressed and not event.echo:
  if event.keycode in [KEY_SPACE,KEY_E,KEY_ENTER]:
   get_viewport().set_input_as_handled();advance()
  elif event.keycode==KEY_ESCAPE:
   get_viewport().set_input_as_handled();finish()
func advance():
 if finished:return
 if shot+1>=SHOTS.size():finish()
 else:set_shot(shot+1)
func finish():
 if finished:return
 finished=true
 State.hero.story.intro_seen=true
 State.hero.story.intro_pending=false
 State.hero.journey.region="forest"
 State.remember_position(Vector3.ZERO)
 State.save_game()
 get_tree().change_scene_to_file.call_deferred("res://scenes/world.tscn")
