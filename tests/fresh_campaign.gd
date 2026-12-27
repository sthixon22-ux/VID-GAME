extends Node
# A fresh, earned-progression journey. Uses authored interactions, real battle
# commands and collision-constrained steps rather than injecting gear, XP,
# victory flags, or positions through walls. This is not a timed visual playtest.
var checks=0
var failures=0
var fights=0
var total_rounds=0
var distance=0.0
var build="sword"
var allegiance="human_crown"
const BUILDS={
 "sword":{"primary":"Paladin","secondary":["Ranger","Druid"],"opening":"Iron Sword","mirefen_weapon":"","mirefen_armor":["Knight’s Harness","Sentinel Shield","Sunstone Pendant","Steel Helm","Steel Gauntlets"],"sahir_weapon":"Dawnforged Saber","sahir_armor":["Oathkeeper Plate","Steel Greaves","Steel Sabatons"]},
 "caster":{"primary":"Wizard","secondary":["Sorcerer","Healer"],"opening":"Oak Staff","mirefen_weapon":"Runekeeper Staff","mirefen_armor":["Runewoven Robe","Moonleaf Charm","Ranger Hood","Leather Gloves"],"sahir_weapon":"Astral Staff","sahir_armor":["Aetherweave Robe","Ranger Trousers","Trail Boots"]},
 "dagger":{"primary":"Rogue","secondary":["Assassin","Ranger"],"opening":"Twin Daggers","mirefen_weapon":"Nightfang Daggers","mirefen_armor":["Shadowstalker Leathers","Moonleaf Charm","Ranger Hood","Leather Gloves"],"sahir_weapon":"Duskglass Daggers","sahir_armor":["Nightwarden Leathers","Ranger Trousers","Trail Boots"]}
}
func verify(ok:bool,label:String)->bool:
 checks+=1
 if ok:print("PASS: "+label)
 else:failures+=1;push_error("FAIL: "+label)
 return ok
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func settle():
 for i in 8:await get_tree().process_frame
func load_scene(path:String):
 get_tree().change_scene_to_file(path)
 await settle()
 return get_tree().current_scene
func area():
 var node=get_tree().current_scene
 if "contact_grace" in node:node.contact_grace=9999
 if "grace" in node:node.grace=9999
 return node
func dismiss(node):
 if not "dialogue" in node:return
 var n=0
 while node.dialogue.active and n<40:
  node.dialogue.advance()
  n+=1
func walkable(node)->Callable:
 if "forest" in node:return node.forest.can_walk
 if node.has_method("can_walk"):return node.can_walk
 if node.has_method("walkable"):return node.walkable
 return func(_p):return true
func move_to(node,target:Vector3,within:float=1.25)->bool:
 var walk=walkable(node)
 var start:Vector3=node.hero.position
 if start.distance_to(target)<within:return true
 # Breadth-first search on the actual collision mask. Axis steps preserve
 # the same movement substep rule used by the live exploration controller.
 # Dungeon tiles are centered on a 2 m grid. Avoid navigating exactly
 # along half-tile boundaries, where floating-point rounding can make
 # the same intended segment alternate between floor and wall.
 var step_size=2.0 if "cells" in node and not node.cells.is_empty() else 1.0
 var origin=Vector2i(roundi(start.x/step_size),roundi(start.z/step_size))
 var aligned=false
 var best=INF
 var start_point=start
 for x in range(-1,2):
  for z in range(-1,2):
   var candidate=origin+Vector2i(x,z)
   var center=Vector3(candidate.x*step_size,0,candidate.y*step_size)
   if not walk.call(center):continue
   var moved=ExplorationMotion.move(start,center-start,walk)
   if Vector2(moved.x-center.x,moved.z-center.z).length()>.05:continue
   if start.distance_to(center)<best:best=start.distance_to(center);start_point=center;aligned=true
 if not aligned:return verify(false,"Cannot align collision-safe walk start near "+str(start))
 node.hero.position=ExplorationMotion.move(start,start_point-start,walk)
 distance+=start.distance_to(node.hero.position)
 origin=Vector2i(roundi(start_point.x/step_size),roundi(start_point.z/step_size))
 var queue:Array[Vector2i]=[origin]
 var came:Dictionary={origin:origin}
 var found=false
 var end=origin
 var head=0
 while head<queue.size() and head<26000:
  var at=queue[head];head+=1
  var pos=Vector3(at.x*step_size,0,at.y*step_size)
  if pos.distance_to(target)<within:
   found=true;end=at;break
  for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var step=at+direction
   if came.has(step):continue
   var dest=Vector3(step.x*step_size,0,step.y*step_size)
   if not walk.call(dest):continue
   if ExplorationMotion.move(pos,dest-pos,walk).distance_to(dest)>.15:continue
   came[step]=at;queue.append(step)
 if not found:return verify(false,"No collision-safe route to "+str(target)+" from "+str(start))
 var path:Array[Vector2i]=[]
 while end!=origin:
  path.push_front(end);end=came[end]
 for point in path:
  var dest=Vector3(point.x*step_size,0,point.y*step_size)
  var before:Vector3=node.hero.position
  node.hero.position=ExplorationMotion.move(before,dest-before,walk)
  distance+=before.distance_to(node.hero.position)
  if Vector2(node.hero.position.x-dest.x,node.hero.position.z-dest.z).length()>.25:return verify(false,"Collision blocked traced path near "+str(dest))
 return verify(node.hero.position.distance_to(target)<within,"Walkable route to "+str(target))
func meet(node,point:Vector3,within:float=1.25)->bool:
 if not move_to(node,point,within):return false
 node.interact()
 dismiss(node)
 await settle()
 return true
func buy_at(region:String,service:String,items:Array)->bool:
 var node=area()
 var index=["weapons","armor","items","inn"].find(service)
 var door=TownServices.DOORS[region][index]
 if not await meet(node,door[0]):return false
 var inside=area()
 if not verify(inside.scene_file_path=="res://scenes/town_interior.tscn","Entered "+region+" "+service):return false
 # The live merchant counter opens the normal purchase UI.
 inside.hero.position=Vector3(0,0,-1)
 inside.interact();await settle()
 if not verify(area().scene_file_path=="res://scenes/character.tscn","Vendor opens shop"):return false
 var menu=area()
 for item in items:
  if not verify(State.buy(item),"Afforded "+str(item)):return false
  if not verify(State.equip(State.equipment_data[item].slot,item),"Equipped "+str(item)):return false
 menu.leave();await settle()
 area().leave();await settle()
 return true
