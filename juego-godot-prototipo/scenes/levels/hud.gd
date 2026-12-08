extends CanvasLayer
# Interfaz del nivel: contador de intentos y barra de progreso por obstáculos superados.
# Necesita que, en Main, existan los nodos "Player" y "Obstaculos" (hermanos de este).
# La barra tiene un segmento por cada obstáculo del nivel. Cada vez que pasas uno,
# se llena un segmento y el muñequito se mueve hasta él.

const Partida = preload("res://scenes/levels/partida.gd")

# Cuánto tiene que pasar el esqueleto del centro de un obstáculo para contarlo como saltado
const MARGEN := 60.0

const ANCHO_PISTA := 360.0   # ancho total de la barra (mismo valor que la Pista en hud.tscn)
const ANCHO_ICONO := 40.0    # ancho del muñequito
const ALTO_SEGMENTO := 14.0
const HUECO := 2.0           # separación entre segmentos
const COLOR_VACIO := Color(1, 1, 1, 0.25)
const COLOR_LLENO := Color(0.35, 0.85, 0.4)

@onready var texto_intentos: Label = $Panel/Intentos
@onready var pista: Control = $Panel/Fila/Pista
@onready var icono: TextureRect = $Panel/Fila/Pista/Esqueleto
@onready var contador: Label = $Panel/Fila/Contador
@onready var jugador: Node2D = get_node_or_null("../Player")
@onready var contenedor: Node = get_node_or_null("../Obstaculos")

var obstaculos := []   # todos los obstáculos, ordenados de izquierda a derecha
var segmentos := []    # un rectángulo por obstáculo
var superados := 0
var paso := 0.0        # distancia entre el inicio de un segmento y el siguiente


func _ready() -> void:
	texto_intentos.text = "Intento %d" % Partida.intentos

	if contenedor != null:
		for o in contenedor.get_children():
			if o is Node2D:
				obstaculos.append(o)
		obstaculos.sort_custom(func(a, b): return a.global_position.x < b.global_position.x)

	# Un segmento por cada obstáculo que hay en el nivel
	var n := maxi(obstaculos.size(), 1)
	var ancho_segmento := (ANCHO_PISTA - HUECO * (n - 1)) / n
	paso = ancho_segmento + HUECO
	for i in n:
		var seg := ColorRect.new()
		seg.color = COLOR_VACIO
		seg.size = Vector2(ancho_segmento, ALTO_SEGMENTO)
		seg.position = Vector2(i * paso, pista.custom_minimum_size.y - ALTO_SEGMENTO)
		pista.add_child(seg)
		segmentos.append(seg)

	_actualizar(false)


func _process(_delta: float) -> void:
	if jugador == null:
		return
	var antes := superados
	while superados < obstaculos.size() and jugador.global_position.x > obstaculos[superados].global_position.x + MARGEN:
		superados += 1
	if superados != antes:
		_actualizar(true)


func _actualizar(animar: bool) -> void:
	contador.text = "%d / %d" % [superados, obstaculos.size()]
	for i in segmentos.size():
		segmentos[i].color = COLOR_LLENO if i < superados else COLOR_VACIO

	# El muñequito se coloca al final de los segmentos ya llenos
	var x := clampf(superados * paso - ANCHO_ICONO / 2.0, 0.0, ANCHO_PISTA - ANCHO_ICONO)
	if animar:
		create_tween().tween_property(icono, "position:x", x, 0.2)
	else:
		icono.position.x = x
