@tool
class_name Platform
extends StaticBody2D
## A solid rectangle drawn from its top-left corner. Change `size` and the
## colors in the Inspector; the collision shape is built to match at runtime.

const OUTLINE_COLOR := Color("1f2937")
const GRASS_HEIGHT := 8.0

@export var size := Vector2(256, 64):
	set(value):
		size = value
		queue_redraw()
@export var fill_color := Color("bfb5a6"):
	set(value):
		fill_color = value
		queue_redraw()
## Set alpha to 0 for no grass strip on top.
@export var top_color := Color("7fb069"):
	set(value):
		top_color = value
		queue_redraw()


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = size / 2.0
	add_child(collision)


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, fill_color)
	if top_color.a > 0.0:
		draw_rect(Rect2(0, 0, size.x, minf(GRASS_HEIGHT, size.y)), top_color)
	draw_rect(rect, OUTLINE_COLOR, false, 3.0)
