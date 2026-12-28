class_name CinematicBeat
extends Node3D
## An in-world cutscene camera using the actual player, guardian and terrain.
## It never replaces the existing story or combat callback. Dialogue remains
## the only advance clock, so a skip, quick click, reload or headless test
## never waits for camera motion. No separate pre-rendered assets.
const SPECIAL={
 "shrine":"The bell beneath the woods",
 "boss":"The Hollow Warden",
 "boss_win":"The oath beneath the crown",
 "ending":"A new road",
 "stable_after_bond":"A promise of companionship",
 "reedcross_arrival":"A messenger from the river",
 "marsh_royal":"An audience with King Aldren",
 "marsh_key":"The covenant beneath the water",
 "marsh_boss_before":"The drowned oath",
 "marsh_boss_after":"The river's promise",
 "underdeep_key":"The witness seal",
 "underdeep_boss_before":"The witness of the forgotten",
 "underdeep_boss_after":"The sealed name",
 "mournglen_seren":"A mother's promise",
 "black_march_after":"The road of your choosing",
 "demon_citadel_boss_before":"The father and the crown",
 "demon_citadel_boss_after":"The free crossing",
 "aurel_boss_before":"The king and the blockade",
 "aurel_boss_after":"The people's covenant"
}
# Specific deductions from each restored place. They bridge the old
# covenant, the double seal and each local crisis without exposing the
# hidden bloodline before the archive's actual guardian revelation.
const BRIDGES={
 "boss_win":[["Hero","If the seal is older than the crown, the monarch inherited the oath. The crown didn't create it. I need to find out what the oath originally promised."]],
 "marsh_royal":[["Hero","The Warden showed me a seal older than the crown. I want to know who made that promise."],["King Aldren","I inherited the royal charge to protect the crossings. I cannot tell you every promise made before my reign. Ask Iona what the river remembers."]],
 "marsh_boss_after":[["Hero","If the glass copy survived, we can compare the original covenant with the orders that chained you."]],
 "sahir_boss_after":[["Hero","A second seal turned protection into a weapon. Vorr's forge is where I can trace who paid for it."]],
 "kharholt_boss_after":[["Hero","Both courts bought weapons from the same wound. I should ask the wardkeepers of Leafhaven whether the living gates remember a different promise."]],
 "canopy_boss_after":[["Hero","The living seal reacted before I knew how to touch it. Those frozen dispatches might tell us what the wards were built to recognize."]],
 "nivehold_boss_after":[["Hero","Seren's warning traveled with people the official record erased. The lighthouse logs may tell us where they went."]],
 "galecrest_boss_after":[["Hero","The bell and the sea-gate are one network. If I find its witness record, I can learn why the crossings are being forced awake."]],
 "underdeep_boss_after":[["Hero","I need to see my father's plans at Cinderfall, and what opening those gates is doing to the families who live there."]],
 "cinderfall_boss_after":[["Hero","Neither crown's orders explain every loss. I will listen to the people carrying those memories in Mournglen."]],
 "mournglen_boss_after":[["Hero","The wardkeeper saw both courts' decisions firsthand. I owe her a hearing before I decide which road to take."]],
 "mournglen_seren":[["Hero","Then at Black March I will learn how the seals work for the people crossing them, not just how they serve a ruler."]],
 "black_march_boss_after":[["Hero","Avar can show both roads, but he cannot choose the cost I am willing to accept."]],
}
static func extra(id:String)->Array:return BRIDGES.get(id,[]).duplicate(true)
var key=""
var scene:Node3D
var old_camera:Camera3D
var cinematic_camera:Camera3D
var overlay:CanvasLayer
var chapter:Label
var emblem:Node3D
var cameo:Node3D
var current_focus=Vector3.ZERO
var current_eye=Vector3.ZERO
var desired_focus=Vector3.ZERO
var desired_eye=Vector3.ZERO
var ready_shot=false
var finished=false
var clock=0.0
var shot_age=0.0
var current_size=9.0
var desired_size=9.0
var classic_offset=Vector3(0,30,18.8)

static func title_for(id:String)->String:
 if SPECIAL.has(id):return SPECIAL[id]
 for region in ExpeditionRules.regions:
  var record:Dictionary=ExpeditionRules.regions[region]
  if id==region+"_boss_before":return str(record.boss_title)
  if id==region+"_boss_after":return str(record.title)+" · the oath restored"
  if id==region+"_intro":return str(record.name)+" · a new journey"
  if id==region+"_after":return str(record.name)+" · the onward road"
 return ""

static func qualifies(id:String,hero:Dictionary)->bool:
 if title_for(id).is_empty():return false
 # Even debug scene loads may not play a parentage reveal out of order.
 if id in ["mournglen_seren","black_march_after","demon_citadel_boss_before","demon_citadel_boss_after","aurel_boss_before","aurel_boss_after"] and not ExpeditionRules.progress(hero).ancestry_revealed:return false
 return not hero.get("campaign",{}).get("cinematics_seen",[]).has(id)

