class_name StoryFlow_HUD extends CanvasLayer

@onready var _label_id: Label = %level_id_Label
@onready var _label_enviro: Label = %enviro_Label
@onready var _label_ow: Label = %ow_Label
@onready var _label_uw: Label = %uw_Label

func set_base_labels(
id:String,
enviro:String,
ow:String,
uw:String
) -> void:
	_label_id.text = id
	_label_enviro.text = enviro
	_label_ow.text = ow
	_label_uw.text = uw
