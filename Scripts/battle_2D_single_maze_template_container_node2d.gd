class_name Battle_Maze extends Node2D

@onready var _win_area: Area2D = %Win_Area2D

func _ready() -> void:
	pass
	#_ready_connections()
#
#func _ready_connections() -> void:
	#_win_area.body_entered.connect(_on_win_area_entered_by_a_body)
	#
#func _on_win_area_entered_by_a_body(body:PhysicsBody2D) -> void:
	#if body is ActionPawn:
		#var who_controls: Battle_Maze_Container.WHO_CONTROLS = \
			#body.get_who_controls_me()
			#
		#if who_controls == Battle_Maze_Container.WHO_CONTROLS.PLAYER:
			#Manage_Battle.ref.change_state(
				#Manage_Battle.STATES.WON)
		#else:
			#Manage_Battle.ref.change_state(
				#Manage_Battle.STATES.LOST)
			#
