extends Node2D

@onready var finish: Area2D = $Finish
@onready var label: Label = $Label


func _ready() -> void:
	finish.body_entered.connect(_on_finish_body_entered)


func _on_finish_body_entered(body: Node2D) -> void:
	label.text = body.name + " reached the finish!"
