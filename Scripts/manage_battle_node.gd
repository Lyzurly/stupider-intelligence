class_name Manage_Battle extends Node
static var ref: Manage_Battle
func _init() -> void:
	ref = self
	
signal battle_ended
	
var _state: STATES = STATES.NONE
var _previous_state: STATES = STATES.NONE
enum STATES{
	NONE,
	INTRO,
	GAMEPLAY,
	CLEANUP,
	WON,
	LOST,
	}
	
func _ready() -> void:
	pass
	
func is_state(which:STATES) -> bool:
	return which == _state
func was_previously_state(which:STATES) -> bool:
	return which == _previous_state

func change_state(to:STATES) -> bool:
	var change_approved: bool = true
	
	if _state == to:
		change_approved = false
		
	match to:
		STATES.NONE:
			change_approved = _check_none()
		STATES.INTRO:
			change_approved = _check_intro()
		STATES.GAMEPLAY:
			change_approved = _check_gameplay()
		STATES.CLEANUP:
			change_approved = _check_cleanup()
		STATES.WON:
			change_approved = _check_won()
		STATES.LOST:
			change_approved = _check_lost()
			
	# If so far so good...
	# and we're not switching to NONE...
	# and we're not already in the parent state...
		# then we still good
	if change_approved \
	and not to == STATES.NONE \
	and not Manage_Game.ref.is_state(
	Manage_Game.STATES.BATTLE
	):
		change_approved = Manage_Game.ref.change_state(
							Manage_Game.STATES.BATTLE)

	if change_approved:
		match to:
			STATES.NONE:
				_on_none()
			STATES.INTRO:
				_on_intro()
			STATES.GAMEPLAY:
				_on_gameplay()
			STATES.CLEANUP:
				_on_cleanup()
			STATES.WON:
				_on_won()
			STATES.LOST:
				_on_lost()
		_previous_state = _state
		_state = to
		
		match to:
			STATES.NONE:
				_after_none(_previous_state)
			STATES.INTRO:
				_after_intro()
			STATES.GAMEPLAY:
				_after_gameplay()
			STATES.CLEANUP:
				_after_cleanup()
			STATES.WON:
				_after_won()
			STATES.LOST:
				_after_lost()
		
		print("BATTLE STATE: ",STATES.find_key(_state))
	else:
		print("REJECTED: BATTLE STATE: ",STATES.find_key(_state))

	return change_approved	
		
func _check_none() -> bool:
	return true
func _on_none() -> void:
	pass
func _after_none(previous:STATES) -> void:
	if not previous == STATES.NONE:
		push_error("HEY LYZ PUT THIS IN THE CLEANUP STATE LATER AND idk maybe try and add other stuff in cleanup. Should u do a setup phase? idk ily")
		push_error("ALSO pls don't forget the stuff in Won and Lost namely the repeated code =p")
		#Manage_Action_Areas.ref.set_currently_hovered(null)
		#breakpoint
		
		Manage_BattleParty.ref.set_current_attacker(
			Manage_Party.CHARACTERS.NONE)
		Manage_Cursor.ref.change_hover_state(
			Manage_Cursor.HOVERING.NOTHING,null)
		Manage_Action_Areas.ref.reset_player_action_area_log()
		#Manage_Cursor.ref.set_hovered_item(null)
		Manage_BattleScene.ref.destroy_battle_canvaslayers()

func _check_intro() -> bool:
	return true
func _on_intro() -> void:
	Level_Container.ref.show_if_needed()
	Battle_Menu.ref.show_menu(STATES.INTRO)
	Manage_MazeActionIcons.ref.create_held_icons()
func _after_intro() -> void:
	pass
	
func _check_gameplay() -> bool:
	return true
func _on_gameplay() -> void:
	Battle_Menu.ref.show_menu(STATES.GAMEPLAY)
	Manage_BattleScene.ref.load_maze_canvaslayer()
func _after_gameplay() -> void:
	pass
	
func _check_cleanup() -> bool:
	return true
func _on_cleanup() -> void:
	pass
func _after_cleanup() -> void:
	pass

func _check_won() -> bool:
	return true
func _on_won() -> void:
	Manage_Abilities.ref.get_current_manager().change_state(false)
	battle_ended.emit()
	Battle_Menu.ref.show_menu(STATES.WON)
func _after_won() -> void:
	Manage_Transitions.ref.set_won_or_lost(
		Manage_Battle.STATES.WON)

func _check_lost() -> bool:
	return true
func _on_lost() -> void:
	Manage_Abilities.ref.get_current_manager().change_state(false)
	battle_ended.emit()
	Battle_Menu.ref.show_menu(STATES.LOST)
func _after_lost() -> void:
	Manage_Transitions.ref.set_won_or_lost(
		Manage_Battle.STATES.LOST)
