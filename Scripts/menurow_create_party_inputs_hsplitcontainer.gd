@abstract class_name MenuRow_CreateParty_Inputs extends Control

@abstract func _ready_instance() -> void

@abstract func _name1_textbox() -> LineEdit
@abstract func _name2_textbox() -> LineEdit

@abstract func _class1_dropdown() -> OptionButton
@abstract func _class2_dropdown() -> OptionButton

@abstract func _on_name1_changed(to:String) -> void
@abstract func _on_name2_changed(to:String) -> void

@abstract func _on_class1_chosen(id:int) -> void
@abstract func _on_class2_chosen(id:int) -> void

var _has_debug_classes:bool = false

func _ready() -> void:
	_ready_class_lists()
	_ready_connections()
	_ready_instance()

func _ready_connections() -> void:
	Manage_Party.ref.randomize_party.connect(_on_randomize_party)
	
	_name1_textbox().text_changed.connect(_on_name1_changed)
	_name1_textbox().text_changed.connect(_on_any_input_used)
	
	_name2_textbox().text_changed.connect(_on_name2_changed)
	_name2_textbox().text_changed.connect(_on_any_input_used)
	
	_class1_dropdown().item_selected.connect(_on_class1_chosen)
	_class1_dropdown().item_selected.connect(_on_any_input_used)
	
	_class2_dropdown().item_selected.connect(_on_class2_chosen)
	_class2_dropdown().item_selected.connect(_on_any_input_used)
	
func _ready_class_lists() -> void:
	if Manage_Party.ref.has_debug_classes():
		_has_debug_classes = true
		
	for class_string: String in \
	Manage_Party.CLASSES.keys():
		var string_to_add: String = class_string
		string_to_add = \
			string_to_add.replace("_"," ")
		
		if class_string == "NONE":
			string_to_add = "Choose class..."
		elif class_string == "Legend" \
		and not _has_debug_classes:
			continue
			
		_class1_dropdown().add_item(string_to_add)
		_class2_dropdown().add_item(string_to_add)
	
func _on_any_input_used(_doesnt_matter:Variant=666) -> void:
	Manage_MenuBehavior.ref.a_create_party_property_was_set.emit()

func _on_randomize_party() -> void:
	var name1 = Manage_Party.ref.get_random_character_name()
	var name2 = Manage_Party.ref.get_random_character_name()
	_name1_textbox().text = name1
	_name2_textbox().text = name2
	_on_name1_changed(name1)
	_on_name2_changed(name2)
	print("PARTY: Names are ",name1," and ",name2)
	
	var class_count: int = _class1_dropdown().item_count
	var class1: int = randi_range(1,class_count-1)
	var class2: int = randi_range(1,class_count-1)
	_class1_dropdown().select(class1)
	_class2_dropdown().select(class2)
	_on_class1_chosen(class1)
	_on_class2_chosen(class2)
	print("PARTY: Classes are ",Manage_Party.CLASSES.find_key(class1)," and ",Manage_Party.CLASSES.find_key(class2))

	_on_any_input_used()
