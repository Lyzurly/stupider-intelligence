class_name Manage_Abilities extends Node
static var ref: Manage_Abilities
func _init() -> void:
	ref = self

signal ability_chosen(which:ABILITIES)

signal ability_usage_begun(which:ABILITIES)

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

func get_current() -> ABILITIES:
	return _current
func set_current_by_enum(to: ABILITIES) -> void:
	_current = to
	ability_chosen.emit(_current)

func set_current_by_string(to: String) -> void:
	var abil_enum_index: int = \
		ABILITIES[to]
	var abil_enum_entry: ABILITIES = \
		abil_enum_index as ABILITIES
	set_current_by_enum(abil_enum_entry)
	
func update_execution_ui(
ability_limit_count:Label,
ability_limit_text:Label) -> void:
	var attacker_class: Manage_Party.CLASSES = \
		Manage_Party.ref.get_party_data_content(
			Manage_BattleParty.ref.get_current_attacker(),
			Manage_Party.PARTY_CONTENT.CLASS)
			
	var count: String = \
		str(
			Manage_Party.ref.get_class_ability_data_content(
			attacker_class,
			_current,
			Manage_Party.ABILITY_CONTENT.LIMIT)
			)
	var text: String = \
			Manage_Party.ref.get_class_ability_data_content(
			attacker_class,
			_current,
			Manage_Party.ABILITY_CONTENT.TEXT)
	
	ability_limit_count.text = count
	ability_limit_text.text = text
	
