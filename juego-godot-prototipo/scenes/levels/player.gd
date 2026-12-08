extends Area2D

const Partida = preload("res://scenes/levels/partida.gd")
# Script para el nodo raíz "Player" (tipo Area2D), con hijos Sprite2D y CollisionPolygon2D

# Ajusta estos valores a tu gusto
const JUMP_VELOCITY := -500.0
const GRAVITY := 1200.0
const SPEED := 400.0   # velocidad constante hacia la derecha
const FLIPS := 1.0     # vueltas completas por salto (1 = un frontflip)

var velocity_y := 0.0
var ground_y := 0.0    # altura del suelo (se toma de la posición inicial en la escena)
var spin_speed := 0.0  # velocidad de giro en radianes por segundo
var flipping := false  # true si el salto actual es con frontflip
var terminado := false  # true si ya murió o ganó
var apoyo: Area2D = null  # caja pisable sobre la que está de pie (null = suelo normal)

const TOLERANCIA_ATERRIZAJE := 30.0  # píxeles: cuánto puede "hundirse" en la caja y aún contar como aterrizaje


func _ready() -> void:
	ground_y = position.y

	# Tiempo que dura un salto completo (subida + bajada)
	var air_time := 2.0 * absf(JUMP_VELOCITY) / GRAVITY
	spin_speed = TAU * FLIPS / air_time

	# Al tocar cualquier otra Area2D (los obstáculos), muere
	area_entered.connect(_al_tocar)


# Rectángulo global (en píxeles) que ocupa un CollisionPolygon2D
func _limites(poligono: CollisionPolygon2D) -> Rect2:
	var t := poligono.global_transform
	var pts := poligono.polygon
	var r := Rect2(t * pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(t * p)
	return r


func _al_tocar(otra: Area2D) -> void:
	if otra.is_in_group("pisable") and velocity_y >= 0.0:
		var yo := _limites($CollisionPolygon2D)
		var caja := _limites(otra.get_node("CollisionPolygon2D"))
		# Si los pies están justo a la altura de la parte de arriba de la caja: aterriza
		if yo.end.y - caja.position.y <= TOLERANCIA_ATERRIZAJE:
			_aterrizar_en(otra)
			return
	morir()  # choque lateral, por debajo, o cualquier otro obstáculo


func _aterrizar_en(caja_area: Area2D) -> void:
	apoyo = caja_area
	rotation = 0.0
	flipping = false
	velocity_y = 0.0
	position.y = _altura_sobre(caja_area)


# Valor de position.y con el que los pies quedan justo encima de la caja (jugador sin girar)
func _altura_sobre(caja_area: Area2D) -> float:
	var caja := _limites(caja_area.get_node("CollisionPolygon2D"))
	var pts: PackedVector2Array = $CollisionPolygon2D.polygon
	var max_y := -INF
	for p in pts:
		max_y = maxf(max_y, p.y)
	return caja.position.y - max_y * global_scale.y


func _process(delta: float) -> void:
	# Altura del "suelo" bajo el jugador: el suelo normal o la parte de arriba de una caja
	var suelo_y := ground_y
	if apoyo != null:
		var caja := _limites(apoyo.get_node("CollisionPolygon2D"))
		var yo := _limites($CollisionPolygon2D)
		if yo.position.x < caja.end.x:
			suelo_y = _altura_sobre(apoyo)
		else:
			apoyo = null  # ya pasó el borde de la caja: cae al suelo
	var on_ground := position.y >= suelo_y

	# Espacio: salto normal. Flecha arriba: salto con frontflip. Solo desde el suelo
	if on_ground:
		if Input.is_action_just_pressed("ui_accept"):
			velocity_y = JUMP_VELOCITY
			flipping = false
		elif Input.is_action_just_pressed("ui_up"):
			velocity_y = JUMP_VELOCITY
			flipping = true

	# Avanzar siempre hacia la derecha
	position.x += SPEED * delta

	# Gravedad
	velocity_y += GRAVITY * delta
	position.y += velocity_y * delta

	# En el aire y solo si es salto con flecha: girar (la colisión gira con él)
	if flipping and position.y < suelo_y:
		rotation += spin_speed * delta

	# Al tocar el suelo, se queda ahí y se endereza
	if position.y >= suelo_y:
		position.y = suelo_y
		velocity_y = 0.0
		rotation = 0.0
		flipping = false


func morir() -> void:
	if terminado:
		return
	terminado = true
	set_process(false)       # deja de moverse
	modulate = Color.RED     # se pone rojo
	await get_tree().create_timer(0.6).timeout
	Partida.intentos += 1    # cuenta un intento más
	get_tree().reload_current_scene()  # reinicia el nivel


# Lo llama el portal al tocarlo: muestra "HAS GANADO" y a los 3 segundos cierra el juego
func ganar() -> void:
	if terminado:
		return
	terminado = true
	set_process(false)       # deja de moverse

	# Mensaje en pantalla
	var capa := CanvasLayer.new()
	var texto := Label.new()
	texto.text = "¡HAS GANADO!"
	texto.add_theme_font_size_override("font_size", 96)
	texto.add_theme_color_override("font_outline_color", Color.BLACK)
	texto.add_theme_constant_override("outline_size", 16)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	capa.add_child(texto)
	get_tree().current_scene.add_child(capa)

	await get_tree().create_timer(3.0).timeout
	get_tree().quit()
