class_name UI
extends RefCounted
# Avoid RGB-subpixel glyph atlases and very small HUD fonts on the Windows
# compatibility renderer. Use the built-in, freely usable face, with a
# private FontFile so no other theme/resource is mutated.
static var hud_font:Font
static func readable_font()->Font:
 if hud_font==null:
  var fallback=ThemeDB.fallback_font
  if fallback is FontFile:
   var face:FontFile=fallback.duplicate()
   face.antialiasing=TextServer.FONT_ANTIALIASING_GRAY
   face.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_DISABLED
   face.multichannel_signed_distance_field=false
   face.hinting=TextServer.HINTING_LIGHT
   face.generate_mipmaps=false
   hud_font=face
  else:hud_font=fallback
 return hud_font
static func readable_label(label_:Label,points:int=18):
 label_.add_theme_font_override("font",readable_font())
 label_.add_theme_font_size_override("font_size",points)
 label_.add_theme_color_override("font_color",Color("fff0d6"))
 label_.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
 label_.add_theme_constant_override("shadow_offset_x",0)
 label_.add_theme_constant_override("shadow_offset_y",0)
 label_.add_theme_constant_override("outline_size",0)
static func dark_panel(parent:Node,position_:Vector2,size_:Vector2)->Panel:
 var panel_=Panel.new()
 parent.add_child(panel_)
 panel_.position=position_
 panel_.size=size_
 panel_.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var style=StyleBoxFlat.new()
 style.bg_color=Color(.045,.075,.11,.96)
 style.border_color=Color("927e52")
 style.set_border_width_all(1)
 style.set_corner_radius_all(8)
 panel_.add_theme_stylebox_override("panel",style)
 return panel_
static func vital_meter(parent:Node,width:float,height:float,color:Color)->Dictionary:
 var bar=ProgressBar.new()
 parent.add_child(bar)
 bar.custom_minimum_size=Vector2(width,height)
 bar.size=Vector2(width,height)
 bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 bar.show_percentage=false
 bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
 bar.min_value=0.;bar.max_value=1.;bar.step=1.
 var bg=StyleBoxFlat.new()
 bg.bg_color=Color("172331")
 bg.border_color=Color("6d7682")
 bg.set_border_width_all(1)
 bg.set_corner_radius_all(5)
 var fill=StyleBoxFlat.new()
 fill.bg_color=color
 fill.set_corner_radius_all(5)
 bar.add_theme_stylebox_override("background",bg)
 bar.add_theme_stylebox_override("fill",fill)
 var label_=Label.new()
 bar.add_child(label_)
 label_.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 label_.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 label_.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label_.mouse_filter=Control.MOUSE_FILTER_IGNORE
 readable_label(label_,18)
 return {"bar":bar,"label":label_,"fill":fill,"color":color}
static func set_meter(meter:Dictionary,caption:String,value:int,maximum:int,warn_low:bool=false):
 var cap=maxi(1,maximum)
 var amount=clampi(value,0,cap)
 meter.bar.max_value=cap
 meter.bar.value=amount
 var text_="%s  %s / %s"%[caption,amount,cap]
 if meter.label.text!=text_:meter.label.text=text_
 meter.fill.bg_color=Color("8a4145") if warn_low and (float(amount)/cap)<.25 else meter.color
static func companion_vitals(hero:Dictionary)->Dictionary:
 var companion:Dictionary=hero.get("companion",{})
 var id=str(companion.get("current","intro_wolf"))
 var record:Dictionary=companion.get("records",{}).get(id,{})
 var active=bool(companion.get("active",false))
 if id=="intro_wolf":
  return {"name":"Mira's Wolf","level":0,"hp":int(companion.get("intro_hp",55)),"max_hp":55,"active":active,"loan":true}
 var definition:Dictionary=CompanionRules.data.get(id,{"name":"Companion","hp":55})
 var max_hp=int(definition.hp)+int(record.get("level",1))*3+CompanionRules.pet_bonus(hero,"max_hp")
 return {"name":str(definition.name),"level":int(record.get("level",1)),"hp":int(record.get("hp",max_hp)),"max_hp":max_hp,"active":active,"loan":false}
static func panel(parent: Node, position: Vector2, size: Vector2) -> VBoxContainer:
 var layer=CanvasLayer.new()
 parent.add_child(layer)
 var panel_=PanelContainer.new()
 layer.add_child(panel_)
 var theme_=Theme.new()
 theme_.default_font=readable_font()
 theme_.default_font_size=17
 var frame=StyleBoxFlat.new()
 frame.bg_color=Color(0.055,0.095,0.15,0.94)
 frame.border_color=Color("b6a272")
 frame.set_border_width_all(2)
 frame.set_corner_radius_all(10)
 frame.content_margin_left=14
 frame.content_margin_right=14
 frame.content_margin_top=10
 frame.content_margin_bottom=10
 theme_.set_stylebox("panel","PanelContainer",frame)
 for style in ["normal","hover","pressed","focus"]:
  var button_style=StyleBoxFlat.new()
  button_style.bg_color=Color("35516c") if style=="hover" else Color("1c3046")
  button_style.set_corner_radius_all(5)
  button_style.content_margin_top=7
  button_style.content_margin_bottom=7
  button_style.content_margin_left=12
  theme_.set_stylebox(style,"Button",button_style)
 theme_.set_color("font_color","Label",Color("f5e8cc"))
 panel_.theme=theme_
 panel_.position=position
 panel_.size=size
 var scroll=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
 panel_.add_child(scroll)
 var v=VBoxContainer.new()
 v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 scroll.add_child(v)
 return v
static func label(parent: Node, text_: String) -> Label:
 var l=Label.new()
 l.text=text_
 if parent is VBoxContainer:
  l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 parent.add_child(l)
 return l
static func button(parent: Node, text_: String, action: Callable) -> Button:
 var b=Button.new()
 b.text=text_
 if parent is VBoxContainer: b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 parent.add_child(b)
 b.pressed.connect(action)
 return b
