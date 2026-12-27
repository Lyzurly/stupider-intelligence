class_name Interactable_PopoutList extends MarginContainer

@onready var _vbox: VBoxContainer = %PopoutList_VBoxContainer
var _items: Array[Interactable_PopoutItem] = []

func get_list() -> Array[Interactable_PopoutItem]:
	return _items

func get_my_popout() -> Interactable_Popout:
	return get_owner()

func add_to_list(what:Interactable_PopoutItem) -> void:
	assert(
		not _items.has(what),
		"Huh weird coz " + what.name + " shouldn't be tryna go in its list twice")
	_items.append(what)
	_vbox.add_child(what)
