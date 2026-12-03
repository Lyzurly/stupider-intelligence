@tool extends NPC; func _make_it_a_tool_script() -> void: pass

func _my_name() -> String:
	return "Nate"

func _my_dialogue() -> Array[String]:
	if not Manage_Events.ref.is_event_completed(
	Manage_Events.EVENTS.OW1_TALKED_TO_MANAGER):
		return [
			"Don't worry, I got this, it's fine!"
		]
	else: # The Manager has been talked to...
		return [
			"Oh, YOU'RE gonna fix this now? Don't blame the chatbot, it's just a tool!"
		]

func _ready_instance() -> void:
	pass

func _on_walking_action_pressed_instance() -> void:
	pass

func _on_body_entered_instance(_body:PhysicsBody3D) -> void:
	pass
func _on_body_exited_instance(_body:PhysicsBody3D) -> void:
	pass
