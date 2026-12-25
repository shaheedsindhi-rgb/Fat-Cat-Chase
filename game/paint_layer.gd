extends Node2D
## A canvas that asks someone else to draw on it.
var painter: Callable

func _draw() -> void:
	if painter.is_valid():
		painter.call(self)
