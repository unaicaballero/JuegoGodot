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


func _ready() -> void:
	ground_y = position.y

	# Tiempo que dura un salto completo (subida + bajada)
	var air_time := 2.0 * absf(JUMP_VELOCITY) / GRAVITY
	spin_speed = TAU * FLIPS / air_time

	# Al tocar cualquier otra Area2D (los obstáculos), muere
	area_entered.connect(func(_otra: Area2D) -> void: morir())


func _process(delta: float) -> void:
	var on_ground := position.y >= ground_y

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
	if flipping and position.y < ground_y:
		rotation += spin_speed * delta

	# Al tocar el suelo, se queda ahí y se endereza
	if position.y >= ground_y:
		position.y = ground_y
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
