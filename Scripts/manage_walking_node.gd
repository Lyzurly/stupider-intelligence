class_name Manage_Walking extends Node
static var ref: Manage_Walking
func _init() -> void:
	ref = self
	
var _previous_state: STATES = STATES.NONE
var _state: STATES = STATES.NONE
enum STATES{
	NONE,
	OVERWORLD,
	UNDERWORLD,
	CUTSCENE
	}
	
func _ready() -> void:
	pass

func _previous_is_state(which:STATES) -> bool:
	return which == _previous_state
func change_to_previous() -> void:
	if Manage_Game.ref.is_state(
	Manage_Game.STATES.BATTLE):
		match _previous_state:
			STATES.OVERWORLD:
				var which: Manage_Overworld.OVERWORLDS = \
					Manage_Overworld.ref.get_current()
				Manage_Overworld.ref.try_switch(which)
			STATES.UNDERWORLD:
				var which: Manage_Underworld.UNDERWORLDS = \
					Manage_Underworld.ref.get_current()
				Manage_Underworld.ref.try_switch(which)
			_:
				assert(false,"Whoa what lmfao why...but how did we get to battle if not over/underworld?, or??")
	else:
		change_state(_previous_state, true)
	
func is_state(which:STATES) -> bool:
	return which == _state

func change_state(to:STATES, is_previous:bool=false) -> bool:
	var change_approved: bool = false
		
	match to:
		STATES.NONE:
			change_approved = _check_none()
		STATES.OVERWORLD:
			change_approved = _check_overworld()
		STATES.UNDERWORLD:
			change_approved = _check_underworld()
		STATES.CUTSCENE:
			if _state == to:
				change_approved = false
			else:
				change_approved = _check_cutscene()
	
	# If so far so good...
	# and we're not switching to NONE...
	# and we're not already in the parent state...
		# then we still good
	if change_approved \
	and not to == STATES.NONE \
	and not Manage_Game.ref.is_state(
	Manage_Game.STATES.WALKING
	):
		change_approved = Manage_Game.ref.change_state(
							Manage_Game.STATES.WALKING)
	
	if change_approved:
		match to:
			STATES.NONE:
				_before_none()
			STATES.OVERWORLD:
				_before_overworld()
			STATES.UNDERWORLD:
				_before_underworld()
			STATES.CUTSCENE:
				_before_cutscene()
				
		_previous_state = _state
		_state = to
		
		match to:
			STATES.NONE:
				_after_none()
			STATES.OVERWORLD:
				_after_overworld(is_previous)
			STATES.UNDERWORLD:
				_after_underworld(is_previous)
			STATES.CUTSCENE:
				_after_cutscene()
		
		print("WALKING STATE: ",STATES.find_key(_state))
	else:
		print("REJECTED: WALKING STATE: ",STATES.find_key(_state))

	return change_approved	
		
func _check_none() -> bool:
	return true
func _before_none() -> void:
	pass
func _after_none() -> void:
	pass

func _check_overworld() -> bool:
	return true
func _before_overworld() -> void:
	await get_tree().process_frame
	if is_instance_valid(Player.ref):
		Player.ref.lock_movement(false)
	Level_Container.ref.show_if_needed()
func _after_overworld(is_previous:bool) -> void:
	if is_previous:
		## No need to switch back to anything; we're already there.
		if _previous_is_state(STATES.CUTSCENE):
			Manage_Input.ref.cutscene_end_delay()
	else:
		Manage_Overworld.ref.do_switch()

func _check_underworld() -> bool:
	return true
func _before_underworld() -> void:
	await get_tree().process_frame
	Player.ref.lock_movement(false)
	Level_Container.ref.show_if_needed()
func _after_underworld(is_previous:bool) -> void:
	if is_previous:
		pass ## No need to switch back to anything; we're already there.
	else:
		Manage_Underworld.ref.do_switch()
		
func _check_cutscene() -> bool:
	return true
func _before_cutscene() -> void:
	Player.ref.lock_movement(true)
func _after_cutscene() -> void:
	pass
