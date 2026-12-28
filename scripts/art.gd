class_name Art
extends RefCounted
# Primitive geometry is immutable. Reuse common boxes/spheres/cylinders
# rather than creating thousands of identical GPU meshes every area load.
static var box_meshes:Dictionary={}
static var primitive_meshes:Dictionary={}
static func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
 var mesh=MeshInstance3D.new()
 var shape:BoxMesh=box_meshes.get(size)
 if shape==null:
  shape=BoxMesh.new();shape.size=size
  if box_meshes.size()<512:box_meshes[size]=shape
 mesh.mesh=shape
 mesh.position=pos
 var material=StandardMaterial3D.new()
 material.albedo_color=color
 mesh.material_override=material
 parent.add_child(mesh)
 return mesh
static func shape(parent: Node3D, pos: Vector3, scale_: Vector3, color: Color, kind: String="sphere") -> MeshInstance3D:
 var mesh=MeshInstance3D.new()
 var shape:PrimitiveMesh=primitive_meshes.get(kind)
 if shape==null:
  if kind=="cone":
   var cone=CylinderMesh.new()
   cone.top_radius=0.0;cone.bottom_radius=0.5;cone.height=1.0;cone.radial_segments=16
   shape=cone
  elif kind=="cylinder":
   var cylinder=CylinderMesh.new()
   cylinder.top_radius=.5;cylinder.bottom_radius=.5;cylinder.height=1.;cylinder.radial_segments=20
   shape=cylinder
  else:
   var sphere=SphereMesh.new()
   sphere.radial_segments=24;sphere.rings=12
   shape=sphere
  primitive_meshes[kind]=shape
 mesh.mesh=shape
 mesh.position=pos
 mesh.scale=scale_
 var material=StandardMaterial3D.new()
 material.albedo_color=color
 material.roughness=0.85
 mesh.material_override=material
 parent.add_child(mesh)
 return mesh
static func actor(kind: String, gear: Dictionary={}) -> Node3D:
 if kind in ["VaelorKing","AldrenKing","RoyalGuard","CrownMagus"]:
  var demonic=kind=="VaelorKing"
  var monarch=kind in ["VaelorKing","AldrenKing"]
  var equipment={"Chest":"Obsidian Mantle" if demonic else ("Oathkeeper Plate" if kind!="CrownMagus" else "Aetherweave Robe"),"Weapon":"Obsidian Edge" if demonic else ("Archivist Staff" if kind=="CrownMagus" else "Dawnforged Saber"),"Shield":"Sentinel Shield" if kind in ["AldrenKing","RoyalGuard"] else "None","Helmet":"None"}
  var actor=HeroVisual.new(equipment,{"class":"Necromancer" if demonic else ("Wizard" if kind=="CrownMagus" else "Paladin"),"sex":"Male","skin":2 if demonic else 0})
  NarrativeArt.bind(actor,{"AldrenKing":"aldren_battle","VaelorKing":"vaelor_battle","RoyalGuard":"royal_guard","CrownMagus":"crown_magus"}[kind])
  if monarch:actor.set_meta("royal_court","vaelor" if demonic else "aldren")
  if demonic:MarshArt.decorate_demon(actor)
  return actor
 if kind in ["SandDrake","Scarab","GlassWisp","GlassSovereign","CragHound","ForgeSentinel","StormRoc","IronrootColossus","Thorncat","VenomIdol","CanopyWisp","FangKeeper","Frostling","RimeHound","IceSentinel","FrostWarden","StormHarpy","TideCrawler","LightningWisp","StormWarden","MemoryEcho","VaultSentinel","GlyphWisp","MemoryKeeper","AshFiend","EmberHound","SlagConstruct","AshboundGeneral","OathEcho","MournHound","VowSentinel","OathboundSpecter","GateRaider","ObsidianHound","VoidWatcher","GateChampion","TetherGuard","GateEngine","AshHerald","SiegeSentinel"]:return FrontierCreature.new(kind)
 if kind in ["MireLeech","BogWisp","ReedStalker","DrownedSentinel","ReliquaryKeeper"]:return MarshCreature.new(kind)
 if kind=="Goblin":return MonsterActor.new("Goblin")
 if kind=="Wolf": return CompanionVisual.build("intro_wolf")
 if kind=="Bristleback":return MonsterActor.new("Bristleback")
 if kind=="Hero":
  var appearance:Dictionary=State.hero.get("profile",{}).duplicate(true)
  appearance["class"]=State.hero.primary
  return load("res://scripts/hero_visual.gd").new(gear,appearance)
 if kind=="Mira":
  var npc=load("res://scripts/hero_visual.gd").new({"Chest":"Leather Vest","Weapon":"Iron Sword","Shield":"None"},{"class":"Healer","sex":"Female"})
  NarrativeArt.bind_speaker(npc,"Mira","forest")
  npc.find_child("EquippedWeapon",true,false).hide()
  return npc
 if kind=="Warden":return MonsterActor.new("VerdantWarden")
 if kind=="Mossling":return MonsterActor.new("Mossling")
 return Node3D.new()
