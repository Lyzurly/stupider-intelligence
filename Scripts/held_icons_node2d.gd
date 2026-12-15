class_name Maze_HeldIcons extends Node2D

@onready var _icon_crosshair: Holdable_Icon = %Icon_Crosshair
@onready var _icon_box_sprite: Holdable_Icon = %Icon_Box_Sprite

func get_icon(which:Manage_MazeActionIcons.HOLDABLE_ICONS) -> Node2D:
	match which:
		Manage_MazeActionIcons.HOLDABLE_ICONS.CROSSHAIR:
			return _icon_crosshair
		Manage_MazeActionIcons.HOLDABLE_ICONS.BOX:
			return _icon_box_sprite
		_:
			return null
		
		
