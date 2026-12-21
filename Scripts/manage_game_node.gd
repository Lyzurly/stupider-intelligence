class_name Manage_Game extends Node
static var ref: Manage_Game
func _init() -> void:
	ref = self

var _previous_state: STATES = STATES.NONE
var _state: STATES = STATES.NONE
enum STATES{
	NONE,
	MENUS, ## Main, Create Party, Shops, Pause,
	CINEMATIC,
	WALKING, ## Overworld, Location, Cutscene
	BATTLE, ## EXCLUSIVE: Intro, Gameplay, Win, Lost
			## FLOATING: Cursor (ie it is active across exclusive states)
	}
	
func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	Managers.ref.managers_ready.connect(_on_managers_ready)
	
func _on_managers_ready() -> void:
	Manage_Menus.ref.change_state(Manage_Menus.STATES.MAIN)

func is_state(which:STATES) -> bool:
	return which == _state
func was_previously_state(which:STATES) -> bool:
	return which == _previous_state

func change_state(to:STATES) -> bool:
	var change_approved: bool = true
	
	#NOTE This is commented out,
	#NOTE because it should be handled
	#NOTE on the child-state-machines themselves.
	#if _state == to:
		#change_approved = false
	
	change_approved = _check_any()
	if change_approved:
		match to:
			STATES.NONE:
				change_approved = _check_none()
			STATES.MENUS:
				change_approved = _check_menus()
			STATES.CINEMATIC:
				change_approved = _check_cinematic()
			STATES.WALKING:
				change_approved = _check_walking()
			STATES.BATTLE:
				change_approved = _check_battle()
				
	var previous_state: STATES = STATES.NONE
	
	print("\n")
	print_rich("[font_size=50][b]GAME STATE CHANGE ----->")
	
	if change_approved:
		_before_any()
		match to:
			STATES.NONE:
				_before_none()
			STATES.MENUS:
				_before_menus()
			STATES.CINEMATIC:
				_before_cinematic()
			STATES.WALKING:
				_before_walking()
			STATES.BATTLE:
				_before_battle()
		
		previous_state = _state
		_state = to
		
		print_rich("\t[font_size=50][color=686868ff](PREVIOUS) : ",STATES.find_key(previous_state))
		
	print_rich("\t\t[font_size=50][color=c7b456ff](CURRENT) : [b]",STATES.find_key(_state))
	
	if not change_approved:
		print_rich("\t[font_size=50][color=de4545ff](REJECTED) : ",STATES.find_key(_state))
		
	print_rich("[font_size=50][b]<----- GAME STATE CHANGE")
	print("\n")
	
	if not change_approved:
		return change_approved
		
	_previous_state = previous_state
	
	match _previous_state:
		STATES.NONE:
			_on_previously_none()
		STATES.MENUS:
			_on_previously_menus()
		STATES.CINEMATIC:
			_on_previously_cinematic()
		STATES.WALKING:
			_on_previously_walking()
		STATES.BATTLE:
			_on_previously_battle()
		
	_after_any()
	match to:
		STATES.NONE:
			_after_none()
		STATES.MENUS:
			_after_menus()
		STATES.CINEMATIC:
			_after_cinematic()
		STATES.WALKING:
			_after_walking()
		STATES.BATTLE:
			_after_battle()
				
	return change_approved
	
func _check_any() -> bool:
	return true
func _before_any() -> void:
	pass
func _after_any() -> void:
	if was_previously_state(STATES.NONE):
		return
	#if Manage_Cinematics.ref.is_blackedout():
	#	Manage_Cinematics.ref.ultimate_blackout(false)

		
func _check_none() -> bool:
	return true
func _before_none() -> void:
	pass
func _after_none() -> void:
	pass
func _on_previously_none() -> void:
	pass

func _check_menus() -> bool:
	return true
func _before_menus() -> void:
	pass
func _after_menus() -> void:
	pass
func _on_previously_menus() -> void:
	Manage_Menus.ref.change_state(Manage_Menus.STATES.NONE)
	
func _check_cinematic() -> bool:
	#TODO BLOCK IF COMING FROM PAUSE
	return true
func _before_cinematic() -> void:
	Manage_MenuBehavior.ref.hide_if_needed()
	Manage_Camera.ref.switch(Manage_Camera.CAMERAS.CINEMATIC)
func _after_cinematic() -> void:
	Manage_Cinematics.ref.switch(Manage_Cinematics.CINEMATICS.CINEMATIC_1)
	Level_Container.ref.show_if_needed()
func _on_previously_cinematic() -> void:
	Log.pr("_on_previously_cinematic just happened!")
	#push_error("HI LYZ: _on_previously_cinematic ran; search it in output to see when coz I'm tryna debug it maybe not happening at the time I would think. Basically it should fire at the beginning after skipping and when the Walking overworld state has been approved...If that's not where it is... y tho") 
	if Manage_Cinematics.ref.is_blackedout():
		Manage_Cinematics.ref.ultimate_blackout(false)
	Manage_Cinematics.ref.reset_skip_desirability()
	Manage_Cinematics.ref.set_current(Manage_Cinematics.CINEMATICS.NONE)
	
func _check_walking() -> bool:
	return true
func _before_walking() -> void:
	Manage_MenuBehavior.ref.hide_if_needed()
	Manage_Camera.ref.switch(
		Manage_Camera.CAMERAS.WALKING)
func _after_walking() -> void:
	pass
func _on_previously_walking() -> void:
	Manage_Walking.ref.change_state(Manage_Walking.STATES.NONE)
		
func _check_battle() -> bool:
	return true
func _before_battle() -> void:
	Manage_MenuBehavior.ref.hide_if_needed()
	Manage_Camera.ref.switch(
		Manage_Camera.CAMERAS.BATTLE)
func _after_battle() -> void:
	Manage_BattleScene.ref.switch()
func _on_previously_battle() -> void:
	Manage_Battle.ref.change_state(Manage_Battle.STATES.NONE)
