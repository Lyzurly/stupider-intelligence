class_name Manage_Party extends Node
static var ref: Manage_Party
func _init() -> void:
	ref = self

@warning_ignore_start("unused_signal")
signal randomize_party
@warning_ignore_restore("unused_signal")

const _RANDOM_NAMES_LIST: Array[String] = [
	"Jane","John","Bilal","Kelly","Yorsena","Falerin","Piloo","Zkeh","Qwi","Nova","Jess","Gonyus","Aieu","Blonik","Beebik","Tom","Tina","Demarius","Kiara","Shonda","Shane","Terrance","Tia","Tyler","Cecilia","Johnson","Simpson","Carver","Palak","Thakkar","Casey","Sam","Grant","Bella","J. Watson","K. Sanders","Joanne","Harry","Victoria","Renee","Paula","Jeff","Yoshida","Mario","Luigi","Robin","Robyn","R. Stefans","Stefano","Julianna","Juliano","Juan","Ymir","Mohammed","Abram","Stacey","Ron","Ron A.","Billie","Carpenter","Josh","Sylvia","Elizabeth","Gertrude","Kayla","Pippy","Maddie","Susie","Jeanette","Mark","Jake","Nathan","B. Hilton","Freepal Istine"
	]
var _random_names_list: Array[String] = []
func get_random_character_name() -> String:
	print("Shuffling names in list \n",_random_names_list,"\n...")
	_random_names_list.shuffle()
	print("Fetching random name from \n",_random_names_list,"\n...")
	var charname: String = _random_names_list.pop_front()
	return charname
	
enum CHARACTERS {
	NONE,
	CHARACTER1,
	CHARACTER2,
	CHARACTER3,
	CHARACTER4
	}

enum CLASSES {
	NONE,
	Legend,
	#Project_Manager,
	Automation_Dev,
	Backend_Dev,
	Frontend_Dev,
	Full_Stack_Dev,
	#Quality_Assurer,
	}

enum CLASS_CONTENT { ## Content
	ABILITY_LIST, ## Dictionary
	}
	
enum PARTY_CONTENT { ## Content
	ORDER, ## int
	ATTACKED_THIS_ROUND, ## bool
	ALIVE, ## bool
	IN_PARTY, ## bool
	NAME, ## String
	CLASS, ## CLASSES
	}

enum ABILITY_CONTENT { ## Content
	LIMIT, ## float
	FATIGUE, ## float
	TEXT, ## String
	}

