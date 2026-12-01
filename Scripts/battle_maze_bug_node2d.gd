class_name Bug extends Node2D

@onready var _sprite: Sprite2D = %Bug_Sprite2D

var _is_hovered: bool = false

func _ready() -> void:
	print("Bug ",self.name," is at ",
	global_position," globally, and ",position," locally. It's sprite rectangle is ",_sprite.get_rect())
	
	
	Manage_Ability_FightBug.ref.log_bug(true,self)

func _physics_process(_delta: float) -> void:
	if _is_hovered:
		var mouse_pos: Vector2 = \
			get_local_mouse_position()
		if not _sprite.get_rect().has_point(mouse_pos):
			_is_hovered = false
			Manage_Ability_FightBug.ref.set_hovered_bug(false,self)
			print("Bug ",self.name," is no longer hovered!")

func get_sprite() -> Sprite2D:
	return _sprite
	
func set_as_hovered(indeed:bool) -> void:
	_is_hovered = indeed
