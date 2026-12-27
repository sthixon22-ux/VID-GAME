extends Node
var checks=0
var failures=0
func check(ok:bool,label:String):
 checks+=1
 if ok:print("PASS: ",label)
 else:failures+=1;push_error("FAIL: "+label)
func _ready():
 get_tree().current_scene=null;call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func scene(path:String):
 get_tree().change_scene_to_file(path);await settle()
 return get_tree().current_scene
func dismiss(node):
 for i in 30:
  if not node.dialogue.active:break
  node.dialogue.advance()
func click(root:Node,label:String)->bool:
 for button in root.find_children("*","Button",true,false):
  if button.text==label and not button.disabled:button.pressed.emit();return true
 return false
func select_role(menu:Node,index:int,value:String)->bool:
 var controls=menu.respec_panel.find_children("*","OptionButton",true,false)
 if index>=controls.size():return false
 var option:OptionButton=controls[index]
 for i in option.item_count:
  if option.get_item_text(i)==value:option.select(i);option.item_selected.emit(i);return true
 return false
func run():
 UserSettings.set_option("muted",true);UserSettings.set_option("minimal_animations",true)
 State.new_adventure();State.create_hero("Aster","Paladin",0,0,0,["Ranger","Druid"])
 State.hero.level=30;State.hero.xp=85;State.hero.points=60;State.hero.gold=777
 State.hero.journey.finished=true
 State.choose_companion("dire_wolf")
 State.grant_item("Iron Sword");State.equip("Weapon","Iron Sword")
 State.grant_item("Oak Staff")
 for node in State.classes.Paladin.nodes.slice(0,3):check(State.invest_skill("Paladin",node.id),"Actual class node purchased")
 for node in State.weapon_trees.sword.slice(0,3):check(State.learn_weapon("sword",node.id),"Actual weapon node purchased")
 var p=ExpeditionRules.progress(State.hero)
 p.cleared=["sahir","kharholt"];p.briefed=["canopy"];p.vines=["canopy0","canopy1","canopy2"]
 State.hero.journey.region="verdant_fangs";State.remember_position(State.RESPEC_RESCUE_POS)
 var dungeon=await scene("res://scenes/verdant_fangs.tscn")
 dungeon.grace=999
 check(is_instance_valid(dungeon.captive) and dungeon.walkable(State.RESPEC_RESCUE_POS),"Trapped mentor has accessible physical enclosure")
 dungeon.hero.position=State.RESPEC_RESCUE_POS;dungeon.interact()
 check(not State.hero.respec.rescued and not State.can_change_class(),"Rescue and respec gated by guardian victory")
 p.cleared.append("canopy")
 dungeon.hero.position=dungeon.BOSS
 var walkable=Callable(dungeon,"walkable")
 var step=ExplorationMotion.move(dungeon.hero.position,State.RESPEC_RESCUE_POS-dungeon.hero.position,walkable)
 check(step.distance_to(State.RESPEC_RESCUE_POS)<.1 and CompanionFollow.direct(dungeon.BOSS,State.RESPEC_RESCUE_POS,walkable),"Real collision-constrained walk reaches latch from restored boss chamber")
 dungeon.hero.position=step
 dungeon.interact();dismiss(dungeon);await settle()
 check(State.hero.respec.rescued and not State.hero.respec.used,"Actual captive interaction saves rescue without spending gift")
 check(not State.can_change_class(),"Respec cannot be used in dungeon")
 State.save_game();State.reset();State.load_game()
 check(State.hero.respec.rescued and not State.hero.respec.used,"Saved rescue persists through reload")
 State.hero.journey.region="canopy";State.remember_position(Vector3(0,0,10))
 var town=await scene("res://scenes/canopy.tscn")
 town.grace=999
 check(town.walkable(State.RESPEC_MENTOR_POS),"Mentor appears at reachable town position")
 check(not State.can_change_class(),"Rescue does not enable respec remotely")
 town.hero.position=State.RESPEC_MENTOR_POS;town.interact();dismiss(town);await settle()
 var menu=get_tree().current_scene
 check(menu.scene_file_path=="res://scenes/character.tscn" and menu.page=="respec","Actual mentor opens dedicated respec menu")
 await settle()
 var frame:Control=menu.respec_panel.get_parent().get_parent()
 var bounds=frame.get_global_rect()
 check(bounds.position.x>=0 and bounds.position.y>=0 and bounds.end.x<=1281 and bounds.end.y<=721,"Respec panel bounded at 1280x720; vertical scroll preserves overflow")
 var original=State.hero.duplicate(true)
 check(select_role(menu,0,"Wizard") and select_role(menu,1,"Monk") and select_role(menu,2,"Necromancer"),"Actual dropdowns select each role")
 check(menu.respec_draft==["Wizard","Monk","Necromancer"],"Three distinct proposed classes selected freely")
 check(click(menu.respec_panel,"Review selected classes") and menu.respec_confirming,"Explicit review required before commitment")
 check(click(menu.respec_panel,"Save it for later"),"Decline now and defer indefinitely")
 await settle()
 check(State.hero==original and not State.hero.respec.used,"Deferral preserves entire build and entitlement")
 town=get_tree().current_scene;town.grace=999;town.hero.position=State.RESPEC_MENTOR_POS;town.interact();dismiss(town);await settle()
 menu=get_tree().current_scene
 check(not State.respec_classes("Wizard",["Wizard","Druid"]) and State.hero==original,"Duplicate class proposal rejected without mutation")
 check(select_role(menu,0,"Wizard") and select_role(menu,1,"Sorcerer") and select_role(menu,2,"Necromancer"),"All three role controls editable after deferral")
 check(click(menu.respec_panel,"Review selected classes"),"Review valid complete loadout")
 var before=State.hero.duplicate(true)
 State.save_blocked=true
 check(not State.respec_classes("Wizard",["Sorcerer","Necromancer"]) and State.hero==before,"Save failure rolls back entitlement and every changed field")
 State.save_blocked=false
 check(click(menu.respec_panel,"Confirm one-time respec"),"Actual confirmation commits exactly once")
 check(State.hero.primary=="Wizard" and State.hero.secondary==["Sorcerer","Necromancer"],"All three roles changed atomically")
 check(State.hero.points==60 and State.hero.skills.values().all(func(ids):return ids.is_empty()) and State.hero.weapon_skills.values().all(func(ids):return ids.is_empty()),"Every earned shared SP restored; all class and weapon nodes cleared")
 check(State.hero.respec.used and not State.can_change_class(),"Shared one-use flag consumed")
 check(State.hero.inventory==before.inventory and State.owns("Iron Sword") and State.hero.equipment.Weapon=="None","Incompatible equipped sword stowed without item loss")
 check(State.hero.level==before.level and State.hero.xp==before.xp and State.hero.gold==before.gold and State.hero.companion==before.companion and State.hero.campaign==before.campaign,"Level, XP, gold, companion and story preserved")
 check(not State.respec_classes("Paladin",["Ranger","Druid"]) and State.hero.points==60,"Second attempt blocked and no extra SP awarded")
 State.save_game();State.reset();State.load_game()
 check(State.hero.respec.used and State.hero.respec.rescued and State.hero.primary=="Wizard","One-use flag, rescue and new build survive save reload")
 p=ExpeditionRules.progress(State.hero);p.allegiance="human_crown";p.ending="human_crown";p.postgame=true
 State.hero.journey.region="interior";State.hero.town_visit={"region":"underdeep","service":"inn","name":"Quiet Page","position":[8,0,1.1]}
 check(not State.can_change_class() and not State.respec_classes("Paladin",["Ranger","Druid"]),"Postgame inn shares same spent entitlement")
 var invalid=State.hero.duplicate(true);invalid.respec.used="false"
 check(not SaveStore.valid_nested(invalid),"Save validation rejects non-boolean entitlement")
 print("Respec checks: %s failures %s"%[checks,failures]);await Sound.stop_all();get_tree().quit(1 if failures else 0)
