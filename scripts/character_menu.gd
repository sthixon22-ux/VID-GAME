extends Node
var page="equipment"
var selected_class="Paladin"
var slot="Weapon"
var selected_skill="oath"
var weapon_family="sword"
var weapon_node="edge"
var body: Control
var preview: SubViewport
var preview_root: Node3D
var preview_actor: Node3D
var shop_preview: WeaponPreview
var shop_info: Label
var graph: SkillGraph
var info: VBoxContainer
var point_label: Label
var header_title: Label
var time_=0.0
var model_yaw=PI+0.35
var pending_companion=""
var renaming_companion=""
var pending_companion_name:LineEdit
var rename_companion_name:LineEdit
var companion_tree_id="dire_wolf"
var companion_skill="predator"
var respec_draft:Array=[]
var respec_confirming=false
var respec_panel:VBoxContainer
func _ready():
 selected_class=State.hero.primary
 var layer=CanvasLayer.new()
 add_child(layer)
 var backdrop=ColorRect.new()
 backdrop.color=Color("0d1627")
 backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 layer.add_child(backdrop)
 var header=UI.panel(self,Vector2(20,16),Vector2(1240,100))
 header_title=UI.label(header,"")
 header_title.add_theme_font_size_override("font_size",25)
 var tabs=HBoxContainer.new()
 header.add_child(tabs)
 UI.button(tabs,"Equipment",func(): show_page("equipment"))
 UI.button(tabs,"Class trees",func(): show_page("skills"))
 UI.button(tabs,"Weapons",func(): show_page("weapons"))
 UI.button(tabs,"Companion",func(): show_page("companions"))
 UI.button(tabs,"Inventory",func(): show_page("inventory"))
 UI.button(tabs,"Journal",func(): show_page("journal"))
 UI.button(tabs,"Return  [Esc]",leave)
 body=Control.new()
 body.position=Vector2(0,125)
 body.size=Vector2(1280,590)
 layer.add_child(body)
 show_page(State.menu_page)
func clear_body():
 # Retire visible preview targets before detaching their actor hierarchy.
 for view in body.find_children("*","SubViewport",true,false):
  view.render_target_update_mode=SubViewport.UPDATE_DISABLED
 for child in body.get_children():
  body.remove_child(child)
  child.queue_free()
 shop_preview=null
 shop_info=null
 preview_actor=null
 preview=null
 graph=null
 pending_companion_name=null
 rename_companion_name=null
func content_panel(pos: Vector2, size_: Vector2) -> VBoxContainer:
 # Reparent the generated panel out of its helper CanvasLayer into this page.
 var box=UI.panel(body,Vector2.ZERO,size_)
 var panel=box.get_parent().get_parent()
 var layer_=panel.get_parent()
 layer_.remove_child(panel)
 body.add_child(panel)
 panel.position=pos
 layer_.queue_free()
 return box
func show_page(which: String):
 if page=="respec" and which!="respec":respec_draft=[];respec_confirming=false
 if page=="companions" and which!="companions":renaming_companion=""
 page=which
 header_title.text="%s / %s · LEVEL %s · %s GOLD" % [State.hero.profile.name,State.hero.primary,State.hero.level,State.hero.gold]
 clear_body()
 match which:
  "skills": build_skills()
  "respec": build_respec()
  "shop": build_shop()
  "companions": build_companions()
  "companion_tree":build_companion_tree()
  "weapons": build_weapons()
  "journal": build_journal()
  "inventory": build_inventory()
  _: build_equipment()
 constrain_page(body)
