extends Node
# Audio regression uses the same stream loader and two-player playback path as
# a live scene, explicitly bypassing the headless audio silence guard.
var checks:=0
var failures:=0
func check(condition:bool,label:String):
 checks+=1
 if condition:print("PASS: "+label)
 else:
  failures+=1
  push_error("FAIL: "+label)
func _ready():
 call_deferred("run")
func run():
 var saved_muted=UserSettings.muted
 var saved_db=UserSettings.music_db
 UserSettings.muted=false
 UserSettings.music_db=-20.0
 Sound.apply_settings()
 for title in Sound.SCORE_TRACKS:
  var stream=Sound.score_stream(title)
  check(stream!=null,"Imported original score: "+title)
  if not stream:continue
  check(stream.loop and is_zero_approx(stream.loop_offset),"Native full-track loop: "+title)
  check(stream.get_length()>=35.0 and stream.get_length()<=51.0,"Musical phrase duration: "+title)
 check(Sound.score_stream("not_a_track")==null,"Unregistered theme safely rejected")
 for p in [["sahir","desert"],["nivehold","highland"],["mirefen_river","river"],["underdeep","shadow"],["aurel","town"],["forest","woodland"],["canopy","woodland"],["galecrest","highland"],["black_march","shadow"]]:
  check(Sound.area_theme(p[0])==p[1],"Regional score: "+p[0])
 check(Sound.area_theme("sahir",true)=="sanctuary","Ancient dungeon theme")
 check(Sound.area_theme("underdeep",true)=="shadow","Dark dungeon theme")
 # Switching quickly cannot strand old music players, even during a crossfade.
 Sound._play_score("title")
 check(Sound.current=="title" and Sound.music.stream!=null,"Title uses new soundtrack")
 await get_tree().create_timer(.06).timeout
 Sound._play_score("town")
 Sound._play_score("battle")
 Sound._play_score("boss")
 check(Sound.current=="boss","Boss score replaces battle")
 check(Sound.get_child_count()==2,"Two reusable players despite rapid switching")
 await get_tree().create_timer(.62).timeout
 check(Sound.standby.stream==null and not Sound.standby.playing,"Previous stream released after fade")
 check(is_equal_approx(Sound.music.volume_db,-20.0),"Fade restores configured volume")
 var playing=Sound.music
 Sound._play_score("boss")
 check(Sound.music==playing,"Same theme continues rather than restart")
 UserSettings.music_db=-11
 Sound.apply_settings()
 check(is_equal_approx(Sound.music.volume_db,-11.0),"Volume changes apply to original score")
 UserSettings.muted=true
 Sound.apply_settings()
 check(not Sound.music.playing and Sound.standby.stream==null,"Mute stops music and fading player")
 Sound._play_score("woodland")
 check(Sound.current=="woodland" and not Sound.music.playing,"Muted transition stores new cue silently")
 UserSettings.muted=false
 Sound.apply_settings()
 check(Sound.music.playing and Sound.current=="woodland","Unmuting resumes selected cue")
 # Native Ogg loop enable and actual repeated playback across end of track.
 Sound.music.seek(Sound.music.stream.get_length()-.08)
 await get_tree().create_timer(.35).timeout
 check(Sound.music.playing,"Score stays playing across loop edge")
 check(Sound.music.get_playback_position()<1.0,"Native loop wraps around without manual restart")
 await Sound.stop_all()
 check(Sound.current=="" and Sound.music.stream==null and Sound.standby.stream==null,"Shutdown releases both streams")
 UserSettings.muted=saved_muted
 UserSettings.music_db=saved_db
 Sound.apply_settings()
 print("Original score checks: %s failures %s"%[checks,failures])
 get_tree().quit(0 if failures==0 else 1)
