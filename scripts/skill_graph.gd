class_name SkillGraph
extends Control
signal selected(id: String)
var class_name_="Paladin"
var family=""
var nodes: Array=[]
var buttons: Dictionary={}
var selected_id="oath"
var learned: Array=[]
var point_budget=-1
var tint=Color("d8bc78")
func configure(class_: String):
 class_name_=class_
 family=""
 nodes=State.classes[class_].nodes
 learned=State.hero.skills[class_]
 tint=Color(State.classes[class_].color)
 build()
func configure_weapon(type_: String):
 family=type_
 nodes=State.weapon_trees[type_]
 learned=State.hero.weapon_skills[type_]
 tint=Color("9dc6df")
 build()
func configure_companion(id:String):
 point_budget=int(State.hero.companion.records.get(id,{}).get("points",0))
 family="companion"
 nodes=State.companions[id].nodes
 learned=State.hero.companion.records.get(id,{}).get("skills",[])
 tint=Color(State.companions[id].color)
 build()
func build():
 for child in get_children(): child.queue_free()
 buttons.clear()
 for node in nodes:
  var id: String=node.id
  var button=Button.new()
  button.custom_minimum_size=Vector2(162,62)
  var prerequisites:Array=node.get("prerequisites",node.get("requires",[]))
  var budget=point_budget if point_budget>=0 else int(State.hero.points)
  var locked=int(node.cost)>budget or not prerequisites.all(func(id_):return learned.has(id_))
  var badge=""
  if not family.is_empty() and family!="companion":badge="MOVE · " if not node.get("grants",[]).is_empty() else "PASSIVE · "
  button.text=node.name+"\n"+badge+("LEARNED" if learned.has(id) else "%s %s" % [int(node.cost),"BP" if family=="companion" else "SP"])
  button.tooltip_text=node.description
  button.theme=UI.retro_theme()
  if learned.has(id):button.theme_type_variation="SkillLearned"
  elif locked:button.theme_type_variation="SkillLocked"
  button.add_theme_font_override("font",UI.readable_font())
  button.add_theme_font_size_override("font_size",16)
  button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
  button.pressed.connect(func():
   selected_id=id
   selected.emit(id)
   queue_redraw())
  add_child(button)
  buttons[id]=button
 resized.connect(layout,CONNECT_ONE_SHOT)
 layout()
func center_of(node: Dictionary) -> Vector2:
 return Vector2(100+float(node.position[0])*(size.x-200),40+float(node.position[1])*(size.y-80))
func layout():
 for node in nodes: buttons[node.id].position=center_of(node)-Vector2(81,31)
 queue_redraw()
func _draw():
 draw_style_box(UI.frame_style(),Rect2(Vector2.ZERO,size))
 for i in range(42):
  var p=Vector2(14+fmod(i*117.3,maxf(1,size.x-28)),14+fmod(i*73.8,maxf(1,size.y-28)))
  draw_rect(Rect2(p,Vector2(2,2)),Color(0.74,.65,.44,.27))
 for node in nodes:
  var center=center_of(node)
  var requirements: Array=node.get("prerequisites",node.get("requires",[])) if not family.is_empty() else node.requires
  for prerequisite in requirements:
   var source: Dictionary={}
   for candidate in nodes:
    if candidate.id==prerequisite: source=candidate
   if not source.is_empty(): draw_line(center,center_of(source),tint if learned.has(node.id) else Color("42536a"),2,true)
  if node.id==selected_id:
   for side in [-1,1]:
    var marker=Vector2(center.x+side*84,center.y)
    draw_colored_polygon(PackedVector2Array([marker+Vector2(side*5,-7),marker+Vector2(0,0),marker+Vector2(side*5,7)]),Color("ffe1a2"))
