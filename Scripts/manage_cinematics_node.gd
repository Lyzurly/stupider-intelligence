class_name Manage_Cinematics extends Manage_Level
static var ref: Manage_Cinematics
func _init() -> void:
	ref = self

const _BLACKOUT_FADE_SPEED: float = 4.

@onready var _label_skip: Label = %Label_Skip
@onready var _blackout_ultimate: TextureRect = %Blackout_Ultimate_TextureRect
	

enum CINEMATICS {
	NONE,
	CINEMATIC_1,CINEMATIC_2,CINEMATIC_3,CINEMATIC_4,CINEMATIC_5,
	}
var _current: CINEMATICS = CINEMATICS.NONE

var _skip_desired: bool = false
var _blacking_out: bool = false

var _data: Dictionary[CINEMATICS,Dictionary] = {
	CINEMATICS.NONE:{},
	CINEMATICS.CINEMATIC_1:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://bnt4tq6t4bjse"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://dsvi7knyt542x")
	},
	CINEMATICS.CINEMATIC_2:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://brhmirj3boin0"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://cnm5yt6strlkn")
	},
	CINEMATICS.CINEMATIC_3:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://bpo6svotutiqm"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://7wq1ynucwryt")
	},
	CINEMATICS.CINEMATIC_4:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://bcswdbeeh35ij"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://d1jwibgil1eeh")
	},
	CINEMATICS.CINEMATIC_5:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://coojjhi58ramq"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://c2ifkl0ktxr37")
	},
}

func _ready_instance() -> void:
	pass

func _my_type() -> LEVEL_TYPES:
	return LEVEL_TYPES.CINEMATIC

func switch(to:CINEMATICS) -> void:
	if get_current() == to:
		return
	set_current(to)
	_load_level(
		_data[to][LEVEL_CONTENT.SCENE],
		_data[to][LEVEL_CONTENT.ENVIRONMENT],
	)

func get_data() -> Dictionary[CINEMATICS,Dictionary]:
	return _data

func get_blackout_speed() -> float:
	return _BLACKOUT_FADE_SPEED
func is_blackedout() -> bool:
	return _blackout_ultimate.modulate.a > 0.
	
func instant_blackout(show_blackout:bool) -> void:
	_blackout_ultimate.modulate.a = 1. if show_blackout else 0.
	
func ultimate_blackout(indeed:bool,increase_speed_by_factor:float=1.) -> void:
	if _blacking_out:
		Log.pr("already blacking out, new",indeed,"request denied")
		
	Log.pr("blacking out ",indeed)
	print_stack()
	var target_alpha: float = 1. if indeed else 0.
	var tween_ease: Tween.EaseType = \
		 Tween.EaseType.EASE_OUT if indeed else Tween.EaseType.EASE_IN
	
	var tween: Tween = create_tween()
	
	if indeed:
		_blacking_out = true
	else:
		if not is_blackedout():
			_blackout_ultimate.modulate.a = 1.
		if not tween.finished.is_connected(_on_blackout_finished):
			tween.finished.connect(_on_blackout_finished,CONNECT_ONE_SHOT)
	
	var blackout_speed: float = _BLACKOUT_FADE_SPEED * increase_speed_by_factor
	Log.pr("Cinematic blackout speed:",blackout_speed)
	
	tween.tween_property(
		_blackout_ultimate,
		"modulate:a",
		target_alpha,
		blackout_speed
		).set_ease(tween_ease)

func _on_blackout_finished() -> void:
	_blacking_out = false

func get_skip_label() -> Label:
	return _label_skip
		
func get_current() -> CINEMATICS:
	return _current

func set_current(to:CINEMATICS) -> void:
	_current = to
	
func get_skip_desirability() -> bool:
	return _skip_desired
func set_skip_desirability() -> void:
	_skip_desired = true
func reset_skip_desirability() -> void:
	_skip_desired = false
	_label_skip.visible = false