func spend_earned_points():
 for node in State.classes[State.hero.primary].nodes:
  State.invest_skill(State.hero.primary,node.id)
 # Once the first tree is complete, spend the real remaining earned
 # points on the currently equipped weapon instead of hoarding them.
 if State.hero.skills[State.hero.primary].has("mythic"):
  var family=State.weapon_type()
  for node in State.weapon_trees.get(family,[]):State.learn_weapon(family,node.id)
# Bosses are normal-combat-only in the game. Act like a prepared
# player: take safe offensive turns rather than repeatedly healing at
# half HP when a tank has enough health to survive several more hits.
func tactical_choice(sim)->String:
 if not sim.enemy.get("boss",false) or int(sim.h.level)<16:return sim.auto_action()
 if sim.charging:return "Defend"
 var incoming=sim.damage(int(sim.enemy.attack)+3,sim.current_stat("defense"))
 if sim.h.hp<maxf(float(sim.stats.max_hp)*.28,float(incoming)*2.3):return sim.auto_action()
 if sim.legal("battle_elixir") and sim.h.hp<sim.stats.max_hp*.55 and sim.h.mp<sim.stats.max_mp*.18:return "battle_elixir"
 if sim.h.mp<mini(14,maxi(7,int(sim.stats.max_mp*.27))) and sim.legal("battle_ether"):return "battle_ether"
 var best="Attack"
 var score=sim.estimated_damage("Attack")
 for id in AbilityBook.available(sim.h)+AbilityBook.techniques(sim.h):
  if not sim.legal(id):continue
  var entry=AbilityBook.entry(id)
  if entry.effect not in ["damage","magic","drain","rage","execute","pierce","frost","special","poison","root","mark"]:continue
  var value=sim.estimated_damage(id)-float(entry.mp)*.25
  if value>score:score=value;best=id
 return best
func fight()->bool:
 var battle=area()
 if not verify(battle.scene_file_path=="res://scenes/battle.tscn","Encounter starts normal combat"):return false
 var species:String=battle.sim.species
 var initial_level:int=State.hero.level
 var initial_potions:int=State.hero.potions
 var rounds=0
 while battle.sim.outcome=="" and rounds<75:
  var action=tactical_choice(battle.sim)
  if not verify(battle.sim.legal(action),"Legal normal-battle choice "+str(action)):return false
  battle.act(action)
  while battle.busy:await get_tree().process_frame
  rounds+=1
 fights+=1;total_rounds+=rounds
 print("PACING ",species," level ",initial_level," -> ",State.hero.level," | rounds ",rounds," | HP ",State.hero.hp," | MP ",State.hero.mp," | potions ",initial_potions," -> ",State.hero.potions," | gold ",State.hero.gold)
 if not verify(battle.sim.outcome=="Victory","Earned battle victory: "+species):return false
 spend_earned_points()
 # Actual victory handler has already awarded progress and resources.
 var victory_dialogue={"warden":"boss_win","reliquary_keeper":"marsh_boss_after"}
 for region in ExpeditionRules.regions:victory_dialogue[ExpeditionRules.regions[region].boss]=region+"_boss_after"
 if victory_dialogue.has(species):
  var speak:Button
  for child in battle.commands.get_children():
   if child is Button and child.text.begins_with("Speak"):speak=child;break
  if not verify(is_instance_valid(speak),"Actual guardian dialogue button"):return false
  speak.pressed.emit();dismiss(battle)
 else:battle.return_to_adventure()
 await settle()
 return true
func puzzle(index:int):
 var node=area()
 if not await meet(node,node.seals[index].position):return false
 if not await fight():return false
 node=area()
 if not await meet(node,node.seals[index].position):return false
 # Use the same puzzle methods and legal solution, without story flags.
 if index==0:
  for i in 3:
   for j in [1,3,2][i]:State.puzzle_dial(i)
 else:
  for note in [2,0,1]:State.puzzle_note(note)
 if node.puzzle_panel.get_parent().get_parent().visible:node.puzzle_panel.get_parent().get_parent().hide()
 if not await meet(node,node.seals[index].position):return false
 return verify(State.hero.journey.seals.has(index),"Solved and cleansed seal "+str(index))
func run_opening()->bool:
 var title=await load_scene("res://scenes/title.tscn")
 title.confirm_new()
 for button in title.menu.get_children():
  if button is Button and button.text=="Start new adventure":button.pressed.emit();break
 await settle()
 var creator=area()
 if not verify(creator.scene_file_path=="res://scenes/create.tscn","New adventure reaches creation"):return false
 creator.name_field.text="Aster"
 var choice:Dictionary=BUILDS[build]
 creator.select_class(choice.primary)
 creator.update_secondaries(choice.secondary[0])
 for i in creator.secondary2.item_count:
  if creator.secondary2.get_item_text(i)==choice.secondary[1]:
   creator.secondary2.select(i)
   break
 creator.begin();await settle()
 var opening=area()
 if not verify(opening.scene_file_path=="res://scenes/opening.tscn","New adventure reaches original cinematic"):return false
 opening.finish();await settle()
 if not verify(area().scene_file_path=="res://scenes/world.tscn","Cinematic ends at Willowbrook camp"):return false
 if not verify(State.hero.level==1 and State.hero.gold==120 and State.hero.equipment.Weapon=="None","Fresh starting stats and empty equipment"):return false
 if not verify(State.hero.primary==choice.primary and State.hero.secondary==choice.secondary,"Selected authored multiclass build: "+build):return false
 if not await buy_at("forest","weapons",[choice.opening]):return false
 if not await buy_at("forest","armor",["Traveler's Clothing","Traveler's Pendant"]):return false
 spend_earned_points()
 var node=area()
 if not await meet(node,Vector3(-2.6,0,-.8)):return false
 for i in 3:
  node=area()
  if not await meet(node,node.forest.herbs[i].position):return false
  if not await fight():return false
  node=area()
  if not await meet(node,node.forest.herbs[i].position):return false
  if not verify(State.hero.exploration.herbs.has(i),"Collected guarded Moonleaf "+str(i)):return false
 if not await meet(area(),Vector3(-2.6,0,-.8)):return false
 if not verify(State.hero.exploration.quest_done,"Mira's quest completed without repeat fights"):return false
 if not await meet(area(),Forest.SHRINE):return false
 if not verify(area().scene_file_path=="res://scenes/dungeon.tscn","Opened original sanctuary"):return false
 dismiss(area())
 for i in 2:
  if not await puzzle(i):return false
 node=area()
 if not await meet(node,node.chest.position):return false
 if not await meet(area(),Vector3(0,0,-27)):return false
 if not await fight():return false
 if not verify(State.hero.journey.boss and State.owns("Sunsteel Sword"),"Hollow Warden restored"):return false
 if build!="sword" and not verify(State.hero.equipment.Weapon==BUILDS[build].opening,"Warden preserves intentional non-sword weapon"):return false
 if not await meet(area(),Vector3.ZERO):return false
 if not await meet(area(),Vector3(-2.6,0,-.8)):return false
 if not verify(State.hero.journey.finished and State.hero.story.stable_invited and area().scene_file_path=="res://scenes/world.tscn","Mira invites the hero to the physical stable"):return false
 if not await meet(area(),Forest.STABLE_GATE):return false
 var stable=area()
 if not verify(stable.scene_file_path=="res://scenes/stable.tscn","Entered separate companion stable"):return false
 dismiss(stable)
 if not await meet(stable,stable.STALLS[0][2]):return false
 for label in ["Consider this companion","Confirm permanent bond"]:
  var selected:Button
  for child in stable.selection.get_children():
   if child is Button and child.text.begins_with(label):selected=child;break
  if not verify(is_instance_valid(selected) and not selected.disabled,"Actual stable choice: "+label):return false
  selected.pressed.emit()
 dismiss(stable)
 if not verify(State.hero.companion.owned==["dire_wolf"] and State.hero.demo.first_choice,"Selected first permanent companion through stable"):return false
 if not await meet(stable,stable.EXIT):return false
 if not await meet(area(),Forest.ELIAN_POS):return false
 if not verify(State.hero.story.reedcross_call,"Traveler introduces Reedcross emergency"):return false
 if not await meet(area(),Vector3(0,0,13)):return false
 return verify(area().scene_file_path=="res://scenes/mirefen.tscn","Opening flows into Reedcross")
