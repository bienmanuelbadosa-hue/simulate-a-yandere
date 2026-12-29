extends CharacterBody3D

const WALK_SPEED = 1.5
const TURN_SPEED = 8.0
const ALERT_TURN_SPEED = 16.0
const WAIT_TIME = 3.0

@export var route: Node3D  # drag Route node here in the Inspector

@onready var agent: NavigationAgent3D = $NavigationAgent3D
@onready var model: Node3D = $Model
@onready var sight_ray: RayCast3D = $SightRay
@onready var alert: Label3D = $Alert
@onready var alert_sound: AudioStreamPlayer3D = $AlertSound
@onready var player: Node3D = get_tree().get_first_node_in_group("player")

var current_stop := 0
var wait_left := 0.0
var is_ready := false
var suspicion_number := 0
var is_alerted := false
var last_seen_position := Vector3.ZERO

const VIEW_DISTANCE = 8.0
const VIEW_ANGLE = 45.0  # to each side

func _ready() -> void:
	# Give the navigation map one frame to load
	await get_tree().physics_frame
	go_to_stop()
	is_ready = true

func go_to_stop() -> void:
	agent.target_position = route.get_child(current_stop).global_position

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Stand still unless we're walking
	velocity.x = 0
	velocity.z = 0

	if is_ready && not is_alerted:
		if wait_left > 0:
			# Waiting at a stop
			wait_left -= delta
			if wait_left <= 0:
				# Pick the next stop, looping back to the first
				current_stop = (current_stop + 1) % route.get_child_count()
				go_to_stop()
		elif agent.is_navigation_finished():
			# Just arrived
			wait_left = WAIT_TIME
		else:
			walk(delta)
	elif is_alerted: 
		var direction = last_seen_position - model.global_position
		var target_angle = atan2(-direction.x, -direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_angle, ALERT_TURN_SPEED * delta)
	move_and_slide()

func walk(delta: float) -> void:
	var direction := agent.get_next_path_position() - global_position
	direction.y = 0
	direction = direction.normalized()

	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED

	var target_angle := atan2(-direction.x, -direction.z)
	model.rotation.y = lerp_angle(model.rotation.y, target_angle, TURN_SPEED * delta)


func _on_vision_timer_timeout() -> void:
	if can_see_player() && player.is_suspicious == true:
		last_seen_position = player.global_position  # remember where player was
		suspicion_number = clamp(suspicion_number + 10, 0, 100)
	else:
		suspicion_number = clamp(suspicion_number - 10, 0, 100)
	
	if suspicion_number >= 100:
		alert.text = "!"
		alert.visible = true
		if not is_alerted:
			is_alerted = true
			alert_sound.playing = true
	elif suspicion_number > 0:
		alert.text = "?"
		alert.visible = true
	else:
		alert.visible = false
		is_alerted = false

func can_see_player() -> bool:
	var target: Vector3 = player.get_node("CollisionShape3D").global_position

	# 1. Close enough
	if global_position.distance_to(player.global_position) > VIEW_DISTANCE:
		return false

	# 2. In front of me
	var forward := -model.global_basis.z
	var to_player := player.global_position - global_position
	to_player.y = 0
	if rad_to_deg(forward.angle_to(to_player)) > VIEW_ANGLE:
		return false

	# 3. Nothing in the way
	sight_ray.target_position = sight_ray.to_local(target)  # aim at the player
	sight_ray.force_raycast_update()                        # check right now
	return sight_ray.is_colliding() and sight_ray.get_collider() == player
	
