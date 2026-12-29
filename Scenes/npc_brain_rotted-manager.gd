@tool extends NPC; func _make_it_a_tool_script() -> void: pass

func _my_name() -> String:
	return "Rotted Manager"

func _my_dialogue() -> Array[String]:
	var player_name: String = \
		Manage_Party.ref.get_partymember_content_by_order(
			1,Manage_Party.PARTY_CONTENT.NAME)
			
	Manage_Events.ref.event_completed(Manage_Events.EVENTS.OW1_TALKED_TO_MANAGER,true)
	if not Manage_Events.ref.is_event_completed(
	Manage_Events.EVENTS.OW1_TALKED_TO_MANAGER):
		return [
			"Hey " + player_name + ", big problem. Client portal's screwed up. Like bad.",
			"Nate said Clod automatically deployed the website.",
			"Sounds like a load of crap to me. Why would they even make it able to do that?"
		]
	else: # The Manager has been talked to...
		return [
			"But don't tell me you're NOT going to use Clod to fix it... You're already at the bottom of the leaderboard!"
		]

func _ready_instance() -> void:
	pass

func _on_walking_action_pressed_instance() -> void:
	pass

func _on_body_entered_instance(_body:PhysicsBody3D) -> void:
	pass
func _on_body_exited_instance(_body:PhysicsBody3D) -> void:
	pass
