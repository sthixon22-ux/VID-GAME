class_name RoadStory
extends RefCounted
# The guide knows a place rather than a quest menu. These are authored
# local directions tied to existing entrance, inscription and travel nodes.
const GREETER=Vector3(4,0,11)
const ARRIVALS={
 "sahir":"The cistern is nearly dry. Ask Archivist Safiya at the north square.",
 "kharholt":"The anvils have fallen silent. Forgekeeper Brann waits beyond the market.",
 "canopy":"The vines are closing over the path. Find Warden Elowen by the nursery road.",
 "nivehold":"Warm yourself first. Archivist Eydis is at the northern square.",
 "galecrest":"The beacon went dark in the storm. Speak to Lighthouse Keeper Maren.",
 "underdeep":"The archive doors remember names. Archivist Sable is in the north square.",
 "cinderfall":"There are families still missing. Ask Quartermaster Vesra at the relief camp.",
 "mournglen":"The old memorial is restless. Caretaker Liora is waiting by the refuge.",
 "black_march":"Both courts send riders here. Gatekeeper Avar can tell you where to begin.",
 "demon_citadel":"The crossing is full of refugees. Find Refuge Warden Kaela by the market.",
 "aurel":"The petitioners have been turned away. Captain Anwen is in the northern square."
}
const LATCHES={
 "sahir":["Turn the sun-dial latch","The recovered mirror inscriptions fit the bronze lock. Sand spills from the threshold."],
 "kharholt":["Crank the iron gate","The forge songs give the proper sequence. Gears turn as the gates rise."],
 "canopy":["Touch the living seal","The pale stone warms; living roots draw back from the temple threshold."],
 "nivehold":["Unfasten the frost seal","The expedition records show the old seal. The icebound latch loosens."],
 "galecrest":["Lift the storm bolt","The beacons' signals match the bolt markings. The sea gate unlocks."],
 "underdeep":["Press the archive seal","The three registry fragments fit the lock. An ancient passage opens."],
 "cinderfall":["Release the coolant latch","The relief records reveal the safe pressure setting. The iron door opens."],
 "mournglen":["Join the memorial tokens","The echoes resonate with the lock. The memorial's gates draw apart."],
 "black_march":["Release the ward gate","The three wards answer the recovered markings. The way to the champion opens."],
 "demon_citadel":["Free the crossing lock","The witnesses' testimony unlocks the old voluntary crossing."],
 "aurel":["Open the petition gate","The records reveal the forgotten petition seal. The keep's doors open."]
}
static func arrival(region:String)->String:return str(ARRIVALS.get(region,"Speak with the local guide."))
static func action(region:String)->String:return str(LATCHES.get(region,["Open the door",""])[0])
static func opened(region:String)->String:return str(LATCHES.get(region,["","The door opens."])[1])
static func guidance(region:String)->Array:
 var info:Dictionary=ExpeditionRules.regions[region]
 return [["Gate attendant",arrival(region)],["Hero","I'll speak with "+str(info.quest_npc)+". Is there anything nearby worth exploring?"],["Gate attendant","The town is safe. Follow the paths to the marked landmarks, and rest at the inn whenever you need. The northern road ends at "+str(info.title)+"."]]
static func extra(id:String)->Array:
 for region in ExpeditionRules.regions:
  if not id.begins_with(region+"_"):continue
  var info:Dictionary=ExpeditionRules.regions[region]
  var speaker=str(info.quest_npc)
  match id.trim_prefix(region+"_"):
   "intro":
    return [[speaker,"Use the roads beyond the market; the markers on your map show the three sites. Once you have those readings, find me here again. There is no hurry if someone else needs help."]]
   "key":
    return [[speaker,"The northern trail ends at the guarded entrance to "+str(info.title)+". "+action(region)+", and the door will give way. Return to the inn if you're short on supplies."]]
   "tablet_0","tablet_1","tablet_2":
    if ExpeditionRules.count(State.hero,region)==3:return [["Hero","That is the last record. I should show all three to "+speaker+" in "+str(info.town)+"."]]
   "after":
    if region=="black_march" or region in ["aurel","demon_citadel"]:return []
    if region=="mournglen":return [[speaker,"Seren waits beside the southern hearth. Once you've spoken, take the eastern road to Black March and ask for Gatekeeper Avar."]]
    var next=str(info.next)
    if ExpeditionRules.regions.has(next):
     var destination=ExpeditionRules.regions[next]
     return [[speaker,"The road by the eastern gate leads to "+str(destination.town)+". Ask for "+str(destination.quest_npc)+" when you arrive. Take your time on the road."]]
 return []
