class_name MarshCreature
extends Node3D
var battle=false
var native:Node3D
var species:String
func _init(kind:String="BogWisp"):species=kind
func _ready():
 match species:
  "ReedStalker":native=CompanionVisual.build("dire_wolf",false)
  "DrownedSentinel","ReliquaryKeeper":native=CompanionVisual.build("golem",false)
  _:native=MonsterActor.new(species)
 add_child(native)
 if species=="ReedStalker":WildCreatureDesign.hound(native,species)
 elif species in ["DrownedSentinel","ReliquaryKeeper"]:
  WildCreatureDesign.construct(native,species)
 if species=="ReliquaryKeeper":native.scale=Vector3.ONE*1.48
 if is_instance_valid(native.retro_sprite):native.retro_sprite.use_creature(species)
 set_meta("creature_identity",species)
func motion(moving:bool,sprint:bool=false):
 if native and native.has_method("motion"):native.motion(moving,sprint)
func play_action(label:String)->float:
 if native and native.has_method("play_action"):
  native.battle=battle;return native.play_action(label)
 return .6
func play_reaction():
 if native and native.has_method("play_reaction"):
  native.battle=battle;native.play_reaction()
