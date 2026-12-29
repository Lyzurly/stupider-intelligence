extends Cinematic_DramaSubtitlePan

func _my_character_animation_event_triggers() -> Dictionary[Manage_Events.EVENTS,Dictionary]:
	return {}
	
func _ready_instance() -> void:
	pass
	
func _my_length() -> float:
	return -1.

func _my_top_subtitle_text() -> String:
	return "Society flourished through hard work"
func _my_bottom_subtitle_text() -> String:
	return "and determination..."

func _next_cinematic() -> Manage_Cinematics.CINEMATICS:
	return Manage_Cinematics.CINEMATICS.CINEMATIC_4

func _on_cinematic_instance_end() -> void:
	pass
