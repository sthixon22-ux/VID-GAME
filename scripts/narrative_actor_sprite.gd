class_name NarrativeActorSprite
extends RetroActorSprite
## Narrative actors use real authored three-direction full body sprites;
## the fourth direction mirrors the painted right profile. Combat kings
## additionally have an actual painted attack pose and inherited animation.
var npc_id=""
var npc_region=""
var sheet_column=0
var royal_combat=false
func use_humanoid(_gear:Dictionary,_appearance:Dictionary,_court:String="",_horns:bool=false,_weapon_hidden:bool=false):
 var host=get_parent()
 npc_id=str(host.get_meta("npc_identity","traveler"))
 npc_region=str(host.get_meta("npc_region","forest"))
 royal_combat=NarrativeArt.sheet_info(npc_id).x==7
 living=true;hover=false;art_cell=NarrativeArt.CELL
 pixel_size=(2.75 if npc_id in ["aldren_battle","vaelor_battle"] else 2.45 if npc_id=="aldren_robe" else 2.28)/float(art_cell)
 # The 6 pixel source bottom margin and visible feet align to world zero.
 offset=Vector2(0,float(art_cell)*.5-6.)
 atlas_row=0
 identity="hero:npc:"+npc_id
 if royal_combat:
  texture=NarrativeArt.battle_texture(npc_id);hframes=8;vframes=4
 elif npc_id in NarrativeArt.ROLES:
  texture=NarrativeArt.role_color(npc_id,npc_region);hframes=1;vframes=3;sheet_column=0
 else:
  var e=NarrativeArt.sheet_info(npc_id)
  texture=NarrativeArt.sheet_texture(e.x);hframes=NarrativeArt.SHEETS[e.x].size();vframes=e.z;sheet_column=e.y
 set_meta("retro_identity","npc:"+npc_id)
 set_meta("npc_identity",npc_id)
 set_meta("detailed_sprite",true)
 set_meta("narrative_art",true)
 refresh_frame()
func refresh_frame():
 if texture==null:return
 if royal_combat:
  flip_h=false
  super.refresh_frame()
  return
 last_direction=direction()
 flip_h=last_direction==3
 frame_coords=Vector2i(sheet_column,[0,1,2,1][last_direction])
func _process(delta:float):
 super._process(delta)
 if not royal_combat and moving:
  # Mira's authored escort uses her real side/back views while walking;
  # preserve physical motion and add a subtle stride lift at her rig.
  position.y+=absf(sin(elapsed*(13. if running else 9.)))*.045
