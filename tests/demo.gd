extends Node
var total=0
var failures=0
func check(value: bool, label: String):
 total+=1
 if value: print("PASS: ",label)
 else:
  failures+=1
  push_error(label)
func _ready():
 get_tree().current_scene=null
 call_deferred("run")
func scene(path: String):
 get_tree().change_scene_to_file(path)
 await get_tree().process_frame
 await get_tree().process_frame
 return get_tree().current_scene
func dismiss(dialogue: Dialogue):
 var count=0
 while dialogue.active and count<30:
  dialogue.advance()
  count+=1
func kit(primary: String):
 State.new_adventure()
 State.create_hero("Aster",primary,1,2,1)
 for item in ["Iron Sword","Traveler's Clothing","Traveler's Pendant"]:
  State.buy(item)
  State.equip(State.equipment_data[item].slot,item)
func tactical(sim: Combat) -> String:
 if sim.charging: return "Defend"
 if sim.h.hp<sim.stats.max_hp*0.55:
  if sim.h.potions>0: return "Items"
  if sim.regeneration==0 and sim.legal("Regrowth"): return "Regrowth"
 if sim.legal("Sacred Strike"): return "Sacred Strike"
 return "Sword Slash" if sim.legal("Sword Slash") else "Attack"
func fight(battle):
 var safety=0
 while battle.sim.outcome=="" and safety<100:
  battle.act(tactical(battle.sim))
  while battle.busy: await get_tree().process_frame
  safety+=1
 check(battle.sim.outcome=="Victory","Real battle victory: "+battle.sim.species)
