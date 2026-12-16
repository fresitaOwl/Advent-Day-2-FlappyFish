extends Area2D

signal hit
signal scored

func _on_body_entered(body):
	hit.emit()

func _on_score_area_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	scored.emit