const _CLASS_DATA: Dictionary[CLASSES,Dictionary] = {
	CLASSES.Legend: {
		CLASS_CONTENT.ABILITY_LIST: {
			Manage_Abilities.ABILITIES.Navigate:{
				ABILITY_CONTENT.LIMIT: 9999.,
				ABILITY_CONTENT.FATIGUE: -10.,
				ABILITY_CONTENT.TEXT: "meters remaining"},
			Manage_Abilities.ABILITIES.Fight_Bug:{
				ABILITY_CONTENT.LIMIT: 9999.,
				ABILITY_CONTENT.FATIGUE: -10.,
				ABILITY_CONTENT.TEXT: "attack points left"},
		},
	},
	#CLASSES.Project_Manager: {
		#CLASS_CONTENT.ABILITY_LIST: {
			#Manage_Abilities.ABILITIES.Optimize:{
				#ABILITY_CONTENT.LIMIT: 3,
				#ABILITY_CONTENT.TEXT: "extra boosts to all abilities!"},
			#Manage_Abilities.ABILITIES.Reveal_Path:{
				#ABILITY_CONTENT.LIMIT: 1,
				#ABILITY_CONTENT.TEXT: "section revealed!"},
		#},
	#},
	CLASSES.Automation_Dev: {
		CLASS_CONTENT.ABILITY_LIST: {
			Manage_Abilities.ABILITIES.Program_Path:{
				ABILITY_CONTENT.LIMIT: 6.,
				ABILITY_CONTENT.FATIGUE: 30.,
				ABILITY_CONTENT.TEXT: "arrows remaining"},
			Manage_Abilities.ABILITIES.Auto_Navigate:{
				ABILITY_CONTENT.LIMIT: -1.,
				ABILITY_CONTENT.FATIGUE: 50.,
				ABILITY_CONTENT.TEXT: "Navigating..."},
		},
	},
	CLASSES.Backend_Dev: {
		CLASS_CONTENT.ABILITY_LIST: {
			Manage_Abilities.ABILITIES.Program_Path:{
				ABILITY_CONTENT.LIMIT: 4,
				ABILITY_CONTENT.FATIGUE: 30.,
				ABILITY_CONTENT.TEXT: "arrows remaining"},
			Manage_Abilities.ABILITIES.Fight_Bug:{
				ABILITY_CONTENT.LIMIT: 1,
				ABILITY_CONTENT.FATIGUE: 100.,
				ABILITY_CONTENT.TEXT: "attack point let"},
		},
	},
	CLASSES.Frontend_Dev: {
		CLASS_CONTENT.ABILITY_LIST: {
			Manage_Abilities.ABILITIES.Navigate:{
				ABILITY_CONTENT.LIMIT: 8,
				ABILITY_CONTENT.FATIGUE: 50.,
				ABILITY_CONTENT.TEXT: "meters remaining"
			},
			Manage_Abilities.ABILITIES.Fight_Bug:{
				ABILITY_CONTENT.LIMIT: 1,
				ABILITY_CONTENT.FATIGUE: 100.,
				ABILITY_CONTENT.TEXT: "attack point left"},
		},
	},
	CLASSES.Full_Stack_Dev: {
		CLASS_CONTENT.ABILITY_LIST: {
			Manage_Abilities.ABILITIES.Program_Path:{
				ABILITY_CONTENT.LIMIT: 2,
				ABILITY_CONTENT.FATIGUE: 30.,
				ABILITY_CONTENT.TEXT: "arrows remaining"},
			Manage_Abilities.ABILITIES.Navigate:{
				ABILITY_CONTENT.LIMIT: 5,
				ABILITY_CONTENT.FATIGUE: 50.,
				ABILITY_CONTENT.TEXT: "meters remaining"
				},
			Manage_Abilities.ABILITIES.Auto_Navigate:{
				ABILITY_CONTENT.LIMIT: -1,
				ABILITY_CONTENT.FATIGUE: 50.,
				ABILITY_CONTENT.TEXT: "Navigating..."},
			Manage_Abilities.ABILITIES.Fight_Bug:{
				ABILITY_CONTENT.LIMIT: 1,
				ABILITY_CONTENT.FATIGUE: 100.,
				ABILITY_CONTENT.TEXT: "attack point left"},
		},
	},
	#CLASSES.Quality_Assurer: {
		#CLASS_CONTENT.ABILITY_LIST: {
			#Manage_Abilities.ABILITIES.Optimize:{
				#ABILITY_CONTENT.LIMIT: 3,
				#ABILITY_CONTENT.TEXT: "extra boosts to all abilities!"},
			#Manage_Abilities.ABILITIES.Weaken_Bug:{
				#ABILITY_CONTENT.LIMIT: 1,
				#ABILITY_CONTENT.TEXT: "weaken remaining"},
		#},
	#},
	}

var _party_data: Dictionary[CHARACTERS,Dictionary] = {
	CHARACTERS.CHARACTER1:{
		PARTY_CONTENT.ORDER: 1,
		PARTY_CONTENT.ATTACKED_THIS_ROUND: false,
		PARTY_CONTENT.ALIVE: true,
		PARTY_CONTENT.IN_PARTY: true,
		PARTY_CONTENT.NAME: "",
		PARTY_CONTENT.CLASS: CLASSES.Automation_Dev,
	},
	CHARACTERS.CHARACTER2:{
		PARTY_CONTENT.ORDER: 2,
		PARTY_CONTENT.ATTACKED_THIS_ROUND: false,
		PARTY_CONTENT.ALIVE: true,
		PARTY_CONTENT.IN_PARTY: false,
		PARTY_CONTENT.NAME: "",
		PARTY_CONTENT.CLASS: CLASSES.NONE,
	},
	CHARACTERS.CHARACTER3:{
		PARTY_CONTENT.ORDER: 3,
		PARTY_CONTENT.ATTACKED_THIS_ROUND: false,
		PARTY_CONTENT.ALIVE: true,
		PARTY_CONTENT.IN_PARTY: false,
		PARTY_CONTENT.NAME: "",
		PARTY_CONTENT.CLASS: CLASSES.NONE,
	},
	CHARACTERS.CHARACTER4:{
		PARTY_CONTENT.ORDER: 4,
		PARTY_CONTENT.ATTACKED_THIS_ROUND: false,
		PARTY_CONTENT.ALIVE: true,
		PARTY_CONTENT.IN_PARTY: false,
		PARTY_CONTENT.NAME: "",
		PARTY_CONTENT.CLASS: CLASSES.NONE,
	},
}

var _include_debug_classes: bool = false ## e.g. Legend
const _DEBUG_CLASS_COUNT: int = 1

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	randomize_party.connect(_on_randomize_party)

func _on_randomize_party() -> void:
	print("Refilling random names list...")
	_random_names_list.clear()
	_random_names_list.append_array(_RANDOM_NAMES_LIST)

func has_debug_classes() -> bool:
	return _include_debug_classes
func include_debug_classes() -> void:
	_include_debug_classes = true

