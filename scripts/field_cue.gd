class_name FieldCue
extends RefCounted
## Map current actionable context to the actual in-range target, not every
## decorative sign. Treasure checks match the interaction priority.
static var icons:Dictionary={}
static func icon(color:Color)->Sprite3D:
 var key=color.to_html()
 if not icons.has(key):
  # Rasterize a simple original mark; no runtime font atlas or glyph.
  var img=Image.create(64,96,false,Image.FORMAT_RGBA8)
  img.fill(Color.TRANSPARENT)
  for y in 96:
   for x in 64:
    var stem=(x>=18 and x<=46 and y>=5 and y<=59)
    var dot=Vector2(x-32,y-75).length_squared()<=16*16
    if stem or dot:img.set_pixel(x,y,Color("321b19"))
    var inner_stem=x>=23 and x<=41 and y>=10 and y<=54
    var inner_dot=Vector2(x-32,y-75).length_squared()<=11*11
    if inner_stem or inner_dot:img.set_pixel(x,y,color)
  icons[key]=ImageTexture.create_from_image(img)
 var sprite=Sprite3D.new();sprite.texture=icons[key];sprite.pixel_size=.012
 sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED;sprite.no_depth_test=true
 sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 return sprite
static func blocked(scene:Node)->bool:
 if not is_instance_valid(scene):return true
 if scene.has_method("modal") and scene.modal():return true
 if scene.has_method("modal_active") and scene.modal_active():return true
 for name_ in ["dialogue","options","auto_panel"]:
  if name_ in scene and is_instance_valid(scene.get(name_)) and scene.get(name_).active:return true
 for name_ in ["transitioning","leaving","encounter_busy"]:
  if name_ in scene and scene.get(name_):return true
 for name_ in ["menu","pause_menu","puzzle_panel","panel","selection"]:
  if name_ in scene:
   var panel=scene.get(name_)
   if panel is VBoxContainer and panel.get_parent().get_parent().visible:return true
 return false
