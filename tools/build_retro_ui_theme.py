from pathlib import Path
p=Path(__file__).resolve().parents[1]/'assets'/'retro_ui'
def write(name, svg):
    (p/(name+'.svg')).write_text(svg)
def pill(name, outer, border, glint, top, mid, bottom, shine, shadow, focus=False):
    write(name, f'''<svg xmlns="http://www.w3.org/2000/svg" width="96" height="40" viewBox="0 0 96 40">
    <rect x="1" y="2" width="94" height="37" rx="18" fill="#29162a"/>
    <rect x="1" y="1" width="94" height="37" rx="18" fill="{outer}"/>
    <rect x="3.5" y="3" width="89" height="32" rx="15.5" fill="{border}"/>
    <path d="M88 17H8C9 10 14 5 22 5h52c8 0 13 5 14 12z" fill="{glint}"/>
    <rect x="6" y="5.5" width="84" height="28" rx="13.5" fill="{top}"/>
    <path d="M6.4 19H89.6v1.1c0 7.3-5.8 13-13 13H19.4c-7.2 0-13-5.7-13-13Z" fill="{mid}"/>
    <path d="M9 26H87c-2 4.4-6 7.1-11 7.1H20C15 33.1 11 30.4 9 26Z" fill="{bottom}"/>
    <rect x="18" y="7.5" width="60" height="3.5" rx="1.75" fill="{shine}"/>
    <path d="M9 24c0 2.3 2.9 5.8 5.8 7.2M87 24c0 2.3-2.9 5.8-5.8 7.2" fill="none" stroke="{shadow}" stroke-width="1.1" stroke-linecap="round"/>
    </svg>''')
pill('button_red','#7d451c','#e5b94a','#fff1a0','#811e2d','#b62f36','#e25842','#d86c66','#74302b')
pill('button_hover','#835921','#ffe26e','#fff7bb','#9c2d33','#d14840','#f47e52','#ffae8e','#92422e')
pill('button_pressed','#663616','#cb8d30','#f3ce6e','#5c192b','#9c2332','#c54534','#bf4e51','#602126')
pill('button_disabled','#4a3c42','#857459','#b3a181','#393a43','#494851','#56545d','#73717a','#302c37')
pill('button_learned','#705124','#e8ca73','#fff0bf','#755726','#a27833','#c89d43','#dec381','#74542e')
pill('button_learned_hover','#816027','#f8de8e','#ffefb7','#8f682d','#b99142','#d9b555','#f2d692','#8a6433')
pill('button_locked','#433c4e','#897b63','#b7a995','#313046','#47465c','#5b596f','#7e7b8e','#36364a')
pill('button_locked_hover','#635042','#cda76d','#f7d493','#544451','#6d5762','#856a6c','#ab8d8f','#56434d')
write('focus','''<svg xmlns="http://www.w3.org/2000/svg" width="96" height="40" viewBox="0 0 96 40"><rect x="0.8" y="0.8" width="94.4" height="38.4" rx="19" fill="none" stroke="#fff4bb" stroke-width="1.6"/><path d="M9 11 5 20l4 9m78-18 4 9-4 9" fill="none" stroke="#fff4bc" stroke-width="2"/></svg>''')
# Complete 9-slice; large corners feature angular pressed-metal fittings.
write('frame','''<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
<defs><linearGradient id="n" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#22213b"/><stop offset="1" stop-color="#101829"/></linearGradient></defs>
<path d="M6 1H58L63 6V58L58 63H6L1 58V6Z" fill="#131421"/>
<path d="M7 2H57L62 7V57L57 62H7L2 57V7Z" fill="#ad7833"/>
<path d="M9 4H55L60 9V55L55 60H9L4 55V9Z" fill="#1c1a2d"/>
<path d="M9 5H55L59 9V55L55 59H9L5 55V9Z" fill="url(#n)"/>
<path d="M10 6H54M6 10V54" stroke="#dcb66b" stroke-width="1" opacity=".8"/>
<path d="M10 58H54M58 10V54" stroke="#8f6435" stroke-width="1"/>
<g fill="#221b2e" stroke="#e3b85b" stroke-width="1.3">
 <path d="M3 3h8v8H3z"/><path d="M53 3h8v8h-8z"/>
 <path d="M3 53h8v8H3z"/><path d="M53 53h8v8h-8z"/>
</g><g fill="#fff0a2">
<path d="M7 4 10 7 7 10 4 7Z"/><path d="M57 4 60 7 57 10 54 7Z"/>
<path d="M7 54 10 57 7 60 4 57Z"/><path d="M57 54 60 57 57 60 54 57Z"/></g>
<g fill="#9d672c"><path d="M7 6 8 7 7 8 6 7Z"/><path d="M57 6 58 7 57 8 56 7Z"/><path d="M7 56 8 57 7 58 6 57Z"/><path d="M57 56 58 57 57 58 56 57Z"/></g>
</svg>''')
# Smaller inset for meters & text fields. Use frame gradient without corner studs.
write('inset','''<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32"><path d="M4 1h24l3 3v24l-3 3H4l-3-3V4Z" fill="#301e28"/><path d="M5 3h22l2 2v22l-2 2H5l-2-2V5Z" fill="#91693b"/><path d="M6 4h20l2 2v20l-2 2H6l-2-2V6Z" fill="#151629"/><path d="M5 8V5H8M24 5h3v3" stroke="#e1be79" fill="none"/></svg>''')
write('arrow','''<svg xmlns="http://www.w3.org/2000/svg" width="20" height="16"><path fill="#472831" d="M1 3h18l-9 12Z"/><path fill="#f9d47a" d="M3 2h14l-7 10Z"/><path fill="#fff4b0" d="M3 2h14v2H3z"/></svg>''')
for name,on in [('switch_on',True),('switch_off',False)]:
    write(name,f'''<svg xmlns="http://www.w3.org/2000/svg" width="40" height="20"><rect x="1" y="1" width="38" height="18" rx="8" fill="#3c2d32" stroke="#d4a554"/><rect x="3" y="3" width="34" height="14" rx="6" fill="{'#285a44' if on else '#6c2534'}"/><circle cx="{29 if on else 11}" cy="10" r="6" fill="#e8bd61" stroke="#6e4726"/><path d="M{26 if on else 8} 7h6" stroke="#fff0b1"/></svg>''')
