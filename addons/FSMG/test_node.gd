@tool
extends GraphNode
class_name StateNode


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_slot(0, true, 0, Color.RED, true, 0, Color.RED)