static func tree(root:Node3D,pos:Vector3,size_:float=1.0):
 LandscapeFlora.tree(root,pos,size_)
static func sign_(root: Node3D, pos: Vector3, text_: String) -> Label3D:
 var label=ClassicSign.new()
 label.font=UI.readable_font()
 root.add_child(label)
 label.position=pos
 label.text=text_.replace("[E] ","").replace(" · [E]","").replace(" [E]","")
 label.font_size=32
 label.pixel_size=.00825
 label.visibility_range_end=0
 label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 label.modulate=Color("fff0ca")
 label.outline_size=3
 label.outline_modulate=Color("222b31")
 return label
static func environment_(root: Node3D):
 var light=DirectionalLight3D.new()
 light.rotation_degrees=Vector3(-48,-28,0)
 light.light_color=Color("fff4df")
 light.light_energy=.92
 light.shadow_enabled=false
 light.directional_shadow_max_distance=42.0
 root.add_child(light)
 var env=WorldEnvironment.new()
 env.environment=Environment.new()
 env.environment.background_mode=Environment.BG_SKY
 var sky=Sky.new()
 var sky_material=ProceduralSkyMaterial.new()
 sky_material.sky_top_color=Color("427ca9")
 sky_material.sky_horizon_color=Color("d0e4e1")
 sky_material.ground_horizon_color=Color("d6e4c5")
 sky.sky_material=sky_material
 env.environment.sky=sky
 env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.environment.ambient_light_color=Color("c3d5db")
 env.environment.ambient_light_energy=0.48
 env.environment.fog_enabled=false
 env.environment.fog_density=.0025
 env.environment.fog_light_color=Color("97b6ad")
 env.environment.tonemap_mode=Environment.TONE_MAPPER_LINEAR
 env.environment.tonemap_exposure=1.0
 env.environment.adjustment_enabled=false
 env.environment.adjustment_saturation=1.07
 root.add_child(env)
 var ground=box(root,Vector3(0,-0.25,0),Vector3(240,0.4,240),Color("537a43"))
 ground.name="OpaqueTerrain"
 ground.material_override=RetroWorld.ground("forest")
 # Flat ground can receive shadows without filling every shadow cascade.
 ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static var materials: Dictionary={}
static func surface(color: Color, texture_: String, tiles: float=1.0) -> Material:
 var key="%s_%s_%s" % [color.to_html(),texture_,tiles]
 if materials.has(key): return materials[key]
 if texture_ in ["grass","dirt"]:
  var mat=ShaderMaterial.new()
  mat.shader=load("res://assets/shaders/fantasy_ground.gdshader")
  mat.set_shader_parameter("detail_color",RetroWorld.texture("ground_forest" if texture_=="grass" else "dirt"))
  mat.set_shader_parameter("tint",Color.WHITE.lerp(color,.20))
  mat.set_shader_parameter("path",texture_=="dirt")
  materials[key]=mat;return mat
 if texture_=="wood":
  var mat=ShaderMaterial.new()
  mat.shader=load("res://assets/shaders/fantasy_wood.gdshader")
  mat.set_shader_parameter("atlas",RetroWorld.texture("wood"))
  mat.set_shader_parameter("tint",color)
  materials[key]=mat;return mat
 # Hand-painted nearest-filtered tile imagery on authored architectural
 # surfaces and moving doors; no smooth normal-map sheen remains.
 if texture_ in ["stone","tile","metal","plaster","fabric"]:
  var material=RetroWorld.material(color,texture_)
  materials[key]=material;return material
 return RetroWorld.material(color,"stone")
