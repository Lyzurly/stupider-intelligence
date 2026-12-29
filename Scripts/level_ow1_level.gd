extends Level

#region NOTE Currently has no subsubclass ===============
func _ready_subclass() -> void:
	_ready_instance()
#endregion ----------------------------------------------

func _my_character_animation_event_triggers() -> Dictionary[Manage_Events.EVENTS,Dictionary]:
	return {
		Manage_Events.EVENTS.OW1_FIRST_ENTRY:{
			Manage_Characters.CHARACTERS.NATE:{ # Animation Event
				ANIM_CONTENT.PLAYER: %Nate_AnimationPlayer,
				ANIM_CONTENT.TREE: %Nate_AnimationTree,
				ANIM_CONTENT.NAME: "run_around"
			},
		},
		Manage_Events.EVENTS.OW1_APPROACH_CLIENT_PORTAL_BEFORE_MANAGER_TALK:{
			Manage_Characters.CHARACTERS.NATE:{ # Animation Event
				ANIM_CONTENT.PLAYER: %Nate_AnimationPlayer,
				ANIM_CONTENT.TREE: %Nate_AnimationTree,
				ANIM_CONTENT.NAME: "block_player"
			},
		},
		Manage_Events.EVENTS.OW1_TALKED_TO_MANAGER:{
			Manage_Characters.CHARACTERS.NATE:{ # Animation Event
				ANIM_CONTENT.PLAYER: %Nate_AnimationPlayer,
				ANIM_CONTENT.TREE: %Nate_AnimationTree,
				ANIM_CONTENT.NAME: "run_around"
			},
			Manage_Characters.CHARACTERS.ROTTED_MANAGER:{ # Animation Event
				ANIM_CONTENT.PLAYER: %RMan_AnimationPlayer,
				ANIM_CONTENT.TREE: %RMan_AnimationTree,
				ANIM_CONTENT.NAME: "approach_player"
			},
		},
	}
		
func _ready_instance() -> void:
	Manage_Events.ref.event_completed(Manage_Events.EVENTS.OW1_FIRST_ENTRY,true)
