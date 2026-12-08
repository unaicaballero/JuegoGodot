extends Camera2D

# Nodo al que sigue la cámara (el esqueleto). Se asigna en el Inspector.
@export var objetivo: Node2D
# Cuánto se adelanta la cámara respecto al esqueleto, para ver el camino que viene.
# Súbelo para ver más por delante, bájalo para que el esqueleto quede más centrado.
@export var adelanto := 350.0

var altura_vista := 648.0


func _ready() -> void:
	# Alto de la pantalla según Project Settings (por defecto 648)
	altura_vista = float(ProjectSettings.get_setting("display/window/size/viewport_height", 648))

	# La cámara no se sale del nivel por la izquierda, arriba ni abajo.
	# El borde derecho (Limit Right) se cambia en el Inspector de la cámara.
	limit_left = 0
	limit_top = 0
	limit_bottom = int(altura_vista)



func _process(_delta: float) -> void:
	if objetivo == null:
		return
	# Solo sigue en horizontal: aunque el esqueleto salte, la cámara no sube
	position.x = objetivo.position.x + adelanto
	position.y = altura_vista / 2.0
