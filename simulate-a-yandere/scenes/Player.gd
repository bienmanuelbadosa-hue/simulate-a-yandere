extends CharacterBody3D


const WALK_SPEED = 2.0
const RUN_SPEED = 5.0
const TURN_SPEED = 10.0
const MOUSE_SENS = 0.003

@onready var camera_pivot: Node3D = $CameraPivot
@onready var model: Node3D = $Model

func _ready() -> void:
	# Hide the cursor and lock it to the window
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera_pivot.rotation.y -= event.relative.x * MOUSE_SENS
		camera_pivot.rotation.x -= event.relative.y * MOUSE_SENS
		# Stop the camera from flipping over
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-60), deg_to_rad(40))

	# Esc frees the mouse
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	 
	var speed = WALK_SPEED
	if Input.is_action_pressed("run"):
		speed = RUN_SPEED
	
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	# Move relative to where the camera is facing
	var direction := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, camera_pivot.rotation.y)

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	# Turn the model toward where we're walking
	if direction != Vector3.ZERO:
		var target_angle = atan2(-direction.x, -direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_angle, TURN_SPEED * delta)

	move_and_slide()