static func point(scene:Node,p:Vector3,context:String)->Vector3:
 if blocked(scene):return Vector3.INF
 if "treasures" in scene and is_instance_valid(scene.treasures):
  var id=scene.treasures.nearby(p)
  if not id.is_empty():return scene.treasures.chests[id].global_position
 var path=scene.scene_file_path
 if path.ends_with("world.tscn"):
  if p.distance_to(Forest.STABLE_GATE)<2.6:return Forest.STABLE_GATE
  if scene.forest.elian.visible and p.distance_to(Forest.ELIAN_POS)<2.25:return Forest.ELIAN_POS
  var door=TownServices.nearby("forest",p)
  if not door.is_empty():return door[0]
  if p.distance_to(Vector3(0,0,13))<3:return Vector3(0,0,13)
  if p.distance_to(Vector3(3.5,0,1))<2.2:return Vector3(3.5,0,1)
  if p.distance_to(Vector3(0,0,5))<2.2:return Vector3(0,0,5)
  if p.distance_to(scene.forest.mira.position)<2.4:return scene.forest.mira.global_position
  for q in Forest.QUEST_NPCS:
   if p.distance_to(q)<2:return q
  for q in scene.forest.crystals+scene.forest.herbs:
   if q.visible and p.distance_to(q.position)<2 and context.begins_with("[E]"):return q.global_position
  if Forest.shrine_near(p):return Forest.SHRINE
 elif path.ends_with("/dungeon.tscn"):
  if p.distance_to(scene.EXIT_POSITION)<scene.EXIT_RADIUS:return scene.EXIT_POSITION
  if scene.chest.visible and p.distance_to(scene.chest.position)<2:return scene.chest.global_position
  for q in scene.seals:
   if q.visible and p.distance_to(q.position)<2:return q.global_position
  if scene.boss.visible and p.distance_to(scene.boss.position)<4:return scene.boss.global_position
 elif path.ends_with("mirefen.tscn") or path.ends_with("mirefen_river.tscn"):
  if scene.river_area:
   for e in [[scene.RIVER_RETURN,3.0],[scene.SLUICE_LEVER,2.3],[scene.RELIQUARY_GATE,2.8]]:
    if p.distance_to(e[0])<e[1]:return e[0]
   for i in scene.SURVEYS.size():
    if p.distance_to(scene.SURVEYS[i])<2 and not State.hero.campaign.readings.has(i):return scene.SURVEYS[i]
   for i in scene.REEDS.size():
    if p.distance_to(scene.REEDS[i])<2 and not State.hero.campaign.reeds.has(i):return scene.REEDS[i]
  else:
   for q in [scene.SAHIR_GATE,scene.RIVER_GATE]:
    if p.distance_to(q)<3:return q
   var door=TownServices.nearby("mirefen",p)
   if not door.is_empty():return door[0]
   for q in [scene.ROYAL,scene.IONA,scene.SELLA,scene.JORY]:
    if p.distance_to(q)<2.5:return q
   if p.distance_to(scene.RETURN_GATE)<3:return scene.RETURN_GATE
 elif path.ends_with("reliquary.tscn"):
  for e in [[scene.EXIT,3.0],[scene.CACHE,2.5],[scene.WEST,3.0],[scene.EAST,3.0],[scene.BOSS_GATE,4.0]]:
   if p.distance_to(e[0])<e[1]:return e[0]
 elif path.ends_with("stable.tscn"):
  if p.distance_to(scene.EXIT)<1.65:return scene.EXIT
  if p.distance_to(scene.MIRA)<2:return scene.MIRA
  for e in scene.STALLS:
   if p.distance_to(e[2])<1.65:return e[1]
 elif path.ends_with("town_interior.tscn"):
  if p.distance_to(Vector3(0,0,5))<2:return Vector3(0,0,5)
  if p.distance_to(Vector3(0,0,-1))<2:return Vector3(0,0,-1)
 elif "region_id" in scene and "dungeon" in scene:
  if scene.dungeon:
   if scene.region_id=="canopy" and not State.hero.respec.rescued and p.distance_to(State.RESPEC_RESCUE_POS)<2:return State.RESPEC_RESCUE_POS
   if p.distance_to(Vector3(0,0,3))<2.5:return Vector3(0,0,3)
   if scene.info.mechanic=="heat":
    for q in scene.HEAT_SHELTERS:
     if p.distance_to(q)<2.5:return q
   for q in scene.MECHANISMS:
    if p.distance_to(q)<2.4:return q
   if p.distance_to(scene.BOSS)<4:return scene.BOSS
  else:
   if scene.region_id=="canopy" and State.hero.respec.rescued and p.distance_to(State.RESPEC_MENTOR_POS)<2:return State.RESPEC_MENTOR_POS
   if scene.region_id=="mournglen" and scene.progress().cleared.has(scene.region_id) and p.distance_to(scene.SEREN_POS)<2.4:return scene.SEREN_POS
   var door=TownServices.nearby(scene.region_id,p)
   if not door.is_empty():return door[0]
   if p.distance_to(RoadStory.GREETER)<2.2:return RoadStory.GREETER
   if p.distance_to(scene.GUIDE)<2.5:return scene.GUIDE
   if p.distance_to(Vector3(4,0,-8))<2.5:return Vector3(4,0,-8)
   for q in [scene.TOMB,scene.BACK]:
    if p.distance_to(q)<3:return q
   if (not scene.onward_region().is_empty() or scene.region_id=="black_march") and p.distance_to(scene.ONWARD)<3:return scene.ONWARD
   for q in scene.targets():
    if p.distance_to(q)<2.5:return q
   var landmark=scene.optional_landmark()
   if not landmark.is_empty() and p.distance_to(landmark[0])<2.5:return landmark[0]
 return Vector3.INF
