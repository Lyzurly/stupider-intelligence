extends AreaGate

func _my_unlocking_event() -> Manage_Events.EVENTS:
	return Manage_Events.EVENTS.OW1_TALKED_TO_MANAGER

func _on_instance_event_completed():
	_unlock_gate()