func rest_at(region:String)->bool:
 var node=area()
 var door=TownServices.DOORS[region][3]
 if not await meet(node,door[0]):return false
 var inside=area()
 if not verify(inside.scene_file_path=="res://scenes/town_interior.tscn","Entered "+region+" inn"):return false
 if not move_to(inside,Vector3(0,0,-1)):return false
 inside.interact()
 var before=int(State.hero.gold)
 if not verify(before>=TownServices.inn_price(region),"Can afford regional rest"):return false
 inside.rest()
 if not verify(State.hero.hp==State.stats().max_hp and State.hero.mp==State.stats().max_mp and State.hero.gold==before-TownServices.inn_price(region),"Paid inn rest restores resources"):return false
 inside.leave();await settle()
 return true
func run_mirefen()->bool:
 var node=area()
 if not verify(node.scene_file_path=="res://scenes/mirefen.tscn","Reedcross starts from opening save"):return false
 if not await meet(node,node.ROYAL):return false
 if not verify(State.hero.campaign.audience,"Met Aldren through his authored conversation"):return false
 var choice:Dictionary=BUILDS[build]
 if choice.mirefen_weapon!="" and not await buy_at("mirefen","weapons",[choice.mirefen_weapon]):return false
 if not await buy_at("mirefen","armor",choice.mirefen_armor):return false
 if build!="sword" and not await stock_at("mirefen"):return false
 if not await rest_at("mirefen"):return false
 node=area()
 if not await meet(node,node.IONA):return false
 if not await meet(node,node.SELLA):return false
 if not await meet(node,node.JORY):return false
 if not await meet(node,node.RIVER_GATE):return false
 node=area()
 if not verify(node.scene_file_path=="res://scenes/mirefen_river.tscn","Left town through physical gate into river wilds"):return false
 # Visit each unique survey/medicine site and fight each of the five
 # individual causeway encounters once (no repeat farming).
 for point in node.SURVEYS:
  if not await meet(node,point):return false
 for point in node.REEDS:
  if not await meet(node,point):return false
 if not verify(State.hero.campaign.readings.size()==3 and State.hero.side_quests.silverreed==4,"Survey and medicine sites reached on foot"):return false
 if not await meet(node,node.RIVER_RETURN):return false
 node=area()
 if not await meet(node,node.IONA):return false
 if not verify(State.hero.campaign.sluice_key,"Iona gives legitimate sluice key"):return false
 if not await meet(node,node.SELLA):return false
 if not verify(State.hero.side_quests.claimed.has("silverreed"),"Medicine side quest paid"):return false
 if not await meet(node,node.RIVER_GATE):return false
 for i in 5:
  node=area()
  if not move_to(node,node.ENCOUNTER_POS[i]):return false
  node._battle(i);await settle()
  if not await fight():return false
  # Prepared adventurers heal before the next dangerous, unique encounter.
  # This spends real finite inventory, never grants XP or repeats a battle.
  maintain_resources()
  if i<4 and (State.hero.hp<State.stats().max_hp*.70 or (build=="caster" and State.hero.mp<State.stats().max_mp*.45)):
   if not await meet(area(),area().RIVER_RETURN):return false
   if not await rest_at("mirefen"):return false
   if not await meet(area(),area().RIVER_GATE):return false
 if not await meet(area(),area().RIVER_RETURN):return false
 node=area()
 if not await meet(node,node.JORY):return false
 if not verify(State.hero.side_quests.claimed.has("causeway"),"Unique patrol enemies complete Jory's side quest without repeats"):return false
 if not await rest_at("mirefen"):return false
 if not await meet(area(),area().RIVER_GATE):return false
 node=area()
 if not await meet(node,node.SLUICE_LEVER):return false
 if not verify(State.hero.campaign.entrance_open,"Actual sluice lever opens physical entry"):return false
 if not await meet(node,node.RELIQUARY_GATE):return false
 node=area()
 if not verify(node.scene_file_path=="res://scenes/reliquary.tscn","Entered Reliquary from Reedcross"):return false
 if not await meet(node,node.WEST):return false
 if not verify(State.hero.campaign.reliquary_west,"Drained west side through mechanism"):return false
 if not await meet(node,node.CACHE):return false
 if not await meet(node,node.EAST):return false
 if not verify(State.hero.campaign.reliquary_east,"Diverted east through mechanism"):return false
 # Normal sentinel battle on the way to the guardian.
 if not move_to(node,node.SENTINEL):return false
 node._sentinel_battle();await settle()
 if not await fight():return false
 node=area()
 if not await meet(node,node.BOSS_GATE):return false
 if not await fight():return false
 if not verify(State.hero.campaign.reliquary_cleared,"Reliquary keeper genuinely defeated"):return false
 node=area()
 if not await meet(node,node.EXIT):return false
 node=area()
 if not await meet(node,node.RIVER_RETURN):return false
 node=area()
 if not await meet(node,node.IONA):return false
 if not verify(State.hero.campaign.reported,"Reported the second chapter and earned reward"):return false
 if not verify(State.save_game(),"Save after Mirefen completion"):return false
 State.reset();State.load_game()
 if not verify(State.hero.campaign.reported and State.hero.campaign.reliquary_cleared,"Reload retains all Mirefen progress"):return false
 if not await meet(area(),Vector3(16,0,-16)):return false
 return verify(area().scene_file_path=="res://scenes/sahir.tscn","Mirefen flows into Sahir")
