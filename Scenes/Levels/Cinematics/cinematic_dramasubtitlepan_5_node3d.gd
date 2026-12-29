extends Cinematic_DramaSubtitlePan

@onready var _bug_animations: AnimationPlayer = %Bug_AnimationPlayer

func _my_character_animation_event_triggers() -> Dictionary[Manage_Events.EVENTS,Dictionary]:
	return {}
	
func _ready_instance() -> void:
	_bug_animations.play("swarm")
	
func _my_length() -> float:
	return -1.

func _my_top_subtitle_text() -> String:
	return ""
	#return "But now, they threaten everything"
func _my_bottom_subtitle_text() -> String:
	return ""
	#return "that we have accomplished..."

func _next_cinematic() -> Manage_Cinematics.CINEMATICS:
	return Manage_Cinematics.CINEMATICS.NONE

func _on_cinematic_instance_end() -> void:
	pass
