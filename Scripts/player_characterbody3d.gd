class_name Player extends CharacterBody3D
static var ref: Player
func _init() -> void:
	ref = self
	
@onready var _mesh_container: Player_MeshContainer = %Player_MeshContainer

@onready var _mesh: Node3D

@onready var _detect_area: Area3D = %Detect_Area3D

const SPEED = 12

var _movement_locked: bool = false

func _ready() -> void:
	_ready_mesh()
	_ready_connections()

func _ready_mesh() -> void:
	_mesh = _mesh_container.get_player_mesh()

func _ready_connections() -> void:
	_detect_area.area_entered.connect(
		_on_area_entered)

func lock_movement(indeed:bool) -> void:
	_movement_locked = indeed

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if _movement_locked:
		velocity = Vector3.ZERO
		return

	var input_dir: Vector2 = Input.get_vector("Left", "Right", "Forward", "Backward")
	Manage_Input.ref.walk(input_dir)
	var managed_input_dir: Vector2 = Manage_Input.ref.get_managed_walking_input_dir()
	
	var direction: Vector3 = (transform.basis * Vector3(managed_input_dir.x, 0, managed_input_dir.y)).normalized()
	
	_mesh_container.global_rotation.y = transform.basis.get_euler().y
	
	if direction:
		
		var diagonal: bool = false
		var dir_to_face: float
		if direction.is_equal_approx(
		Vector3(0,0,-1)):
			dir_to_face = -90.
		elif direction.is_equal_approx(
		Vector3(0,0,1)):
			dir_to_face = 90.
		elif direction.is_equal_approx(
		Vector3(-1,0,0)):
			dir_to_face = 0.
		elif direction.is_equal_approx(
		Vector3(1,0,0)):
			dir_to_face = -180.
		elif direction.x < 0 \
		and direction.z < 0:
			diagonal = true
			dir_to_face = -45.
		elif direction.x > 0 \
		and direction.z > 0:
			diagonal = true
			dir_to_face = 135.
		elif direction.x > 0 \
		and direction.z < 0:
			diagonal = true
			dir_to_face = -135.
		elif direction.x < 0 \
		and direction.z > 0:
			diagonal = true
			dir_to_face = 45.
		
		var speed_scalar: float = \
			1.0 \
				if is_equal_approx(direction.z,0) \
				else \
			1.0 + abs(direction.z)/2
		
		if diagonal:
			speed_scalar = 1.0 + abs(direction.z)/4
		
		Camera_Walking.ref.lower_lerp_speed()
		velocity.x = direction.x * SPEED * speed_scalar
		velocity.z = direction.z * SPEED * speed_scalar
		
		#_mesh.global_rotation.y = \
			#lerp(
				#_mesh.global_rotation.y,
				#deg_to_rad(dir_to_face),
				#Camera_Walking.ref.get_low_lerp_speed())
		_mesh.global_rotation.y = \
			lerp(
				_mesh.global_rotation.y,
				deg_to_rad(dir_to_face),
				Camera_Walking.ref.get_default_lerp_speed())
		#print("\nVEL: ",velocity,"\nDIR: ",direction,"\nVEL-L: ",velocity.length(),"\n")
		#print("\n",direction,"\n",dir_to_face,"\n")
			
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
	if velocity == Vector3.ZERO:
		Camera_Walking.ref.reset_lerp_speed()
	
	

	move_and_slide()

func _on_area_entered(area:Area3D) -> void:
	if area is OW_Underworld \
	and Manage_Events.ref.is_event_completed(
	Manage_Events.EVENTS.OW1_TALKED_TO_MANAGER):
		Manage_Battle.ref.change_state(
			Manage_Battle.STATES.INTRO)
		#Manage_Underworld.ref.try_switch(
			#Manage_Underworld.ref.UNDERWORLDS.OW1_UW1)
		