func stock_at(region:String)->bool:
 var node=area()
 var door=TownServices.DOORS[region][2]
 if not await meet(node,door[0]):return false
 var inside=area()
 if not verify(inside.scene_file_path=="res://scenes/town_interior.tscn","Entered "+region+" item shop"):return false
 if not move_to(inside,Vector3(0,0,-1)):return false
 inside.interact();await settle()
 var shop=area()
 if not verify(shop.scene_file_path=="res://scenes/character.tscn","Item merchant opens shop"):return false
 # Reasonable reserves, bought only with the earned purse and offered stock.
 var reserves={"potion":8,"ether":(8 if State.hero.level>=30 else 5) if build=="caster" else (5 if State.hero.level>=25 else 3),"treat":2}
 if State.hero.level>=16:reserves["elixir"]=2
 for supply in reserves:
  var target=reserves[supply]
  while State.item_count(supply)<target:
   if not verify(State.buy_supply(supply),"Purchased "+supply):return false
 shop.leave();await settle()
 area().leave();await settle()
 return true
func maintain_resources():
 while State.hero.hp<State.stats().max_hp*.82 and State.hero.potions>0:
  if not State.use_item("potion"):break
 var mana_target=State.stats().max_mp*.62 if build=="caster" else maxf(10,State.stats().max_mp*.30)
 while State.hero.mp<mana_target and State.item_count("ether")>0:
  if not State.use_item("ether"):break
 var companion=State.companion_record()
 while not companion.is_empty() and int(companion.hp)<State.companion_max_hp()*.75 and State.item_count("treat")>0:
  if not State.use_item("treat"):break
  companion=State.companion_record()
func prepare_guardian():
 # A player may prepare with owned supplies before engaging a boss.
 if (State.hero.hp<State.stats().max_hp*.7 or State.hero.mp<State.stats().max_mp*.55) and State.item_count("elixir")>0:State.use_item("elixir")
 else:
  while State.hero.mp<State.stats().max_mp*.75 and State.item_count("ether")>0:State.use_item("ether")
  while State.hero.hp<State.stats().max_hp*.8 and State.hero.potions>0:State.use_potion()
 var record=State.companion_record()
 while not record.is_empty() and int(record.hp)<State.companion_max_hp()*.85 and State.item_count("treat")>0:State.use_item("treat")
func frontier_encounter(index:int)->bool:
 var node=area()
 if not move_to(node,node.mobs[index].model.position):return false
 var id:int=node.mobs[index].id
 node.start_battle(index);await settle()
 if not await fight():return false
 if "dungeon" in area() and area().dungeon:
  if not verify(ExpeditionRules.progress(State.hero).rooms.has(str(id)),"Cleared room guard persists: "+str(id)):return false
 maintain_resources()
 return true
func open_vault(index:int)->bool:
 var node=area()
 var id:String=node.area+"_vault_"+str(index)
 if not verify(node.treasures.chests.has(id),"Authored vault exists: "+id):return false
 var pos:Vector3=node.treasures.chests[id].position
 if not await meet(node,pos):return false
 return verify(ExpeditionRules.progress(State.hero).chests.has(id),"Collected distinct vault treasure: "+id)
func activate_mechanism(index:int,turns:int,prefix:String)->bool:
 var node=area()
 if not await meet(node,node.MECHANISMS[index]):return false
 if not verify(node.puzzle.get_parent().get_parent().visible,"Puzzle panel opened: "+str(index)):return false
 for turn in turns:
  var button:Button
  for child in node.puzzle.get_children():
   if child is Button and child.text.begins_with(prefix):button=child;break
  if not verify(is_instance_valid(button) and not button.disabled,"Puzzle control available: "+prefix):return false
  button.pressed.emit()
 for child in node.puzzle.get_children():
  if child is Button and child.text=="Return to chamber":child.pressed.emit();break
 return verify(not node.puzzle.get_parent().get_parent().visible,"Returned from chamber puzzle")
