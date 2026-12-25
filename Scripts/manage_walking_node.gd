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

func _was_previously_state(which:STATES) -> bool:
	return which == _previous_state

func change_to_previous() -> void:
	if Manage_Game.ref.is_state(Manage_Game.STATES.BATTLE):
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
	var change_approved: bool = true
	
	change_approved = _check_any()
	if change_approved:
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
	
	var previous_state: STATES = _previous_state
	
	if change_approved:
		change_approved = _try_change_to_parent(to)
	
	print("\n")
	print_rich("\t[font_size=30][b]WALKING STATE CHANGE ----->")
	
	if change_approved:
		_before_any()
		match to:
			STATES.NONE:
				_before_none()
			STATES.OVERWORLD:
				_before_overworld()
			STATES.UNDERWORLD:
				_before_underworld()
			STATES.CUTSCENE:
				_before_cutscene()
		
		previous_state = _state
		_state = to
		
		print_rich("\t\t[font_size=30][color=686868ff](PREVIOUS) : ",STATES.find_key(previous_state))
		
	print_rich("\t\t\t[font_size=30][color=c7b456ff](CURRENT) : [b]",STATES.find_key(_state))
	
	if not change_approved:
		print_rich("\t\t[font_size=30][b][color=de4545ff](REJECTED) : ",STATES.find_key(_state))
		
	print_rich("\t[font_size=30][b]<----- WALKING STATE CHANGE")
	print("\n")
	
	if not change_approved:
		return change_approved
		
	_previous_state = previous_state
	
	match _previous_state:
		STATES.NONE:
			_on_previously_none()
		STATES.OVERWORLD:
			_on_previously_overworld()
		STATES.UNDERWORLD:
			_on_previously_underworld()
		STATES.CUTSCENE:
			_on_previously_cutscene()
		
	_after_any()
	match to:
		STATES.NONE:
			_after_none()
		STATES.OVERWORLD:
			_after_overworld(is_previous)
		STATES.UNDERWORLD:
			_after_underworld(is_previous)
		STATES.CUTSCENE:
			_after_cutscene()
		
	return change_approved	

func _try_change_to_parent(current_request:STATES) -> bool:
	if current_request == STATES.NONE:
		return true
	
	# If parent is not already managing this machine...
	if not Manage_Game.ref.is_state(Manage_Game.STATES.WALKING
	):
		return Manage_Game.ref.change_state(Manage_Game.STATES.WALKING)
		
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
		if _was_previously_state(STATES.CUTSCENE):
			Manage_Input.ref.cutscene_end_delay()
	else:
		Manage_Overworld.ref.do_switch()
func _on_previously_overworld() -> void:
	pass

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
func _on_previously_underworld() -> void:
	pass
		
func _check_cutscene() -> bool:
	return true
func _before_cutscene() -> void:
	Player.ref.lock_movement(true)
func _after_cutscene() -> void:
	pass
func _on_previously_cutscene() -> void:
	pass
