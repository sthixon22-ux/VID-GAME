extends Node
# Original chamber-ensemble score, split by mood. Ogg native looping avoids the
# gap from the old manual music.finished restart and keeps runtime files small.
const SCORE_TRACKS=["title","town","woodland","river","sanctuary","desert","highland","shadow","battle","boss"]
var music: AudioStreamPlayer
var standby: AudioStreamPlayer
var fade: Tween
var mix:=1.0
var muted: bool:
 get: return UserSettings.muted
var current=""
func _ready():
 get_tree().auto_accept_quit=false
 music=AudioStreamPlayer.new()
 add_child(music)
 standby=AudioStreamPlayer.new()
 add_child(standby)
 UserSettings.changed.connect(apply_settings)
 apply_settings()

func area_theme(region:String,underground:bool=false)->String:
 if underground:return "shadow" if region in ["underdeep","cinderfall","mournglen","black_march","demon_citadel"] else "sanctuary"
 match region:
  "sahir","cinderfall":return "desert"
  "kharholt","nivehold","galecrest":return "highland"
  "mirefen","mirefen_river":return "river"
  "underdeep","mournglen","black_march","demon_citadel":return "shadow"
  "aurel":return "town"
  _:return "woodland"

func score_stream(name_:String)->AudioStreamOggVorbis:
 if not name_ in SCORE_TRACKS:return null
 var stream=load("res://assets/audio/score/%s.ogg"%name_) as AudioStreamOggVorbis
 if stream:
  stream.loop=true
  stream.loop_offset=0.0
 return stream

func theme_(name_: String):
 if DisplayServer.get_name()=="headless": return
 _play_score(name_)

func _play_score(name_:String):
 if name_==current and music.stream:return
 var stream=score_stream(name_)
 if not stream:return
 _cancel_fade()
 standby.stop()
 standby.stream=null
 # Reuse two players; rapid region changes cannot accumulate abandoned
 # players or running tweens. The previous track releases after the fade.
 var old=music
 music=standby
 standby=old
 current=name_
 music.stream=stream
 if muted:
  standby.stop()
  standby.stream=null
  mix=1.0
  _set_mix(1.0)
  return
 music.play()
 mix=0.0
 _set_mix(0.0)
 fade=create_tween().set_ignore_time_scale(true)
 fade.tween_method(_set_mix,0.0,1.0,0.52)
 fade.tween_callback(_finish_fade)

func _cancel_fade():
 if fade and fade.is_valid():fade.kill()
 fade=null

func _finish_fade():
 standby.stop()
 standby.stream=null
 fade=null
 _set_mix(1.0)

func _set_mix(value:float):
 mix=clampf(value,0.0,1.0)
 if not is_instance_valid(music) or not is_instance_valid(standby):return
 music.volume_db=UserSettings.music_db+linear_to_db(maxf(0.0001,sqrt(mix)))
 standby.volume_db=UserSettings.music_db+linear_to_db(maxf(0.0001,sqrt(1.0-mix)))

func cue(name_: String):
 if DisplayServer.get_name()=="headless": return
 if muted: return
 var player=AudioStreamPlayer.new()
 add_child(player)
 player.volume_db=UserSettings.effects_db
 player.stream=load("res://assets/audio/%s.wav" % name_)
 player.finished.connect(player.queue_free)
 player.play()
func toggle():
 UserSettings.set_option("muted",not muted)
func apply_settings():
 if not is_instance_valid(music) or not is_instance_valid(standby): return
 if muted:
  _cancel_fade()
  music.stop()
  standby.stop()
  standby.stream=null
  _set_mix(1.0)
  for child in get_children():
   if child is AudioStreamPlayer and child!=music and child!=standby:
    child.stop()
    child.queue_free()
 elif music.stream and not music.playing:
  standby.stop()
  standby.stream=null
  _cancel_fade()
  _set_mix(1.0)
  music.play()
 else:_set_mix(mix)
 for child in get_children():
  if child is AudioStreamPlayer and child!=music and child!=standby: child.volume_db=UserSettings.effects_db
func _exit_tree():
 _cancel_fade()
 for child in get_children():
  if child is AudioStreamPlayer:
   child.stop()
   child.stream=null

func stop_all():
 _cancel_fade()
 current=""
 for child in get_children():
  if child is AudioStreamPlayer:
   child.stop()
   child.stream=null
   if child!=music and child!=standby:child.queue_free()
 await get_tree().create_timer(0.15).timeout
func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST:
  await stop_all()
  get_tree().quit()
