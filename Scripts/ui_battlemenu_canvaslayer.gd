class_name Battle_Menu extends CanvasLayer
static var ref: Battle_Menu
func _init() -> void:
	ref = self
	
#signal next_player_attacker_ready(
	#attacker_name:String,
	#attacker_class: Manage_Party.CLASSES)

@onready var _menu_timer: Timer = %BattleMenu_Timer

@onready var _intro_text_container: MarginContainer = %IntroText_MenuBox_MarginContainer
@onready var _gameplay_menu_container: MarginContainer = %GameplayMenu_MarginContainer
@onready var _opponent_menu_container: MarginContainer = %OpponentMenu_MarginContainer
@onready var _win_container: MarginContainer = %Win_Container
@onready var _lose_container: MarginContainer = %Lose_Container
@onready var _ai_chat_container: MarginContainer = %AI_Chat_MarginContainer
@onready var _ai_output_label: Label = %AI_Output_Label
@onready var _ai_intro_container: MarginContainer = %AI_Intro_MarginContainer

@onready var _abilities_container: AbilitiesContainer = %Abilities_PanelContainer

var _last_known_state: Manage_Battle.STATES = Manage_Battle.STATES.NONE	

func _ready() -> void:
	print("BattleMenu CanvasLayer created")
	_ready_visibilities()
	_ready_connections()

func _ready_connections() -> void:
	_menu_timer.timeout.connect(_on_menu_timer_timeout)
	
func _ready_visibilities() -> void:
	_on_any()

func show_menu(
to_show:Manage_Battle.STATES,
#to_hide:Manage_Battle.STATES
) -> void:
	_on_any()
	_last_known_state = to_show
	match to_show:
		Manage_Battle.STATES.INTRO:
			_on_intro()
		Manage_Battle.STATES.GAMEPLAY:
			_on_gameplay()
		Manage_Battle.STATES.WON:
			_on_won()
		Manage_Battle.STATES.LOST:
			_on_lost()
			
func _on_menu_timer_timeout() -> void:
	print("MENU TIMER TIMEOUT")
	_menu_timer.stop()
	if _last_known_state == Manage_Battle.STATES.NONE:
		push_error("Wait um why is the last known state none lmfao")
		
	match _last_known_state:
		Manage_Battle.STATES.INTRO:
			_after_intro()
		Manage_Battle.STATES.GAMEPLAY:
			_after_gameplay()
		Manage_Battle.STATES.WON:
			_after_won()
		Manage_Battle.STATES.LOST:
			_after_lost()

func _after_intro() -> void:
	Manage_Battle.ref.change_state(Manage_Battle.STATES.GAMEPLAY)
	
func _after_gameplay() -> void:
	pass
	
func _after_won() -> void:
	pass
	
func _after_lost() -> void:
	pass
#TODO #TODO #TODO
# Consider refactoring these names because they confuse me into thinking they are states but rly they are menustuff		
func _on_any() -> void:
	_on_intro(false)
	_on_gameplay(false)
	_on_won(false)
	_on_lost(false)
	
func _handle_ui_visibility_if_needed(
ui_array:Array[Control],
do_show:bool
) -> void:
	for ui_object in ui_array:
		if not ui_object:
			continue
		ui_object.visible = do_show

func _on_intro(do_show:bool = true) -> void:
	var ui_array: Array[Control] = [
		_intro_text_container
	]
	_handle_ui_visibility_if_needed(ui_array,do_show)
	
	if not do_show:
		return
		
	if _menu_timer:
		_menu_timer.start(3)

func _on_gameplay(do_show:bool = true) -> void:
	var ui_array: Array[Control] = [
		_gameplay_menu_container,_opponent_menu_container
	]
	
	if do_show:
		_abilities_container.change_state(AbilitiesContainer.STATES.CHOOSE)
	_handle_ui_visibility_if_needed(ui_array,do_show)

func _on_won(do_show:bool = true) -> void:
	var ui_array: Array[Control] = [
		_win_container
	]
	_handle_ui_visibility_if_needed(ui_array,do_show)
	
	if not do_show:
		return
		
func ai_chat_begins(says:String) -> void:
	_ai_chat_container.visible = true
	_ai_intro_container.visible = false
	_ai_output_label.text = "Let's try going " + says + "..."

