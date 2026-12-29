@abstract class_name Cinematic extends Level

@abstract func start_in_menu_when_ready() -> void
@abstract func start_when_ready(allow_skipping:bool=true) -> void

func _ready_subclass() -> void:
	_ready_instance()
