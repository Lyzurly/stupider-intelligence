class_name Manage_Transitions extends Node
static var ref: Manage_Transitions
func _init() -> void:
	ref = self
	
var _battle_ended:bool = false
var _won_or_lost_battle:Manage_Battle.STATES = \
	Manage_Battle.STATES.NONE

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	Manage_Battle.ref.battle_ended.connect(_on_battle_ended)

func _physics_process(_delta: float) -> void:
	if _battle_ended \
	and not _won_or_lost_battle \
	== Manage_Battle.STATES.NONE:
		_battle_ended = false
		_exit_battle(_won_or_lost_battle)
		_won_or_lost_battle = Manage_Battle.STATES.NONE
		
func set_won_or_lost(which:Manage_Battle.STATES) -> void:
	_won_or_lost_battle = which

func _exit_battle(won_or_lost:Manage_Battle.STATES) -> void:
	Manage_Abilities.ref.end_turn.emit()
	match won_or_lost:
		Manage_Battle.STATES.LOST:
			await get_tree().create_timer(10.).timeout
			get_tree().reload_current_scene()
		Manage_Battle.STATES.WON:
			await get_tree().create_timer(5.).timeout
			Manage_Walking.ref.change_to_previous()
	print("Manage Transition knows battle ended")


func _on_battle_ended() -> void:
	_battle_ended = true
	
