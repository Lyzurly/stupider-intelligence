@abstract class_name Placeable_MazeIcon extends Maze_Interactable
## Subclass of abstract [Maze_Interactable], which itself is a subclass of abstract [Maze_Object].

var _placeable: bool = true
var _is_pre_placed: bool = false
var _is_placed: bool = false
var _hover_ready:bool = false
var _interact_ready:bool = false

func _ready_subsubclass() -> void:
	_make_visible(false)

func is_hover_ready() -> bool:
	return _hover_ready
	
#TODO: Consider making these exclusive states? Hover too idk?
func is_interact_ready() -> bool:
	return _interact_ready
func is_placeable() -> bool:
	return _placeable
	
func is_pre_placed() -> bool:
	return _is_pre_placed
func is_placed() -> bool:
	return _is_placed 
	
func _on_subclass_hovered(indeed:bool) -> void:
	if not is_placed():
		return
	#Log.pr(indeed, ": Hovering placed interactable ",self)
	_on_instance_hovered(indeed)

func _on_subclass_interacted_with(indeed:bool) -> void:
	_on_instance_interacted_with(indeed)

func set_hover_readiness(indeed:bool) -> void:
	if indeed: _hover_ready = true
	else: _hover_ready = false
func _set_interact_readiness(indeed:bool) -> void:
	#Log.pr("Interact readiness of",self.name,"is",indeed,"!")
	if indeed: _interact_ready = true
	else: _interact_ready = false

func place_me(indeed:bool) -> void:
	if is_placed():
		return
	print("Place initiated on ",self)
	if not _placeable:
		print("Place abandoned; Not placeable")
		return
	assert(
		not is_placed(),
		"WHOA whoa why we able to place " + name + " if it IS placed lmao"
		)
	if indeed:
		print("Trying to place ",name,"...")
	else:
		print("Trying to UNPLACE ",name,"...")
	
	if not Manage_Cursor.ref.get_hovered_item():
		print("Place abandoned; no hovered thing to place it on is found!")
		return
	if not Manage_Action_Areas.ref.get_currently_hovered():
		print("Place abandoned; hovered Action Area to place it on is not found! It did find ",Manage_Cursor.ref.get_hovered_item()," though lol")
		return
	if Manage_Action_Areas.ref.get_currently_hovered(
	).get_placeable():
		print("Place abandoned; ",
		Manage_Action_Areas.ref.get_currently_hovered(
			).get_placeable(),
		" is already placed in this action area hahah")
		return
		
	#if not visible:
		#print("Place abandoned; Not visible")
		#return
	if is_pre_placed():
		if indeed: ## Action1
			print(name," is pre-placed; Placing!")
			
			_is_pre_placed = false
			_is_placed = true
			Manage_Action_Areas.ref.get_currently_hovered(
				).set_placeable(self)
			Manage_MazeActionIcons.ref.place_held_placeable(self,false)
			Manage_Cursor.ref.lock(false,get_as_node())
			Manage_Abilities.ref.get_current_manager().update_limit(-1)
			Manage_MazeActionIcons.ref.interactable_icon_on_stamp(self)
			set_hover_readiness(true)
			_set_interact_readiness(true)
		else: ## Action2
			print(name," is pre-placed; Un-Pre-Placing!")
			_is_pre_placed = false
			get_sprite().visible = false
			Manage_MazeActionIcons.ref.held_icons_visibility(true)
			Manage_Cursor.ref.lock(false,get_as_node())
			
	else: ## Neither placed not pre-placed
		if indeed:
			print(name," is not pre-placed; Pre-Placing!")
			_make_visible(true)
			Manage_Cursor.ref.lock(true,get_as_node())
			_is_pre_placed = true
			get_sprite().visible = true
			Manage_MazeActionIcons.ref.held_icons_visibility(false)
			Manage_MazeActionIcons.ref.interactable_icon_visibility(
				get_sprite(),true,.3,Vector2(1.3,1.3))
			#Manage_MazeActionIcons.ref.interactable_icon_visibility(
				#get_sprite(),false,.2)
		else: ## Try removing a placed arrow
			pass
			#Manage_Ability_ProgramPath.ref.remove_arrow()

func lock_currently_held_placeable(indeed:bool) -> void:
	#WARNING Hey lyz maybe don't handle hiding/showing here because the placeable will accidentally get hidden when rapidly clicked among interactable popouttery. Not saying it can't be fixed, but be ready to deal with that =p
	if indeed:
		_placeable = false
	else:
		_placeable = true
		
func _make_visible(indeed:bool) -> void:
	if indeed:
		var action_area: Action_Area = \
			Manage_Action_Areas.ref.get_currently_hovered()
		self.global_position = action_area.global_position
		visible = true
	else:
		self.global_position = Vector2(0.,-2000)
		visible = false
