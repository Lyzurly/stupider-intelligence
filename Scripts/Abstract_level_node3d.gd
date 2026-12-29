@abstract class_name Level extends Node3D

enum ANIM_CONTENT {
	PLAYER,TREE,NAME
	}

@abstract func _my_character_animation_event_triggers() -> Dictionary[Manage_Events.EVENTS,Dictionary]

@abstract func _ready_instance() -> void
@abstract func _ready_subclass() -> void


func _ready() -> void:
	_ready_connections()
	_ready_subclass()

func _ready_connections() -> void:
	Manage_Events.ref.any_event_completed.connect(_on_any_event_completed)
		

func add_environment(which:Level_Environment) -> void:
	add_child(which)

func _on_any_event_completed(which:Manage_Events.EVENTS) -> void:
	_play_animation_if_needed(which)

func _play_animation_if_needed(which:Manage_Events.EVENTS) -> void:
	var event_dictionary: Dictionary = _my_character_animation_event_triggers()[which]
	
	for character:Manage_Characters.CHARACTERS in event_dictionary:
		var anim_player: AnimationPlayer = event_dictionary[character][ANIM_CONTENT.PLAYER]
		#var anim_tree: AnimationTree
		var anim_name: String = event_dictionary[character][ANIM_CONTENT.NAME]
		
		anim_player.play(anim_name)
		
		
