extends Cinematic_DramaSubtitlePan

@onready var _alarm_spotlight: SpotLight3D = %Alarm_SpotLight3D
@onready var _alarm_timer: Timer = %Alarm_Timer

const _ALARM_ON_LENGTH: float = 1.
const _ALARM_OFF_LENGTH: float = 1.4

var _alarm_on: bool = false

func _my_character_animation_event_triggers() -> Dictionary[Manage_Events.EVENTS,Dictionary]:
	return {}
	
func _ready_instance() -> void:
	_alarm_timer.timeout.connect(_on_alarm_timeout)
	_alarm_timer.start(_ALARM_ON_LENGTH)

func _my_length() -> float:
	return -1.

func _my_top_subtitle_text() -> String:
	return "And for a time,"
func _my_bottom_subtitle_text() -> String:
	return "the chatbots seemed harmless..."

func _next_cinematic() -> Manage_Cinematics.CINEMATICS:
	if _is_in_menu():
		return Manage_Cinematics.CINEMATICS.CINEMATIC_1
	else:
		return Manage_Cinematics.CINEMATICS.CINEMATIC_5

func _on_cinematic_instance_end() -> void:
	pass

		
func _on_alarm_timeout() -> void:
	if _alarm_on: #Alarm is off
		_alarm_spotlight.visible = false
		_alarm_timer.start(_ALARM_ON_LENGTH)
		_alarm_on = false
	else: #Alarm is on
		_alarm_spotlight.visible = true
		_alarm_timer.start(_ALARM_OFF_LENGTH)
		_alarm_on = true
