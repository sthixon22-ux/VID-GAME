from pathlib import Path
p=Path(__file__).resolve().parents[1]/'assets'/'retro_ui'
def write(name, svg):
    (p/(name+'.svg')).write_text(svg)
def plaque(name, edge, brass, glint, top, middle, bottom, leaf, shade):
    # Verdant Oath's own clipped/jointed metal-work silhouette: no capsule,
    # mirror highlight stripe or familiar borrowed game art.
    write(name, f'''<svg xmlns="http://www.w3.org/2000/svg" width="96" height="40" viewBox="0 0 96 40">
    <path d="M8 1H88L95 8v26l-6 5H7L1 33V8Z" fill="#201824"/>
    <path d="M8 1H88L95 8v24l-7 6H8L1 31V8Z" fill="{edge}"/>
    <path d="M9 3H87L92 8v23l-5 4H9l-5-4V8Z" fill="{brass}"/>
    <path d="M10 5H86l4 4v20l-4 4H10l-4-4V9Z" fill="{shade}"/>
    <path d="M12 7H84l4 4v16l-4 4H12l-4-4V11Z" fill="{middle}"/>
    <path d="M12 7H84l4 4v2H8v-2Z" fill="{top}"/>
    <path d="M8 27h80l-4 4H12Z" fill="{bottom}"/>
    <path d="M11 3H85" stroke="{glint}" stroke-width="1"/>
    <path d="M10 32H86" stroke="{edge}" stroke-width="1"/>
    <path d="M3 10v8M93 10v8" stroke="{glint}" stroke-width="1"/>
    <!-- A small brass leaf clasp on each end, distinct from a glossy pill. -->
    <g fill="{leaf}" stroke="{shade}" stroke-width=".65">
      <path d="M10 14l4 4-4 7-3-5Z"/>
      <path d="M86 14l-4 4 4 7 3-5Z"/>
    </g>
    <path d="M10 17v5M86 17v5" stroke="{glint}" stroke-width=".9" stroke-linecap="square"/>
    </svg>''')
plaque('button_red','#5e3930','#c99b57','#f1d195','#833843','#682b35','#943f40','#bd9255','#37212e')
plaque('button_hover','#82532f','#e4bf77','#fff1b1','#a04b49','#863744','#b65747','#e7c478','#512c36')
plaque('button_pressed','#4c302c','#a87a43','#c5a36d','#622a35','#4d212c','#743339','#a17d43','#2b1b24')
plaque('button_disabled','#4b4043','#91816c','#b0a28d','#45414a','#363943','#514f57','#7e766a','#2a2b34')
plaque('button_learned','#57472e','#c9af65','#f7e3a3','#627951','#375d43','#55794d','#cfb76d','#293c32')
plaque('button_learned_hover','#7d5f37','#e7cf88','#fff2bd','#7d985b','#49734b','#6a8c54','#ebd390','#3a5238')
plaque('button_locked','#403d4a','#8f8065','#c0ad82','#505164','#373b4c','#575c68','#8c8172','#2b2938')
plaque('button_locked_hover','#605142','#c6a16c','#eedaad','#65586b','#494a5d','#726578','#c1a275','#3c3142')
write('focus','''<svg xmlns="http://www.w3.org/2000/svg" width="96" height="40" viewBox="0 0 96 40"><path d="M8 1H88l7 7v24l-7 7H8l-7-7V8Z" fill="none" stroke="#fff0b4" stroke-width="1.5"/><path d="M3 11v16m90-16v16" fill="none" stroke="#fff4bf" stroke-width="2"/></svg>''')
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
    add_tex(n,'button_'+n,20,20,11,12,(15,15,6,6))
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