func run():
 Engine.time_scale=8
 UserSettings.set_option("minimal_animations",true)
 for primary in ["Paladin","Ranger","Druid"]:
  State.new_adventure()
  check(State.hero.primary=="" and State.hero.secondary.is_empty(),"New game has no preselected classes")
  check(State.hero.equipment.values().all(func(value): return value=="None") and State.hero.inventory.is_empty(),"New game starts with no equipped or owned equipment")
  check(State.create_hero("Aster",primary,1,2,1),"Character creation accepts "+primary)
  check(State.hero.secondary.size()==2 and not State.hero.secondary.has(primary),"Creation assigns distinct secondary classes")
  check(not State.equip("Weapon","Sunsteel Sword"),"Unowned equipment cannot be equipped")
  check(not State.buy("Sunsteel Sword") and State.hero.gold==120,"Unaffordable purchase does not spend gold")
  kit(primary)
  check(State.starter_ready() and State.hero.gold>=25,"Starter kit affordable for "+primary)
  var gold=State.hero.gold
  check(not State.buy("Iron Sword") and State.hero.gold==gold,"Duplicate purchase cannot spend gold")
  State.grant_item("Oak Shield") # Fixture for the shield-specific combat mechanic.
  State.equip("Shield","Oak Shield")
  var sim=Combat.new(State.hero,State.stats())
  check(sim.legal("sword_slash") and sim.legal("shield_bash"),"Stable ability IDs and equipped techniques work")
  State.equip("Shield","None")
  check(not Combat.new(State.hero,State.stats()).legal("shield_bash"),"Shield Bash unavailable without shield")
  State.equip("Shield","Oak Shield")
  State.equip("Weapon","None")
  check(not Combat.new(State.hero,State.stats()).legal("sword_slash"),"Sword techniques unavailable unarmed")
  State.equip("Weapon","Iron Sword")
  State.hero.hp=35
  sim=Combat.new(State.hero,State.stats())
  var regrowth=sim.round_("regrowth")
  check(sim.regeneration==3 and regrowth.any(func(event): return event.text=="Regrowth"),"Regrowth applies a three-round heal-over-time")
  sim.round_("Defend")
  check(sim.regeneration==2 and sim.events.any(func(event): return event.text=="Regrowth · renewal"),"Regrowth ticks on following rounds")
  State.restore()
  var block_stats=State.stats()
  block_stats.dexterity=0
  sim=Combat.new(State.hero,block_stats)
  sim.round_("Defend")
  check(sim.nature_blessing>0,"Shield block primes data-defined class chemistry")
  sim.round_("Hunter's Mark")
  check(sim.nature_blessing==0 and sim.events.any(func(event): return event.text.contains("empowered")),"Ranger ability consumes nature blessing exactly once")
  check(not State.invest_skill(primary,"mythic"),"Advanced skills cannot bypass prerequisites")
  State.hero.points=20
  for node in ["oath","shield","light"]: State.invest_skill(primary,node)
  check(not State.invest_skill(primary,"mythic"),"Mythic still needs its full prerequisite path")
  for index in range(3): State.reward(true)
  check(not State.invest_skill(primary,"mythic"),"Three victories cannot bypass missing prerequisite nodes")
  State.hero.level=50
  State.hero.class_mastery[primary]=100
  State.hero.points=100
  for node in State.classes[primary].nodes:
   if node.id!="mythic" and not State.hero.skills[primary].has(node.id): State.invest_skill(primary,node.id)
  check(State.invest_skill(primary,"mythic") and State.can_mythic(primary),"Purchased prerequisite path unlocks primary mythic")
  var next: String=State.hero.secondary[0]
  State.set_primary(next)
  check(State.hero.primary==primary and State.can_mythic(primary),"Created primary designation cannot be changed")
  State.learn_weapon("sword","edge")
  check(State.learn_weapon("sword","flow"),"Shared points unlock the separate weapon tree")
  State.save_game()
  var owned=State.hero.inventory.duplicate()
  State.reset()
  State.load_game()
  check(State.hero.profile.name=="Aster" and State.hero.inventory==owned and State.hero.weapon_skills.sword.has("flow"),"New profile, inventory and separate progression survive reload")
 kit("Paladin")
 State.hero.hp=1
 State.hero.mp=0
 State.hero.potions=0
 State.hero.companion.active=false
 var weak_stats=State.stats()
 weak_stats.dexterity=0
 var weak=Combat.new(State.hero,weak_stats)
 check(weak.auto_resolve()=="Defeat","New-rule Auto-Battle can lose")
 kit("Paladin")
 var direct=Combat.new(State.hero,State.stats())
 var auto=Combat.new(State.hero,State.stats())
 auto.auto_resolve()
 while direct.outcome=="" and direct.turns<200:
  var action=direct.auto_action()
  direct.round_(action)
 check(direct.h==auto.h and direct.enemy_hp==auto.enemy_hp,"New normal and Auto-Battle use identical deterministic rules")
 State.new_adventure()
 State.create_hero("Reserve","Paladin",0,0,0)
 check(State.buy("Traveler's Pendant"),"Optional starter accessory can be purchased")
 State.buy("Traveler's Clothing")
 check(not State.buy("Trail Boots"),"Starter reserve protects the first weapon budget")
 var previous_gold=State.hero.gold
 State.hero.gold=25
 check(not State.buy_potion(),"Potions cannot spend reserved weapon funds")
 State.hero.gold=previous_gold
 for item in ["Oak Staff"]:
  check(State.buy(item),"Reserved budget still buys essential equipment: "+item)
 # All six companion definitions have a functioning model and three combat behaviors.
 for id in State.companions:
  kit("Paladin")
  check(not State.choose_companion(id),"Permanent bond gated until intro completion: "+id)
  State.hero.journey.finished=true
  check(State.choose_companion(id),"Choose first companion: "+id)
  var other: String=State.companions.keys().filter(func(value): return value!=id)[0]
  check(not State.choose_companion(other),"Cannot choose second companion before postgame")
  var model=CompanionVisual.build(id)
  check(model is CompanionActor and model.skeleton.get_bone_count()>10,"Skinned companion model builds: "+id)
  model.free()
  State.companion_record().points=3
  check(State.train_companion("predator") and not State.train_companion("predator"),"Companion training spends points once")
  for behavior in ["Attack","Support","Defend"]:
   State.restore()
   State.hero.hp=65
   State.hero.companion.behavior=behavior
   var sim=Combat.new(State.hero,State.stats())
   sim.round_("Attack")
   check(sim.events.any(func(event): return event.actor=="Wolf"),id+" automated behavior: "+behavior)
  State.hero.companion.postgame_unlocked=true
  check(State.choose_companion(other),"Postgame permits second permanent companion")
  var third: String=State.companions.keys().filter(func(value): return value!=id and value!=other)[0]
  check(not State.choose_companion(third) and State.hero.companion.owned.size()==2,"Two-companion lifetime cap enforced")
  State.save_game()
  State.reset()
  State.load_game()
  check(State.hero.companion.owned.size()==2 and State.activate_companion(id),"Ownership, training records and active selection persist")
 # Actual new-player scene flow through creation, shop, guarded plants, dungeon and bond selection.
 State.new_adventure()
 var creator=await scene("res://scenes/create.tscn")
 creator.name_field.text="Rowan"
 creator.select_class("Druid")
 creator.begin()
 await get_tree().process_frame
 await get_tree().process_frame
 var cinematic=get_tree().current_scene
 check(cinematic.scene_file_path=="res://scenes/opening.tscn","Creator enters original cinematic")
 cinematic.finish()
 await get_tree().process_frame
 await get_tree().process_frame
 var world=get_tree().current_scene
 check(world.scene_file_path=="res://scenes/world.tscn" and State.hero.equipment.Weapon=="None","Cinematic ends in village unequipped")
 world.hero.position=TownServices.DOORS.forest[0][0]
 world.interact()
 for i in 6:await get_tree().process_frame
 var interior=get_tree().current_scene
 check(interior.scene_file_path=="res://scenes/town_interior.tscn","Weapon shop door enters an actual interior")
 interior.hero.position=Vector3(0,0,-1)
 interior.interact()
 for i in 6:await get_tree().process_frame
 check(get_tree().current_scene.page=="shop","Indoor merchant opens weapon shop page")
 State.buy("Iron Sword")
 State.equip("Weapon","Iron Sword")
 get_tree().current_scene.leave()
 for i in 6:await get_tree().process_frame
 get_tree().current_scene.leave()
 for i in 6:await get_tree().process_frame
 world=get_tree().current_scene
 # Armor and pendant are optional; the completed demo still permits the same build.
 State.shop_id="willowbrook_armor"
 for item in ["Traveler's Clothing","Traveler's Pendant"]:
  State.buy(item)
  State.equip(State.equipment_data[item].slot,item)
 world.hero.position=Vector3(-2.6,0,-0.8)
 world.interact()
 dismiss(world.dialogue)
 for i in range(3):
  world.hero.position=world.forest.herbs[i].position
  world.interact()
  await get_tree().process_frame
  await get_tree().process_frame
  var battle=get_tree().current_scene
  check(battle.scene_file_path=="res://scenes/battle.tscn","Moonleaf site has a visible encounter guard")
  await fight(battle)
  battle.return_to_adventure()
  await get_tree().process_frame
  await get_tree().process_frame
  world=get_tree().current_scene
  world.hero.position=world.forest.herbs[i].position
  world.interact()
 check(State.hero.exploration.herbs.size()==3 and State.hero.demo.field_guards.size()==3,"Guard victories unlock distinct Moonleaf gathering")
 world.hero.position=Vector3(-2.6,0,-0.8)
 world.interact()
 dismiss(world.dialogue)
 world.hero.position=Forest.SHRINE
 world.interact()
 dismiss(world.dialogue)
 await get_tree().process_frame
 await get_tree().process_frame
 var dungeon=get_tree().current_scene
 check(dungeon.scene_file_path=="res://scenes/dungeon.tscn","New economy character enters sanctuary")
 dismiss(dungeon.dialogue)
 for i in range(2):
  dungeon.hero.position=dungeon.seals[i].position
  dungeon.interact()
  await get_tree().process_frame
  await get_tree().process_frame
  var battle=get_tree().current_scene
  await fight(battle)
  battle.return_to_adventure()
  await get_tree().process_frame
  await get_tree().process_frame
  dungeon=get_tree().current_scene
  solve_puzzle(i)
  dungeon.hero.position=dungeon.seals[i].position
  dungeon.interact()
  dismiss(dungeon.dialogue)
 dungeon.hero.position=dungeon.chest.position
 dungeon.interact()
 dismiss(dungeon.dialogue)
 dungeon.hero.position=Vector3(0,0,-27)
 dungeon.interact()
 dismiss(dungeon.dialogue)
 await get_tree().process_frame
 await get_tree().process_frame
 var boss=get_tree().current_scene
 await fight(boss)
 check(State.hero.journey.boss and State.owns("Sunsteel Sword"),"Boss grants an owned unique reward")
 boss.return_to_adventure()
 await get_tree().process_frame
 await get_tree().process_frame
 dungeon=get_tree().current_scene
 dungeon.hero.position=Vector3.ZERO
 dungeon.interact()
 await get_tree().process_frame
 await get_tree().process_frame
 world=get_tree().current_scene
 world.hero.position=Vector3(-2.6,0,-0.8)
 world.interact()
 dismiss(world.dialogue)
 await get_tree().process_frame
 await get_tree().process_frame
 check(State.hero.journey.finished and State.hero.story.stable_invited and get_tree().current_scene==world,"Quest ending invites the player to the physical Bondyard")
 world.hero.position=Forest.STABLE_GATE;world.interact()
 for i in 8:await get_tree().process_frame
 var yard=get_tree().current_scene
 check(yard.scene_file_path=="res://scenes/stable.tscn","Bondyard is a separate playable area")
 dismiss(yard.dialogue)
 yard.hero.position=yard.STALLS[2][2];yard.interact()
 yard.confirm_selection("spirit_fox")
 check(yard.choose_bond("spirit_fox"),"New player completes first permanent bond through stall interaction")
 dismiss(yard.dialogue)
 State.save_game()
 State.reset()
 State.load_game()
 check(State.hero.journey.finished and State.hero.companion.current=="spirit_fox","Complete new demo progression survives reload")
 yard.hero.position=yard.EXIT;yard.interact()
 await get_tree().process_frame
 await get_tree().process_frame
 world=get_tree().current_scene
 State.restore()
 world.hero.position=Vector3(0,0,5)
 world.show_board()
 State.enemy_id="warden"
 State.encounter_id=1000
 var echo=await scene("res://scenes/battle.tscn")
 await fight(echo)
 check(State.hero.demo.echo and State.hero.companion.postgame_unlocked,"Actual postgame echo victory unlocks second bond")
 check(State.choose_companion("golem") and not State.choose_companion("dragon"),"Postgame grants exactly one additional companion, not all six")
 State.save_game()
 State.reset()
 State.load_game()
 check(State.hero.companion.owned.size()==2 and State.hero.companion.current=="golem","Two permanent companions and postgame completion persist")
 UserSettings.set_option("minimal_animations",false)
 print("Demo checks: %s Failures: %s" % [total,failures])
 get_tree().quit(1 if failures else 0)

func solve_puzzle(index:int):
 if index==0:
  for dial in range(3):
   for turn in [1,3,2][dial]: State.puzzle_dial(dial)
 else:
  for note in [2,0,1]: State.puzzle_note(note)