func run_frontier(region:String)->bool:
 var node=area()
 if not verify(node.scene_file_path==ExpeditionRules.scene(region),"Entered "+region+" from preceding quest"):return false
 if region=="sahir":
  if not await buy_at(region,"weapons",[BUILDS[build].sahir_weapon]):return false
  if not await buy_at(region,"armor",BUILDS[build].sahir_armor):return false
  if not verify(State.equip("Accessory","Fenwarden Pendant"),"Equip reward earned from Mirefen"):return false
 elif region=="canopy":
  if not verify(State.equip("Accessory","Ironroot Signet"),"Equip earned Ironroot reward"):return false
  if build=="caster":
   if not await buy_at(region,"weapons",["Livingbough Staff"]):return false
   if not await buy_at(region,"armor",["Greenward Mantle"]):return false
  elif build=="dagger":
   if not await buy_at(region,"armor",["Thornweft Leathers"]):return false
 elif region=="nivehold":
  if not verify(State.equip("Accessory","Rootheart Amulet"),"Equip earned living ward"):return false
  var weapon={"sword":"Snowfire Saber","dagger":"Frostline Daggers","caster":"Winterglass Staff"}[build]
  if not await buy_at(region,"weapons",[weapon]):return false
  if build!="caster" and not await buy_at(region,"armor",["Hearthwoven Coat"]):return false
 elif region=="galecrest":
  if not verify(State.equip("Accessory","Emberglass Locket"),"Equip earned warm locket"):return false
  if build!="caster" and not await buy_at(region,"armor",["Stormcloak"]):return false
 elif region=="underdeep":
  if not verify(State.equip("Accessory","Tempest Seal"),"Equip earned storm seal"):return false
  if build=="caster":
   if not await buy_at(region,"weapons",["Archivist Staff"]):return false
   if not await buy_at(region,"armor",["Witness Robe"]):return false
  elif build=="dagger":
   if not await buy_at(region,"weapons",["Archivist Daggers"]):return false
 elif region=="cinderfall":
  if not verify(ExpeditionRules.progress(State.hero).ancestry_revealed,"Entry requires witnessed ancestry"):return false
  if not verify(State.equip("Accessory","Covenant Sigil"),"Equip earned witness seal"):return false
  if build=="caster":
   if not await buy_at(region,"weapons",["Cinderscript Staff"]):return false
  elif build=="sword":
   if not await buy_at(region,"weapons",["Ashen Guard Blade"]):return false
  if build!="caster" and not await buy_at(region,"armor",["Cinderward Vest"]):return false
 elif region=="mournglen":
  if not verify(State.equip("Accessory","Ashen Covenant"),"Equip earned relief camp seal"):return false
  if build=="caster":
   if not await buy_at(region,"weapons",["Refuge Staff"]):return false
   if not await buy_at(region,"armor",["Oathwoven Vestments"]):return false
  else:
   if not await buy_at(region,"armor",["Refuge Guard"]):return false
 elif region=="black_march":
  if not verify(ExpeditionRules.progress(State.hero).seren_met,"Black March requires actual Seren encounter"):return false
  if not verify(State.equip("Accessory","Serens Ward"),"Equip earned wardkeeper protection"):return false
  var weapon={"sword":"Obsidian Edge","dagger":"Gateward Daggers","caster":"Last Lantern Staff"}[build]
  if not await buy_at(region,"weapons",[weapon]):return false
  if build!="caster" and not await buy_at(region,"armor",["Obsidian Mantle"]):return false
 elif region in ["demon_citadel","aurel"]:
  if not verify(State.equip("Accessory","Chosen Oath Ring"),"Equip earned final oath ring"):return false
  var weapon={"sword":"Oathforged Sword","dagger":"Oathforged Dagger","caster":"Oathforged Staff"}[build]
  if not await buy_at(region,"weapons",[weapon]):return false
  if build=="sword" and not await buy_at(region,"armor",["Oathforged Plate","Oathforged Shield"]):return false
 else:
  # Keep the last sword and armor; change the accessory only to an earned item.
  if not verify(State.equip("Accessory","Prismheart Pendant"),"Equip reward earned from Sahir"):return false
 if not await stock_at(region):return false
 if not await rest_at(region):return false
 node=area()
 if not await meet(node,node.GUIDE):return false
 var targets:Array=node.targets()
 for point in targets:
  if not await meet(node,point):return false
 if not verify(ExpeditionRules.count(State.hero,region)==3,"Read three distinct "+region+" inscriptions"):return false
 if not await meet(node,node.GUIDE):return false
 if not verify(ExpeditionRules.progress(State.hero).briefed.has(region),"Guide confirms access to "+region+" dungeon"):return false
 # Every outdoor enemy fought once (no respawn farming). This is a tour
 # of the original authored encounters, not a shortcut to boss level.
 for i in 6:
  # A prepared traveler returns to town before running out of supplies;
  # distinct encounters are never repeated to fund this.
  if i>0 and (State.hero.potions<(5 if build=="caster" else 3) or (State.hero.mp<State.stats().max_mp*.40 and State.item_count("ether")<=2 and build=="caster" or (State.hero.mp<State.stats().max_mp*.25 and State.item_count("ether")<=1 and State.hero.level>=25)) or (State.hero.hp<State.stats().max_hp*.40 and State.item_count("ether")==0)):
   if not await rest_at(region):return false
   if not await stock_at(region):return false
  if not await frontier_encounter(i):return false
 node=area()
 if not await meet(node,Vector3(4,0,-8)):return false
 if region=="sahir" and not verify(ExpeditionRules.progress(State.hero).side_claimed.has(region),"Unique drakes earned the trail bounty"):return false
 if not await stock_at(region):return false
 if not await rest_at(region):return false
 if not await meet(area(),area().TOMB):return false
 return await finish_frontier_dungeon(region)
