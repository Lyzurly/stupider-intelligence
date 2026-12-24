@abstract class_name Cinematic_DramaSubtitlePan extends Cinematic

const _DEFAULT_LENGTH: float = 12.
const _MENU_LENGTH_FACTOR: float = 2.
const _BEGINNING_OF_END_DESCALAR: float = .45
const _BLACKOUT_START_DESCALAR: float = .3

const _SUBTITLE_OFFSET_OFFSET: float = 400
const _SUBTITLE_FADE_IN_SPEED: float = 2.

var _overall_length: float = _DEFAULT_LENGTH
var _menu_length_offset : float = 0.
var _beginning_of_end_length: float = _DEFAULT_LENGTH * .45
var _beginning_of_end_time: float
var _blackout_start_time: float

@onready var _canvas_layer: CanvasLayer = %Cinematic_CanvasLayer
@onready var _timer_overall_length: Timer = %Timer_OverallLength
@onready var _timer_beginning_of_end: Timer = %Timer_BeginningOfEnd
@onready var _timer_blackout_start: Timer = %Timer_BlackoutStart
@onready var _subtitle_top: Label = %Label_Subtitle_Top
@onready var _subtitle_bottom: Label = %Label_Subtitle_Bottom

@abstract func _my_length() -> float
@abstract func _my_top_subtitle_text() -> String
@abstract func _my_bottom_subtitle_text() -> String
@abstract func _next_cinematic() -> Manage_Cinematics.CINEMATICS
@abstract func _on_cinematic_instance_end() -> void
@abstract func _ready_instance() -> void

var _queued:bool = false
var _skipping_allowed: bool = true
var _in_menu:bool = false

func _ready() -> void:
	_ready_skip()
	_ready_connections()
	_ready_subtitles()
	_ready_timers()
	_ready_instance()
	_ready_if_queued()

func _ready_if_queued() -> void:
	if _queued:
		_start()
	
func _ready_skip() -> void:
	if _is_in_menu():
		return
	if Manage_Cinematics.ref.get_skip_desirability():
		_on_skip_confirmed()

func _ready_connections() -> void:
	_timer_overall_length.timeout.connect(_on_length_timeout)
	_timer_beginning_of_end.timeout.connect(_on_beginning_of_end_timeout)
	_timer_blackout_start.timeout.connect(_on_blackout_start_timeout)
	
	Manage_Input.ref.skip_begun.connect(_on_skip_begun)
	Manage_Input.ref.skip_confirmed.connect(_on_skip_confirmed)
	Manage_Input.ref.skip_cancelled.connect(_on_skip_cancelled)
	

func _ready_subtitles() -> void:
	_subtitle_top.visible = not _is_in_menu()
	_subtitle_bottom.visible = not _is_in_menu()
	_subtitle_top.modulate.a = 0.
	_subtitle_bottom.modulate.a = 0.
	
func _ready_timers(init:bool=true) -> void:
	if not init:
		_timer_overall_length.stop()
		_timer_beginning_of_end.stop()
		_timer_blackout_start.stop()
		return
	
		
	if _my_length() < 0:
		if _in_menu:
			_menu_length_offset = _DEFAULT_LENGTH * _MENU_LENGTH_FACTOR
		_overall_length = _DEFAULT_LENGTH + _menu_length_offset
	else:
		if _in_menu:
			_menu_length_offset = _my_length() * _MENU_LENGTH_FACTOR
		_overall_length = _my_length() + _menu_length_offset
	
	_beginning_of_end_length = _overall_length * _BEGINNING_OF_END_DESCALAR
	_beginning_of_end_time = _overall_length - _beginning_of_end_length
	
	var blackout_start_length = _overall_length * _BLACKOUT_START_DESCALAR
	_blackout_start_time = _overall_length - blackout_start_length
	
func _on_skip_begun() -> void:
	print("Skip begun during ", self)
	Manage_Input.ref.show_skip_info(
		Manage_Cinematics.ref.get_skip_label())
	Manage_Cinematics.ref.get_skip_label(
		).visible = true

func _on_skip_confirmed() -> void:
	print("Skip confirmed during ", self)
	var _blackout_skip_timer: Timer = Timer.new()
	_blackout_skip_timer.timeout.connect(
		_on_blackout_skip_timeout)
	_blackout_skip_timer.one_shot = true
	add_child(_blackout_skip_timer)
	Manage_Cinematics.ref.ultimate_blackout(true)
	_blackout_skip_timer.start(
		Manage_Cinematics.ref.get_blackout_speed()
		)

func _on_skip_cancelled() -> void:
	print("Skip cancelled during ", self)
	Manage_Cinematics.ref.get_skip_label(
		).visible = false
	
