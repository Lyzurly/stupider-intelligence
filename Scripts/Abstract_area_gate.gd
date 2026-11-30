@abstract class_name AreaGate extends Node3D

#@onready var _gate: StaticBody3D = %Gate_StaticBody3D

@abstract func _my_unlocking_event() -> Manage_Events.EVENTS
@abstract func _on_instance_event_completed()

func _ready() -> void:
	Manage_Events.ref.any_event_completed.connect(_on_any_event_completed)

func _on_any_event_completed(which: Manage_Events.EVENTS) -> void:
	if which == _my_unlocking_event():
		_on_instance_event_completed()

func _unlock_gate() -> void:
	queue_free()
