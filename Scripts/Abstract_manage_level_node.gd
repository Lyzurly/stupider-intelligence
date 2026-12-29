@abstract class_name Manage_Level extends Node

@abstract func _ready_instance() -> void
@abstract func _my_type() -> LEVEL_TYPES

enum LEVEL_TYPES {
	NONE,
	MENU_CINEMATIC,
	CINEMATIC,
	OVERWORLD,
	UNDERWORLD,
	BATTLE_SCENE,
	}
	
enum LEVEL_CONTENT {
	SCENE, # PackedScene
	ENVIRONMENT, # PackedScene
	PLAYER_MAIN_SPOT_COLOR, # Color
	PLAYER_BRAIN_LIGHT_COLOR, # Color
	}
	
func _ready() -> void:
	_ready_instance()

func _load_level(
level_scene:PackedScene,
enviro_scene:PackedScene,
player_main_spot_color:Color=Color(),
player_brain_light_color:Color=Color(),
) -> void:
	var approved: bool = false
	var type: Manage_Level.LEVEL_TYPES = _my_type()
	
	match type:
		LEVEL_TYPES.MENU_CINEMATIC:
			approved = Manage_Menus.ref.is_state(Manage_Menus.STATES.MAIN)
		LEVEL_TYPES.CINEMATIC:
			approved = Manage_Game.ref.is_state(Manage_Game.STATES.CINEMATIC)
		LEVEL_TYPES.OVERWORLD:
			approved = Manage_Walking.ref.is_state(Manage_Walking.STATES.OVERWORLD)
		LEVEL_TYPES.UNDERWORLD:
			approved = Manage_Walking.ref.is_state(Manage_Walking.STATES.UNDERWORLD)
		LEVEL_TYPES.BATTLE_SCENE:
			approved = Manage_Game.ref.is_state(Manage_Game.STATES.BATTLE)
	
	assert(
		approved,
		"WHOA WHOA WHOA you are tryna to instantiate a level (" \
			+ str(level_scene) \
			+ ") BEFORE having switched to the state that corresponds to that levels' type (" \
			+ LEVEL_TYPES.find_key(type) \
			+ ") Trust me, you don't wanna do that."
		)
		
	Level_Container.ref.load_level(
		type,
		level_scene,enviro_scene,
		player_main_spot_color,
		player_brain_light_color)

			
				
