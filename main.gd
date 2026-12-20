extends Node2D

const RESTART_DELAY := 4.0

var elapsed := 0.0
var finished := false

@onready var finish: Area2D = $Finish
@onready var fall_zone: Area2D = $FallZone
@onready var label: Label = $HUD/Label
@onready var time_label: Label = $HUD/TimePanel/VBox/Time


func _ready() -> void:
	finish.body_entered.connect(_on_finish_body_entered)
	fall_zone.body_entered.connect(_on_fall_zone_body_entered)
	label.text = ""


func _process(delta: float) -> void:
	if finished:
		return
	elapsed += delta
	time_label.text = "%02d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]


func _on_finish_body_entered(body: Node2D) -> void:
	if finished or not body.is_in_group("players"):
		return
	finished = true
	label.text = body.name + " reached the finish!"
	get_tree().create_timer(RESTART_DELAY).timeout.connect(get_tree().reload_current_scene)


func _on_fall_zone_body_entered(body: Node2D) -> void:
	if body is Player:
		body.call_deferred("respawn")
	else:
		body.queue_free()