func build_equipment():
 var slots=content_panel(Vector2(20,0),Vector2(310,570))
 UI.label(slots,"EQUIPPED GEAR").add_theme_font_size_override("font_size",22)
 for key in State.hero.equipment:
  var selected: String=key
  UI.button(slots,"%s\n%s" % [key,State.hero.equipment[key]],func():
   slot=selected
   show_page("equipment"))
 var viewport_container=SubViewportContainer.new()
 viewport_container.position=Vector2(345,0)
 viewport_container.size=Vector2(450,450)
 viewport_container.stretch=true
 body.add_child(viewport_container)
 preview=SubViewport.new()
 preview.size=Vector2i(450,450)
 preview.own_world_3d=true
 preview.msaa_3d=Viewport.MSAA_DISABLED
 preview.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
 viewport_container.add_child(preview)
 preview_root=Node3D.new()
 preview.add_child(preview_root)
 Art.studio(preview_root)
 preview_actor=Art.actor("Hero",State.hero.equipment)
 preview_root.add_child(preview_actor)
 preview_actor.rotation.y=model_yaw
 var camera=Camera3D.new()
 preview_root.add_child(camera)
 camera.fov=36
 camera.position=Vector3(0,1.5,4.8)
 camera.look_at(Vector3(0,1.2,0))
 camera.current=true
 var stats=content_panel(Vector2(345,450),Vector2(450,120))
 var attributes=State.stats()
 UI.label(stats,GameRules.summary(attributes))
 UI.label(stats,"Crit %.1f%% · dodge %.1f%% · bonus gold %.1f%%" % [GameRules.critical_chance(attributes.critical)*100,GameRules.dodge_chance(attributes.dexterity)*100,GameRules.gold_chance(attributes.dexterity)*100])
 var row=HBoxContainer.new()
 stats.add_child(row)
 UI.button(row,"Rotate left",func(): model_yaw-=0.55)
 UI.button(row,"Rotate right",func(): model_yaw+=0.55)
 var options=content_panel(Vector2(810,0),Vector2(450,570))
 UI.label(options,"CHOOSE %s" % slot.to_upper()).add_theme_font_size_override("font_size",22)
 UI.label(options,"Owned items · buy new gear inside town shops" if State.hero.profile.economy else "Legacy wardrobe · owned gear preserved")
 var items: Array=[]
 for item in State.equipment_data:
  if State.equipment_data[item].slot==slot and State.owns(item): items.append(item)
 items.append("None")
 for item in items:
  var name_: String=item
  var data: Dictionary=State.equipment_data.get(item,{"attack":0,"defense":0})
  var old: Dictionary=State.equipment_data.get(State.hero.equipment[slot],{"attack":0,"defense":0})
  var difference={}
  for key in GameRules.STAT_KEYS: difference[key]=int(data.get(key,0))-int(old.get(key,0))
  var button=UI.button(options,"%s%s\n%s" % ["✓ " if State.hero.equipment[slot]==item else "",item,GameRules.summary(difference,true)],func():
   State.equip(slot,name_)
   Sound.cue("confirm")
   show_page("equipment"))
  button.tooltip_text="Change visible gear and derived stats. Two-handed weapons stow your shield."
  button.disabled=item!="None" and (not State.compatible(item) or (slot=="Shield" and GameRules.two_handed(State.equipment_data.get(State.hero.equipment.Weapon,{}))))
 if items.size()==1: UI.label(options,"No equipment owned for this slot.
Enter the western weapon shop in Willowbrook.")
func build_skills():
 var heading=content_panel(Vector2(20,0),Vector2(1240,82))
 var tabs=HBoxContainer.new()
 heading.add_child(tabs)
 var picker=OptionButton.new()
 picker.custom_minimum_size=Vector2(245,38)
 for class_ in State.classes: picker.add_item(class_+(" · PRIMARY" if State.hero.primary==class_ else ""))
 picker.select(State.classes.keys().find(selected_class))
 picker.item_selected.connect(func(index):
  selected_class=State.classes.keys()[index]
  selected_skill="oath"
  show_page("skills"))
 tabs.add_child(picker)
 UI.label(tabs,"Loadout: %s / %s / %s" % [State.hero.primary,State.hero.secondary[0],State.hero.secondary[1]]).size_flags_horizontal=Control.SIZE_EXPAND_FILL
 point_label=UI.label(heading,"Available skill points: %s · Shared by every class and weapon tree · Gold nodes are learned." % State.hero.points)
 graph=SkillGraph.new()
 graph.position=Vector2(25,90)
 graph.size=Vector2(845,470)
 body.add_child(graph)
 graph.configure(selected_class)
 graph.selected_id=selected_skill
 graph.selected.connect(func(id):
  selected_skill=id
  refresh_skill_info())
 info=content_panel(Vector2(895,90),Vector2(365,470))
 refresh_skill_info()
func refresh_skill_info():
 for child in info.get_children():
  info.remove_child(child)
  child.queue_free()
 var node=State.skill_node(selected_class,selected_skill)
 UI.label(info,selected_class.to_upper()+" / "+node.name).add_theme_font_size_override("font_size",21)
 var description=UI.label(info,node.description)
 description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 description.custom_minimum_size=Vector2(300,75)
 var learned=State.hero.skills[selected_class].has(node.id)
 var missing: Array=[]
 for requirement in node.requires:
  if not State.hero.skills[selected_class].has(requirement): missing.append(State.skill_node(selected_class,requirement).name)
 var state="LEARNED" if learned else ("Requires: "+", ".join(missing) if not missing.is_empty() else "Available to learn")
 UI.label(info,"%s\nCost: %s skill points\nPoints available: %s" % [state,int(node.cost),State.hero.points])
 if node.id=="mythic":
  var label=UI.label(info,"AVAILABLE IN COMBAT" if learned and State.hero.primary==selected_class else "Requires learning this node and this class PRIMARY.\nUnlock stays saved when switching classes.")
  label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var learn=UI.button(info,"Learn skill" if not learned else "Already learned",func():
  State.invest_skill(selected_class,selected_skill)
  Sound.cue("confirm")
  show_page("skills"))
 UI.label(info,"%s · %s SP · No level or victory requirements" % [node.rarity,node.cost])
 learn.disabled=learned or not missing.is_empty() or State.hero.points<int(node.cost) or not State.active_classes().has(selected_class)
 if State.can_change_class():UI.button(info,"Review one-time full respec",func():show_page("respec"))
 elif State.hero.respec.used:UI.label(info,"Your one-time class and weapon respec has been used.")
 else:UI.label(info,"Class roles remain fixed unless you use the one-time respec from Mentor Taran in Leafhaven after Chapter 5 (or the Archive inn after the ending).")
 UI.label(info,"Learned class bonuses remain until a confirmed full respec. A full tree costs 60 shared SP; earn 2 per level. Only points and prerequisite paths gate nodes.")
 constrain_page(info)
func _process(delta):
 time_+=delta
 if is_instance_valid(preview_actor):
  preview_actor.rotation.y=lerp_angle(preview_actor.rotation.y,model_yaw,minf(1,delta*8))
  Art.animate(preview_actor,time_,false)
func _unhandled_input(event):
 if event is InputEventKey and event.pressed and event.keycode in [KEY_ESCAPE,KEY_I]: leave()
func leave():
 State.save_game()
 get_tree().change_scene_to_file(State.travel_scene())

func paragraph(parent: Node, text: String):
 var label=UI.label(parent,text)
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 label.custom_minimum_size=Vector2(300,0)
func build_shop():
 var left=content_panel(Vector2(20,0),Vector2(390,565))
 UI.label(left,str(ShopBook.data.get(State.shop_id,{}).get("name","Outfitter")).to_upper()).add_theme_font_size_override("font_size",23)
 paragraph(left,"Weapon access combines all three classes. Inspect an item to preview it; purchases remain in your inventory." if not State.shop_id.ends_with("items") else "Potions, ether and companion rations. Use supplies from inventory outside battle or from the battle item command.")
 var specialty=ShopBook.specialty(State.shop_id)
 if not specialty.is_empty() and not State.shop_id.ends_with("items"):paragraph(left,"Local specialty: "+str(specialty.name)+". All compatible stock remains available.")
 shop_preview=WeaponPreview.new()
 left.add_child(shop_preview)
 shop_info=UI.label(left,"Hover over an item to preview it · keyboard focus also works")
 UI.label(left,"Gold: %s · funds reserved only for your first weapon" % State.hero.gold)

 UI.button(left,"View equipped gear",func(): show_page("equipment"))
 UI.button(left,"Return to building" if State.hero.journey.region=="interior" else "Return to village",leave)
 var right=content_panel(Vector2(430,0),Vector2(830,565))
 UI.label(right,"BUY & EQUIP · owned items remain in your inventory")
 for name_ in ShopBook.display_stock(State.shop_id):
  var item: String=name_
  var entry: Dictionary=State.equipment_data[item]
  if entry.slot=="Any" or item=="Sunsteel Sword": continue
  var owned=State.owns(item)
  var compatible=State.compatible(item)
  var button=UI.button(right,"%s · %s%s\n%s" % [item,"OWNED / EQUIP" if owned else "%d gold" % int(entry.price)," · incompatible" if not compatible else "",GameRules.summary(entry,true)],func():
   if State.owns(item) or State.buy(item): State.equip(entry.slot,item)
   show_page("shop"))
  button.disabled=not compatible or (not owned and not State.can_buy(item))
  if ShopBook.featured(item,State.shop_id):button.text=item+" ★"+button.text.trim_prefix(item)
  button.tooltip_text=entry.description+" · "+entry.rarity+(" · Regional specialty" if ShopBook.featured(item,State.shop_id) else "")
  if entry.slot!="Any":
   button.mouse_entered.connect(func(): preview_shop_weapon(item))
   button.focus_entered.connect(func(): preview_shop_weapon(item))
 for id in ShopBook.data.get(State.shop_id,{}).get("supplies",[]):
  var supply:String=id
  var entry:Dictionary=InventoryBook.data[id]
  var button=UI.button(right,"%s · %s gold · %s owned\n%s" % [entry.name,entry.price,State.item_count(id),entry.description],func():
   State.buy_supply(supply)
   show_page("shop"))
  button.disabled=State.hero.gold<int(entry.price)+State.weapon_reserve()
  button.mouse_entered.connect(func(): preview_supply(supply))
  button.focus_entered.connect(func(): preview_supply(supply))
 var stock=ShopBook.display_stock(State.shop_id)
 if not stock.is_empty():preview_shop_weapon(stock[0])
 else:
  var supplies:Array=ShopBook.data.get(State.shop_id,{}).get("supplies",[])
  if not supplies.is_empty():preview_supply(supplies[0])
func preview_shop_weapon(item: String):
 if not is_instance_valid(shop_preview): return
 shop_preview.show_item(item)
 var entry: Dictionary=State.equipment_data[item]
 var sources:Array=[]
 for class_ in State.active_classes():
  if State.classes[class_].proficiencies.has(entry.get("weapon_type","")): sources.append(class_)
 if sources.is_empty() and State.proficiencies().has(entry.get("weapon_type","")):sources.append("permanent weapon mastery")
 var access="Usable through: "+", ".join(sources) if not sources.is_empty() else ("Compatible armor" if State.compatible(item) else "Not usable by your class combination")
 shop_info.text="%s · %s gold\n%s\n%s%s" % [item,int(entry.price),GameRules.summary(entry,true),access,"\nTWO HANDED · shield is stowed" if GameRules.two_handed(entry) else ""]
func preview_supply(id: String):
 shop_preview.show_item(id)
 shop_info.text=InventoryBook.data[id].name+"\n"+InventoryBook.data[id].description
func build_inventory():
 var left=content_panel(Vector2(20,0),Vector2(590,565))
 UI.label(left,"TRAVEL SATCHEL").add_theme_font_size_override("font_size",28)
 var stats=State.stats()
 paragraph(left,"HP %s / %s · MP %s / %s\nCompanion: %s\nUse supplies freely outside battle. Nothing is spent when the target is already full." % [State.hero.hp,stats.max_hp,State.hero.mp,stats.max_mp,State.companion_name()])
 for id in InventoryBook.data:
  var item_id:String=id
  var entry:Dictionary=InventoryBook.data[id]
  paragraph(left,entry.description)
  UI.button(left,"Use %s · %s owned" % [entry.name,State.item_count(id)],func():
   if item_id=="waystone":travel_choices(false);return
   if State.use_item(item_id):
    Sound.cue("heal")
    if item_id=="escape_rope":leave();return
   show_page("inventory")).disabled=not State.can_use_item(id)
 var right=content_panel(Vector2(630,0),Vector2(630,565))
 var companion_id=str(State.hero.companion.current)
 if State.companions.has(companion_id):
  var field:Dictionary=State.companions[companion_id].field_ability
  paragraph(right,field.name+"\n"+field.description)
  UI.button(right,"Use companion field ability",func():
   if companion_id in ["warhorse","griffin"]:travel_choices(true);return
   if CompanionRules.field(State.hero):
    if companion_id=="dragon":leave();return
   show_page("inventory")).disabled=not CompanionRules.field_ready(State.hero)
 UI.label(right,"OWNED EQUIPMENT")
 for item in State.equipment_data:
  if State.owns(item): paragraph(right,item+" · "+State.equipment_data[item].slot)
 UI.button(right,"Equip and inspect gear",func(): show_page("equipment"))
 paragraph(right,"Your classes: %s / %s / %s\nRoles locked until a later chapter.\nBase stats: 60%% primary + 20%% from each secondary, including level growth." % [State.hero.primary,State.hero.secondary[0],State.hero.secondary[1]])
func build_weapons():
 var heading=content_panel(Vector2(20,0),Vector2(1240,82))
 var row=HBoxContainer.new()
 heading.add_child(row)
 var picker=OptionButton.new()
 picker.custom_minimum_size=Vector2(245,38)
 for family in State.weapon_trees: picker.add_item(family.capitalize())
 picker.select(State.weapon_trees.keys().find(weapon_family))
 picker.item_selected.connect(func(index):
  weapon_family=State.weapon_trees.keys()[index]
  weapon_node=State.weapon_trees[weapon_family][0].id
  show_page("weapons"))
 row.add_child(picker)
 UI.label(row,"%s tree · %s shared skill points" % [weapon_family.capitalize(),State.hero.points]).size_flags_horizontal=Control.SIZE_EXPAND_FILL
 UI.label(heading,"60 points per full tree · 2 shared points per level · Points and prerequisites only")
 graph=SkillGraph.new()
 graph.position=Vector2(25,90)
 graph.size=Vector2(845,470)
 body.add_child(graph)
 graph.configure_weapon(weapon_family)
 if not graph.buttons.has(weapon_node): weapon_node=State.weapon_trees[weapon_family][0].id
 graph.selected_id=weapon_node
 graph.selected.connect(func(id): weapon_node=id; refresh_weapon_info())
 info=content_panel(Vector2(895,90),Vector2(365,470))
 refresh_weapon_info()
func refresh_weapon_info():
 for child in info.get_children():
  info.remove_child(child)
  child.queue_free()
 var node: Dictionary={}
 for candidate in State.weapon_trees[weapon_family]:
  if candidate.id==weapon_node: node=candidate
 UI.label(info,weapon_family.to_upper()+" / "+node.name)
 paragraph(info,node.description)
 var learned=State.hero.weapon_skills[weapon_family].has(node.id)
 var missing: Array=[]
 for prerequisite in node.prerequisites:
  if not State.hero.weapon_skills[weapon_family].has(prerequisite): missing.append(prerequisite)
 paragraph(info,"Cost %s SP · available %s\n%s" % [int(node.cost),State.hero.points,"Prerequisites: "+", ".join(missing) if not missing.is_empty() else "Prerequisites met"])
 var button=UI.button(info,("Learn new move" if not node.get("grants",[]).is_empty() else "Learn passive") if not learned else "Already learned",func():
  State.learn_weapon(weapon_family,weapon_node)
  show_page("weapons"))
 button.disabled=learned or not missing.is_empty() or State.hero.points<int(node.cost)
 paragraph(info,"Move nodes unlock an attack only; passive nodes improve stats while using that weapon family. Any weapon tree may be studied. The final Freedom node permanently grants its proficiency regardless of class. Physical two-handed restrictions still apply.")
 constrain_page(info)
func build_companions():
 var left=content_panel(Vector2(20,0),Vector2(390,565))
 UI.label(left,"COMPANION BOND").add_theme_font_size_override("font_size",25)
 if not pending_companion.is_empty() and not State.hero.companion.owned.is_empty():
  paragraph(left,"PERMANENT CHOICE: "+State.companions[pending_companion].name+". You cannot replace this companion with an unchosen one later.")
  pending_companion_name=UI.companion_name_field(left,pending_companion)
  UI.button(left,"Confirm permanent bond",func():
   if State.choose_companion(pending_companion,pending_companion_name.text):
    pending_companion=""
    show_page("companions")
   elif not State.save_notice.is_empty():UI.label(left,State.save_notice))
  UI.button(left,"Cancel choice",func(): pending_companion=""; show_page("companions"))
 if not State.hero.companion.owned.is_empty() and State.hero.journey.finished:
  paragraph(left,"THE BELL BENEATH THE WOODS\nWillowbrook quest complete. Your permanent companion is ready for the road to Reedcross.")
  UI.button(left,"Continue adventure",leave)
  UI.button(left,"Save & return to title",func():
   State.save_game()
   get_tree().change_scene_to_file("res://scenes/title.tscn"))
 paragraph(left,"One active companion. After returning to Mira, meet and choose your first permanent companion at the Moonleaf Bondyard on Willowbrook’s west side. A second choice unlocks after the optional Warden echo. Maximum two owned companions. The temporary wolf is a loan.")
 UI.label(left,"Active: "+State.companion_name())
 UI.label(left,"Behavior: "+State.hero.companion.behavior)
 for behavior in ["Attack","Support","Defend"]:
  var selected: String=behavior
  UI.button(left,behavior,func():
   State.hero.companion.behavior=selected
   State.save_game()
   show_page("companions"))
 paragraph(left,"Travel blessing: +25% movement speed with every permanent companion. All main quest routes are accessible to every companion.")
 var right=content_panel(Vector2(430,0),Vector2(830,565))
 var preview_id=pending_companion if not pending_companion.is_empty() else State.hero.companion.current
 companion_preview(right,preview_id)
 var record=State.companion_record()
 if not record.is_empty():
  UI.label(right,"%s · Level %s · XP %s/%s · HP %s/%s · %s bond points" % [State.companion_name(),record.level,record.xp,CompanionRules.threshold(int(record.level)),record.hp,State.companion_max_hp(),record.points])
  UI.button(right,"Open companion skill tree · %s bond points" % record.points,func():
   companion_tree_id=State.hero.companion.current
   show_page("companion_tree"))
  if pending_companion.is_empty():
   var active_id:String=State.hero.companion.current
   if renaming_companion==active_id:
    rename_companion_name=UI.companion_name_field(right,active_id,str(record.get("nickname","")))
    var naming=HBoxContainer.new();right.add_child(naming)
    UI.button(naming,"Save companion name",func():
     if State.rename_companion(active_id,rename_companion_name.text):
      renaming_companion=""
      show_page("companions")
     elif not State.save_notice.is_empty():UI.label(right,State.save_notice))
    UI.button(naming,"Cancel",func():renaming_companion="";show_page("companions"))
   else:UI.button(right,"Name / rename companion",func():renaming_companion=active_id;show_page("companions"))
 if preview_id!="intro_wolf":
  paragraph(right,"Hero bond: "+State.companions[preview_id].role)
  UI.button(right,"Inspect "+State.companion_name(preview_id)+" skill tree",func():
   companion_tree_id=preview_id
   show_page("companion_tree"))
 UI.label(right,"THE SIX BONDS")
 for id in State.companions:
  var selected: String=id
  var entry: Dictionary=State.companions[id]
  var owned=State.hero.companion.owned.has(id)
  var limit=2 if State.hero.companion.postgame_unlocked else 1
  var button=UI.button(right,"%s · %s
%s · travel +25%%" % [CompanionRules.display_label(State.hero,id),"OWNED / ACTIVATE" if owned else ("Meet at the Bondyard" if State.hero.companion.owned.is_empty() else "Choose permanently"),entry.role],func():
   renaming_companion=""
   if State.hero.companion.owned.has(selected):
    pending_companion=""
    State.activate_companion(selected)
   else: pending_companion=selected
   show_page("companions"))
  button.disabled=not owned and (not State.hero.journey.finished or State.hero.companion.owned.is_empty() or State.hero.companion.owned.size()>=limit)
func build_companion_tree():
 var heading=content_panel(Vector2(20,0),Vector2(1240,82))
 var tabs=HBoxContainer.new()
 heading.add_child(tabs)
 var picker=OptionButton.new()
 for id in State.companions:picker.add_item(CompanionRules.display_label(State.hero,id))
 picker.select(State.companions.keys().find(companion_tree_id))
 picker.item_selected.connect(func(index):
  companion_tree_id=State.companions.keys()[index]
  companion_skill="predator"
  show_page("companion_tree"))
 tabs.add_child(picker)
 UI.label(tabs,"Companion abilities and bond bonuses").size_flags_horizontal=Control.SIZE_EXPAND_FILL
 UI.label(heading,"80 bond points per full tree · 2 per companion level · Owned companions train independently")
 graph=SkillGraph.new()
 graph.position=Vector2(25,90)
 graph.size=Vector2(845,470)
 body.add_child(graph)
 graph.configure_companion(companion_tree_id)
 graph.selected_id=companion_skill
 graph.selected.connect(func(id):companion_skill=id;refresh_companion_skill())
 info=content_panel(Vector2(895,90),Vector2(365,470))
 refresh_companion_skill()
func refresh_companion_skill():
 for child in info.get_children():
  info.remove_child(child)
  child.queue_free()
 var data:Dictionary=State.companions[companion_tree_id]
 var record:Dictionary=State.hero.companion.records.get(companion_tree_id,{"skills":[],"points":0})
 var node:Dictionary={}
 for candidate in data.nodes:
  if candidate.id==companion_skill:node=candidate
 UI.label(info,State.companion_name(companion_tree_id)+" / "+node.name).add_theme_font_size_override("font_size",22)
 paragraph(info,node.description)
 paragraph(info,"%s BP required · %s available\nBond: %s" % [int(node.cost),int(record.points),data.role])
 var ready=true
 var missing:Array=[]
 for prerequisite in node.requires:
  if not record.skills.has(prerequisite):
   ready=false
   for candidate in data.nodes:
    if candidate.id==prerequisite:missing.append(candidate.name)
 paragraph(info,"LEARNED" if record.skills.has(node.id) else ("Requires: "+", ".join(missing) if not ready else "Prerequisites met"))
 if not State.hero.companion.owned.has(companion_tree_id):paragraph(info,"Choose this permanent companion before investing bond points.")
 var button=UI.button(info,"Learn companion skill",func():
  State.train_companion_for(companion_tree_id,companion_skill)
  show_page("companion_tree"))
 button.disabled=not State.hero.companion.owned.has(companion_tree_id) or record.skills.has(node.id) or not ready or record.points<int(node.cost)
 paragraph(info,"Attack / Support / Defend determines which learned abilities your companion uses automatically. Abilities spend its turn and have cooldowns. Bond points belong to this companion, not the hero.")
 UI.button(info,"Back to companions",func():show_page("companions"))
func build_journal():
 var left=content_panel(Vector2(20,0),Vector2(590,565))
 if State.hero.journey.finished:paragraph(left,"MIREFEN · THE DROWNED OATH\n"+MirefenRules.goal(State.hero))
 UI.label(left,"THE BELL BENEATH THE WOODS").add_theme_font_size_override("font_size",23)
 var journey=State.hero.journey
 var steps=[
  [State.starter_ready(),"Buy a weapon inside the western shop"],
  [journey.started,"Speak to Mira beside the camp"],
  [State.hero.exploration.herbs.size()==3,"Gather Moonleaf along Whisperwood and Sunmeadow road"],
  [State.hero.exploration.quest_done,"Return the Moonleaf to Mira"],
  [journey.seals.size()==2,"Cleanse both sanctuary root seals"],
  [journey.boss,"Defeat the Hollow Warden; Defend its charged blow"],
  [journey.finished,"Return the living ember to Mira"],
  [not State.hero.companion.owned.is_empty(),"Follow Mira to the Moonleaf Bondyard west of town and meet your first permanent companion"],
  [State.hero.story.reedcross_call,"Speak to Messenger Elian at the southern gate, then follow the road to Reedcross"]]
 for step in steps: paragraph(left,("✓ " if step[0] else "○ ")+step[1])
 paragraph(left,"Optional: unlock species mastery, train your companion, improve equipment, and challenge the optional Warden echo from the village board.")
 if State.hero.journey.finished:
  paragraph(left,"MIREFEN: "+MirefenRules.goal(State.hero))
  var campaign=ExpeditionRules.progress(State.hero)
  if campaign.cleared.has("canopy"):
   if State.hero.respec.used:paragraph(left,"One-time respec: used.")
   elif State.hero.respec.rescued:paragraph(left,"Optional: visit Mentor Taran near Leafhaven's south square in Canopy Reach whenever you want to reset all class and weapon skill points and choose new roles.")
   else:paragraph(left,"Optional: return to the Temple of Verdant Fangs in Canopy Reach. A traveler is trapped beside the restored Fang Keeper's chamber; free him to unlock a one-time full class and weapon respec.")
  if not campaign.ending.is_empty():paragraph(left,"CAMPAIGN COMPLETE · "+("Opposed Vaelor" if campaign.ending=="human_crown" else "Opposed Aldren")+" · Postgame exploration unlocked. "+("One-time respec already used." if State.hero.respec.used else "Unused one-time respec available at the Archive inn."))
  for region in ExpeditionRules.regions:
   if ExpeditionRules.accessible(State.hero,region):
    paragraph(left,region.to_upper()+": "+ExpeditionRules.goal(State.hero,region))
    var visited=campaign.discoveries.has(region)
    var discovered_name=""
    for location in ExpeditionRules.regions[region].locations:
     if not ExpeditionRules.regions[region].targets.has([location[0],location[1]]):discovered_name=location[2];break
    if not discovered_name.is_empty():paragraph(left,("✓ Wayfarer discovery: " if visited else "○ Optional scenic landmark: ")+discovered_name)
 for id in QuestBook.data:
  var quest:Dictionary=QuestBook.data[id]
  paragraph(left,"%s · %s/%s%s\n%s" % [quest.name,QuestBook.progress(State.hero,id),quest.goal," · CLAIMED" if State.hero.side_quests.claimed.has(id) else (" · ACTIVE" if State.hero.side_quests.started.has(id) else " · speak to "+quest.giver),quest.description])
 UI.label(left,"Recorded exploration time: %s minutes" % (int(State.hero.demo.elapsed)/60))
 var right=content_panel(Vector2(630,0),Vector2(630,565))
 UI.label(right,"FIELD GUIDE & INVENTORY").add_theme_font_size_override("font_size",24)
 for species in ["goblin","bristleback","mossling","mire_leech","bog_wisp","reed_stalker","drowned_sentinel","sand_drake","dune_scarab","glass_wisp","crag_hound","forge_sentinel","storm_roc","thorncat","venom_idol","canopy_wisp","frostling","rime_hound","ice_sentinel","storm_harpy","tide_crawler","lightning_wisp","memory_echo","vault_sentinel","glyph_wisp","ash_fiend","ember_hound","slag_construct","oath_echo","mourn_hound","vow_sentinel","gate_raider","obsidian_hound","void_watcher","tether_guard","gate_engine","ash_herald","royal_guard","crown_magus","siege_sentinel"]:
  var wins=int(State.hero.monsters.get(species,0))
  if species=="goblin": wins=maxi(wins,int(State.hero.mastery))
  paragraph(right,"%s · %s / 10 normal victories
%s" % [JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))[species].name,wins,("AUTO-BATTLE UNLOCKED" if wins>=10 else "Normal victories unlock optional Auto-Battle.") if species!="warden" else "The Hollow Warden must be faced normally."])
 UI.label(right,"Potions: %s · restore 45 HP" % State.hero.potions)
 UI.button(right,"Use a potion",func(): State.use_item("potion"); show_page("journal")).disabled=not State.can_use_item("potion")
 paragraph(right,"Rest at the village camp to restore HP, MP and companion HP. Save at any time outside battle. If defeated, you return fully restored to your last rested inn or Willowbrook camp, without rewards.")
 paragraph(right,"Owned equipment: "+", ".join(State.hero.inventory))

func companion_preview(parent: Node, id: String):
 UI.label(parent,"PREVIEW / "+CompanionRules.display_label(State.hero,id))
 var container=SubViewportContainer.new()
 container.custom_minimum_size=Vector2(400,245)
 container.stretch=true
 parent.add_child(container)
 var viewport=SubViewport.new()
 viewport.size=Vector2i(780,245)
 viewport.own_world_3d=true
 viewport.msaa_3d=Viewport.MSAA_DISABLED
 viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
 container.add_child(viewport)
 var root=Node3D.new()
 viewport.add_child(root)
 Art.studio(root)
 preview_actor=CompanionVisual.build(id)
 root.add_child(preview_actor)
 model_yaw=PI+1.2
 preview_actor.rotation.y=model_yaw
 var camera=Camera3D.new()
 root.add_child(camera)
 camera.fov=40
 camera.current=true
 fit_companion_camera(camera,preview_actor,viewport)
 viewport.size_changed.connect(fit_companion_camera.bind(camera,preview_actor,viewport))
 call_deferred("fit_companion_camera",camera,preview_actor,viewport)

func fit_companion_camera(camera:Camera3D,actor:Node3D,viewport:SubViewport):
 if not is_instance_valid(camera) or not is_instance_valid(actor) or not is_instance_valid(viewport):return
 if actor is CompanionActor and is_instance_valid(actor.retro_sprite):
  # Frame the actual billboard artwork at a consistent visual scale.
  # Hidden skeletal rig dimensions intentionally no longer drive this view.
  # Large springing poses and wings fit, small companions don't inflate.
  var aspect=float(viewport.size.x)/maxf(1.0,float(viewport.size.y))
  var max_span=actor.retro_sprite.art_cell*actor.retro_sprite.pixel_size
  camera.projection=Camera3D.PROJECTION_ORTHOGONAL
  camera.size=maxf(3.1,max_span/maxf(aspect,.5)*1.12)
  var focus=Vector3(0,.94,0)
  camera.position=focus+Vector3(2.3,1.3,4.3).normalized()*6.0
  camera.look_at(focus)
  return
 var bounds=GearVisual.bounds(actor)
 var center=bounds.get_center()
 var direction=Vector3(2.3,1.3,4.3).normalized()
 camera.position=center+direction
 camera.look_at(center)
 var inverse=camera.basis.inverse()
 var tangent=tan(deg_to_rad(camera.fov*.5))
 var aspect=float(viewport.size.x)/maxf(1,float(viewport.size.y))
 var distance=1.0
 for x in [0,1]:
  for y in [0,1]:
   for z in [0,1]:
    var corner=bounds.position+Vector3(bounds.size.x*x,bounds.size.y*y,bounds.size.z*z)
    var point=inverse*(corner-center)
    distance=maxf(distance,maxf(absf(point.x)/(tangent*aspect),absf(point.y)/tangent)+point.z)
 camera.position=center+direction*maxf(2.8,distance*1.16)

func constrain_page(root: Node):
 for child in root.get_children():
  if child is Label: child.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  if child is Button and child.get_parent() is VBoxContainer:
   child.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
   if child.tooltip_text.is_empty(): child.tooltip_text=child.text
  if not child is SubViewport: constrain_page(child)

func travel_choices(companion_field:bool):
 clear_body()
 var panel=content_panel(Vector2(280,40),Vector2(720,470))
 var griffin=companion_field and State.hero.companion.current=="griffin"
 UI.label(panel,"Choose a local flight landmark" if griffin else "Choose a discovered town")
 if griffin:
  var points=TravelRules.waypoints(State.hero)
  for i in points.size():
   var destination=str(i)
   UI.button(panel,points[i][0],func():
    if CompanionRules.field(State.hero,destination):leave())
  if points.is_empty():UI.label(panel,"Local flights require an outdoor region.")
 else:
  for region in TravelRules.discovered(State.hero):
   var destination=str(region)
   UI.button(panel,TravelRules.TOWNS[destination],func():
    var success=CompanionRules.field(State.hero,destination) if companion_field else State.use_item("waystone",destination)
    if success:leave())
 UI.button(panel,"Cancel — spend nothing",func():show_page("inventory"))

func build_respec():
 respec_panel=content_panel(Vector2(240,12),Vector2(800,540))
 UI.label(respec_panel,"A NEW PATH · ONE-TIME RESPEC").add_theme_font_size_override("font_size",27)
 if not State.can_change_class():
  paragraph(respec_panel,"This gift has already been used or is unavailable here. Find Mentor Taran after rescuing him at the Temple of Verdant Fangs.")
  UI.button(respec_panel,"Back to class trees",func():show_page("skills"));return
 if respec_draft.size()!=3:respec_draft=[State.hero.primary]+State.hero.secondary.duplicate()
 paragraph(respec_panel,"All %s earned skill points return to your pool. Every purchased class and weapon node resets, including Freedom. Level, experience, gold, belongings, companion and story are preserved. Newly incompatible equipment goes into your bag." % State.respec_total_points())
 if respec_confirming:
  UI.label(respec_panel,"CONFIRM YOUR NEW PATH").add_theme_font_size_override("font_size",22)
  paragraph(respec_panel,"Primary: %s
Secondaries: %s and %s
This consumes your only respec, even if the selected roles stay the same." % respec_draft)
  UI.button(respec_panel,"Confirm one-time respec",confirm_respec)
  UI.button(respec_panel,"Back to edit classes",func():respec_confirming=false;show_page("respec"))
  UI.button(respec_panel,"Save it for later",cancel_respec)
  return
 for i in 3:
  var index=i
  var row=HBoxContainer.new();respec_panel.add_child(row)
  UI.label(row,["Primary (60%)","Secondary 1 (20%)","Secondary 2 (20%)"][i]).custom_minimum_size=Vector2(210,0)
  var picker=OptionButton.new();row.add_child(picker);picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  for value in State.classes:picker.add_item(value)
  picker.select(State.classes.keys().find(respec_draft[i]))
  picker.item_selected.connect(func(selected):select_respec_role(index,String(State.classes.keys()[selected])))
 var preview=GameRules.combined_stats(State.classes,respec_draft[0],respec_draft.slice(1,3),int(State.hero.level))
 paragraph(respec_panel,"Base stats at level %s (before gear, companion bonuses or new skill investments):
%s" % [State.hero.level,GameRules.summary(preview)])
 var profs:Array=[]
 for role in respec_draft:
  for family in State.classes[role].proficiencies:
   if not profs.has(family):profs.append(family)
 paragraph(respec_panel,"New weapon proficiencies: "+", ".join(profs))
 var available_weapon=false
 for item in State.equipment_data:
  if State.equipment_data[item].slot=="Weapon" and State.owns(item) and profs.has(State.equipment_data[item].get("weapon_type","")):available_weapon=true;break
 if not available_weapon and not profs.has("unarmed"):paragraph(respec_panel,"You don't yet own a compatible weapon for this combination. Your current gear stays in your bag; consider buying a suitable weapon before traveling.")
 UI.button(respec_panel,"Review selected classes",func():respec_confirming=true;show_page("respec"))
 UI.button(respec_panel,"Save it for later",cancel_respec)
func select_respec_role(index:int,value:String):
 if respec_confirming or index<0 or index>=respec_draft.size() or not State.classes.has(value):return
 var existing=respec_draft.find(value)
 if existing>=0:respec_draft[existing]=respec_draft[index]
 respec_draft[index]=value
 show_page("respec")
func cancel_respec():
 respec_draft=[];respec_confirming=false
 leave()
func confirm_respec():
 if not respec_confirming or not State.can_change_class() or respec_draft.size()!=3:return
 if State.respec_classes(respec_draft[0],respec_draft.slice(1,3)):
  respec_draft=[];respec_confirming=false
  selected_class=State.hero.primary;selected_skill="oath"
  Sound.cue("confirm");show_page("skills")
 else:
  paragraph(respec_panel,"The respec was not saved. Your previous build is unchanged; try again when saving is available.")
