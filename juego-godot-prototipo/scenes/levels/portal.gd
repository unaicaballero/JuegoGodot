extends Area2D
# Script del Area2D del Portal. Cuando el esqueleto lo toca, gana el nivel.


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(otra: Area2D) -> void:
	if otra.has_method("ganar"):
		otra.ganar()