func _on_lost(do_show:bool = true) -> void:
	var ui_array: Array[Control] = [
		_lose_container
	]
	_handle_ui_visibility_if_needed(ui_array,do_show)
	
	if not do_show:
		return
		
	print("you lost")
	print_stack()
		
func on_current_attacker_finished() -> void:
	if not Manage_Battle.ref.is_state(
	Manage_Battle.STATES.GAMEPLAY):
		return
	Manage_Party.ref.set_party_data_content(
		Manage_BattleParty.ref.get_current_attacker(),
		Manage_Party.PARTY_CONTENT.ATTACKED_THIS_ROUND,
		true
		)

	Manage_BattleParty.ref.set_current_attacker(
		Manage_Party.CHARACTERS.NONE)
		
	_abilities_container.clear_current_attacker_abilities()
	
	if not Manage_Battle.ref.is_state(Manage_Battle.STATES.GAMEPLAY):
			return
	
	prepare_next_player_attacker()
	
	_abilities_container.change_state(AbilitiesContainer.STATES.CHOOSE)

func prepare_next_player_attacker() -> void:
	var next_attacker_name: String
	var next_attacker_class: Manage_Party.CLASSES = \
		Manage_Party.CLASSES.NONE
	
	var party_data: Dictionary[Manage_Party.CHARACTERS,Dictionary] = \
		Manage_Party.ref.get_party_data()
	
	const INF_ORDER: int = 999999999999999999
	var next_attacker_order: int = INF_ORDER
	var next_attacker: Manage_Party.CHARACTERS = \
		Manage_BattleParty.ref.get_current_attacker() 
	
	if next_attacker == Manage_Party.CHARACTERS.NONE:
		for party_character: Manage_Party.CHARACTERS \
		in party_data:
			var current_attacker_is_in_party: bool = \
				party_data[party_character][
				Manage_Party.PARTY_CONTENT.IN_PARTY]
			if not current_attacker_is_in_party:
				continue
			var current_attacker_order: int = \
				party_data[party_character][
				Manage_Party.PARTY_CONTENT.ORDER]
			var current_attacker_has_attacked: bool = \
				party_data[party_character][
				Manage_Party.PARTY_CONTENT.ATTACKED_THIS_ROUND]
			var current_attacker_is_alive: bool = \
				party_data[party_character][
				Manage_Party.PARTY_CONTENT.ALIVE]
			if current_attacker_order < next_attacker_order \
			and not current_attacker_has_attacked \
			and current_attacker_is_alive:
				next_attacker_order = current_attacker_order
			else:
				continue
				
			next_attacker = party_character
		
		if not next_attacker:
			#next_attacker
			pass
			#WARNING: What is this lmao i forgot to finish this but... everthing works so?? trash this condition?
		
		next_attacker_name = \
			party_data[next_attacker][
			Manage_Party.PARTY_CONTENT.NAME]
		next_attacker_class = \
			party_data[next_attacker][
			Manage_Party.PARTY_CONTENT.CLASS]
			
		print("Considering setting CURRENT attacker to next attacker: ",
				Manage_Party.CHARACTERS.find_key(next_attacker))
		Manage_BattleParty.ref.set_current_attacker(next_attacker)
		Battle_PlayerTeam.ref.set_current_attacker(
			next_attacker,next_attacker_order)
		
		Manage_Abilities.ref.set_current_class(
			next_attacker_class)
		_abilities_container.update_current_attacker_name(next_attacker_name)
		_abilities_container.update_current_attacker_class(next_attacker_class)
		
		assert(not next_attacker_order == INF_ORDER,
		"Uh oh you didn't find the order of the next attacker, is everyone dead lmao?")
	
		assert(not next_attacker == Manage_Party.CHARACTERS.NONE,
		"Oh dearie me, you didn't find a next attacker at all, is everyone dead lmao?")
		
		#push_error("UM hey lyz everything is fine, BUT why does uncommenting the code below this mess up all of the gameplay menu loadins? Just comment the breakpoint in and check it out luv u")
		#breakpoint
		
		
		#next_player_attacker_ready.emit(
			#next_attacker_name,next_attacker_class)
		
