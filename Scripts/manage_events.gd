class_name Manage_Events extends Node
static var ref: Manage_Events
func _init() -> void:
	ref = self
	
signal any_event_completed(which:EVENTS)
	
enum EVENTS {
	
	OW1_TALKED_TO_MANAGER,
	
}
	
var _data: Dictionary[EVENTS,bool] = {
	EVENTS.OW1_TALKED_TO_MANAGER:false
}

func _ready() -> void:
	print("Events manager is ready!")

func is_event_completed(which:EVENTS) -> bool:
	return _data[which]
func event_completed(which:EVENTS) -> void:
	_data[which] = true
	any_event_completed.emit(which)
