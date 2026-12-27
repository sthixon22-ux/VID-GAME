extends Node
var checks=0
var failures=0
func verify(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL: "+label)
 else:print("PASS: "+label)
func _ready():get_tree().current_scene=null;call_deferred("run")
func change(path:String):
 get_tree().change_scene_to_file(path)
 for i in 8:await get_tree().process_frame
 return get_tree().current_scene
func run():
 State.new_adventure()
 State.create_hero("Protected normal","Wizard",0,0,0,["Monk","Assassin"])
 State.hero.gold=234;State.save_game()
 var bytes=FileAccess.get_file_as_bytes(State.SAVE)
 var normal=State.hero.duplicate(true)
 verify(not DeveloperTour.route("aurel",Vector3.ZERO),"Normal adventure cannot access tour route")
 verify(State.begin_tour() and State.hero.level==55,"Tour creates separate level 55 hero")
 verify(State.hero.profile.name!="Protected normal","Tour hero independent")
 var menu=await change("res://scenes/developer_tour.tscn")
 verify(menu is DeveloperTour,"Actual developer tour menu loaded")
 for d in DeveloperTour.destinations():
  verify(DeveloperTour.route(d[1],d[2]),"Route permitted: "+str(d[0]))
  var actual=await change(State.travel_scene())
  verify(State.hero.journey.region==d[1] and actual.scene_file_path==State.travel_scene(),"Actual destination loaded: "+str(d[0]))
  if "walkable" in actual:verify(actual.walkable(actual.hero.position),"Legal spawn: "+str(d[0]))
  elif "can_walk" in actual:verify(actual.can_walk(actual.hero.position),"Legal spawn: "+str(d[0]))
  elif "forest" in actual:verify(actual.forest.can_walk(actual.hero.position),"Legal spawn: "+str(d[0]))
  State.save_game()
 for b in DeveloperTour.bosses():
  verify(DeveloperTour.fight(b),"Boss route: "+str(b[0]))
  var battle=await change("res://scenes/battle.tscn")
  verify(battle.sim.species==b[2],"Actual battle loads: "+str(b[0]))
  State.save_game()
 for choice in ["human_crown","demon_throne"]:
  verify(DeveloperTour.ending(choice),"Ending flag: "+choice)
  var actual=await change(State.travel_scene())
  verify(ExpeditionRules.progress(State.hero).postgame,"Postgame accessible: "+choice)
  verify(actual.hero!=null,"Real finale scene: "+choice)
 State.load_game()
 verify(State.tour_active and State.hero.level==55,"F9 stays in sandbox")
 verify(FileAccess.get_file_as_bytes(State.SAVE)==bytes,"Normal save bytes unchanged throughout tour")
 verify(State.end_tour() and State.hero==normal,"Explicit exit restores exact normal runtime hero")
 verify(FileAccess.get_file_as_bytes(State.SAVE)==bytes,"Normal save still byte-identical")
 State.reset();State.load_game()
 verify(State.hero.profile.name=="Protected normal" and State.hero.gold==234,"Reload normal save after exit")
 print("Developer tour checks: %s failures %s"%[checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
