class_name TrailMap
extends Control
var hero_position=Vector3.ZERO
var dungeon=false
var markers:Array=[]
var floor_cells:Dictionary={}
var routes:Array=[]
var houses:Array=[]
func point(pos:Vector3)->Vector2:
 var region=str(State.hero.journey.region)
 if ExpeditionRules.is_region(region):return Vector2(105+pos.x*2.04,26+(pos.z+65)/90.0*150)
 if ExpeditionRules.is_dungeon(region):return Vector2(105+pos.x*3.7,166+pos.z*3.25)
 if region=="reliquary":return Vector2(105+pos.x*3.4,166+pos.z*2.85)
 if region=="mirefen":return Vector2(105+pos.x*3.05,26+(pos.z+25)/40.0*150)
 if region=="mirefen_river":return Vector2(105+pos.x*2.92,26+(pos.z+68)/78.0*150)
 if dungeon:return Vector2(105+pos.x*3.8,164+pos.z*4.0)
 return Vector2(13+(pos.x+27)/105.0*184,26+(pos.z+81)/98.0*150)
func polygon(points:Array,color_:Color):
 var mapped=PackedVector2Array()
 for p in points:mapped.append(point(Vector3(p[0],0,p[1])))
 draw_colored_polygon(mapped,color_)
 mapped.append(mapped[0]);draw_polyline(mapped,color_.lightened(.28),1.0,true)
func patch(x0:float,x1:float,z0:float,z1:float,color_:Color):
 polygon([[x0,z0],[x1,z0],[x1,z1],[x0,z1]],color_)
func trail(points:Array,width_:float=2.0):
 if points.size()<2:return
 var mapped=PackedVector2Array()
 for p in points:mapped.append(point(p))
 draw_polyline(mapped,Color("c8b586"),width_,true)
func _draw():
 draw_style_box(frame(),Rect2(Vector2.ZERO,size))
 var region=str(State.hero.journey.region)
 if ExpeditionRules.is_region(region):
  var fill=Color(ExpeditionRules.regions[region].color).darkened(.40)
  patch(-43,43,-65,25,fill)
  for line in routes:trail(line,2.)
  for house in houses:draw_rect(Rect2(point(house)-Vector2(4,3),Vector2(8,6)),Color("a48a6a"))
  for location in ExpeditionRules.regions[region].locations:
   var p=Vector3(location[0],0,location[1])
   draw_arc(point(p),3.5,0,TAU,12,Color("d5c49a"),1.0,true)
 elif region=="mirefen":
  patch(-28,28,-25,15,Color("747954"))
  for line in routes:trail(line,2.7)
  for house in houses:draw_rect(Rect2(point(house)-Vector2(4,5),Vector2(8,10)),Color("a28a64"))
 elif region=="mirefen_river":
  patch(-30,30,-68,10,Color("777958"))
  for line in routes:trail(line,2)
  for r in MirefenLayout.WATER:patch(r.position.x,r.end.x,r.position.y,r.end.y,Color("365d67"))
  for r in MirefenLayout.BRIDGES:patch(r.position.x,r.end.x,r.position.y,r.end.y,Color("c8b586"))
 elif dungeon:
  for cell in floor_cells:
   var center=point(Vector3(cell.x*2,0,cell.y*2))
   var extent=(point(Vector3(cell.x*2+1,0,cell.y*2+1))-center).abs()
   draw_rect(Rect2(center-extent,extent*2),Color("627678"))
 else:
  polygon([[-27,17],[-27,-81],[78,-81],[78,-31],[18,-31],[18,17]],Color("46654d"))
  patch(-27,16.2,-16,17,Color("7f7659"))
  patch(19.8,78,-81,-31,Color("74814f"))
  patch(16.2,19.8,-81,17,Color("6296a3"))
  # The invalid south-eastern notch has no land; draw only the river lip.
  trail(Forest.ROUTE,2.3)
  for house in houses:draw_rect(Rect2(point(house)-Vector2(3.7,3.2),Vector2(7.4,6.4)),Color("a3936e"))
 for marker in markers:
  draw_circle(point(marker.position),3,marker.color)
 var hero_dot=point(hero_position)
 draw_colored_polygon(PackedVector2Array([hero_dot+Vector2(0,-7),hero_dot+Vector2(6,0),hero_dot+Vector2(0,7),hero_dot+Vector2(-6,0)]),Color("432a29"))
 draw_colored_polygon(PackedVector2Array([hero_dot+Vector2(0,-5),hero_dot+Vector2(4,0),hero_dot+Vector2(0,5),hero_dot+Vector2(-4,0)]),Color("fff0bd"))
 var title=region.to_upper().replace("_"," ")
 if ExpeditionRules.is_region(region):title=String(ExpeditionRules.regions[region].name).to_upper()
 elif region=="reliquary":title="SUNKEN RELIQUARY"
 elif region=="mirefen":title="N · REEDCROSS"
 elif region=="mirefen_river":title="N · MIREFEN RIVER"
 elif not ExpeditionRules.is_dungeon(region):title="SANCTUARY" if dungeon else "N · WILLOWBROOK TRAIL"
 var font=UI.readable_font()
 var short_title=title
 while font.get_string_size(short_title,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x>size.x-24 and short_title.length()>4:short_title=short_title.substr(0,short_title.length()-2)+"…"
 draw_string(font,Vector2(12,21),short_title,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("fff0d6"))
func frame()->StyleBox:
 return UI.frame_style()