write('knob','''<svg xmlns="http://www.w3.org/2000/svg" width="16" height="22"><path d="M8 1 15 7v8l-7 6-7-6V7Z" fill="#291b2f" stroke="#d3a851"/><path d="M8 3 13 8v6l-5 5-5-5V8Z" fill="#b77a39"/><path d="M8 3 12 8 8 10 4 8Z" fill="#ffdf8e"/></svg>''')
write('knob_hover','''<svg xmlns="http://www.w3.org/2000/svg" width="16" height="22"><path d="M8 1 15 7v8l-7 6-7-6V7Z" fill="#75452a" stroke="#fff0a4"/><path d="M8 3 13 8v6l-5 5-5-5V8Z" fill="#dc9c40"/><path d="M8 3 12 8 8 10 4 8Z" fill="#fff5b2"/></svg>''')
# Generate readable native Godot theme. Styles share textures (no rendering atlases churn).
files=[x.stem for x in p.glob('*.svg') if not x.stem.endswith('_portrait')]
files.sort()
exts={n:f'{i+1}_{n}' for i,n in enumerate(files)}
resources=[]
def add_tex(name,filename,l,r,t,b,cm):
    s=f'''[sub_resource type="StyleBoxTexture" id="{name}"]
texture = ExtResource("{exts[filename]}")
texture_margin_left = {float(l)}
texture_margin_right = {float(r)}
texture_margin_top = {float(t)}
texture_margin_bottom = {float(b)}
content_margin_left = {float(cm[0])}
content_margin_right = {float(cm[1])}
content_margin_top = {float(cm[2])}
content_margin_bottom = {float(cm[3])}
'''
    resources.append(s)
def add_flat(name,bg,border='0.57, 0.41, 0.22, 1',width=1,radius=2):
    resources.append(f'''[sub_resource type="StyleBoxFlat" id="{name}"]
bg_color = Color({bg})
border_color = Color({border})
border_width_left = {width}
border_width_top = {width}
border_width_right = {width}
border_width_bottom = {width}
corner_radius_top_left = {radius}
corner_radius_top_right = {radius}
corner_radius_bottom_left = {radius}
corner_radius_bottom_right = {radius}
content_margin_left = 4.0
content_margin_right = 4.0
content_margin_top = 3.0
content_margin_bottom = 3.0
''')
for n in ['red','hover','pressed','disabled','learned','learned_hover','locked','locked_hover']:
    add_tex(n,'button_'+n,20,20,11,12,(13,13,6,6))
