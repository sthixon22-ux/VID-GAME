extends Node3D
var menu: VBoxContainer
var options: OptionsPanel
var clock=0.0
func _ready():
 options=OptionsPanel.new()
 add_child(options)
 Art.environment_(self)
 # A real little Willowbrook-style vignettescape behind the title menu,
 # built from the same retro world assets the player will encounter.
 for i in range(16): Art.tree(self,Vector3(sin(i*1.9)*8,0,cos(i*1.9)*8),1.0+float(i%3)*.12)
 var plaza=Art.box(self,Vector3(1.7,.025,-.2),Vector3(6.5,.07,7.8),Color.WHITE)
 plaza.material_override=Art.surface(Color("d1c5a3"),"stone",3)
 LandscapeEdge.trail(self,[Vector3(1,0,8),Vector3(1,0,3.8),Vector3(1,0,-5)],2.1,Art.surface(Color("c7ad80"),"dirt",1.4))
 RegionalArt.house(self,Vector3(-.8,0,-6.4),"forest","weapons")
 RegionalArt.house(self,Vector3(4.6,0,-6.4),"forest","items")
 var hero=Art.actor("Hero",State.hero.equipment)
 add_child(hero)
 hero.position=Vector3(-0.8,0,0)
 hero.rotation.y=PI-.3
 var wolf=Art.actor("Wolf")
 add_child(wolf)
 wolf.position=Vector3(0.8,0,0.6)
 var camera=Camera3D.new()
 add_child(camera)
 camera.projection=Camera3D.PROJECTION_ORTHOGONAL
 camera.size=10.8
 camera.position=Vector3(-3.0,17,10.8)
 camera.look_at(Vector3(-3.0,.4,0))
 camera.current=true
 menu=UI.panel(self,Vector2(70,90),Vector2(500,510))
 Sound.theme_("woodland")
 main_menu()
func clear():
 for c in menu.get_children():
  menu.remove_child(c)
  c.queue_free()
func main_menu():
 clear()
 if State.tour_active:
  UI.label(menu,"DEVELOPER WORLD TOUR · disposable adventure")
  UI.button(menu,"Tour destinations",func():get_tree().change_scene_to_file("res://scenes/developer_tour.tscn"))
  UI.button(menu,"Resume tour",func():get_tree().change_scene_to_file(State.travel_scene()))
  UI.button(menu,"Exit tour · restore normal adventure",func():State.end_tour();main_menu())
  return
 if not FileAccess.file_exists(State.SAVE): State.new_adventure()
 var title=UI.label(menu,"VERDANT OATH")
 title.add_theme_font_size_override("font_size",42)
 title.add_theme_color_override("font_color",Color("f5d487"))
 title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 UI.label(menu,"The Bell Beneath the Woods\nTwelve-chapter campaign · two endings\nClassic Edition\n")
 UI.button(menu,"Continue adventure",func(): get_tree().change_scene_to_file(State.travel_scene())).disabled=State.save_blocked
 if not State.save_notice.is_empty(): UI.label(menu,State.save_notice)
 UI.button(menu,"Settings",options.open)
 UI.button(menu,"New adventure",confirm_new)
 if State.tour_available():
  UI.button(menu,"Developer World Tour · no save changes",func():
   if State.begin_tour():get_tree().change_scene_to_file("res://scenes/developer_tour.tscn"))
 UI.button(menu,"Music / sound: %s" % ("Off" if Sound.muted else "On"),func():
  Sound.toggle()
  main_menu())
 UI.label(menu,"\nWASD move · E interact · Fixed overhead view\nShift sprint · Escape menu\n\nAn original turn-based fantasy adventure.")
func confirm_new():
 if State.tour_active:return
 clear()
 UI.label(menu,"Begin a new adventure?\nYour current save will be copied to hero.backup.json.")
 UI.button(menu,"Start new adventure",func():
  if FileAccess.file_exists(State.SAVE):
   if DirAccess.copy_absolute(State.SAVE,"user://hero.backup.json")!=OK:
    UI.label(menu,"Could not back up the save. New adventure cancelled.")
    return
   DirAccess.remove_absolute(State.SAVE)
  State.new_adventure()
  State.return_position=Vector3.ZERO
  State.cleared_until.clear()
  State.enemy_id="goblin"
  State.save_game()
  get_tree().change_scene_to_file("res://scenes/create.tscn"))
 UI.button(menu,"Back",main_menu)