func get_partymember_content_by_order(
order:int, ## 1,2,3 or 5
what:PARTY_CONTENT
) -> Variant:
	var content: Variant
	var member_dictionary: Dictionary
	var party_data: Dictionary[CHARACTERS,Dictionary] = \
		ref.get_party_data()
		
	for character in party_data.keys():
		var charorder: int = \
			party_data[character][
			PARTY_CONTENT.ORDER]
			
		if not charorder == order:
			continue
		
		member_dictionary = party_data[character]
	
	content = \
		member_dictionary[what]
		
	return content
	
func get_class_data_content(
which:CLASSES,
what:CLASS_CONTENT,
) -> Variant:
	return _CLASS_DATA[which][what]
	
func get_party_data() -> Dictionary[CHARACTERS,Dictionary]:
	return _party_data

func set_party_data_content(
who:CHARACTERS,
what:PARTY_CONTENT,
to:Variant) -> void:
	assert(
		not who == CHARACTERS.NONE,
		"Whoa lyz u tried setting party data on a NOTHING CHARACTER lmao"
		)
	_party_data[who][what] = to
	_check_if_attacking_needs_reset()

func get_party_data_content(
who:CHARACTERS,
what:PARTY_CONTENT,
) -> Variant:
	return _party_data[who][what]
	

#func set_character_ability_data_content(
#who:CHARACTERS,
#what:ABILITY_CONTENT,
#to:Variant) -> void:
	#pass
#
#func get_character_ability_data_content(
#who:CHARACTERS,
#what:ABILITY_CONTENT,
#) -> Variant:
	#pass

func get_class_ability_data_content(
which_class:CLASSES,
which_ability:Manage_Abilities.ABILITIES,
what_content:ABILITY_CONTENT,
) -> Variant:
	return _CLASS_DATA[which_class
						][CLASS_CONTENT.ABILITY_LIST
						][which_ability
						][what_content]
 
func get_class_from_int(from:int) -> CLASSES:
	var from_true_class_int: int = -1
	
	if has_debug_classes():
		from_true_class_int = from
	else:
		from_true_class_int = from + _DEBUG_CLASS_COUNT
		
	var class_to_return: CLASSES = \
		CLASSES.NONE
	match from_true_class_int:
		#1: class_to_return = CLASSES.Project_Manager
		#2: class_to_return = CLASSES.Automation_Dev
		#3: class_to_return = CLASSES.Backend_Dev
		#4: class_to_return = CLASSES.Frontend_Dev
		#5: class_to_return = CLASSES.Full_Stack_Dev
		#6: class_to_return = CLASSES.Quality_Assurer
		1: class_to_return = CLASSES.Legend
		2: class_to_return = CLASSES.Automation_Dev
		3: class_to_return = CLASSES.Backend_Dev
		4: class_to_return = CLASSES.Frontend_Dev
		5: class_to_return = CLASSES.Full_Stack_Dev
	return class_to_return
	
func all_names_set() -> bool:
	var chosen: bool = true
	var chosen_names: Array[String] = []
	var party_data: Dictionary[CHARACTERS,Dictionary] = \
		ref.get_party_data()
	
	for character in party_data:
		var chosen_name: String = \
			party_data[character][
			PARTY_CONTENT.NAME] 
		chosen_names.append(chosen_name)
	
	for chosen_name in chosen_names:
		if chosen_name == "":
			print(chosen_names)
			return false
		
	
	return chosen
	

func all_classes_chosen() -> bool:
	var chosen: bool = true
	var chosen_classes: Array[CLASSES] = []
	var party_data: Dictionary[CHARACTERS,Dictionary] = \
		ref.get_party_data()
	
	for character in party_data:
		var chosen_class: CLASSES = \
			party_data[character][
			PARTY_CONTENT.CLASS] 
		chosen_classes.append(chosen_class)
	
	for chosen_class in chosen_classes:
		if chosen_class == CLASSES.NONE:
			print(chosen_classes)
			return false
	
	return chosen

func _check_if_attacking_needs_reset() -> void:
	var party_size: int = 0
	var has_attacked_count: int = 0
	for party_character: CHARACTERS in _party_data:
		var is_in_party: bool = \
			_party_data[
				party_character][PARTY_CONTENT.IN_PARTY]
		
		if is_in_party:
			party_size += 1
		else:
			continue
				
		var current_attacker_has_attacked: bool = \
			_party_data[
				party_character][PARTY_CONTENT.ATTACKED_THIS_ROUND]
		
		if current_attacker_has_attacked:
			has_attacked_count += 1
			
	if has_attacked_count >= party_size:
		for party_character: CHARACTERS in _party_data:
			var is_in_party: bool = \
				_party_data[
					party_character][PARTY_CONTENT.IN_PARTY]
			if not is_in_party:
				continue
			set_party_data_content(
				party_character,
				PARTY_CONTENT.ATTACKED_THIS_ROUND,
				false
				)
				
		print("Resetted all attackers this round!")
	
