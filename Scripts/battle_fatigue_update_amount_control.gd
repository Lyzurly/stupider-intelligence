class_name Battle_Fatigue_UpdateAmount extends Control

@onready var _update_label: Label = %FatigueUpdate_Label
@onready var _update_animation_player: AnimationPlayer = %FatigueUpdate_AnimationPlayer

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	_update_animation_player.animation_finished.connect(_on_animation_finished)

func update_amount(to:float) -> void:
	var sign_string: String = \
		"-" if to < 0 else "+"
	var num_abs: float = \
		abs(to)
	var final_string: String = \
		sign_string + "%1.0f" % num_abs
	_update_label.text = final_string

	_update_animation_player.play("update")

func _on_animation_finished(anim_name:String) -> void:
	if anim_name == "update":
		queue_free()
		Log.pr("Fatigue update animation queue freed")