func start(world:Node3D,id:String,skip:Callable)->bool:
 scene=world;key=id
 old_camera=get_viewport().get_camera_3d()
 if not is_instance_valid(old_camera):return false
 cinematic_camera=Camera3D.new();add_child(cinematic_camera)
 cinematic_camera.projection=Camera3D.PROJECTION_ORTHOGONAL;cinematic_camera.size=9.0;cinematic_camera.near=.15;cinematic_camera.far=200
 if "actors" in world:classic_offset=Vector3(0,9.3,16.0)
 cinematic_camera.global_transform=old_camera.global_transform
 cinematic_camera.make_current()
 overlay=CanvasLayer.new();overlay.layer=19;add_child(overlay)
 var screen=Control.new();screen.theme=UI.retro_theme();screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);screen.mouse_filter=Control.MOUSE_FILTER_IGNORE;overlay.add_child(screen)
 UI.dark_panel(screen,Vector2(10,3),Vector2(1260,52))
 chapter=Label.new();chapter.text="VERDANT OATH  /  "+title_for(id).to_upper();chapter.position=Vector2(32,15)
 UI.readable_label(chapter,20)
 chapter.add_theme_color_override("font_color",Color("e5d5a8"));chapter.add_theme_font_size_override("font_size",21);screen.add_child(chapter)
 var b=Button.new();b.text="Skip scene [Esc]";b.position=Vector2(1070,7);b.size=Vector2(180,42);b.add_theme_font_override("font",UI.readable_font());b.pressed.connect(skip);screen.add_child(b)
 return true

func actor_position(property:String,fallback:Vector3)->Vector3:
 var value=scene.get(property) if property in scene else null
 if value is Node3D and is_instance_valid(value):return value.global_position
 return fallback

func hero_position()->Vector3:
 if "actors" in scene and not scene.actors.is_empty():
  var value=scene.actors.get("Hero")
  if is_instance_valid(value):return value.global_position
 return actor_position("hero",old_camera.global_position-Vector3(0,1.2,4))

func other_position(hero_pos:Vector3,who:String="")->Vector3:
 # Regional NPCs carry their actual speaker identities. Willowbrook's
 # characters already have direct references in the authored forest.
 for child in scene.get_children():
  if child is Node3D and child.has_meta("story_speaker") and str(child.get_meta("story_speaker"))==who and child.visible:
   return child.global_position
 if "forest" in scene and scene.forest!=null:
  if who=="Mira" and is_instance_valid(scene.forest.mira):return scene.forest.mira.global_position
  if who=="Messenger Elian" and is_instance_valid(scene.forest.elian):return scene.forest.elian.global_position
 if who=="Mira" and "mira" in scene:return actor_position("mira",hero_pos+Vector3(0,0,-3))
 # The finale's real wardkeeper arrives after the ruler yields. This cameo
 # is local to the battle-backed cinematic and leaves with it.
 if key in ["demon_citadel_boss_after","aurel_boss_after"] and who in ["Refuge Warden Kaela","Captain Anwen"] and "actors" in scene:
  if not is_instance_valid(cameo):
   var region="demon_citadel" if key.begins_with("demon") else "aurel"
   var info:Dictionary=ExpeditionRules.regions[region]
   cameo=HeroVisual.new({"Chest":"Leather Vest","Weapon":"None","Shield":"None"},{"class":info.npc_class,"sex":info.npc_sex})
   NarrativeArt.bind_speaker(cameo,who,region)
   add_child(cameo);cameo.global_position=hero_pos+Vector3(0,0,2.7);cameo.rotation.y=PI
  return cameo.global_position

 if "actors" in scene:
  var value=scene.actors.get("Goblin")
  if is_instance_valid(value):return value.global_position
 if "_boss_" in key or key in ["boss","boss_win"]:
  return actor_position("keeper",actor_position("boss",hero_pos+Vector3(0,0,-3.2)))
 if key=="marsh_royal" and "ROYAL" in scene:return scene.ROYAL
 if key=="marsh_key" and "IONA" in scene:return scene.IONA
 if key=="mournglen_seren" and "SEREN_POS" in scene:return scene.SEREN_POS
 if "GUIDE" in scene:return scene.GUIDE
 if key=="shrine":return Forest.SHRINE
 if key=="ending":return Vector3(-2.6,0,-.8)
 if key=="stable_after_bond" and "mira" in scene:return actor_position("mira",hero_pos+Vector3(0,0,-3))
 # For launch/shrine/messenger sequences the player's actual camera already
 # points into the correct place; find a nearby point along its viewing axis.
 return hero_pos-old_camera.global_basis.z.normalized()*2.8

