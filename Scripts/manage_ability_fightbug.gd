class_name Manage_Ability_FightBug extends Node
static var ref: Manage_Ability_FightBug
func _init() -> void:
	ref = self
	
var _hovered_bug: Bug

var _all_bugs: Array[Bug] = []

var _is_fighting: bool = false
var _mouse_pos: Vector2

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	Manage_Abilities.ref.ability_chosen.connect(_on_ability_chosen)

func _physics_process(_delta: float) -> void:
	if is_fighting():
		for bug:Bug in _all_bugs:
			if not bug:
				continue
			_mouse_pos = bug.get_local_mouse_position()
			#print(_mouse_pos_at_bug)
			if bug.get_sprite().get_rect().has_point(_mouse_pos):
				print("BUG FOUND")
				set_hovered_bug(true,bug)
				bug.set_as_hovered(true)
 
func log_bug(indeed:bool, which:Bug) -> void:
	if indeed:
		_all_bugs.append(which)
	else:
		_all_bugs.erase(which)

func set_hovered_bug(indeed:bool, to:Bug) -> void:
	if indeed:
		_hovered_bug = to
	else:
		if _hovered_bug == to:
			_hovered_bug = null
		else:
			push_error("Whoa how'd this bug get unset if it isn't real")

func is_hovering_a_bug() -> bool:
	return not _hovered_bug == null
	
func fight_bug() -> void:
	print("FIGHTING A BUG (",_hovered_bug,")")
	var hovered_bug: Bug = _hovered_bug
	set_hovered_bug(false,hovered_bug)
	log_bug(false,hovered_bug)
	hovered_bug.queue_free()
	Manage_Abilities.ref.set_current_limit(
		Manage_Abilities.ref.get_current_limit() - 1)
	
	if Manage_Abilities.ref.get_current_limit() \
	<= 0:
		print("Fighting complete!")
		change_state(false)
		Manage_Abilities.ref.ability_ended.emit(
			Manage_Abilities.ABILITIES.Fight_Bug)
	else:
		pass
			
func change_state(indeed_fighting:bool) -> void:
	_is_fighting = indeed_fighting
	if _is_fighting:
		_on_is_fighting()
	else:
		_on_is_not_fighting()

func is_fighting() -> bool:
	return _is_fighting	
func _on_ability_chosen(ability:Manage_Abilities.ABILITIES) -> void:
	if ability == Manage_Abilities.ABILITIES.Fight_Bug:
		change_state(true)

func _on_is_fighting() -> void:
	pass
	
func _on_is_not_fighting() -> void:
	pass

func _on_battle_ended() -> void:
	_reset_bugs_log()

func _reset_bugs_log() -> void:
	_all_bugs.clear()
