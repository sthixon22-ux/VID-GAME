class_name UI
extends RefCounted
# Avoid RGB-subpixel glyph atlases and very small HUD fonts on the Windows
# compatibility renderer. Use the built-in, freely usable face, with a
# private FontFile so no other theme/resource is mutated.
static var hud_font:Font
static var classic_theme:Theme
const CLASSIC_THEME="res://assets/retro_ui/retro_theme.tres"
## One shared theme keeps the handcrafted art reusable across every menu and
## avoids allocating styles/textures repeatedly during long play sessions.
static func retro_theme()->Theme:
 if classic_theme==null:
  var resource=load(CLASSIC_THEME) as Theme
  classic_theme=resource.duplicate()
  classic_theme.default_font=readable_font()
 return classic_theme
static func frame_style()->StyleBox:
 return retro_theme().get_stylebox("panel","Panel")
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
 panel_.add_theme_stylebox_override("panel",frame_style())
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
 bg.bg_color=Color("141829")
 bg.border_color=Color("b18a4e")
 bg.set_border_width_all(2)
 bg.set_corner_radius_all(4)
 bg.shadow_color=Color("161122")
 bg.shadow_size=1
 var fill=StyleBoxFlat.new()
 fill.bg_color=color
 fill.border_color=color.lightened(.26)
 fill.set_border_width_all(1)
 fill.set_corner_radius_all(3)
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
 var tint=Color("8a4145") if warn_low and (float(amount)/cap)<.25 else meter.color
 if meter.fill.bg_color!=tint:
  meter.fill.bg_color=tint
  meter.fill.border_color=tint.lightened(.26)
static func companion_vitals(hero:Dictionary)->Dictionary:
 var companion:Dictionary=hero.get("companion",{})
 var id=str(companion.get("current","intro_wolf"))
 var record:Dictionary=companion.get("records",{}).get(id,{})
 var active=bool(companion.get("active",false))
 if id=="intro_wolf":
  return {"name":"Mira's Wolf","level":0,"hp":int(companion.get("intro_hp",55)),"max_hp":55,"active":active,"loan":true}
 var definition:Dictionary=CompanionRules.data.get(id,{"name":"Companion","hp":55})
 var max_hp=int(definition.hp)+int(record.get("level",1))*3+CompanionRules.pet_bonus(hero,"max_hp")
 return {"name":CompanionRules.display_name(hero,id),"level":int(record.get("level",1)),"hp":int(record.get("hp",max_hp)),"max_hp":max_hp,"active":active,"loan":false}
static func companion_name_field(parent:Node,id:String,current:String="")->LineEdit:
 label(parent,"Companion name (optional)")
 var edit=LineEdit.new()
 edit.max_length=CompanionRules.NICKNAME_LIMIT
 edit.placeholder_text=CompanionRules.species_name(id)
 edit.text=CompanionRules.clean_nickname(current)
 edit.custom_minimum_size=Vector2(0,36)
 edit.tooltip_text="Leave blank to use the default species name."
 parent.add_child(edit)
 return edit
static func panel(parent: Node, position: Vector2, size: Vector2, scrollable: bool = true) -> VBoxContainer:
 var layer=CanvasLayer.new()
 parent.add_child(layer)
 var panel_=PanelContainer.new()
 layer.add_child(panel_)
 panel_.theme=retro_theme()
 panel_.position=position
 panel_.size=size
 var v=VBoxContainer.new()
 v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 if scrollable:
  var scroll=ScrollContainer.new()
  scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
  panel_.add_child(scroll)
  scroll.add_child(v)
 else:
  # Fixed-size HUD cards hold a known handful of fields. A scrollbar on
  # these steals gauge width and can clip the final health value.
  panel_.add_child(v)
 return v
static func label(parent: Node, text_: String) -> Label:
 var l=Label.new()
 l.text=text_
 if text_.length()<54 and text_.length()>3 and text_==text_.to_upper() and text_!=text_.to_lower() and not text_.contains("\n"):
  l.add_theme_color_override("font_color",Color("f3cf81"))
 if parent is VBoxContainer:
  l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 parent.add_child(l)
 return l
static func button(parent: Node, text_: String, action: Callable) -> Button:
 var b=Button.new()
 b.text=text_
 b.theme=retro_theme()
 if parent is VBoxContainer: b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 parent.add_child(b)
 b.pressed.connect(action)
 return b
