class_name RegionThreshold
extends Node3D
# Actual buildings and hinged door leaves, with a collision footprint
# matching the facade. The interactive point is the approach step, not
# a floating label. The chamber behind is the separately loaded dungeon.
var left_leaf:Node3D
var right_leaf:Node3D
var front:Vector3
var region:String
var exit_only=false
func _init(region_:String,point:Vector3,exit_:bool=false):
 region=region_;front=point;exit_only=exit_
 name="VisibleDungeonThreshold"
func _ready():
 position=front+Vector3(0,0,1.6 if exit_only else -1.6)
 if exit_only:rotation.y=PI
 var t=RegionalArt.theme(region)
 var wall=Color(t.wall);var trim=Color(t.trim);var accent=Color(t.accent);var roof=Color(t.roof)
 var depth=1.2 if exit_only else 5.2
 var width=5.8 if exit_only else 10.4
 # The entry recess reads as a real tunnel, with side bays and a dark
 # passage behind the leaves. Solid footprint ends at the facade's toe.
 for side in [-1,1]:
  var side_x=side*(2.2 if exit_only else 3.7)
  RegionalArt.solid(self,Vector3(side_x,1.92,-depth*.5),Vector3(1.65 if exit_only else 2.8,3.84,depth),wall,"stone")
  RegionalArt.solid(self,Vector3(side*2.12,1.85,.02),Vector3(.55,3.7,.85),trim,"stone")
  RegionalArt.solid(self,Vector3(side*2.12,.22,.05),Vector3(.82,.44,1.13),wall)
  RegionalArt.solid(self,Vector3(side*2.12,3.68,0),Vector3(.78,.25,1.0),accent)
  var lamp=Art.shape(self,Vector3(side*2.8,2.63,.33),Vector3(.32,.46,.29),accent,"cylinder")
  lamp.material_override=CreatureSculpt.clay(accent,.18,.6,.30)
 RegionalArt.solid(self,Vector3(0,3.82,-depth*.5),Vector3(width,.58,depth),wall)
 RegionalArt.solid(self,Vector3(0,4.17,-depth*.5),Vector3(width+.36,.18,depth+.28),trim)
 RegionalArt.arch(self,Vector3(0,.14,.05),3.65,3.53,.40,trim,wall,true)
 if not exit_only:
  # Distant interior wall means opening the door shows a shaded recess,
  # not grass or sky through the end of the building.
  RegionalArt.solid(self,Vector3(0,1.7,-depth+.1),Vector3(5,3.4,.20),trim.darkened(.47))
  RegionalArt.solid(self,Vector3(0,-.025,-depth*.5),Vector3(4,.15,depth),trim.darkened(.15))
  match region:
   "sahir":
    for i in range(3):
     RegionalArt.solid(self,Vector3(0,4.36+i*.29,-depth*.5),Vector3(width-1.4*i,.32,depth-.8*i),wall.lightened(.04*i))
    CompanionDesign.band(self,Vector3(0,4.65,.45),.53,.075,accent,Vector3(PI/2,0,0))
   "kharholt","cinderfall":
    for side in [-1,1]:
     var pipe=Art.shape(self,Vector3(side*4.2,3.5,.17),Vector3(.45,3.7,.45),trim,"cylinder")
     pipe.material_override=Art.surface(trim,"metal",2)
     CompanionDesign.band(self,Vector3(side*3.8,2.4,.48),.52,.10,accent,Vector3(PI/2,0,0))
    RegionalArt.solid(self,Vector3(0,4.5,-depth*.5),Vector3(6.8,.54,depth),roof,"metal")
   "canopy":
    for side in [-1,1]:
     CreatureSculpt.branch(self,Vector3(side*4.7,-.04,.35),Vector3(side*.72,4.78,-.1),.45,.19,trim,Vector3(side*.8,.6,.15))
     for j in 4:CompanionDesign.plume(self,Vector3(side*(3.8-j*.58),2.75+j*.42,.48),Vector3(side*(4.2-j*.45),3.39+j*.45,.52),.29,.03,Vector3.UP,roof,accent)
   "nivehold":
    for side in [-1,1]:
     CompanionDesign.gem(self,Vector3(side*3.85,4.34,-.50),Vector3(.66,1.32,.55),accent.lightened(.6),.18)
     RegionalArt.solid(self,Vector3(side*3.5,3.99,-depth*.5),Vector3(3.2,.18,depth),Color("d9e6ec"))
   "galecrest":
    for side in [-1,1]:
     RegionalArt.column(self,Vector3(side*4.3,0,-.45),5.5,.40,wall,trim)
     CompanionDesign.gem(self,Vector3(side*4.3,5.63,-.45),Vector3(.45,.65,.45),accent,.35)
   "underdeep","mournglen","black_march":
    for side in [-1,1]:
     CompanionDesign.gem(self,Vector3(side*3.2,4.24,-.35),Vector3(.45,.85,.36),accent,.21)
     for j in 3:RegionalArt.solid(self,Vector3(side*3.42,1.14+j*.72,.21),Vector3(.56,.08,.065),accent)
   _:
    for side in [-1,1]:
     RegionalArt.column(self,Vector3(side*4.65,0,-.35),5.2,.45,wall,trim)
     RegionalArt.solid(self,Vector3(side*3.45,2.5,.17),Vector3(.88,2.6,.07),roof,"fabric")
    RegionalArt.solid(self,Vector3(0,4.55,-depth*.5),Vector3(5.5,.68,depth),roof,"stone")
  CameraObstacles.box(self,Vector3(0,2.15,-depth*.5),Vector3(width,4.3,depth))
 # Broad dry step with a visible crest.
 RegionalArt.solid(self,Vector3(0,-.015,1.0),Vector3(4.65,.19,1.65),wall.lightened(.12))
 RegionalArt.solid(self,Vector3(0,.09,.54),Vector3(4.0,.16,.10),accent)
 left_leaf=make_leaf(-1,trim,accent,wall)
 right_leaf=make_leaf(1,trim,accent,wall)
 if exit_only:
  left_leaf.rotation.y=PI*.45;right_leaf.rotation.y=-PI*.45
 # The plaque sits above the physical doorway; no floating map trigger.
 var text_=str(ExpeditionRules.regions.get(region,{}).get("title","Rootbound Sanctuary")) if not exit_only else "RETURN TO "+str(ExpeditionRules.regions.get(region,{}).get("town","Willowbrook")).to_upper()
 plaque(self,text_,Vector3(0,4.12,.42),trim,accent)
