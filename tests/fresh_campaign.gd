extends Node
# A fresh, earned-progression journey. Uses authored interactions, real battle
# commands and collision-constrained steps rather than injecting gear, XP,
# victory flags, or positions through walls. This is not a timed visual playtest.
var checks=0
var failures=0
var fights=0
var total_rounds=0
var distance=0.0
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
 var origin=Vector2i(roundi(start.x),roundi(start.z))
 var queue:Array[Vector2i]=[origin]
 var came:Dictionary={origin:origin}
 var found=false
 var end=origin
 var head=0
 while head<queue.size() and head<26000:
  var at=queue[head];head+=1
  var pos=Vector3(at.x,0,at.y)
  if pos.distance_to(target)<within:
   found=true;end=at;break
  for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var step=at+direction
   if came.has(step):continue
   var dest=Vector3(step.x,0,step.y)
   if not walk.call(dest):continue
   if ExplorationMotion.move(pos,dest-pos,walk).distance_to(dest)>.15:continue
   came[step]=at;queue.append(step)
 if not found:return verify(false,"No collision-safe route to "+str(target)+" from "+str(start))
 var path:Array[Vector2i]=[]
 while end!=origin:
  path.push_front(end);end=came[end]
 for point in path:
  var dest=Vector3(point.x,0,point.y)
  var before:Vector3=node.hero.position
  node.hero.position=ExplorationMotion.move(before,dest-before,walk)
  distance+=before.distance_to(node.hero.position)
  if node.hero.position.distance_to(dest)>.25:return verify(false,"Collision blocked traced path near "+str(dest))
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
func fight()->bool:
 var battle=area()
 if not verify(battle.scene_file_path=="res://scenes/battle.tscn","Encounter starts normal combat"):return false
 var species:String=battle.sim.species
 var initial_level:int=State.hero.level
 var initial_potions:int=State.hero.potions
 var rounds=0
 while battle.sim.outcome=="" and rounds<75:
  var action=battle.sim.auto_action()
  if not verify(battle.sim.legal(action),"Legal normal-battle choice "+str(action)):return false
  battle.act(action)
  while battle.busy:await get_tree().process_frame
  rounds+=1
 fights+=1;total_rounds+=rounds
 print("PACING ",species," level ",initial_level," -> ",State.hero.level," | rounds ",rounds," | HP ",State.hero.hp," | MP ",State.hero.mp," | potions ",initial_potions," -> ",State.hero.potions," | gold ",State.hero.gold)
 if not verify(battle.sim.outcome=="Victory","Earned battle victory: "+species):return false
 spend_earned_points()
 # Actual victory handler has already awarded progress and resources.
 var victory_dialogue={"warden":"boss_win","reliquary_keeper":"marsh_boss_after","glass_sentinel":"sahir_boss_after","ironroot_colossus":"kharholt_boss_after"}
 if victory_dialogue.has(species):
  battle.dialogue.show_id(victory_dialogue[species],battle.return_to_adventure);dismiss(battle)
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
 creator.select_class("Paladin")
 creator.begin();await settle()
 if not verify(State.hero.level==1 and State.hero.gold==120 and State.hero.equipment.Weapon=="None","Fresh starting stats and empty equipment"):return false
 if not await buy_at("forest","weapons",["Iron Sword"]):return false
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
 if not await meet(area(),Vector3.ZERO):return false
 if not await meet(area(),Vector3(-2.6,0,-.8)):return false
 if not verify(State.hero.journey.finished and area().scene_file_path=="res://scenes/character.tscn","Returned to Mira and opened bond selection"):return false
 if not verify(State.choose_companion("dire_wolf"),"Selected first permanent companion"):return false
 area().leave();await settle()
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
 if not await buy_at("mirefen","armor",["Knight’s Harness","Sentinel Shield","Sunstone Pendant","Steel Helm","Steel Gauntlets"]):return false
 if not await rest_at("mirefen"):return false
 node=area()
 if not await meet(node,node.IONA):return false
 if not await meet(node,node.SELLA):return false
 if not await meet(node,node.JORY):return false
 # Visit each unique survey/medicine site and fight each of the five
 # individual causeway encounters once (no repeat farming).
 for point in node.SURVEYS:
  if not await meet(node,point):return false
 for point in node.REEDS:
  if not await meet(node,point):return false
 if not verify(State.hero.campaign.readings.size()==3 and State.hero.side_quests.silverreed==4,"Survey and medicine sites reached on foot"):return false
 if not await meet(node,node.IONA):return false
 if not verify(State.hero.campaign.sluice_key,"Iona gives legitimate sluice key"):return false
 if not await meet(node,node.SELLA):return false
 if not verify(State.hero.side_quests.claimed.has("silverreed"),"Medicine side quest paid"):return false
 for i in 5:
  node=area()
  if not move_to(node,node.ENCOUNTER_POS[i]):return false
  node._battle(i);await settle()
  if not await fight():return false
  # Use actual supplies, not artificial restoration.
  if State.hero.hp<State.stats().max_hp*.6 and State.hero.potions>0:State.use_item("potion")
  if State.hero.mp<10 and State.item_count("ether")>0:State.use_item("ether")
 node=area()
 if not await meet(node,node.JORY):return false
 if not verify(State.hero.side_quests.claimed.has("causeway"),"Unique patrol enemies complete Jory's side quest without repeats"):return false
 if not await rest_at("mirefen"):return false
 node=area()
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
 if not await meet(node,node.IONA):return false
 if not verify(State.hero.campaign.reported,"Reported the second chapter and earned reward"):return false
 if not verify(State.save_game(),"Save after Mirefen completion"):return false
 State.reset();State.load_game()
 if not verify(State.hero.campaign.reported and State.hero.campaign.reliquary_cleared,"Reload retains all Mirefen progress"):return false
 if not await meet(area(),Vector3(16,0,-16)):return false
 return verify(area().scene_file_path=="res://scenes/sahir.tscn","Mirefen flows into Sahir")
func run():
 Engine.time_scale=8
 UserSettings.set_option("minimal_animations",true)
 UserSettings.set_option("muted",true)
 var success=await run_opening()
 print("Fresh campaign opening: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," traced distance ",roundi(distance)," level ",State.hero.level," gold ",State.hero.gold)
 if success:success=await run_mirefen()
 print("Fresh campaign through Mirefen: ",success," checks ",checks," failures ",failures," fights ",fights," rounds ",total_rounds," traced distance ",roundi(distance)," level ",State.hero.level," gold ",State.hero.gold)
 get_tree().quit(0 if success and failures==0 else 1)
