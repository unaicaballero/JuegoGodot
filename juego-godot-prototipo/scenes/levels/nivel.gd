@tool
extends Node2D

# Ancho de una pantalla en píxeles (el tamaño de ventana del proyecto)
const ANCHO_PANTALLA := 1152

# Largo del nivel medido en pantallas.
# Cámbialo aquí, en el Inspector del nodo Main: los fondos se alargan solos y se ve en el editor.
@export_range(1, 200) var pantallas := 10:
	set(valor):
		pantallas = valor
		_alargar_fondos()


func _ready() -> void:
	_alargar_fondos()


# Alarga todas las capas del grupo "fondo" repitiendo su imagen hacia la derecha.
# Si quieres que un sprite se alargue con el nivel, añádelo al grupo "fondo".
func _alargar_fondos() -> void:
	for capa in get_children():
		if capa is Sprite2D and capa.is_in_group("fondo") and capa.texture != null:
			capa.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			capa.region_enabled = true
			capa.region_rect = Rect2(0, 0, capa.texture.get_width() * pantallas, capa.texture.get_height())


# Dónde termina el nivel (en píxeles). La cámara lo usa como límite derecho.
func ancho_total() -> float:
	var fin := INF
	for capa in get_children():
		if capa is Sprite2D and capa.is_in_group("fondo") and capa.texture != null:
			fin = minf(fin, capa.position.x + capa.texture.get_width() * pantallas * capa.scale.x)
	return 0.0 if fin == INF else fin