func plaque(root:Node3D,text_:String,p:Vector3,trim:Color,accent:Color):
 RegionalArt.solid(root,p,Vector3(3.8,.44,.15),trim,"wood")
 var label=Label3D.new();root.add_child(label);label.position=p+Vector3(0,0,.094);label.text=text_;label.font_size=30
 label.modulate=accent.lightened(.6);label.outline_size=4;label.pixel_size=.0045
func make_leaf(side:int,trim:Color,accent:Color,wall:Color)->Node3D:
 var hinge=Node3D.new();add_child(hinge);hinge.position=Vector3(side*1.67,.14,.25)
 var offset=-side*.81
 var face=RegionalArt.solid(hinge,Vector3(offset,1.33,0),Vector3(1.62,2.66,.18),trim.lightened(.12),"wood" if region in ["canopy","galecrest","mournglen"] else "metal")
 for h in [.27,1.35,2.40]:
  RegionalArt.solid(hinge,Vector3(offset,h,.115),Vector3(1.55,.11,.08),wall)
 for x in [offset-.67,offset+.67]:
  RegionalArt.solid(hinge,Vector3(x,1.33,.11),Vector3(.10,2.59,.085),wall)
 CompanionDesign.band(hinge,Vector3(-side*1.20,1.21,.185),.13,.025,accent,Vector3(PI/2,0,0))
 RegionalArt.solid(hinge,Vector3(offset,1.95,.14),Vector3(.23,.32,.055),accent)
 return hinge
func blocks(p:Vector3)->bool:
 # This matches the solid facade, not the walkway in front of it.
 if exit_only:return false
 var local=p-position
 return absf(local.x)<5.18 and local.z<.42 and local.z> -5.30
func animate_open(done:Callable):
 if not is_instance_valid(left_leaf) or not is_instance_valid(right_leaf):done.call();return
 if UserSettings.minimal_animations:
  left_leaf.rotation.y=PI*.45;right_leaf.rotation.y=-PI*.45;done.call();return
 var tween=create_tween().set_parallel(true)
 tween.tween_property(left_leaf,"rotation:y",PI*.45,.48).set_trans(Tween.TRANS_CUBIC)
 tween.tween_property(right_leaf,"rotation:y",-PI*.45,.48).set_trans(Tween.TRANS_CUBIC)
 tween.chain().tween_callback(done)
