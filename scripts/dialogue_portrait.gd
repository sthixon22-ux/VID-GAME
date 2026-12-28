class_name DialoguePortrait
extends RefCounted
## Dialogue deliberately does not allocate a live 3D viewport or rebuild a
## complete actor on each line. Existing original portrait art is imported
## once, shared by all scenes, and cannot become a stale ViewportTexture.
## An unillustrated speaker (including the customizable hero) gets a
## named text-only line, never a white box or an unrelated stock face.
const PORTRAITS={
 "Mira":"res://assets/retro_ui/mira_portrait.svg",
 "The Hollow Warden":"res://assets/retro_ui/warden_portrait.svg",
 "Wolf":"res://assets/retro_ui/wolf_portrait.svg"
}
static var cached:Dictionary={}
static func texture_for(who:String)->Texture2D:
 var authored=NarrativeArt.portrait(who)
 if authored!=null:return authored
 if not PORTRAITS.has(who):return null
 if not cached.has(who):cached[who]=load(PORTRAITS[who]) as Texture2D
 return cached[who]
