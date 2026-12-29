extends Level

#region NOTE Currently has no subsubclass ===============
func _ready_subclass() -> void:
	_ready_instance()
#endregion ----------------------------------------------

func _my_character_animation_event_triggers() -> Dictionary[Manage_Events.EVENTS,Dictionary]:
	return {}

func _ready_instance() -> void:
	pass

func _ready() -> void:
	print("test script")
