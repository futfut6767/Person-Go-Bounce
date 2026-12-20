class_name Player
extends RigidBody2D

const MOVE_FORCE := 600.0
const THROW_IMPULSE := 900.0
const JUMP_IMPULSE := 500.0

## Only the local player reads input; the others are bodies you can grab and throw.
@export var is_local_player := true
@export var display_name := "You"
@export var color := Color("f28c38")
@export var grab_range := 90.0
@export var hold_distance := 48.0

var facing := Vector2.RIGHT
var held_player: Player = null
var held_by: Player = null
var spawn_position := Vector2.ZERO

var _on_floor := false
var _respawn_requested := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var name_label: Label = $NameLabel


func _ready() -> void:
	add_to_group("players")
	spawn_position = global_position
	sprite.modulate = color
	name_label.text = display_name


func _physics_process(_delta: float) -> void:
	if not is_local_player or held_by != null:
		return

	var direction := Vector2.ZERO
	if Input.is_action_pressed("goLeft"):
		direction.x -= 1.0
	if Input.is_action_pressed("goRight"):
		direction.x += 1.0
	if Input.is_action_pressed("goForward"):
		direction.y -= 1.0
	if Input.is_action_pressed("goDown"):
		direction.y += 1.0

	if direction != Vector2.ZERO:
		direction = direction.normalized()
		facing = direction
		apply_central_force(direction * MOVE_FORCE)

	if Input.is_action_just_pressed("jumping") and _on_floor:
		apply_central_impulse(Vector2.UP * JUMP_IMPULSE)

	if Input.is_action_pressed("grab"):
		if held_player == null:
			_try_grab()
		if held_player != null:
			if is_instance_valid(held_player):
				held_player.global_position = global_position + facing * hold_distance
			else:
				held_player = null
	elif held_player != null:
		_release(true)


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if _respawn_requested:
		_respawn_requested = false
		state.transform = Transform2D(0.0, spawn_position)
		state.linear_velocity = Vector2.ZERO

	_on_floor = false
	for i in state.get_contact_count():
		if state.get_contact_local_normal(i).y < -0.5:
			_on_floor = true
			break


## Sends this player back to where it started. Call deferred from physics signals.
func respawn() -> void:
	if held_player != null:
		_release(false)
	if held_by != null:
		held_by._release(false)
	_respawn_requested = true


func _try_grab() -> void:
	var nearest: Player = null
	var nearest_dist := grab_range
	for node in get_tree().get_nodes_in_group("players"):
		var other := node as Player
		if other == null or other == self or other.held_by != null or other.held_player != null:
			continue
		var dist := global_position.distance_to(other.global_position)
		if dist <= nearest_dist:
			nearest = other
			nearest_dist = dist
	if nearest == null:
		return

	held_player = nearest
	held_player.held_by = self
	add_collision_exception_with(held_player)
	held_player.freeze_mode = RigidBody2D.FREEZE_MODE_KINEMATIC
	held_player.freeze = true


func _release(throw_it: bool) -> void:
	var target := held_player
	held_player = null
	if not is_instance_valid(target):
		return
	target.held_by = null
	target.freeze = false
	remove_collision_exception_with(target)
	target.linear_velocity = linear_velocity
	if throw_it:
		target.apply_central_impulse(facing * THROW_IMPULSE)
