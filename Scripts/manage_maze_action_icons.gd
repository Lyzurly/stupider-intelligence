class_name Manage_MazeActionIcons extends Node
static var ref: Manage_MazeActionIcons
func _init() -> void:
	ref = self
	
enum HOLDABLE_ICONS {
	NONE,
	CROSSHAIR,
	BOX,
}

const _HELD_ICONS_SCENE: PackedScene = preload("uid://dlyvnc7rg30j8")

@onready var _held_icons: Maze_HeldIcons
	
var _icon_crosshair: Holdable_Icon
var _icon_box_sprite: Holdable_Icon

var _current_placeable_icon: Placeable_MazeIcon = null
var _current_held_icons_pos: Vector2 = Vector2.ZERO
var _tween_an_icon: Tween
var _tween_stamped_icon: Tween

var _a_relevant_ability_is_active:bool = false

func _ready() -> void:
	_ready_connections()

func create_held_icons() -> void:
	if _held_icons:
		_held_icons.queue_free()
	_held_icons = _HELD_ICONS_SCENE.instantiate()
	add_child(_held_icons)
	_icon_crosshair = _held_icons.get_icon(HOLDABLE_ICONS.CROSSHAIR)
	_icon_box_sprite = _held_icons.get_icon(HOLDABLE_ICONS.BOX)

func _ready_connections() -> void:
	Manage_Action_Areas.ref.action_area_hovered.connect(_on_action_area_hovered)
	Manage_Abilities.ref.end_turn.connect(_on_end_turn)

func _on_action_area_hovered(which:Action_Area) -> void:
	if not get_held_placeable():
		return
	if not get_held_placeable().is_placed():
		if _held_icons.visible:
			return
		else:
			pass
			#held_icons_visibility(true,which)
		return
	if get_held_placeable().is_hover_ready():
		return
	if which.get_placeable():
		held_icons_visibility(false,which)
		return
	get_held_placeable().set_hover_readiness(true)
	
func get_held_placeable() -> Placeable_MazeIcon:
	return _current_placeable_icon
func _set_held_placeable(to:Placeable_MazeIcon) -> void:
	_current_placeable_icon = to

func place_held_placeable(
which:Placeable_MazeIcon,
indeed:bool,
) -> void:
	if not get_held_placeable() == which:
		Log.pr("Held placeable",get_held_placeable().name,"ain't what u tryna place, which is",which.name,)
		return
	get_held_placeable().place_me(indeed)
	if not indeed:
		_set_held_placeable(null)
	
func _physics_process(_delta: float) -> void:
	_physics_process_handle_icon_stamper()

func _physics_process_handle_icon_stamper() -> void:
	#if not _held_icons:
		#return
	if Manage_Action_Areas.ref.get_currently_hovered():
		if Manage_Action_Areas.ref.get_currently_hovered(
		).get_placeable():
			if Manage_Action_Areas.ref.get_currently_hovered(
			).get_placeable().is_placed():
				held_icons_visibility(false)
				return

	var holdable_icons_to_show: Array[HOLDABLE_ICONS] = []
	var holdable_icons_to_hide: Array[HOLDABLE_ICONS] = []
	holdable_icons_to_hide.append_array(HOLDABLE_ICONS.values())
	holdable_icons_to_hide.erase(HOLDABLE_ICONS.NONE)
	#var interactable_icons_to_handle: Array[Node2D] = []
	var is_placed: bool = false
	var is_pre_placed: bool = false
	var current_ability: Manage_Abilities.ABILITIES = \
		Manage_Abilities.ref.get_current()
	
	match current_ability:
		Manage_Abilities.ABILITIES.Program_Path:
			_a_relevant_ability_is_active = true
			if not get_held_placeable():
				var arrow: Programmed_Arrow = \
					Manage_Ability_ProgramPath.ref.give_player_an_arrow()
				_set_held_placeable(arrow)
				Log.pr("We gotta new arrow ", arrow)
			holdable_icons_to_show.append_array([
				HOLDABLE_ICONS.BOX,
				HOLDABLE_ICONS.CROSSHAIR,
			])
			is_placed = \
				Manage_Ability_ProgramPath.ref.get_current_arrow().is_placed()
			is_pre_placed = \
				Manage_Ability_ProgramPath.ref.get_current_arrow().is_pre_placed()
				
		Manage_Abilities.ABILITIES.Fight_Bug:
			_a_relevant_ability_is_active = true
			holdable_icons_to_show.append_array([
				HOLDABLE_ICONS.CROSSHAIR,
			])
			is_placed = \
				not Manage_Ability_FightBug.ref.is_doing()
		_:
			_a_relevant_ability_is_active = false
			held_icons_visibility(false)
			return
			
	if is_placed or is_pre_placed:
		return
	var action_area: Action_Area = \
		Manage_Action_Areas.ref.get_currently_hovered()
	if not action_area:
		return
	if Manage_Cursor.ref.is_hover_state(
	Manage_Cursor.HOVERING.ACTION_AREA_TILE):
		for icon_to_show in holdable_icons_to_show:
			holdable_icons_to_hide.erase(icon_to_show)
		for icon_to_hide in holdable_icons_to_hide:
			holdable_icon_visibility(icon_to_hide,false,.04)
		var new_pos: Vector2 = \
			action_area.global_position
		if new_pos == _current_held_icons_pos:
			for icon_to_hide in holdable_icons_to_hide:
				#print("stamper is hiding ",HOLDABLE_ICONS.find_key(icon_to_hide))
				holdable_icon_visibility(icon_to_hide,false)
		else:
			for icon_to_show in holdable_icons_to_show:
				#print("stamper is showing
				#",HOLDABLE_ICONS.find_key(icon_to_show))
				holdable_icon_visibility(icon_to_show,true)
			_current_held_icons_pos = new_pos
			_held_icons.global_position = _current_held_icons_pos
		
	else:
		held_icons_visibility(false,action_area)

