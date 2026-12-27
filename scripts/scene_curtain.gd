class_name SceneCurtain
extends CanvasLayer
# The loading handoff reads as crossing a threshold: fade out after the
# door opens and reveal the location in the destination, never teleport
# the player while the old scene is still writing position into the save.
static func cross(host:Node,destination:String,done:Callable):
 if UserSettings.minimal_animations:
  done.call()
  return
 var curtain=SceneCurtain.new();curtain.layer=100;host.add_child(curtain)
 var shade=ColorRect.new();shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);shade.color=Color(0.028,.036,.045,0.0);curtain.add_child(shade)
 var text_=Label.new();shade.add_child(text_);text_.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);text_.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;text_.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 text_.text=destination;text_.modulate.a=0.;text_.add_theme_font_size_override("font_size",32);text_.add_theme_color_override("font_color",Color("e8c996"))
 var fade=host.create_tween().set_parallel(true)
 fade.tween_property(shade,"color:a",1.0,.30)
 fade.tween_property(text_,"modulate:a",1.0,.34)
 fade.chain().tween_interval(.10)
 fade.chain().tween_callback(done)