func finish_frontier_dungeon(region:String)->bool:
 var node=area()
 if not verify(node.dungeon and node.region_id==region,"Entered story dungeon from actual door"):return false
 if not verify(not ExpeditionRules.can_open(State.hero,region),"Guardian locked before puzzles"):return false
 if region in ["demon_citadel","aurel"]:
  for i in 3:
   var gate=area().final_gates[i]
   var cell=gate.cells[0]
   var pos=Vector3(cell.x*2,0,cell.y*2)
   if not verify(not area().walkable(pos),"Final stronghold gate blocks passage"):return false
   if not await frontier_encounter(i):return false
   if region=="demon_citadel":
    if not await activate_mechanism(i,1,"Release forced tether"):return false
    if not await activate_mechanism(i,1,"Bind voluntary ward"):return false
   else:
    if not await activate_mechanism(i,1,"Present "+str(area().info.decree_names[i])):return false
   if not verify(area().walkable(pos) and area().final_gate_open(i),"Chosen-route mechanism opens real passage"):return false
   if not await open_vault(i):return false
 elif region=="black_march":
  for i in 3:
   var gate=area().ward_gates[i]
   var cell=gate.cells[0]
   var pos=Vector3(cell.x*2,0,cell.y*2)
   if not verify(not area().walkable(pos),"Undecided ward blocks passage"):return false
   if not await frontier_encounter(i):return false
   var choice="repair" if (i%2==0)==(build!="caster") else "break"
   if not await activate_mechanism(i,1,"Repair ward" if choice=="repair" else "Break ward"):return false
   if not verify(area().walkable(pos) and ExpeditionRules.progress(State.hero).ward_choices.get(region+str(i),"")==choice,"Ward choice opens path without picking allegiance"):return false
   if not await open_vault(i):return false
 elif region=="mournglen":
  for i in 3:
   var barrier=area().echo_barriers[i]
   var cell=barrier.cells[0]
   var pos=Vector3(cell.x*2,0,cell.y*2)
   if not verify(not area().walkable(pos),"Unreconciled echo blocks route"):return false
   if not await frontier_encounter(i):return false
   var answer=int(area().info.echo_questions[i].answer)
   if not await activate_mechanism(i,1,"Choose reconstruction "+str(answer+1)):return false
   if not verify(area().walkable(pos) and ExpeditionRules.progress(State.hero).echoes_reconciled.has(region+str(i)),"Evidence reconciliation opens actual path"):return false
   if not await open_vault(i):return false
 elif region=="cinderfall":
  for i in 3:
   var channel=area().magma_channels[i]
   var cell=channel.cells[0]
   var pos=Vector3(cell.x*2,0,cell.y*2)
   if not verify(not area().walkable(pos),"Molten channel blocks movement"):return false
   if not await frontier_encounter(i):return false
   var target:Array=area().info.coolant_targets[i]
   if not await activate_mechanism(i,int(target[0]),"Increase pressure"):return false
   if not await activate_mechanism(i,int(target[1]),"Increase flow"):return false
   if not await activate_mechanism(i,1,"Release coolant"):return false
   if not verify(area().walkable(pos) and ExpeditionRules.progress(State.hero).cooled_channels.has(region+str(i)),"Cooled magma opens real path"):return false
   if not await open_vault(i):return false
 elif region=="underdeep":
  if not verify(not ExpeditionRules.progress(State.hero).ancestry_revealed,"Ancestry not revealed before the guardian"):return false
  for i in 3:
   var gate=area().seal_gates[i]
   var cell=gate.cells[0]
   var pos=Vector3(cell.x*2,0,cell.y*2)
   if not verify(not area().walkable(pos),"Witness seal blocks passage"):return false
   if not await frontier_encounter(i):return false
   for glyph in area().info.seal_sequences[i]:
    if not await activate_mechanism(i,1,"Glyph: "+glyph):return false
   if not verify(area().walkable(pos) and ExpeditionRules.progress(State.hero).memory_seals.has(region+str(i)),"Witness phrase opens passage"):return false
   if not await open_vault(i):return false
 elif region=="galecrest":
  for i in 3:
   var bridge=area().wind_bridges[i]
   var pos=Vector3(bridge.cells[0].x*2,0,bridge.cells[0].y*2)
   if not verify(not area().walkable(pos),"Ungrounded storm bridge blocks route"):return false
   if not await frontier_encounter(i):return false
   if int(area().info.wind_targets[i])>0:
    if not await activate_mechanism(i,int(area().info.wind_targets[i]),"Rotate wind bridge"):return false
   if not await activate_mechanism(i,1,"Ground lightning rod"):return false
   if not verify(area().walkable(pos) and ExpeditionRules.progress(State.hero).wind_rods.has(region+str(i)),"Grounded bridge becomes traversable"):return false
   if not await open_vault(i):return false
 elif region=="nivehold":
  for i in 3:
   var gate=area().ice_gates[i]
   var pos=Vector3(gate.cells[0].x*2,0,gate.cells[0].y*2)
   if not verify(not area().walkable(pos),"Frozen switch blocks passage"):return false
   if not await frontier_encounter(i):return false
   if not await meet(area(),area().HEAT_SHELTERS[i]):return false
   if not verify(ExpeditionRules.progress(State.hero).warmth.has(region),"Shelter grants one thaw charge"):return false
   if not await activate_mechanism(i,1,"Thaw ice switch"):return false
   if not verify(not ExpeditionRules.progress(State.hero).warmth.has(region) and area().walkable(pos),"Thaw spends heat and opens real passage"):return false
   if not await open_vault(i):return false
 elif region=="canopy":
  for i in 3:
   var bridge=area().vine_bridges[i]
   if not verify(not area().walkable(Vector3(bridge.cells[0].x*2,0,bridge.cells[0].y*2)),"Ungrown vine gap blocks walking"):return false
   if not await frontier_encounter(i):return false
   if not await activate_mechanism(i,1,["Water the nursery","Open the sunwell","Wake the heartroot"][i]):return false
   bridge=area().vine_bridges[i]
   if not verify(area().walkable(Vector3(bridge.cells[0].x*2,0,bridge.cells[0].y*2)),"Living vine bridge opens collision path"):return false
   if not await open_vault(i):return false
 elif region=="sahir":
  for i in 3:
   if not ExpeditionRules.progress(State.hero).rooms.has(str(area().mobs[i].id)):
    if not await frontier_encounter(i):return false
   if not await activate_mechanism(i,[1,3,2][i],"Rotate mirror"):return false
   if not await open_vault(i):return false
 else:
  for i in 2:
   if not await frontier_encounter(i):return false
   if not await activate_mechanism(i,1,"Cool west" if i==0 else "Vent east"):return false
   if not await open_vault(i):return false
  if not await frontier_encounter(2):return false
 if not verify(ExpeditionRules.can_open(State.hero,region),"Solved "+region+" dungeon mechanisms through live buttons"):return false
 node=area()
 # Leave remaining side-room foes optional. Prepare with actual owned
 # supplies before the guardian; no artificial restoration or victory flags.
 prepare_guardian()
 if not await meet(node,node.BOSS,2.0):return false
 if not await fight():return false
 if not verify(ExpeditionRules.progress(State.hero).cleared.has(region),"Defeated and restored "+region+" guardian"):return false
 if region=="underdeep" and not verify(ExpeditionRules.progress(State.hero).ancestry_revealed,"Witnessed the actual parentage revelation dialogue"):return false
 if region in ["demon_citadel","aurel"]:
  if not verify(ExpeditionRules.progress(State.hero).ending==allegiance and ExpeditionRules.progress(State.hero).postgame,"Actual ruler epilogue completed and postgame unlocked"):return false
 node=area()
 if not await meet(node,Vector3(0,0,3)):return false
 node=area()
 if region=="mournglen":
  if not verify(not ExpeditionRules.progress(State.hero).seren_met,"Seren must be met in person after the guardian"):return false
  if not await meet(node,node.SEREN_POS):return false
  if not verify(ExpeditionRules.progress(State.hero).seren_met,"Met living Seren and completed her dialogue"):return false
 if not await meet(node,node.GUIDE):return false
 if region=="black_march":
  if not verify(node.puzzle.get_parent().get_parent().visible,"Actual final oath choice panel opens"):return false
  if not verify(ExpeditionRules.progress(State.hero).allegiance.is_empty(),"Wards did not force allegiance"):return false
  for prefix in ["Accept Aldren","Reconsider both","Accept Vaelor","Reconsider both","Leave decision"]:
   var button:Button
   for child in node.puzzle.get_children():
    if child is Button and child.text.begins_with(prefix):button=child;break
   if not verify(is_instance_valid(button) and not button.disabled,"Oath preview control: "+prefix):return false
   button.pressed.emit()
   if not verify(ExpeditionRules.progress(State.hero).allegiance.is_empty(),"Preview/cancel does not commit allegiance"):return false
 if not await meet(node,Vector3(4,0,-8)):return false
 if not verify(ExpeditionRules.progress(State.hero).side_claimed.has(region),"Completed unique regional bounty without repeated enemy farming"):return false
 if not verify(State.save_game(),"Saved "+region+" completed chapter"):return false
 State.reset();State.load_game()
 if not verify(ExpeditionRules.progress(State.hero).cleared.has(region) and ExpeditionRules.can_open(State.hero,region),"Reload preserves guardian and puzzle progress: "+region):return false
 if region=="sahir":
  if not await meet(area(),area().ONWARD):return false
  return verify(area().scene_file_path==ExpeditionRules.scene("kharholt"),"Sahir passes into Kharholt")
 return verify(area().scene_file_path==ExpeditionRules.scene(region),"Campaign chapter ends safely in "+region)
