@tool class_name Maze_Interactable_Animation extends Node2D

enum ANIMATIONS {
	hoverpulse
}

@export var _main_color: Color = Color("White")

@onready var _border1: Sprite2D = %Border1_Sprite2D
@onready var _border2: Sprite2D = %Border2_Sprite2D
@onready var _border3: Sprite2D = %Border3_Sprite2D

@onready var _animation_player: AnimationPlayer = %AnimationPlayer

var _tween_visibility: Tween

func _ready() -> void:
	_ready_colors()

func _ready_colors() -> void:
	var gradient2d: GradientTexture2D = \
		GradientTexture2D.new()
	var gradient_itself: Gradient = \
		Gradient.new()
	gradient2d.gradient = gradient_itself
	
	var main_hex: String = _main_color.to_html()
	var main_hex_alpha: String = \
		main_hex.left(6) + "00"
	var main_color_alpha: Color = \
		Color(main_hex_alpha)
	
	gradient2d.gradient.set_color(0,main_color_alpha)
	gradient2d.gradient.set_color(1,_main_color)
	
	#gradient2d.gradient.set_offset(0,.8)
	#gradient2d.gradient.set_offset(1,1.)
	#
	#gradient2d.width = 48
	#gradient2d.height = 48
	#
	#gradient2d.fill = GradientTexture2D.FILL_SQUARE
	#gradient2d.fill_from = Vector2(.5,.5)
	#gradient2d.fill_to = Vector2(1.,0.)
	
	_border1.texture = gradient2d
	_border2.texture = gradient2d
	_border3.texture = gradient2d
	
func play_animation(
indeed:bool,
which:ANIMATIONS
) -> void:
	var animation_name: String = \
		ANIMATIONS.find_key(which)
	if indeed:
		print("prepping animation ",animation_name,"...")
		if _animation_player.is_playing():
			return
		print("playing animation ",animation_name,"!")
		_animation_player.play(animation_name)
	else:
		print("ending animation ",animation_name,"...")
		if not _animation_player.is_playing():
			return
		if _tween_visibility:
			_tween_visibility.kill()
		_tween_visibility = create_tween()
		_tween_visibility.tween_property(
			self,"modulate:a",0.,.4)
		_tween_visibility.finished.connect(
			_on_tween_visibility_finished.bind(false))

func _visibility_tween(showing:bool) -> void:
	var modulate_val: float = 1. if showing else 0.
	var speed_val: float = .07 if showing else .34
	if _tween_visibility:
		_tween_visibility.kill()
	_tween_visibility = create_tween()
	_tween_visibility.tween_property(
		self,"modulate:a",
		modulate_val,speed_val)
	_tween_visibility.finished.connect(
		_on_tween_visibility_finished.bind(showing))
		
func _on_tween_visibility_finished(showing:bool) -> void:
	if not showing:
		_animation_player.stop()
		print("bug hover animation is ended!")
