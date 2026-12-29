class_name Manage_Events extends Node
static var ref: Manage_Events
func _init() -> void:
	ref = self
	
signal any_event_completed(which:EVENTS)
	
enum EVENTS {
	OW1_FIRST_ENTRY,
	OW1_APPROACH_CLIENT_PORTAL_BEFORE_MANAGER_TALK,
	OW1_TALKED_TO_MANAGER,
}
	
var _data: Dictionary[EVENTS,bool] = {
	EVENTS.OW1_FIRST_ENTRY:false,
	EVENTS.OW1_APPROACH_CLIENT_PORTAL_BEFORE_MANAGER_TALK:false,
	EVENTS.OW1_TALKED_TO_MANAGER:false
}

func _ready() -> void:
	print("Events manager is ready!")

func is_event_completed(which:EVENTS) -> bool:
	return _data[which]
func event_completed(which:EVENTS,one_shot:bool) -> void:
	if one_shot and is_event_completed(which):
		return
	_data[which] = true
	any_event_completed.emit(which)