func held_icons_visibility(indeed:bool,in_action_area:Action_Area=null) -> void:
	if indeed \
	and not _held_icons.visible:
		var action_area: Action_Area = in_action_area
		if not action_area:
			if not Manage_Action_Areas.ref.get_currently_hovered():
				return
			action_area = Manage_Action_Areas.ref.get_currently_hovered()
			_held_icons.visible = false
			return
		var action_area_parent: Node2D = \
			action_area.get_parent()
		if not _held_icons.get_parent() == action_area_parent:
			_held_icons.reparent(action_area_parent)
		print("Showing held icons")
		_held_icons.visible = true
		#print("\nwe see held icons at ",_held_icons.global_position)
		#print("associated action area is at ",action_area.global_position)
	elif _held_icons:
		if not indeed \
		and _held_icons.visible:
			#if _held_icons.get_parent() == action_area_parent:
				#_held_icons.reparent(self)
			Log.pr("Hiding held icons. Stack:")
			print_stack()
			Log.pr("End stack")
			_held_icons.visible = false

func get_holdable_icon(which:HOLDABLE_ICONS) -> Holdable_Icon:
	match which:
		HOLDABLE_ICONS.CROSSHAIR:
			return _icon_crosshair
		HOLDABLE_ICONS.BOX:
			return _icon_box_sprite
		_:
			return null

func zoom_hover(
zoom_in:bool,
on:CanvasItem,
) -> void:
	var action_area: Action_Area = Manage_Action_Areas.ref.get_currently_hovered()
	held_icons_visibility(false if zoom_in else true,action_area)
	on.modulate = \
		Color(18.892, 18.892, 18.892, 1.0) if zoom_in else Color(1.0, 1.0, 1.0, 1.0)
	on.scale = \
		Vector2(1.3,1.3) if zoom_in else Vector2(1.,1.)

func holdable_icon_visibility(
which_icon:HOLDABLE_ICONS,
indeed:bool,
hide_speed:float = .6,
scale_to:Vector2 = Vector2(1.2,1.2),
) -> void:
	if which_icon == HOLDABLE_ICONS.NONE:
		return
	#print("visibility now ",indeed," for ",HOLDABLE_ICONS.find_key(which_icon))
	var actual_icon: Holdable_Icon = \
		get_holdable_icon(which_icon)
	if not actual_icon:
		return
	var idle_animation_player: AnimationPlayer = actual_icon.get_animation_player()
	var idle_animation_name: String = actual_icon.get_idle_animation_name()
	_handle_icon_animation_players(indeed,idle_animation_player,idle_animation_name)
	if indeed and actual_icon.is_indeed_visible():
		#print("trying to show ",actual_icon.name," but it already visible apparently; bailing")
		return
	elif not indeed and not actual_icon.is_indeed_visible():
		#print("trying to hide ",actual_icon.name," but it already hidden apparently; bailing")
		return
	print("trying to make visibility ",indeed," on holdable icon ",HOLDABLE_ICONS.find_key(which_icon))
	_icon_visibility(
		actual_icon,
		indeed,
		hide_speed,
		scale_to
	)

