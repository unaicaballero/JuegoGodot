extends Sprite2D
 
# Cuántas veces se repite la imagen de fondo hacia la derecha
@export var repeticiones := 6
 
 
func _ready() -> void:
	var ancho := texture.get_width()
	var alto := texture.get_height()
 
	# Si el sprite está centrado, lo pasamos a esquina superior izquierda
	# manteniendo exactamente la misma posición visual
	if centered:
		position -= Vector2(ancho, alto) * scale / 2.0
		centered = false
 
	# Activamos la repetición de la textura y ampliamos la región visible
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	region_enabled = true
	region_rect = Rect2(0, 0, ancho * repeticiones, alto)
