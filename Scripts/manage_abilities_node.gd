class_name Manage_Abilities extends Node
static var ref: Manage_Abilities
func _init() -> void:
	ref = self

signal ability_chosen(which:ABILITIES,of:Manage_Party.CLASSES)

@warning_ignore_start("unused_signal")
signal ability_ended(which:ABILITIES)
signal end_turn()
@warning_ignore_restore("unused_signal")

var _current_manager: Manage_Ability = null
var _current: ABILITIES = ABILITIES.NONE
enum ABILITIES { ## Abilities party members can use
	NONE,
	Navigate,
	Auto_Navigate,
	#Brute_Force_Solver,
	#A_Star_Solver,
	Fight_Bug,
	Program_Path,
	Optimize,
	Weaken_Bug,
	Reveal_Path
	}

var _current_class: Manage_Party.CLASSES = \
	Manage_Party.CLASSES.NONE
	
var _current_limit: float = -1.
var _last_limit_label: Label

func _ready() -> void:
	_ready_connections()
	
func _ready_connections() -> void:
	ability_ended.connect(_on_ability_ended)

func get_current() -> ABILITIES:
	return _current
func _set_current_by_enum(to: ABILITIES) -> void:
	_current = to
	
func get_current_manager() -> Manage_Ability:
	return _current_manager
func set_current_manager(to:Manage_Ability) -> void:
	Log.pr("Current manager is ",to)
	_current_manager = to
	
func _on_ability_chosen(
to_abil: ABILITIES,
of_class: Manage_Party.CLASSES
) -> void:
	ability_chosen.emit(to_abil,of_class)

func set_current_class(to:Manage_Party.CLASSES) -> void:
	_current_class = to
func get_current_class() -> Manage_Party.CLASSES:
	return _current_class
	
func on_ability_executed(
to_name:String
) -> void:
	_set_current_by_string(to_name)
	_on_ability_chosen(get_current(),get_current_class())
	
func get_current_limit() -> float:
	return _current_limit
func set_current_limit(to:float) -> void:
	if _current_limit <= 0.1:
		_current_limit = 0
	else:
		_current_limit = to
		
	_last_limit_label.text = "%1.0f" % _current_limit

func _set_current_by_string(to: String) -> void:
	var abil_enum_index: int
	
	if to == "_":
		abil_enum_index = 0
	else:
		abil_enum_index = ABILITIES[to]
		
	var abil_enum_entry: ABILITIES = \
		abil_enum_index as ABILITIES
	_set_current_by_enum(abil_enum_entry)
	
func update_execution_ui(
ability_limit_count:Label,
ability_limit_text:Label) -> void:
	_last_limit_label = ability_limit_count
	
	var attacker_class: Manage_Party.CLASSES = \
		Manage_Party.ref.get_party_data_content(
			Manage_BattleParty.ref.get_current_attacker(),
			Manage_Party.PARTY_CONTENT.CLASS)
	
	var count: int = \
		Manage_Party.ref.get_class_ability_data_content(
			attacker_class,
			_current,
			Manage_Party.ABILITY_CONTENT.LIMIT
		)
	_current_limit = float(count)
	
	var count_string: String = \
		str(count) if _current_limit > 0 else ""
	
	var text: String = \
			Manage_Party.ref.get_class_ability_data_content(
			attacker_class,
			_current,
			Manage_Party.ABILITY_CONTENT.TEXT)
	
	ability_limit_count.text = count_string
	ability_limit_text.text = text
	

func _on_ability_ended(which:ABILITIES) -> void:
	_update_fatigue(which)
	print("ABIL ENDED ",ABILITIES.find_key(which))
	
	_current = ABILITIES.NONE
	_current_class = Manage_Party.CLASSES.NONE
	_current_limit = -1
	_last_limit_label = null
	
	Battle_Menu.ref.on_current_attacker_finished()

func _update_fatigue(due_to:ABILITIES) -> void:
	var attacker_class: Manage_Party.CLASSES = \
	Manage_Party.ref.get_party_data_content(
		Manage_BattleParty.ref.get_current_attacker(),
		Manage_Party.PARTY_CONTENT.CLASS)
		
	var by: float = \
	Manage_Party.ref.get_class_ability_data_content(
		attacker_class,
		due_to,
		Manage_Party.ABILITY_CONTENT.FATIGUE
	)
	
	if is_instance_valid(
	Battle_Maze_Container_Player.ref):
		var fatigue_node: Battle_Fatigue = \
			Battle_Maze_Container_Player.ref.get_my_fatigue_node()
		if not fatigue_node:
			return
		fatigue_node.update_fatigue(by)
