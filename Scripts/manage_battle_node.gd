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
	print("Battle manager is ready!")
	
func is_state(which:STATES) -> bool:
	return which == _state
func was_previously_state(which:STATES) -> bool:
	return which == _previous_state

func change_state(to:STATES) -> bool:
	var change_approved: bool = true
	
	if _state == to:
		change_approved = false
	
	change_approved = _check_any()
	if change_approved:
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
				
	var previous_state: STATES = _previous_state
	
	if change_approved:
		change_approved = _try_change_to_parent(to)

	print("\n")
	print_rich("\t[font_size=30][b]BATTLE STATE CHANGE ----->")
	
	if change_approved:
		_before_any()
		match to:
			STATES.NONE:
				_before_none()
			STATES.INTRO:
				_before_intro()
			STATES.GAMEPLAY:
				_before_gameplay()
			STATES.CLEANUP:
				_before_cleanup()
			STATES.WON:
				_before_won()
			STATES.LOST:
				_before_lost()
				
		previous_state = _state
		_state = to
		
		print_rich("\t\t[font_size=30][color=686868ff](PREVIOUS) : ",STATES.find_key(previous_state))
		
	print_rich("\t\t\t[font_size=30][color=c7b456ff](CURRENT) : [b]",STATES.find_key(_state))
	
	if not change_approved:
		print_rich("\t\t[font_size=30][b][color=de4545ff](REJECTED) : ",STATES.find_key(_state))
		
	print_rich("\t[font_size=30][b]<----- BATTLE STATE CHANGE")
	print("\n")
	
	if not change_approved:
		return change_approved
		
	_previous_state = previous_state
	
	match _previous_state:
		STATES.NONE:
			_on_previously_none()
		STATES.INTRO:
			_on_previously_intro()
		STATES.GAMEPLAY:
			_on_previously_gameplay()
		STATES.CLEANUP:
			_on_previously_cleanup()
		STATES.WON:
			_on_previously_won()
		STATES.LOST:
			_on_previously_lost()
	
	_after_any()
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
	
	return change_approved
	
func _try_change_to_parent(current_request:STATES) -> bool:
	if current_request == STATES.NONE:
		return true
	
	# If parent is not already managing this machine...
	if not Manage_Game.ref.is_state(Manage_Game.STATES.BATTLE
	):
		return Manage_Game.ref.change_state(Manage_Game.STATES.BATTLE)
		
	return true

	
func _check_any() -> bool:
	return true
func _before_any() -> void:
	pass
func _after_any() -> void:
	pass
		
func _check_none() -> bool:
	return true
func _before_none() -> void:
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
func _on_previously_none() -> void:
	pass

func _check_intro() -> bool:
	return true
func _before_intro() -> void:
	Level_Container.ref.show_if_needed()
	Battle_Menu.ref.show_menu(STATES.INTRO)
	Manage_MazeActionIcons.ref.create_held_icons()
func _after_intro() -> void:
	pass
func _on_previously_intro() -> void:
	pass
	
func _check_gameplay() -> bool:
	return true
func _before_gameplay() -> void:
	Battle_Menu.ref.show_menu(STATES.GAMEPLAY)
	Manage_BattleScene.ref.load_maze_canvaslayer()
func _after_gameplay() -> void:
	pass
func _on_previously_gameplay() -> void:
	pass
	
func _check_cleanup() -> bool:
	return true
func _before_cleanup() -> void:
	pass
func _after_cleanup() -> void:
	pass
func _on_previously_cleanup() -> void:
	pass

func _check_won() -> bool:
	return true
func _before_won() -> void:
	Manage_Abilities.ref.get_current_manager().change_state(false)
	battle_ended.emit()
	Battle_Menu.ref.show_menu(STATES.WON)
func _after_won() -> void:
	Manage_Transitions.ref.set_won_or_lost(
		Manage_Battle.STATES.WON)
func _on_previously_won() -> void:
	pass

func _check_lost() -> bool:
	return true
func _before_lost() -> void:
	Manage_Abilities.ref.get_current_manager().change_state(false)
	battle_ended.emit()
	Battle_Menu.ref.show_menu(STATES.LOST)
func _after_lost() -> void:
	Manage_Transitions.ref.set_won_or_lost(
		Manage_Battle.STATES.LOST)
func _on_previously_lost() -> void:
	pass
