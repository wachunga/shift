@tool
class_name RPGMapArrival
extends Marker2D

## Unique arrival identifier within this map, used by RPGMapTransfer's Marker field.
@export var arrival_id: String = "":
	set(value):
		arrival_id = value
		update_configuration_warnings()
		queue_redraw()


func _ready() -> void:
	if Engine.is_editor_hint():
		z_as_relative = false
		z_index = RenderingServer.CANVAS_ITEM_Z_MAX
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var accent := Color("#f0009d6b")
	var outline := Color.WHITE
	draw_circle(Vector2.ZERO, 6.0, outline, false, 1.0, true)
	draw_circle(Vector2.ZERO, 6.0, accent, false, 2.0, true)
	var label := arrival_id if not arrival_id.strip_edges().is_empty() else "Arrival (no ID)"
	var font := ThemeDB.fallback_font
	var label_position := Vector2(10, 2)
	draw_string(font, label_position, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, outline)


func _get_configuration_warnings() -> PackedStringArray:
	if arrival_id.strip_edges().is_empty():
		return PackedStringArray(["Set an Arrival Id so MapTransfers can target this point."])
	return PackedStringArray()
