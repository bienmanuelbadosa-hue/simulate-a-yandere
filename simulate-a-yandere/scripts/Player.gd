extends CharacterBody3D

const WALK_SPEED = 2.0
const RUN_SPEED = 5.0
const CROUCH_SPEED = 1.0
const TURN_SPEED = 10.0
const MOUSE_SENS = 0.003
const STAND_HEIGHT = 1.7
const CROUCH_HEIGHT = 1.0

var is_crouching := false
var is_suspicious := false

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var model: Node3D = $Model
@onready var hitbox: CollisionShape3D = $CollisionShape3D
@onready var ceiling_check: ShapeCast3D = $CeilingCheck

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera_pivot.rotation.y -= event.relative.x * MOUSE_SENS
		camera_pivot.rotation.x -= event.relative.y * MOUSE_SENS
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-60), deg_to_rad(40))

	if event.is_action_pressed("ui_cancel") && Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Scroll zoom, kept between 1 and 5
	if event.is_action_pressed("zoom_in"):
		spring_arm.spring_length = max(spring_arm.spring_length - 0.25, 1.0)
	if event.is_action_pressed("zoom_out"):
		spring_arm.spring_length = min(spring_arm.spring_length + 0.25, 2.0)

func set_crouch(crouch: bool) -> void:
	is_crouching = crouch
	var height = CROUCH_HEIGHT if crouch else STAND_HEIGHT
	hitbox.shape.height = height
	hitbox.position.y = height / 2  # keeps the feet on the floor
	model.scale.y = height / STAND_HEIGHT  # squishes mesh and nose together
	camera_pivot.position.y = height - 0.2

func _physics_process(delta: float) -> void:
	#TEMPORARY
	if Input.is_action_just_pressed("temp_toggle") && is_suspicious:
		is_suspicious = false
		print("Just another day")
	elif Input.is_action_just_pressed("temp_toggle"):
		is_suspicious = true
		print("TF ARE YOU DOING!!")
	
	if Input.is_action_just_pressed("crouch"):
		if not is_crouching:
			set_crouch(true)
		else:
			ceiling_check.force_shapecast_update()  # check right now
			if not ceiling_check.is_colliding():    # nothing above her
				set_crouch(false)
	if not is_on_floor():
		velocity += get_gravity() * delta

	var speed = WALK_SPEED
	if is_crouching:
		speed = CROUCH_SPEED
	elif Input.is_action_pressed("run"):
		speed = RUN_SPEED

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, camera_pivot.rotation.y)

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	if direction != Vector3.ZERO:
		var target_angle = atan2(-direction.x, -direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_angle, TURN_SPEED * delta)

	move_and_slide()