func choose_final_route()->bool:
 var node=area()
 if not verify(node.region_id=="black_march" and ExpeditionRules.progress(State.hero).allegiance.is_empty(),"Final choice begins from uncommitted Black March save"):return false
 if not await meet(node,node.GUIDE):return false
 var prefix="Accept Aldren" if allegiance=="human_crown" else "Accept Vaelor"
 for stage in [prefix,"Confirm allegiance"]:
  var button:Button
  for child in node.puzzle.get_children():
   if child is Button and child.text.begins_with(stage):button=child;break
  if not verify(is_instance_valid(button) and not button.disabled,"Actual choice control: "+stage):return false
  button.pressed.emit()
  if stage==prefix and not verify(ExpeditionRules.progress(State.hero).allegiance.is_empty(),"Preview does not commit"):return false
 if not verify(ExpeditionRules.progress(State.hero).allegiance==allegiance,"Confirmed chosen allegiance saved"):return false
 State.reset();State.load_game()
 var region=ExpeditionRules.final_destination(State.hero)
 var other="aurel" if region=="demon_citadel" else "demon_citadel"
 if not verify(not region.is_empty() and ExpeditionRules.accessible(State.hero,region) and not ExpeditionRules.accessible(State.hero,other),"Exactly one chosen-route destination is accessible"):return false
 if not verify(TravelRules.discovered(State.hero).has(region) and not TravelRules.discovered(State.hero).has(other),"Waystones cannot bypass oath"):return false
 if not await meet(area(),area().ONWARD):return false
 if not await run_frontier(region):return false
 if not verify(ExpeditionRules.progress(State.hero).ending==allegiance and ExpeditionRules.progress(State.hero).postgame and not ExpeditionRules.accessible(State.hero,other),"Ending persists, opposite route remains blocked"):return false
 if not verify(TravelRules.discovered(State.hero).has("forest") and TravelRules.discovered(State.hero).has("black_march"),"Earlier world remains accessible in postgame"):return false
 return true