func _on_blackout_skip_timeout() -> void:
	_stop(true)

func start_when_ready(allow_skipping:bool=true) -> void:
	_skipping_allowed = allow_skipping
	_queued = true

func start_in_menu_when_ready() -> void:
	_skipping_allowed = false
	_in_menu = true
	_queued = true
	
func _is_in_menu() -> bool:
	return _in_menu

func _start() -> void:
	if _skipping_allowed:
		if Manage_Cinematics.ref.get_skip_desirability():
			return
	Camera_Cinematic.ref.dramatic_pan(false)
	if _in_menu:
		pass
		#if Manage_Menu_Cinematics.ref.get_previous() == Manage_Cinematics.CINEMATICS.NONE:
		#	Log.pr("Instant blackout happening coz last cinematic was none") 
		#	Manage_Cinematics.ref.instant_blackout(false)
		#else:
		#	Manage_Cinematics.ref.ultimate_blackout(false,_MENU_LENGTH_FACTOR + 1.)
	else:
		Manage_Cinematics.ref.ultimate_blackout(false)
	_canvas_layer.visible = true
	_dramatic_subtitle_movement()
	_subtitle_visibility(true)
	Camera_Cinematic.ref.dramatic_pan(true,_overall_length + _menu_length_offset)
	_subtitle_top.text = _my_top_subtitle_text()
	_subtitle_bottom.text = _my_bottom_subtitle_text()
	_timer_overall_length.start(1)
	_timer_beginning_of_end.start(_beginning_of_end_time)
	_timer_blackout_start.start(_blackout_start_time)
	
func _subtitle_visibility(indeed:bool) -> void:
	var target_alpha: float = 1. if indeed else 0.
	var fade_speed: float = \
		_SUBTITLE_FADE_IN_SPEED if indeed else _beginning_of_end_length
	var tween_ease: Tween.EaseType = \
		 Tween.EaseType.EASE_OUT if indeed else Tween.EaseType.EASE_IN
	
	var tween: Tween = create_tween()
	tween.parallel().tween_property(
		_subtitle_top,
		"modulate:a",
		target_alpha,
		fade_speed
		).set_ease(tween_ease)
	tween.parallel().tween_property(
		_subtitle_bottom,
		"modulate:a",
		target_alpha,
		fade_speed
		).set_ease(tween_ease)
	
func _dramatic_subtitle_movement() -> void:
	var top_offset: float = _subtitle_top.offset_transform_position.x
	var bottom_offset: float = _subtitle_bottom.offset_transform_position.x
	
	var tween: Tween = create_tween()
	tween.parallel().tween_property(
		_subtitle_top,
		"offset_transform_position",
		Vector2(
			top_offset + _SUBTITLE_OFFSET_OFFSET,0.),
		_overall_length + _overall_length/3
		)
	tween.parallel().tween_property(
		_subtitle_bottom,
		"offset_transform_position",
		Vector2(
			bottom_offset + -_SUBTITLE_OFFSET_OFFSET,0.),
		_overall_length
		)


func _stop(is_skip:bool = false) -> void:
	print("A cinematic stopped!")
	_timer_overall_length.stop()
	_canvas_layer.visible = false
	Camera_Cinematic.ref.dramatic_pan(false)
	_overall_length = _DEFAULT_LENGTH
	
	if is_skip:
		_on_skip()
	else:
		_on_cinematic_end()
		
func _on_cinematic_end() -> void:
	var next: Manage_Cinematics.CINEMATICS = _next_cinematic()
	if next == Manage_Cinematics.CINEMATICS.NONE:
		if _is_in_menu():
			Manage_Menu_Cinematics.ref.switch(Manage_Cinematics.CINEMATICS.CINEMATIC_1)
		else:
			Manage_Overworld.ref.try_switch(Manage_Overworld.ref.OVERWORLDS.OW1)
	else:
		if _is_in_menu():
			Manage_Menu_Cinematics.ref.switch(next)
		else:
			Manage_Cinematics.ref.switch(next)

	_on_cinematic_instance_end()
	
func _on_skip() -> void:
	Manage_Overworld.ref.try_switch(
		Manage_Overworld.ref.OVERWORLDS.OW1)
	
func _on_length_timeout() -> void:
	if _overall_length > 0:
		_overall_length -= 1.
		_timer_overall_length.start(1)
	else:
		_stop()
		
func _on_beginning_of_end_timeout() -> void:
	_subtitle_visibility(false)

func _on_blackout_start_timeout() -> void:
	if _in_menu:
		#Manage_Cinematics.ref.ultimate_blackout(true,_MENU_LENGTH_FACTOR + 1.)
		pass
	else:
		Manage_Cinematics.ref.ultimate_blackout(true)