static func mossling()->Node3D:
 return CompanionVisual.model("res://assets/models/enemies/mossling.glb")
static func warden()->Node3D:
 var model=CompanionVisual.model("res://assets/models/enemies/warden.glb")
 # Crown of old branches and hanging votive bells distinguish the guardian from common forest foes.
 var bark=surface(Color("716b52"),"wood",2)
 for side in [-1,1]:
  var bough=shape(model,Vector3(side*1.2,2.8,.1),Vector3(.22,2.4,.22),Color.WHITE,"cylinder")
  bough.rotation.z=-side*.7;bough.material_override=bark
  for i in 3:
   var bell=shape(model,Vector3(side*(1.1+i*.3),2.8+i*.18,.1),Vector3(.22,.3,.22),Color("c8b57d"),"cone")
   bell.rotation.z=PI
   box(model,Vector3(side*(1.1+i*.3),2.35+i*.18,.12),Vector3(.09,.6,.025),Color("91b9b2"))
 var glow=OmniLight3D.new()
 glow.position=Vector3(0,1.8,-.5)
 glow.light_color=Color("8dedc6")
 glow.omni_range=3
 glow.light_energy=.8
 model.add_child(glow)
 return model
static func animate(model: Node3D, time_: float, moving: bool, sprint_mode:int=-1):
 if model.has_method("motion"):
  # Field enemies choose their own gait, independent of the hero sprint key.
  model.motion(moving,Input.is_physical_key_pressed(KEY_SHIFT) if sprint_mode<0 else sprint_mode>0)
  return
 var body=model.get_node_or_null("Body")
 if not body: return
 body.position.y=absf(sin(time_*9))*0.08 if moving else sin(time_*2)*0.025
 body.rotation.z=sin(time_*9)*0.035 if moving else 0.0
 var index=0
 for child in body.get_children():
  if str(child.name).begins_with("Wing_"): child.rotation.z=sin(time_*2)*.08
  if str(child.name).begins_with("Leg_") or str(child.name).begins_with("Arm_"):
   child.rotation.x=sin(time_*9+index*PI)*0.4 if moving else sin(time_*2+index)*0.035
   index+=1

static var leaf_material: ShaderMaterial
static func foliage() -> ShaderMaterial:
 if leaf_material==null:
  leaf_material=ShaderMaterial.new()
  leaf_material.shader=load("res://assets/shaders/leaves.gdshader")
  leaf_material.set_shader_parameter("canopy",load("res://assets/textures/rpg/canopy.png"))
 return leaf_material

static func studio(root:Node3D):
 var env=WorldEnvironment.new()
 env.environment=Environment.new()
 env.environment.background_mode=Environment.BG_COLOR
 env.environment.background_color=Color("172535")
 env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.environment.ambient_light_color=Color("b8c8d6")
 env.environment.ambient_light_energy=0.45
 root.add_child(env)
 var key=DirectionalLight3D.new()
 key.rotation_degrees=Vector3(-35,-25,0)
 key.light_energy=1.1
 key.shadow_enabled=true
 root.add_child(key)
 var fill=OmniLight3D.new()
 fill.position=Vector3(2,2,2)
 fill.light_color=Color("c7dbed")
 fill.light_energy=0.7
 root.add_child(fill)
 shape(root,Vector3(0,-.04,0),Vector3(3.2,.08,3.2),Color("243442"),"cylinder")
