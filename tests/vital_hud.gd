extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path)
 await settle()
 var area=get_tree().current_scene
 if "contact_grace" in area:area.contact_grace=999
 if "grace" in area:area.grace=999
 return area
func validate_meter(meter:Dictionary,value:int,maximum:int,label:String):
 check(meter.bar is ProgressBar and meter.bar.visible and not meter.bar.show_percentage,label+" actual visible bar")
 check(is_equal_approx(meter.bar.value,float(value)) and is_equal_approx(meter.bar.max_value,float(maximum)),label+" exact values")
 check(meter.label.text.contains("%s / %s"%[value,maximum]) and meter.label.get_theme_font_size("font_size")>=18,label+" readable actual values")
func check_layout(hud:ExplorationHUD):
 var viewport_size=hud.get_viewport().get_visible_rect().size
 for meter in [hud.hp_meter,hud.mp_meter,hud.companion_meter]:
  var rect=meter.bar.get_global_rect()
  check(rect.position.y>590 and rect.end.x<=viewport_size.x and rect.end.y<=viewport_size.y,"Bottom gauge stays in viewport")
  check(not rect.intersects(hud.map.get_global_rect()),"Gauge avoids map overlay")
 check(hud.status.get_global_rect().end.x<=hud.companion_name.get_global_rect().position.x,"Hero and companion headings don't overlap")
 check(hud.companion_name.get_global_rect().end.x<=hud.gold_hint.get_global_rect().position.x,"Companion heading avoids gold")
 check(hud.objective.get_theme_font_size("font_size")>=18 and hud.objective.get_theme_constant("shadow_offset_x")==0,"Objective is large and shadow-free")
func run():
 UserSettings.set_option("muted",true);UserSettings.set_option("minimal_animations",true)
 var font=UI.readable_font()
 check(font is FontFile and font.has_char(65) and font.get_string_size("HP 10/20",HORIZONTAL_ALIGNMENT_LEFT,-1,18).x>10.0,"Dedicated HUD font has real visible glyph metrics")
 if font is FontFile:
  check(font.antialiasing==TextServer.FONT_ANTIALIASING_GRAY and font.subpixel_positioning==TextServer.SUBPIXEL_POSITIONING_DISABLED and not font.multichannel_signed_distance_field,"Actual gray antialias font with no RGB subpixel atlas")
 State.new_adventure();State.create_hero("Hud Tester","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.story.intro_seen=true
 State.grant_item("Iron Sword");State.equip("Weapon","Iron Sword")
 State.hero.hp=20;State.hero.mp=7;State.hero.companion.intro_hp=22
 var world=await scene("res://scenes/world.tscn")
 var hud=world.hud_layer
 validate_meter(hud.hp_meter,20,State.stats().max_hp,"Hero HP in Willowbrook")
 validate_meter(hud.mp_meter,7,State.stats().max_mp,"Hero MP in Willowbrook")
 validate_meter(hud.companion_meter,22,55,"Loan wolf HP")
 check(hud.hp_meter.fill.bg_color==Color("8a4145"),"Low HP bar warns visually without changing value")
 check(hud.companion_name.text.contains("Mira's Wolf"),"Loan wolf is named")
 check_layout(hud)
 State.use_item("potion");await settle()
 validate_meter(hud.hp_meter,int(State.hero.hp),State.stats().max_hp,"Healed HP updates outside battle")
 State.use_item("ether");await settle()
 validate_meter(hud.mp_meter,int(State.hero.mp),State.stats().max_mp,"Mana item updates outside battle")
 State.hero.journey.finished=true;State.choose_companion("dire_wolf");State.companion_record().hp=State.companion_max_hp()-12
 State.hero.journey.region="dungeon";State.remember_position(Vector3(0,0,-8))
 var dungeon=await scene("res://scenes/dungeon.tscn")
 hud=dungeon.hud_layer
 validate_meter(hud.companion_meter,int(State.companion_record().hp),State.companion_max_hp(),"Permanent companion HP in dungeon")
 check(hud.companion_name.text.contains("Bond Lv"),"Actual bond level rather than fictitious mana")
 State.hero.companion.active=false;await settle()
 check(hud.companion_name.text.contains("Resting") and hud.companion_meter.bar.modulate.a<1.0,"Inactive companion clearly indicated")
 State.hero.companion.active=true
 State.hero.companion.records.dire_wolf.hp=0;await settle()
 check(hud.companion_name.text.contains("Down") and hud.companion_meter.bar.value==0,"Downed companion reads zero HP")
 State.hero.companion.records.dire_wolf.hp=24;State.hero.hp=50;State.hero.mp=12
 State.enemy_id="mossling";State.encounter_id=100
 var battle=await scene("res://scenes/battle.tscn")
 validate_meter(battle.hero_hp_meter,50,int(battle.sim.stats.max_hp),"Battle hero HP")
 validate_meter(battle.hero_mp_meter,12,int(battle.sim.stats.max_mp),"Battle hero MP")
 validate_meter(battle.companion_hp_meter,24,State.companion_max_hp(),"Battle companion HP")
 validate_meter(battle.enemy_hp_meter,int(battle.sim.enemy_hp),int(battle.sim.enemy.hp),"Battle opponent HP")
 var reference=battle.sim.enemy_hp
 await battle.act("Attack")
 check(battle.enemy_hp_meter.bar.value==battle.sim.enemy_hp and battle.hero_hp_meter.bar.value==battle.sim.h.hp,"Actual animated turn updates both meters")
 battle.return_to_adventure();await settle()
 check(get_tree().current_scene.scene_file_path=="res://scenes/dungeon.tscn","Return to actual dungeon after battle")
 State.hero.journey.region="mirefen_river";State.remember_position(MirefenLayout.RIVER_START)
 var river=await scene("res://scenes/mirefen_river.tscn")
 validate_meter(river.hud.hp_meter,int(State.hero.hp),State.stats().max_hp,"River HUD alive")
 State.hero.journey.region="forest";State.remember_position(TownServices.DOORS.forest[3][0])
 world=await scene("res://scenes/world.tscn");world.contact_grace=999
 world.interact();await settle()
 var inn=get_tree().current_scene
 check(inn.scene_file_path=="res://scenes/town_interior.tscn","Actual inn scene available")
 if inn.scene_file_path=="res://scenes/town_interior.tscn":
  State.hero.gold=500
  State.hero.hp=8;State.hero.mp=1;State.companion_record().hp=2
  inn.rest();await settle()
  validate_meter(inn.hud.hp_meter,State.stats().max_hp,State.stats().max_hp,"Inn HP restores")
  validate_meter(inn.hud.mp_meter,State.stats().max_mp,State.stats().max_mp,"Inn MP restores")
  validate_meter(inn.hud.companion_meter,State.companion_max_hp(),State.companion_max_hp(),"Inn companion HP restores")
 print("Vital HUD checks: %s failures %s"%[checks,failures])
 await Sound.stop_all();get_tree().quit(1 if failures else 0)
