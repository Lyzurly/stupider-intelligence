class_name AbilitiesContainer extends PanelContainer

var _current_state: STATES = STATES.NONE
enum STATES {
	NONE,
	CHOOSE,
	EXECUTE,
}

@onready var _char_name_label: Label = %CharName_Label

@onready var _end_turn_button: Button = %EndTurn_Button

@onready var _execute_ability_container: MarginContainer = %ExecuteAbility_MarginContainer
@onready var _ability_list_container: MarginContainer = %AbilityList_MarginContainer

@onready var _abil_1_button: Button = %Abil_1_Button
@onready var _abil_2_button: Button = %Abil_2_Button
@onready var _abil_3_button: Button = %Abil_3_Button
@onready var _abil_4_button: Button = %Abil_4_Button

@onready var _ability_limit_count: Label = %AbilityLimitCount_Label
@onready var _ability_limit_text: Label = %AbilityLimitText_Label

var _last_ability_button: Button

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	_end_turn_button.pressed.connect(
		_on_end_turn_pressed)
	
	_abil_1_button.pressed.connect(
		_on_abil_1_pressed.bind(
			_abil_1_button)
			)
	_abil_2_button.pressed.connect(
		_on_abil_2_pressed.bind(
			_abil_2_button)
			)
	_abil_3_button.pressed.connect(
		_on_abil_3_pressed.bind(
			_abil_3_button)
			)
	_abil_4_button.pressed.connect(
		_on_abil_4_pressed.bind(
			_abil_4_button)
			)

func change_state(to:STATES) -> void:
	_current_state = to
	match _current_state:
		STATES.NONE:
			_on_none()
		STATES.CHOOSE:
			_on_choose()
		STATES.EXECUTE:
			_on_execute()

func _on_none() -> void:
	_show_abilities_list(false)
	_show_execute_ability_container(false)
	
func _on_choose() -> void:
	Battle_Menu.ref.prepare_next_player_attacker()
	_show_abilities_list(true)
	_show_execute_ability_container(false)
	
func _on_execute() -> void:
	var ability_button_text: String = \
		_last_ability_button.text
	if not ability_button_text:
		return
	print("Pressed ",ability_button_text)
	var enumified_abil_name: String = \
		_last_ability_button.text.replace(" ","_")
	Manage_Abilities.ref.on_ability_executed(
		enumified_abil_name)
		
	
	var current_ability: Manage_Abilities.ABILITIES = \
		Manage_Abilities.ref.get_current()
		
	if current_ability == Manage_Abilities.ABILITIES.NONE:
		return
	else:
		Manage_Abilities.ref.update_execution_ui(
			_ability_limit_count,_ability_limit_text)
		_show_abilities_list(false)
		_show_execute_ability_container(true)
		
	
func _show_abilities_list(indeed:bool) -> void:
	_ability_list_container.visible = indeed

func _show_execute_ability_container(indeed:bool) -> void:
	_execute_ability_container.visible = indeed
	
func clear_current_attacker_abilities() -> void:
	_abil_1_button.text = ""
	_abil_2_button.text = ""
	_abil_3_button.text = ""
	_abil_4_button.text = ""
	

func update_current_attacker_name(to:String) -> void:
	print("Next attacker name should be ",to)
	_char_name_label.text = to
	
func update_current_attacker_class(
to:Manage_Party.CLASSES
) -> void:
	print("Next attacker class should be ",
	Manage_Party.CLASSES.find_key(to))
	var ability_array: Array[Manage_Abilities.ABILITIES] = []
	var ability_dictionary: Dictionary = \
		Manage_Party.ref.get_class_data_content(
			to,
			Manage_Party.CLASS_CONTENT.ABILITY_LIST)
	
	for ability: Manage_Abilities.ABILITIES in ability_dictionary:
		ability_array.append(ability)
	
	var ability_count: int = ability_array.size()
	
	for count in ability_count:
		var ability_enum_string: String = \
			Manage_Abilities.ABILITIES.find_key(ability_array[count])
		var ability_name_string: String = \
			ability_enum_string.replace("_"," ")
		
		#push_error("HEY LYZ good job also can u make sure the ones that arent abilitizing are disabled tbh u shuold rewrite this whole for loop luv ya")
		if count == 0:
			_abil_1_button.text = ability_name_string
		elif count == 1:
			_abil_2_button.text = ability_name_string
		elif count == 2:
			_abil_3_button.text = ability_name_string
		elif count == 3:
			_abil_4_button.text = ability_name_string

func _on_abil_pressed(button:Button) -> void:
	_last_ability_button = button
	change_state(STATES.EXECUTE)
	
	
func _on_abil_1_pressed(button:Button) -> void:
	if button:
		_on_abil_pressed(button)
func _on_abil_2_pressed(button:Button) -> void:
	if button:
		_on_abil_pressed(button)
func _on_abil_3_pressed(button:Button) -> void:
	if button:
		_on_abil_pressed(button)
func _on_abil_4_pressed(button:Button) -> void:
	if button:
		_on_abil_pressed(button)

#func _physics_process(_delta: float) -> void:
	#if Manage_MazeActionIcons.ref.get_held_placeable():
		#if Manage_MazeActionIcons.ref.get_held_placeable(
		#).is_pre_placed():
			#if not _end_turn_button.disabled:
				#_end_turn_button.disabled = true
			#return
		#else:
			#if _end_turn_button.disabled:
				#_end_turn_button.disabled = false
			
func _on_end_turn_pressed() -> void:
	#if Manage_MazeActionIcons.ref.get_held_placeable():
		#if Manage_MazeActionIcons.ref.get_held_placeable(
		#).is_pre_placed():
			#return
	Manage_Abilities.ref.end_turn.emit()
