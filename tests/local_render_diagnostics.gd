extends Node
func _ready():
 call_deferred("run")
func run():
 var failures=0
 var checks=0
 var before=State.hero.duplicate(true)
 var path="user://journey-events.log"
 UserSettings.sample_resources()
 var content=FileAccess.get_file_as_string(path).strip_edges().split("\n")
 var last=JSON.parse_string(content[-1])
 var action:String=last.get("action","") if last is Dictionary else ""
 var data=JSON.parse_string(action.trim_prefix("resource sample ")) if action.begins_with("resource sample ") else null
 for key in ["nodes","objects","resources","static_bytes","video_bytes","texture_bytes","fps"]:
  checks+=1
  if not data is Dictionary or not data.has(key) or data[key]<0:failures+=1;push_error("Invalid diagnostic field: "+key)
 checks+=1
 if State.hero!=before:failures+=1;push_error("Diagnostic changed hero state")
 checks+=1
 if not is_instance_valid(UserSettings.get_node_or_null("LocalResourceDiagnostics")):failures+=1;push_error("Debug sampling timer missing")
 print("Local rendering diagnostic checks: %s failures %s"%[checks,failures])
 get_tree().quit(1 if failures else 0)
