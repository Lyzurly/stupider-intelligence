class_name Managers extends Node
static var ref: Managers
func _init() -> void:
	ref = self
	print("Managers initialized!")
	
signal managers_ready
	
func _ready() -> void:
	print("Managers ready!")
	managers_ready.emit()
