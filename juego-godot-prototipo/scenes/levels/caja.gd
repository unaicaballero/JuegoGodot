extends Sprite2D
# Si "pisable" está activado, el jugador puede aterrizar encima de la caja
# y saltar desde ella. Si la toca de lado (o por debajo), muere igualmente.
# Actívalo en el Inspector de cada caja que quieras que se pueda pisar.

@export var pisable := false


func _ready() -> void:
	if pisable:
		$Area2D.add_to_group("pisable")
