class_name FrontierCreature
extends Node3D
## Dispatch by actual creature identity, not a generic fox/golem with
## floating cones. Original small-monster rigs and original bone-bound
## sculpts preserve the tested native animation/turn interface.
const CONSTRUCTS=["ForgeSentinel","IronrootColossus","VenomIdol","IceSentinel","FrostWarden","VaultSentinel","MemoryKeeper","SlagConstruct","AshboundGeneral","VowSentinel","VoidWatcher","GateChampion","GateEngine","SiegeSentinel"]
const HOUNDS=["CragHound","RimeHound","EmberHound","MournHound","ObsidianHound"]
const WYVERNS=["SandDrake","GlassSovereign","FangKeeper"]
const AVIANS=["StormRoc","StormHarpy","StormWarden"]
const GUARDIANS=["GlassSovereign","IronrootColossus","FangKeeper","FrostWarden","StormWarden","MemoryKeeper","AshboundGeneral","OathboundSpecter","GateChampion"]
var kind="SandDrake"
var battle=false
var native:Node3D
func _init(value:String="SandDrake"):kind=value
func _ready():
 if kind in CONSTRUCTS:native=CompanionVisual.build("golem",false)
 elif kind in HOUNDS:native=CompanionVisual.build("dire_wolf",false)
 elif kind in WYVERNS:native=CompanionActor.new("drake" if kind=="SandDrake" else "dragon",false)
 elif kind in AVIANS:native=CompanionVisual.build("griffin",false)
 else:native=MonsterActor.new(kind)
 add_child(native)
 # The new bone pieces are authored in normalized actor-space BEFORE the
 # outer boss multiplier, so they scale together with the skeleton.
 if kind in CONSTRUCTS:WildCreatureDesign.construct(native,kind)
 elif kind in HOUNDS:WildCreatureDesign.hound(native,kind)
 elif kind in WYVERNS:WildCreatureDesign.wyvern(native,kind)
 elif kind in AVIANS:WildCreatureDesign.avian(native,kind)
 if kind in GUARDIANS and kind!="OathboundSpecter":
  native.scale=Vector3.ONE*(1.55 if kind in CONSTRUCTS else 1.75)
 elif kind=="StormRoc":native.scale=Vector3.ONE*1.22
 if is_instance_valid(native.retro_sprite):native.retro_sprite.use_creature(kind)
 set_meta("creature_identity",kind)
func motion(moving:bool,sprint:bool=false):
 if native and native.has_method("motion"):native.motion(moving,sprint)
func play_action(label:String)->float:
 if native and native.has_method("play_action"):
  native.battle=battle
  return native.play_action(label)
 return .6
func play_reaction():
 if native and native.has_method("play_reaction"):
  native.battle=battle;native.play_reaction()