add_tex('focus','focus',20,20,11,12,(4,4,3,3))
add_tex('frame','frame',13,13,13,13,(14,14,10,10))
add_tex('inset','inset',8,8,8,8,(11,11,6,6))
add_flat('selection','0.35, 0.19, 0.24, 1')
add_flat('track','0.095, 0.09, 0.15, 1')
add_flat('slider_fill','0.48, 0.22, 0.12, 1')
add_flat('scroll','0.19, 0.14, 0.20, 1')
add_flat('thumb','0.66, 0.43, 0.20, 1')
add_flat('thumb_lit','0.84, 0.62, 0.29, 1')
props=[]
def prop(col,val):props.append(col+' = '+val)
def style(typ,key,id):prop(typ+'/styles/'+key,f'SubResource("{id}")')
def icon(typ,key,id):prop(typ+'/icons/'+key,f'ExtResource("{exts[id]}")')
gold='Color(1, 0.91, 0.70, 1)'
bright='Color(1, 0.97, 0.80, 1)'
disabled='Color(0.66, 0.63, 0.58, 1)'
cream='Color(0.98, 0.94, 0.82, 1)'
for typ in ('Button','OptionButton','SkillLearned','SkillLocked'):
    if typ.startswith('Skill'):
        prop(typ+'/base_type','&"Button"')
    palette=('red','hover','pressed') if typ in ('Button','OptionButton') else ('learned','learned_hover','learned') if typ=='SkillLearned' else ('locked','locked_hover','locked')
    for key,id in zip(('normal','hover','pressed'),palette):
        style(typ,key,id)
    style(typ,'disabled','disabled')
    style(typ,'focus','focus')
    for k,c in [('font_color',gold),('font_hover_color',bright),('font_pressed_color',bright),('font_focus_color',bright),('font_disabled_color',disabled),('font_outline_color','Color(0.23, 0.09, 0.13, 1)')]:
        prop(typ+'/colors/'+k,c)
    prop(typ+'/constants/outline_size','2')
    prop(typ+'/constants/h_separation','4')
icon('OptionButton','arrow','arrow')
prop('OptionButton/constants/arrow_margin','8')
style('PanelContainer','panel','frame')
style('Panel','panel','frame')
style('LineEdit','normal','inset')
style('LineEdit','focus','focus')
style('LineEdit','read_only','inset')
for k,c in [('font_color',cream),('font_selected_color',bright),('font_placeholder_color',disabled),('caret_color',gold),('selection_color','Color(0.39, 0.21, 0.25, 1)')]:
    prop('LineEdit/colors/'+k,c)
prop('Label/colors/font_color',cream)
prop('Label/colors/font_shadow_color','Color(0, 0, 0, 0)')
prop('Label/constants/shadow_offset_x','0')
prop('Label/constants/shadow_offset_y','0')
style('PopupMenu','panel','frame')
style('PopupMenu','hover','selection')
for k,c in [('font_color',cream),('font_hover_color',gold),('font_disabled_color',disabled)]:
    prop('PopupMenu/colors/'+k,c)
prop('PopupMenu/constants/v_separation','8')
style('TooltipPanel','panel','inset')
prop('TooltipLabel/colors/font_color',cream)
for typ in ('CheckButton','CheckBox'):
    for k,c in [('font_color',cream),('font_hover_color',bright),('font_pressed_color',gold),('font_disabled_color',disabled)]:
        prop(typ+'/colors/'+k,c)
    style(typ,'focus','focus')
for k,n in [('checked','switch_on'),('unchecked','switch_off'),('checked_disabled','switch_off'),('unchecked_disabled','switch_off')]:
    icon('CheckButton',k,n)
style('HSlider','slider','track')
style('HSlider','grabber_area','slider_fill')
style('HSlider','grabber_area_highlight','slider_fill')
for k,n in [('grabber','knob'),('grabber_highlight','knob_hover'),('grabber_disabled','knob')]:
    icon('HSlider',k,n)
for typ in ('VScrollBar','HScrollBar'):
    style(typ,'scroll','scroll')
    style(typ,'scroll_focus','track')
    style(typ,'grabber','thumb')
    style(typ,'grabber_highlight','thumb_lit')
    style(typ,'grabber_pressed','thumb_lit')
prop('HBoxContainer/constants/separation','5')
prop('VBoxContainer/constants/separation','4')
prop('GridContainer/constants/h_separation','5')
prop('GridContainer/constants/v_separation','4')
header=f'[gd_resource type="Theme" load_steps={len(exts)+len(resources)+1} format=3]\n\n'
for n in files: header+=f'[ext_resource type="Texture2D" path="res://assets/retro_ui/{n}.svg" id="{exts[n]}"]\n'
(p/'retro_theme.tres').write_text(header+'\n'+'\n'.join(resources)+'\n[resource]\ndefault_font_size = 17\n'+'\n'.join(props)+'\n')
