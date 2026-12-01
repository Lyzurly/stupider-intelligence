class_name Manage_InputDisplay extends Node
static var ref: Manage_InputDisplay
func _init() -> void:
	ref = self
	
func get_input_text_from_action(
action:StringName
) -> String:
	return _key_label(action)
	
func _key_label(action_name: StringName) -> String:
	var prefix: String = "( "
	var suffix: String = " )"
	var events: Array[InputEvent] = InputMap.action_get_events(action_name)

	for event: InputEvent in events:
		if event is InputEventKey:
			if not event.physical_keycode == KEY_NONE:
				return prefix + OS.get_keycode_string(event.physical_keycode) + suffix
			elif not event.keycode == KEY_NONE:
				return prefix + OS.get_keycode_string(event.keycode) + suffix
			else:
				return prefix + "ERR: \nMISSING" + suffix
	return prefix + "ERR: \nNOT SET" + suffix