func interactable_icon_visibility(
which_icon:Node2D,
indeed:bool,
hide_speed:float=.6,
scale_to:Vector2=Vector2(1.3,1.3),
idle_animation_player:AnimationPlayer=null,
idle_animation_name:String="",
) -> void:
	_handle_icon_animation_players(indeed,idle_animation_player,idle_animation_name)
	_icon_visibility(
		which_icon,
		indeed,
		hide_speed,
		scale_to
	)
	
func _handle_icon_animation_players(
indeed:bool,
idle_animation_player:AnimationPlayer,
idle_animation_name:String,
) -> void:
	if idle_animation_player:
		if idle_animation_player.is_playing():
			print("Animating ",idle_animation_name," ",indeed," on ",idle_animation_player.get_parent().name)
			idle_animation_player.stop()
		if indeed and not idle_animation_player.is_playing():
			idle_animation_player.play(idle_animation_name)

func _icon_visibility(
which_icon:Node2D,
indeed:bool,
hide_speed:float,
scale_to:Vector2,
) -> void:
	if _tween_an_icon and _tween_an_icon.is_running():
		return
	## If show, kill current tween and immediately show; optionally stop/play animation.
	if indeed:
		print("Icon visibility changing on ",which_icon.name," with a scale of ",scale_to," and a visibility of ",indeed,)
		if _tween_an_icon:
			_tween_an_icon.kill()
		which_icon.set_scale(scale_to)
		if which_icon is Holdable_Icon:
			if which_icon == _icon_box_sprite:
				_icon_box_sprite.modulate.a = 1.
			which_icon.set_visibility(true)
		else: ## Hide it immediately instead of keeping hovered
			_icon_visibility(
				which_icon,
				false,
				hide_speed,
				scale_to
			)
	else:
		if _tween_an_icon and not _tween_an_icon.is_running \
		and is_equal_approx(which_icon.scale.x,1.) \
		and is_equal_approx(which_icon.scale.y,1.):
			return
		#if which_icon == _icon_box_sprite \
		#and is_equal_approx(_icon_box_sprite.modulate.a,0.):
			#return
		print("Icon visibility changing on ",which_icon," with a visibility of ",indeed,"\n\tSTACK TRACE:")
		print_stack()
		print("\n")
		if _tween_an_icon:
			_tween_an_icon.kill()
		_tween_an_icon = create_tween()
		#if not indeed and not is_equal_approx(_icon_box_sprite.modulate.a,0.):
			#print("I swear the box with a visibility of ",
			#_icon_box_sprite.modulate.a," is getting hidden at a speed of ",hide_speed," omg")
			#_tween_an_icon.parallel().tween_property(_icon_box_sprite,"modulate:a",0.,.45
				#).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			#_icon_box_sprite.set_visibility(false)
		_tween_an_icon.parallel().tween_property(which_icon,"scale",Vector2(1.,1.),hide_speed
			).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
		if which_icon is Holdable_Icon:
			if which_icon == _icon_box_sprite \
			and not which_icon.get_animation_player().is_playing():
				_icon_box_sprite.modulate.a = 0.
			which_icon.set_visibility(false)

func interactable_icon_on_stamp(which_icon:CanvasItem) -> void:
	print("STAMPDEBUG; icon stamp begun")
	if not which_icon.visible:
		which_icon.visible = true
	which_icon.set_modulate(Color(18.892, 18.892, 18.892, 1.0))
	which_icon.set_scale(Vector2(.4,.4))
	#if _tween_stamped_icon:
		#print("STAMPDEBUG; KILLED A TWEEN ON ",which_icon)
		#_tween_stamped_icon.kill()
	_tween_stamped_icon = create_tween()
	_tween_stamped_icon.parallel().tween_property(which_icon,"modulate",Color(1.0, 1.0, 1.0, 1.0),.3
		).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	_tween_stamped_icon.parallel().tween_property(which_icon,"scale",Vector2(1.,1.),.6
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	
	held_icons_visibility(false)

func _on_end_turn() -> void:
	if get_held_placeable():
		Log.pr("I kill",get_held_placeable(),"and replace with",null)
		_set_held_placeable(null)