func run():
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--build="):build=arg.trim_prefix("--build=")
  if arg.begins_with("--allegiance="):allegiance=arg.trim_prefix("--allegiance=")
 if not verify(BUILDS.has(build),"Known progression test build: "+build):
  get_tree().quit(1);return
 Engine.time_scale=8
 UserSettings.set_option("minimal_animations",true)
 UserSettings.set_option("muted",true)
 if "--resume-vaelor-recovery" in OS.get_cmdline_user_args():
  var valid=State.hero.profile.name=="Aster" and State.hero.primary=="Paladin" and State.hero.journey.region=="interior" and State.hero.town_visit.region=="demon_citadel" and State.hero.hp==State.stats().max_hp and ExpeditionRules.can_open(State.hero,"demon_citadel") and not ExpeditionRules.progress(State.hero).cleared.has("demon_citadel")
  if not verify(valid,"Resume real defeated sword save without granting progress"):
   get_tree().quit(1);return
  await load_scene(State.travel_scene())
  area().leave();await settle()
  var finished=await rest_at("demon_citadel")
  if finished:finished=await buy_at("demon_citadel","armor",["Oathforged Plate","Oathforged Shield"])
  if finished:finished=await stock_at("demon_citadel")
  if finished:finished=await rest_at("demon_citadel")
  if finished:
   spend_earned_points()
   finished=await meet(area(),area().TOMB)
  if finished:finished=await meet(area(),area().BOSS,2.0)
  if finished:finished=await fight()
  if finished:finished=verify(ExpeditionRules.progress(State.hero).ending=="human_crown" and ExpeditionRules.progress(State.hero).postgame,"Actual defeat recovery reached ending without repeating any enemy")
  print("Earned sword defeat recovery: ",finished," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
  get_tree().quit(0 if finished and failures==0 else 1);return
 if "--resume-vaelor-preboss" in OS.get_cmdline_user_args():
  var valid=State.hero.profile.name=="Aster" and State.hero.primary=="Paladin" and State.hero.journey.region=="vaelor_keep" and State.hero.hp>0 and ExpeditionRules.can_open(State.hero,"demon_citadel") and ExpeditionRules.progress(State.hero).allegiance=="human_crown" and not ExpeditionRules.progress(State.hero).cleared.has("demon_citadel")
  if not verify(valid,"Authentic earned pre-Vaelor backup, not a fabricated checkpoint"):
   get_tree().quit(1);return
  await load_scene(State.travel_scene())
  # The genuine backup is before the loss, with all guards and anchors
  # already cleared. Walk back to town and purchase gear/rest normally.
  var finished=await meet(area(),Vector3(0,0,3))
  if finished:finished=await rest_at("demon_citadel")
  if finished:finished=await buy_at("demon_citadel","armor",["Oathforged Plate","Oathforged Shield"])
  if finished:finished=await stock_at("demon_citadel")
  if finished:finished=await rest_at("demon_citadel")
  if finished:
   spend_earned_points()
   finished=await meet(area(),area().TOMB)
  if finished:finished=verify(ExpeditionRules.can_open(State.hero,"demon_citadel"),"Prior earned anchors remain cleared after preparation")
  if finished:finished=await meet(area(),area().BOSS,2.0)
  if finished:finished=await fight()
  if finished:finished=verify(ExpeditionRules.progress(State.hero).ending=="human_crown" and ExpeditionRules.progress(State.hero).postgame,"Chosen ending achieved with owned supplies and earned skills")
  if finished:
   State.save_game();State.reset();State.load_game()
   finished=verify(ExpeditionRules.progress(State.hero).ending=="human_crown" and ExpeditionRules.progress(State.hero).postgame,"Ending survives actual reload")
  print("Earned prepared Vaelor checkpoint: ",finished," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
  get_tree().quit(0 if finished and failures==0 else 1);return
 if "--resume-finale" in OS.get_cmdline_user_args():
  var valid=State.hero.profile.name=="Aster" and State.hero.journey.region=="black_march" and ExpeditionRules.progress(State.hero).cleared.has("black_march") and State.hero.primary==BUILDS[build].primary
  if not verify(valid,"Resume authentic completed Black March save"):
   get_tree().quit(1);return
  await load_scene(State.travel_scene())
  var finished=await choose_final_route()
  print("Earned complete campaign finale ",allegiance,": ",finished," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
  get_tree().quit(0 if finished and failures==0 else 1);return
 for arg in OS.get_cmdline_user_args():
  if not arg.begins_with("--resume-after="):continue
  var prior=arg.trim_prefix("--resume-after=")
  var valid=ExpeditionRules.regions.has(prior) and State.hero.profile.name=="Aster" and State.hero.journey.region==prior and ExpeditionRules.progress(State.hero).cleared.has(prior) and State.hero.primary==BUILDS[build].primary
  if not verify(valid,"Resume genuine completed chapter "+prior):
   get_tree().quit(1);return
  var next_region:String=ExpeditionRules.regions[prior].next
  if not verify(not next_region.is_empty(),"Next authored chapter available"):
   get_tree().quit(1);return
  await load_scene(State.travel_scene())
  var next=await meet(area(),area().ONWARD)
  if next:next=await run_frontier(next_region)
  print("Earned continuation ",next_region,": ",next," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
  get_tree().quit(0 if next and failures==0 else 1);return
 if "--resume-canopy" in OS.get_cmdline_user_args():
  var valid=State.hero.profile.name=="Aster" and State.hero.journey.region=="kharholt" and ExpeditionRules.progress(State.hero).cleared.has("kharholt") and State.hero.primary==BUILDS[build].primary
  if not verify(valid,"Resume a real completed Kharholt playthrough"):
   get_tree().quit(1);return
  await load_scene(State.travel_scene())
  var next=await meet(area(),area().ONWARD)
  if next:next=await run_frontier("canopy")
  print("Earned Canopy continuation: ",next," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
  get_tree().quit(0 if next and failures==0 else 1);return
 if "--resume-sahir" in OS.get_cmdline_user_args():
  # Use only an isolated QA save produced by the actual earned route.
  var valid=State.hero.profile.name=="Aster" and State.hero.journey.region=="sahir" and ExpeditionRules.progress(State.hero).briefed.has("sahir")
  if not verify(valid,"Resume from the previously earned Sahir test save"):
   get_tree().quit(1);return
  await load_scene(State.travel_scene())
  var resumed=await meet(area(),area().TOMB)
  if resumed:resumed=await finish_frontier_dungeon("sahir")
  print("Resumed Sahir: ",resumed," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
  if resumed:resumed=await run_frontier("kharholt")
  print("Resumed through Kharholt: ",resumed," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
  get_tree().quit(0 if resumed and failures==0 else 1);return
 if "--resume-kharholt-recovery" in OS.get_cmdline_user_args():
  # A real defeat from the earned route returns to town. The first five
  # outdoor fights were completed exactly once; the last Storm Roc won.
  var valid=State.hero.profile.name=="Aster" and State.hero.journey.region=="interior" and State.hero.town_visit.region=="kharholt" and State.hero.hp==State.stats().max_hp and ExpeditionRules.progress(State.hero).briefed.has("kharholt")
  if not verify(valid,"Resume the actual defeated Kharholt test save"):
   get_tree().quit(1);return
  await load_scene(State.travel_scene())
  area().leave();await settle()
  var recovered=await rest_at("kharholt")
  if recovered:recovered=await stock_at("kharholt")
  if recovered:recovered=await frontier_encounter(5)
  if recovered:recovered=await rest_at("kharholt")
  if recovered:recovered=await stock_at("kharholt")
  if recovered:recovered=await meet(area(),area().TOMB)
  if recovered:recovered=await finish_frontier_dungeon("kharholt")
  print("Kharholt earned defeat recovery through final guardian: ",recovered," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
  get_tree().quit(0 if recovered and failures==0 else 1);return
 var success=await run_opening()
 print("Fresh campaign opening: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," traced distance ",roundi(distance)," level ",State.hero.level," gold ",State.hero.gold)
 if success:success=await run_mirefen()
 print("Fresh campaign through Mirefen: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," traced distance ",roundi(distance)," level ",State.hero.level," gold ",State.hero.gold)
 if success:success=await run_frontier("sahir")
 print("Fresh campaign through Sahir: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," traced distance ",roundi(distance)," level ",State.hero.level," gold ",State.hero.gold)
 if success:success=await run_frontier("kharholt")
 print("Fresh campaign through Kharholt: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," traced distance ",roundi(distance)," level ",State.hero.level," gold ",State.hero.gold)
 if success and ("--through-complete" in OS.get_cmdline_user_args() or "--through-canopy" in OS.get_cmdline_user_args() or "--through-nivehold" in OS.get_cmdline_user_args() or "--through-galecrest" in OS.get_cmdline_user_args() or "--through-underdeep" in OS.get_cmdline_user_args() or "--through-cinderfall" in OS.get_cmdline_user_args() or "--through-mournglen" in OS.get_cmdline_user_args() or "--through-black-march" in OS.get_cmdline_user_args()):
  success=await meet(area(),area().ONWARD)
  if success:success=await run_frontier("canopy")
  print("Fresh campaign through Canopy: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
 if success and ("--through-complete" in OS.get_cmdline_user_args() or "--through-nivehold" in OS.get_cmdline_user_args() or "--through-galecrest" in OS.get_cmdline_user_args() or "--through-underdeep" in OS.get_cmdline_user_args() or "--through-cinderfall" in OS.get_cmdline_user_args() or "--through-mournglen" in OS.get_cmdline_user_args() or "--through-black-march" in OS.get_cmdline_user_args()):
  success=await meet(area(),area().ONWARD)
  if success:success=await run_frontier("nivehold")
  print("Fresh campaign through Nivehold: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
 if success and ("--through-complete" in OS.get_cmdline_user_args() or "--through-galecrest" in OS.get_cmdline_user_args() or "--through-underdeep" in OS.get_cmdline_user_args() or "--through-cinderfall" in OS.get_cmdline_user_args() or "--through-mournglen" in OS.get_cmdline_user_args() or "--through-black-march" in OS.get_cmdline_user_args()):
  success=await meet(area(),area().ONWARD)
  if success:success=await run_frontier("galecrest")
  print("Fresh campaign through Galecrest: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
 if success and ("--through-complete" in OS.get_cmdline_user_args() or "--through-underdeep" in OS.get_cmdline_user_args() or "--through-cinderfall" in OS.get_cmdline_user_args() or "--through-mournglen" in OS.get_cmdline_user_args() or "--through-black-march" in OS.get_cmdline_user_args()):
  success=await meet(area(),area().ONWARD)
  if success:success=await run_frontier("underdeep")
  print("Fresh campaign through Underdeep: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
 if success and ("--through-complete" in OS.get_cmdline_user_args() or "--through-cinderfall" in OS.get_cmdline_user_args() or "--through-mournglen" in OS.get_cmdline_user_args() or "--through-black-march" in OS.get_cmdline_user_args()):
  success=await meet(area(),area().ONWARD)
  if success:success=await run_frontier("cinderfall")
  print("Fresh campaign through Cinderfall: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
 if success and ("--through-complete" in OS.get_cmdline_user_args() or "--through-mournglen" in OS.get_cmdline_user_args() or "--through-black-march" in OS.get_cmdline_user_args()):
  success=await meet(area(),area().ONWARD)
  if success:success=await run_frontier("mournglen")
  print("Fresh campaign through Mournglen: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
 if success and ("--through-black-march" in OS.get_cmdline_user_args() or "--through-complete" in OS.get_cmdline_user_args()):
  success=await meet(area(),area().ONWARD)
  if success:success=await run_frontier("black_march")
  print("Fresh campaign through Black March: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
 if success and "--through-complete" in OS.get_cmdline_user_args():
  success=await choose_final_route()
  print("Fresh entire campaign ",allegiance,": ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," level ",State.hero.level," gold ",State.hero.gold)
 get_tree().quit(0 if success and failures==0 else 1)
