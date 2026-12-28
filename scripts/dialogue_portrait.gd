class_name DialoguePortrait
extends RefCounted
## Dialogue deliberately does not allocate a live 3D viewport or rebuild a
## complete actor on each line. Existing original portrait art is imported
## once, shared by all scenes, and cannot become a stale ViewportTexture.
## An unillustrated speaker (including the customizable hero) gets a
## named text-only line, never a white box or an unrelated stock face.
const PORTRAITS={
 "Mira":preload("res://assets/portraits/mira.svg"),
 "The Hollow Warden":preload("res://assets/portraits/warden.svg"),
 "Wolf":preload("res://assets/portraits/wolf.svg")
}
static func texture_for(who:String)->Texture2D:
 return PORTRAITS.get(who,null)
