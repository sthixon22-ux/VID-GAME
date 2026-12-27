extends "res://tests/fresh_campaign.gd"
# Third earned campaign: start Rogue/Assassin/Ranger, finish as
# Wizard/Sorcerer/Healer after the physical Chapter 5 rescue and one-time gift.
# No progress, items, stats, abilities, flags, money or enemies are injected.
var used_respec=false
var encounters_seen:Dictionary={}
func fight()->bool:
 var id=int(State.encounter_id)
 if not verify(not encounters_seen.has(id),"Distinct authored encounter (no farming): "+str(id)):return false
 encounters_seen[id]=true
 return await super.fight()
func invested_points()->int:
 var result=0
 for role in State.classes:
  for node in State.classes[role].nodes:
   if State.hero.skills[role].has(node.id):result+=int(node.cost)
 for family in State.weapon_trees:
  for node in State.weapon_trees[family]:
   if State.hero.weapon_skills[family].has(node.id):result+=int(node.cost)
 return result
func click(root:Node,label:String)->bool:
 for button in root.find_children("*","Button",true,false):
  if button.text==label and not button.disabled:button.pressed.emit();return true
 return false
func choose_role(menu:Node,index:int,value:String)->bool:
 var controls=menu.respec_panel.find_children("*","OptionButton",true,false)
 if index>=controls.size():return false
 var picker:OptionButton=controls[index]
 for i in picker.item_count:
  if picker.get_item_text(i)==value:
   picker.select(i);picker.item_selected.emit(i);return true
 return false
func run_frontier(region:String)->bool:
 if not await super.run_frontier(region):return false
 if region!="canopy":return true
 if not verify(build=="dagger" and State.hero.primary=="Rogue","Earned Chapter 5 as original dagger hero"):return false
 if not verify(not State.hero.respec.rescued and not State.hero.respec.used,"Chapter 5 ends with optional rescue deferred"):return false
 var before_fights=fights
 # Physically revisit the already cleared Temple and walk the earned bridges.
 if not await meet(area(),area().TOMB):return false
 var dungeon=area()
 if not verify(dungeon.dungeon and dungeon.region_id=="canopy" and ExpeditionRules.can_open(State.hero,"canopy"),"Previously earned mechanisms open revisit"):return false
 if not verify(ExpeditionRules.progress(State.hero).cleared.has("canopy"),"Guardian remains restored; no extra boss encounter"):return false
 if not await meet(dungeon,State.RESPEC_RESCUE_POS):return false
 if not verify(State.hero.respec.rescued and not State.hero.respec.used,"Actual captive release unlocks unused gift"):return false
 if not await meet(area(),Vector3(0,0,3)):return false
 if not await meet(area(),State.RESPEC_MENTOR_POS):return false
 var menu=area()
 if not verify(menu.scene_file_path=="res://scenes/character.tscn" and menu.page=="respec","Real Canopy mentor opens dedicated respec page"):return false
 var before=State.hero.duplicate(true)
 var earned_sp=int(State.hero.level)*GameRules.POINTS_PER_LEVEL
 if not verify(earned_sp==int(State.hero.points)+invested_points() and invested_points()>0,"Earned point budget conserved before reset"):return false
 # Exercise actual dropdowns and defer once; return and complete.
 if not verify(choose_role(menu,0,"Wizard") and choose_role(menu,1,"Sorcerer") and choose_role(menu,2,"Healer"),"Preview real three-role controls"):return false
 if not verify(click(menu.respec_panel,"Review selected classes") and click(menu.respec_panel,"Save it for later"),"User can defer the reviewed change"):return false
 await settle()
 if not verify(not State.hero.respec.used and State.hero.primary==before.primary and State.hero.skills==before.skills and State.hero.weapon_skills==before.weapon_skills and State.hero.points==before.points,"Deferral spends nothing and preserves learned nodes"):return false
 if not await meet(area(),State.RESPEC_MENTOR_POS):return false
 menu=area()
 if not verify(choose_role(menu,0,"Wizard") and choose_role(menu,1,"Sorcerer") and choose_role(menu,2,"Healer"),"Reopened mentor allows a freely chosen new build"):return false
 if not verify(click(menu.respec_panel,"Review selected classes"),"Actual confirmation review shown"):return false
 if not verify(click(menu.respec_panel,"Confirm one-time respec"),"Actual permanent confirm pressed"):return false
 if not verify(State.hero.primary=="Wizard" and State.hero.secondary==["Sorcerer","Healer"] and State.hero.respec.used,"New caster loadout committed once"):return false
 if not verify(State.hero.points==earned_sp and invested_points()==0,"Class and weapon trees reset with exact earned SP refund"):return false
 if not verify(State.hero.level==before.level and State.hero.xp==before.xp and State.hero.gold==before.gold and State.hero.inventory==before.inventory and State.hero.companion==before.companion and State.hero.campaign==before.campaign,"XP, level, earned purse, owned gear, bond and story unchanged"):return false
 if not verify(State.hero.equipment.Weapon=="None" and State.owns("Duskglass Daggers"),"Incompatible dagger stowed, ownership preserved"):return false
 if not verify(not State.can_change_class() and not State.respec_classes("Rogue",["Assassin","Ranger"]),"No repeat reset or duplicate refund"):return false
 menu.leave();await settle()
 # Fund a legitimate compatible caster loadout through earned shop purchases.
 build="caster"
 if not await buy_at("canopy","weapons",["Livingbough Staff"]):return false
 if not await buy_at("canopy","armor",["Greenward Mantle"]):return false
 spend_earned_points()
 if not await stock_at("canopy"):return false
 if not await rest_at("canopy"):return false
 if not verify(earned_sp==int(State.hero.points)+invested_points(),"Refunded points re-invested legally into caster tree"):return false
 if not verify(fights==before_fights,"Rescue revisit and class transition involved no repeated combat"):return false
 State.save_game();State.reset();State.load_game()
 if not verify(State.hero.respec.used and State.hero.respec.rescued and State.hero.primary=="Wizard" and State.hero.equipment.Weapon=="Livingbough Staff","Respec and purchased caster gear survive actual save reload"):return false
 used_respec=true
 print("EARNED RESPEC COMPLETE — level ",State.hero.level," total SP ",earned_sp," fights ",fights," gold ",State.hero.gold)
 return true
func choose_final_route()->bool:
 if not verify(used_respec and State.hero.respec.used and State.hero.primary=="Wizard","Reached final oath with earned mid-campaign new build"):return false
 if not await super.choose_final_route():return false
 if not verify(State.hero.respec.used and State.hero.primary=="Wizard" and State.hero.points+invested_points()==State.hero.level*GameRules.POINTS_PER_LEVEL,"Final ending retains consumed gift and exact lifetime point budget"):return false
 # Revisit archive inn via travel route using its existing legal journey.
 # One-use is already verified by actual menu tests; the campaign must
 # finish without altering story or awarding extra points.
 return true
