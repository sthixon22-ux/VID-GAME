class_name TreasureField
extends Node3D
static var table:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/treasure.json"))
var area="forest"
var chests:Dictionary={}
func _init(region:String="forest"):area=region
func _ready():
 var progress=ExpeditionRules.progress(State.hero)
 for id in table:
  var entry:Dictionary=table[id]
  if entry.region!=area:continue
  var chest=Node3D.new();add_child(chest)
  chest.position=Vector3(entry.position[0],0,entry.position[2])
  var wood=Color("684632")
  var trim=Color("cba363")
  # Raised domed lid and bevelled brass accents read as an intentional
  # adventurer's cache rather than a recycled storage crate.
  var base=Art.box(chest,Vector3(0,.24,0),Vector3(1.08,.42,.68),wood)
  base.material_override=Art.surface(Color("98704a"),"wood",1)
  for x in [-.48,.48]:
   Art.box(chest,Vector3(x,.21,0),Vector3(.11,.48,.73),trim)
   for z in [-.32,.32]:Art.box(chest,Vector3(x,.075,z),Vector3(.16,.15,.14),trim.darkened(.18))
  Art.box(chest,Vector3(0,.43,0),Vector3(1.13,.08,.72),trim.darkened(.18))
  var lid=Art.shape(chest,Vector3(0,.48,0),Vector3(1.04,.43,.69),wood,"cylinder")
  lid.rotation.z=PI/2
  lid.scale=Vector3(.69,1.04,.48)
  lid.material_override=Art.surface(Color("99684b"),"wood",1)
  for x in [-.41,.41]:
   var band=Art.shape(chest,Vector3(x,.48,0),Vector3(.7,.095,.49),trim,"cylinder")
   band.rotation.z=PI/2
  Art.box(chest,Vector3(0,.39,.37),Vector3(.22,.23,.055),trim)
  Art.box(chest,Vector3(0,.39,.404),Vector3(.047,.085,.014),Color("322b2c"))
  Art.sign_(chest,Vector3(0,1.6,0),str(entry.get("label","Treasure chest"))+" · [E]")
  chest.visible=not progress.chests.has(id)
  chests[id]=chest
func nearby(pos:Vector3)->String:
 for id in chests:
  if chests[id].visible and chests[id].position.distance_to(pos)<2.2:return id
 return ""
func open_near(pos:Vector3)->bool:
 var id=nearby(pos)
 if id.is_empty():return false
 var p=ExpeditionRules.progress(State.hero)
 if p.chests.has(id):return false
 var entry:Dictionary=table[id]
 p.chests.append(id)
 var gold_awarded=0
 if int(entry.gold)>0:gold_awarded=int(State.award_gold(int(entry.gold),"Treasure").total)
 State.hero.potions+=int(entry.potions)
 State.hero.items.ether+=int(entry.ether)
 if not entry.equipment.is_empty():State.grant_item(entry.equipment)
 State.notice="Treasure: %s gold · %s potions · %s ether%s" % [gold_awarded,entry.potions,entry.ether," · "+entry.equipment if not entry.equipment.is_empty() else ""]
 for supply in entry.get("supplies",{}):
  if InventoryBook.data.has(supply):
   var count=maxi(0,int(entry.supplies[supply]))
   State.hero.items[supply]=State.item_count(supply)+count
   State.notice+=" · "+InventoryBook.data[supply].name+" ×"+str(count)
 chests[id].hide()
 Sound.cue("confirm")
 State.save_game()
 return true

func _process(_delta):
 if State.field_reveal_area!=area:return
 for child in get_parent().get_children():
  if child is ExplorationHUD:
   for id in chests:
    if not chests[id].visible:
     child.map.markers=child.map.markers.filter(func(marker):return marker.get("treasure","")!=id)
    if not chests[id].get_meta("mapped",false) and chests[id].visible:
     child.map.markers.append({"position":chests[id].position,"color":Color("f2d185"),"treasure":id})
     chests[id].set_meta("mapped",true)