func frame_line(index:int,who:String):
 if finished or not is_instance_valid(scene):return
 shot_age=0.0
 var hp=hero_position()
 var op=other_position(hp,who)
 var span=op-hp;span.y=0
 if span.length()<.5:span=Vector3.FORWARD
 var guardian="_boss_" in key or key in ["boss","boss_win"]
 var broad=index==0 or index%5==4
 # Classic overhead staging: show the actual two actors together (a wider
 # shot for distant actors), then favor the speaker with a gentle pan.
 # Never rotate the north-up view or let a cinematic camera cross walls.
 var focus=hp.lerp(op,.5 if broad else (.25 if who=="Hero" else .75))
 focus.y=1.25 if guardian else .55
 desired_focus=focus
 desired_eye=focus+classic_offset
 desired_size=maxf(8.6 if broad else 7.5,span.length()*.62+4.2)
 if guardian:desired_size=maxf(desired_size,9.4)
 if not ready_shot:
  current_eye=desired_eye;current_focus=desired_focus;current_size=desired_size;ready_shot=true
  apply_camera()
 # The two visual seal beats occur only at the lines that actually explain
 # them. No royal parentage image or title appears before dungeon eight.
 var reveal=(key=="boss_win" and index==3) or (key=="underdeep_boss_after" and index>=2 and index<=5) or (key=="black_march_after" and index>=1)
 if reveal and not is_instance_valid(emblem):build_emblem(hp,op)
 if reveal and is_instance_valid(emblem):
  desired_focus=emblem.global_position
  desired_eye=desired_focus+classic_offset
  desired_size=6.2
 elif not reveal and is_instance_valid(emblem):emblem.queue_free();emblem=null

func safe_eye(focus:Vector3,preferred:Vector3)->Vector3:
 # The current stage may have physical walls/camera blockers. Prefer the
 # unobstructed side of the real actor, falling back to the old camera.
 var space=get_world_3d().direct_space_state
 var offset=preferred-focus
 for candidate in [offset,Vector3(-offset.x,offset.y,-offset.z),offset+Vector3.UP*2.5]:
  var end=focus+candidate
  var query=PhysicsRayQueryParameters3D.create(focus,end,CameraObstacles.LAYER)
  var hit=space.intersect_ray(query)
  if hit.is_empty():return end
  var d=focus.distance_to(hit.position)
  if d>2.4:return focus+candidate.normalized()*(d-.25)
 return old_camera.global_position

func build_emblem(hp:Vector3,op:Vector3):
 emblem=Node3D.new();add_child(emblem)
 emblem.global_position=hp.lerp(op,.45)+Vector3.UP*1.7
 var image=Image.create(40,40,false,Image.FORMAT_RGBA8)
 image.fill(Color.TRANSPARENT)
 for y in 40:
  for x in 40:
   var px=x-19;var py=y-19;var r=px*px+py*py
   if r>342:continue
   var color=Color("382839") if r>297 else Color("9b612f") if r>255 else Color("f4ce75") if r>208 else Color("337b75") if r>135 else Color("24545e")
   if r>255 and px+py<0:color=Color("ffedaf")
   if r<165 and abs(px)<=1 and py>=-13 and py<=13:color=Color("e8b95a")
   if r<160 and ((px>0 and abs(py+px-5)<3) or (px<0 and abs(py-px+4)<3) or (abs(px)<4 and py<-5)):color=Color("ffe1a0")
   image.set_pixel(x,y,color)
 var sprite=Sprite3D.new();sprite.texture=ImageTexture.create_from_image(image)
 sprite.pixel_size=.035;sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 sprite.shaded=false;emblem.add_child(sprite)

func apply_camera():
 if current_eye.distance_to(current_focus)<.25:current_eye=current_focus+Vector3(0,2,3)
 cinematic_camera.global_position=current_eye
 cinematic_camera.size=current_size
 cinematic_camera.look_at(current_focus,Vector3.UP)

func _process(delta):
 if not ready_shot or finished:return
 clock+=delta;shot_age+=delta
 var blend=1.0-exp(-delta*4.2)
 current_focus=current_focus.lerp(desired_focus,blend)
 # Gentle camera push while the player reads, with no forced timing.
 # It moves toward the tested line of sight, never past the focus.
 var moving_eye=desired_eye.lerp(desired_focus,.035*(1.0-exp(-shot_age*.45)))
 current_eye=current_eye.lerp(moving_eye,blend)
 current_size=lerpf(current_size,desired_size,blend)
 apply_camera()
 if is_instance_valid(emblem):
  emblem.position.y+=sin(clock*2.1)*delta*.045

func stop():
 if finished:return
 finished=true;set_process(false)
 if is_instance_valid(old_camera) and old_camera.is_inside_tree():old_camera.make_current()
 if is_instance_valid(overlay):
  overlay.hide();overlay.queue_free()
 if is_instance_valid(cinematic_camera):cinematic_camera.queue_free()
 if is_instance_valid(emblem):emblem.queue_free()
 if is_instance_valid(cameo):cameo.queue_free()
 queue_free()
