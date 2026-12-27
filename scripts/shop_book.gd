class_name ShopBook
extends RefCounted
static var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/shops.json"))
static func stock(shop_id:String="willowbrook")->Array:
 return data.get(shop_id,{}).get("equipment",[])
static func in_stock(item:String,shop_id:String="willowbrook")->bool:
 return stock(shop_id).has(item)

## A region specializes in several weapon/armor families, without hiding
## other compatible stock or changing the twelve-class/multiclass rules.
const SPECIALTIES={
 "willowbrook":{"name":"Travelers’ basics","families":["sword","dagger","staff"],"styles":["cloth","leather"]},
 "reedcross":{"name":"Marsh wardens and pathfinders","families":["spear","staff","bow"],"styles":["coat","robe"]},
 "sahir":{"name":"Caravan blades and spellcraft","families":["sword","dagger","wand"],"styles":["leather","cloth"]},
 "kharholt":{"name":"Mountain steel and heavy arms","families":["hammer","axe","greatsword","mace"],"styles":["plate"]},
 "canopy":{"name":"Living wood and hunter’s craft","families":["bow","staff","scythe"],"styles":["coat","leather"]},
 "nivehold":{"name":"Warden steel and winter magic","families":["sword","spear","staff"],"styles":["plate","robe"]},
 "galecrest":{"name":"Windward archery and fast arms","families":["bow","spear","claws"],"styles":["coat","leather"]},
 "underdeep":{"name":"Archivists’ implements and runework","families":["staff","wand","dagger"],"styles":["robe"]},
 "cinderfall":{"name":"Forged axes and ash magic","families":["axe","hammer","staff"],"styles":["plate","leather"]},
 "mournglen":{"name":"Oath keepers and healers","families":["mace","staff","sword"],"styles":["robe","plate"]},
 "black_march":{"name":"Wardbreakers and sentinels","families":["greatsword","dagger","hammer"],"styles":["plate","leather"]},
 "demon_citadel":{"name":"Crossing guard and ancient sigils","families":["sword","scythe","wand"],"styles":["plate","robe"]},
 "aurel":{"name":"Court smiths and ceremonial arms","families":["sword","spear","mace"],"styles":["plate","robe"]}}
static func specialty(id:String)->Dictionary:
 for region in SPECIALTIES:
  if id==region or id.begins_with(region+"_"):return SPECIALTIES[region]
 return {}
static func featured(item:String,id:String)->bool:
 var e:Dictionary=State.equipment_data.get(item,{})
 var s=specialty(id)
 if e.get("slot","")=="Weapon":return s.get("families",[]).has(e.get("weapon_type",""))
 if e.get("slot","")=="Chest":return s.get("styles",[]).has(WardrobeVisual.profile(item).style)
 return false
static func display_stock(id:String,compatible_first:bool=true)->Array:
 var original=stock(id)
 var ordered=original.duplicate()
 ordered.sort_custom(func(a,b):
  var aa=(10 if featured(a,id) else 0)+(20 if compatible_first and State.compatible(a) else 0)
  var bb=(10 if featured(b,id) else 0)+(20 if compatible_first and State.compatible(b) else 0)
  return aa>bb if aa!=bb else original.find(a)<original.find(b))
 return ordered
