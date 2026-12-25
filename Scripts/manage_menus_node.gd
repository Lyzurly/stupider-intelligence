class_name Manage_Menus extends Node
static var ref: Manage_Menus
func _init() -> void:
	ref = self
	
var _previous_state: STATES = STATES.NONE
var _state: STATES = STATES.NONE
enum STATES{
	NONE,
	MAIN,
	CREATE_PARTY,
	PAUSE,
	SHOPPING,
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
		
	change_approved = _check_any()
	if change_approved:
		match to:
			STATES.NONE:
				change_approved = _check_none()
			STATES.MAIN:
				change_approved = _check_main()
			STATES.CREATE_PARTY:
				change_approved = _check_create_party()
			STATES.PAUSE:
				change_approved = _check_pause()
			STATES.SHOPPING:
				change_approved = _check_shopping()
	
	var previous_state: STATES = _previous_state

	if change_approved:
		change_approved = _try_change_to_parent(to)
		
		
	print("\n")
	print_rich("\t[font_size=30][b]MENU STATE CHANGE ----->")
	
	if change_approved:
		_before_any()
		match to:
			STATES.NONE:
				_before_none()
			STATES.MAIN:
				_before_main()
			STATES.CREATE_PARTY:
				_before_create_party()
			STATES.PAUSE:
				_before_pause()
			STATES.SHOPPING:
				_before_shopping()
				
		previous_state = _state
		_state = to
		
		print_rich("\t\t[font_size=30][color=686868ff](PREVIOUS) : ",STATES.find_key(previous_state))
		
	print_rich("\t\t\t[font_size=30][color=c7b456ff](CURRENT) : [b]",STATES.find_key(_state))
	
	if not change_approved:
		print_rich("\t\t[font_size=30][b][color=de4545ff](REJECTED) : ",STATES.find_key(_state))

	print_rich("\t[font_size=30][b]<----- MENU STATE CHANGE")
	print("\n")
	
	if not change_approved:
		return change_approved
		
	_previous_state = previous_state
	
	match _previous_state:
		STATES.NONE:
			_on_previously_none()
		STATES.MAIN:
			_on_previously_main()
		STATES.CREATE_PARTY:
			_on_previously_create_party()
		STATES.PAUSE:
			_on_previously_pause()
		STATES.SHOPPING:
			_on_previously_shopping()
		
	_after_any()
	match to:
		STATES.NONE:
			_after_none()
		STATES.MAIN:
			_after_main()
		STATES.CREATE_PARTY:
			_after_create_party()
		STATES.PAUSE:
			_after_pause()
		STATES.SHOPPING:
			_after_shopping()
			
	return change_approved
	
func _try_change_to_parent(current_request:STATES) -> bool:
	if current_request == STATES.NONE:
		return true
	
	# If parent is not already managing this machine...
	if not Manage_Game.ref.is_state(Manage_Game.STATES.MENUS
	):
		return Manage_Game.ref.change_state(Manage_Game.STATES.MENUS)
		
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
func _after_none() -> void:
	pass
func _on_previously_none() -> void:
	pass

func _check_main() -> bool:
	var approved: bool
	
	if Manage_Game.ref.is_state(Manage_Game.STATES.NONE) \
	and \
	Manage_Game.ref.was_previously_state(Manage_Game.STATES.NONE):
		approved = true
	else:
		approved = false
		
	return approved
func _before_main() -> void:
	Manage_MenuBehavior.ref.create_new_menu(
		Manage_MenuBehavior.BG_SCENES.CINEMATICS,
		Manage_MenuBehavior.ROW_SCENES.GAME_TITLE,
		Manage_MenuBehavior.ROW_SCENES.NEW_OR_LOAD_GAME,
		Manage_MenuBehavior.ROW_SCENES.HIDDEN,
		Manage_MenuBehavior.ROW_SCENES.PROMO_LINKS,
		false,false,false,false
		)
	Manage_MenuBehavior.ref.show_if_needed()
func _after_main() -> void:
	Manage_Menu_Cinematics.ref.switch(Manage_Cinematics.CINEMATICS.CINEMATIC_1)
	Level_Container.ref.show_if_needed()
func _on_previously_main() -> void:
	Manage_Menu_Cinematics.ref.set_current(Manage_Cinematics.CINEMATICS.NONE)

func _check_create_party() -> bool:
	return true
func _before_create_party() -> void:
	#NOTE This code is good for testing cinematics :)
	#Manage_Game.ref.change_state(Manage_Game.STATES.CINEMATIC)
	#return
	Manage_MenuBehavior.ref.create_new_menu(
		Manage_MenuBehavior.BG_SCENES.GENERIC,
		Manage_MenuBehavior.ROW_SCENES.CREATE_PARTY_TITLE,
		Manage_MenuBehavior.ROW_SCENES.CREATE_PARTY_ROW1,
		Manage_MenuBehavior.ROW_SCENES.CREATE_PARTY_ROW2,
		Manage_MenuBehavior.ROW_SCENES.CREATE_PARTY_SUBMIT
		)
	Manage_MenuBehavior.ref.show_if_needed()
func _after_create_party() -> void:
	pass
func _on_previously_create_party() -> void:
	pass
		
func _check_pause() -> bool:
	var approved: bool = false
	
	if Manage_Game.ref.is_state(Manage_Game.STATES.MENUS) \
	and \
	Manage_Game.ref.was_previously_state(Manage_Game.STATES.WALKING):
		Manage_Walking.ref.change_to_previous()

	if Manage_Game.ref.is_state(Manage_Game.STATES.WALKING):
		Manage_MenuBehavior.ref.show_if_needed()
		Player.ref.lock_movement(true)
		approved = true
	
	return approved
func _before_pause() -> void:
	await get_tree().process_frame
	Level_Container.ref.show_if_needed()
func _after_pause() -> void:
	pass
func _on_previously_pause() -> void:
	pass
		
func _check_shopping() -> bool:
	return true
func _before_shopping() -> void:
	pass
func _after_shopping() -> void:
	pass
func _on_previously_shopping() -> void:
	pass
	
