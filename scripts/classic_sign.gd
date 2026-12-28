class_name ClassicSign
extends Label3D
## With the orthographic camera far above the map, camera-distance culling
## hides every old text label. Fade at the hero's actual ground distance
## instead, retaining only the immediate sign or NPC name. Interaction
## itself remains the colored FieldCue and contextual HUD, not white text.
var next_update:=0.0
func _ready():
 visibility_range_end=0.0
 modulate.a=0.0
 outline_modulate.a=0.0
func _process(delta:float):
 next_update-=delta
 if next_update>0:return
 next_update=.12
 var scene=get_tree().current_scene
 if not is_instance_valid(scene) or not "hero" in scene or not is_instance_valid(scene.hero):
  modulate.a=0.0
  outline_modulate.a=0.0
  return
 var offset=global_position-scene.hero.global_position
 var d=Vector2(offset.x,offset.z).length()
 var opacity=1.0-smoothstep(2.6,4.0,d)
 modulate.a=opacity
 # Fade the outline too: otherwise distant glyphs appear as a black ghost.
 outline_modulate.a=opacity
