extends Node
var checks=0
var failures=0
func verify(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null;call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path);await settle();return get_tree().current_scene
func cast_audit(root:Node,region:String):
 var ids={}
 var roles={}
 for s in root.find_children("*","Sprite3D",true,false):
  if s is not NarrativeActorSprite:continue
  var id=str(s.get_meta("npc_identity",""))
  ids[id]=true
  verify(s.texture!=null and s.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,"Actual detailed sprite: "+region+"/"+id)
  verify(s.hframes>0 and s.vframes>=3,"Three genuine views: "+region+"/"+id)
  verify(s.frame_coords.x>=0 and s.frame_coords.x<s.hframes and s.frame_coords.y>=0 and s.frame_coords.y<s.vframes,"Valid sprite frame "+region+"/"+id)
  if s.get_parent().has_meta("decorative_citizen"):roles[id]=true
 verify(roles.size()>=4 and roles.size()<=6,"Four to six distinct incidental citizen roles: "+region+" "+str(roles.keys()))
 return ids
func run():
 UserSettings.set_option("muted",true)
 State.new_adventure();State.create_hero("Cast QA","Paladin",0,0,0,["Ranger","Druid"])
 var seen={}
 # All 46 source designs contain actual unique directional images, no same
 # face/hero armor color substitute. The royal fourth attack row is separate.
 for si in NarrativeArt.SHEETS.size():
  var texture= NarrativeArt.sheet_texture(si)
  verify(texture!=null and texture.get_width()==NarrativeArt.SHEETS[si].size()*128 and texture.get_height()==(512 if si==7 else 384),"Full production directional source sheet "+str(si))
  for id in NarrativeArt.SHEETS[si]:
   for row in (4 if si==7 else 3):
    var im=NarrativeArt.view_image(id,row)
    verify(im.get_used_rect().size.y>30 and im.get_used_rect().size.x>20,"Full-body source pixels "+id+"/"+str(row))
    var fingerprint=hash(im.get_data())
    verify(not seen.has(fingerprint),"Unique source design and direction "+id+"/"+str(row))
    seen[fingerprint]=true
 for label in NarrativeArt.SPEAKERS:
  var id=NarrativeArt.speaker_id(label)
  if not id in NarrativeArt.ROLES:
   var portrait=DialoguePortrait.texture_for(label)
   verify(portrait!=null and portrait==DialoguePortrait.texture_for(label),"Matching single cached dialogue portrait "+label)
 # King portrait and battle armor are intentionally different sources.
 verify(NarrativeArt.speaker_id("King Aldren")=="aldren_robe" and NarrativeArt.speaker_id("Aldren")=="aldren_battle","Narrative crown and actual melee armor are independent designs")
 verify(NarrativeArt.role_color("merchant","forest").get_image().get_data()!=NarrativeArt.role_color("merchant","nivehold").get_image().get_data(),"Actual region-specific citizen cloth palettes")
 # Live first town plus every frontier town using actual campaign routes.
 State.save_game()
 var original=FileAccess.get_file_as_bytes(State.SAVE)
 verify(State.begin_tour(),"QA travel isolated")
 State.hero.respec.rescued=true
 var world=await scene("res://scenes/world.tscn")
 world.contact_grace=99999
 var ids=cast_audit(world,"forest")
 for id in ["mira","rowan","nessa","oren","elian"]:verify(ids.has(id),"Live Willowbrook story identity "+id)
 var visited={}
 for entry in DeveloperTour.destinations():
  var region=str(entry[1])
  if visited.has(region):continue
  visited[region]=true
  if not region in ["mirefen"]+ExpeditionRules.regions.keys():continue
  verify(DeveloperTour.route(region,entry[2]),"Actual region route "+region)
  var area=await scene(State.travel_scene())
  if "grace" in area:area.grace=99999
  ids=cast_audit(area,region)
  if region=="mirefen":
   for id in ["aldren_robe","iona","sella","jory","elian"]:verify(ids.has(id),"Live Reedcross story identity "+id)
  else:
   var info=ExpeditionRules.regions[region]
   verify(ids.has(NarrativeArt.speaker_id(info.quest_npc)),"Living chapter guide is unique "+str(info.quest_npc))
   verify(ids.has(NarrativeArt.speaker_id(info.side_npc)),"Living chapter side character is unique "+str(info.side_npc))
   if region=="mournglen":verify(ids.has("seren"),"Actual Seren reunion art")
   if region=="canopy":verify(ids.has("taran"),"Actual rescued Taran mentor art")
 # Actual final battle through the normal scene entry.
 for entry in DeveloperTour.bosses():
  if not ("aldren" in str(entry[0]).to_lower() or "vaelor" in str(entry[0]).to_lower()):continue
  verify(DeveloperTour.fight(entry),"Actual royal boss route "+str(entry[0]))
  var battle=await scene("res://scenes/battle.tscn")
  var actor=battle.actors.Goblin
  verify(actor.retro_sprite is NarrativeActorSprite,"Royal confrontation uses real authored armor")
  var sprite=actor.retro_sprite as NarrativeActorSprite
  verify(sprite.royal_combat and sprite.hframes==8 and sprite.vframes==4,"Royal combat has real directional attack poses")
  sprite.start_action("Attack",1.0);sprite.refresh_frame()
  verify(sprite.frame_coords.x==3,"Actual action selects authored attack frame")
  verify(sprite.texture.get_width()==1536 and sprite.texture.get_height()==512,"Composed royal atlas complete")
 State.end_tour()
 verify(FileAccess.get_file_as_bytes(State.SAVE)==original,"Normal player save unchanged")
 print("Narrative cast coverage: ",checks," checks; ",failures," failures")
 await Sound.stop_all()
 get_tree().quit(1 if failures else 0)
