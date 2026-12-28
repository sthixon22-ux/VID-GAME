class_name BattleStage
extends RefCounted
## Region-aware stages. The player, companion and enemy keep precisely
## the original combat positions/logic; only the real environment changes.
static func build(root:Node3D,region:String,dungeon:bool,boss:bool):
 var t=RegionalArt.theme(region)
 var wall=Color(t.wall);var trim=Color(t.trim);var accent=Color(t.accent);var roof=Color(t.roof)
 if not dungeon:
  Art.environment_(root)
  var prior=root.get_child(root.get_child_count()-1);root.remove_child(prior);prior.free()
 else:
  var env=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR
  env.environment.background_color=trim.darkened(.60)
  env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
  env.environment.ambient_light_color=accent.lightened(.30)
  env.environment.ambient_light_energy=.48;root.add_child(env)
  var key=DirectionalLight3D.new();key.rotation_degrees=Vector3(-48,-32,0);key.light_color=Color("fff2dc");key.light_energy=.92;key.shadow_enabled=false;root.add_child(key)
 var base=Art.box(root,Vector3(0,-.22,-2),Vector3(35,.42,32),Color.WHITE)
 if dungeon:base.material_override=DungeonArt.floor_material(region,wall.darkened(.23))
 else:base.material_override=RetroWorld.arena_ground(region)
 if boss:
  var platform=Art.shape(root,Vector3(0,.012,0),Vector3(11,.065,8.6),wall,"cylinder")
  platform.material_override=DungeonArt.floor_material(region,wall.darkened(.18))
  platform.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  RetroWorld.ground_sprite(root,"plaza_"+region,Vector3(0,.075,0),10.7,8.3)
 # Original full panoramic picture, not a repeated tile strip or a color
 # overlay. Its billboard foot lies far behind the party (z=-4.5 with hero,
 # foe and companion at z=1,0,-1), so it cannot obscure battle actors.
 # At the fixed ortho camera, regular battles crop only the upper sky;
 # guardian framing reveals more of the skyline and upper wall masonry.
 var backdrop=RetroWorld.sprite(root,"battle_"+region+("_dungeon" if dungeon else "_wilds"),Vector3(0,0,-4.75),19.4)
 backdrop.name="RetroBattlePanorama"
 if not dungeon and not boss:
  var points=[Vector3(-5,.035,-2.1),Vector3(5,.035,-1.9),Vector3(-4.7,.035,2.6),Vector3(5.1,.035,2.4),Vector3(-3.8,.035,2.9),Vector3(3.8,.035,2.7),Vector3(-3.1,.035,-2.45),Vector3(4.0,.035,-2.75),Vector3(-5.5,.035,.4),Vector3(5.7,.035,.6)]
  for i in points.size():
   var v=i%4
   RetroWorld.ground_sprite(root,"detail_"+region+("_"+str(v) if v else ""),points[i],.66+float(i%3)*.15)
 root.set_meta("regional_battle_stage",region+(":dungeon" if dungeon else ":wilds")+(":guardian" if boss else ""))
