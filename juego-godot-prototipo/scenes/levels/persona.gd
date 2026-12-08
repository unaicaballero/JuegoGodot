extends Sprite2D

# Ajusta estos valores a tu gusto
const JUMP_VELOCITY := -500.0
const GRAVITY := 1200.0
const SPEED := 400.0   # velocidad constante hacia la derecha
const FLIPS := 1.0     # vueltas completas por salto (1 = un frontflip)

var velocity_y := 0.0
var ground_y := 0.0   # altura del suelo (se toma de la posición inicial del sprite)
var spin_speed := 0.0 # velocidad de giro en radianes por segundo
var flipping := false # true si el salto actual es con frontflip


func _ready() -> void:
	# El sprite empieza apoyado en el suelo, así que guardamos esa altura
	ground_y = position.y

	# Tiempo que dura un salto completo (subida + bajada)
	var air_time := 2.0 * absf(JUMP_VELOCITY) / GRAVITY
	# Giramos justo lo necesario para dar FLIPS vueltas en ese tiempo
	spin_speed = TAU * FLIPS / air_time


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

	# Avanzar siempre hacia la derecha, como en Geometry Dash
	position.x += SPEED * delta

	# Aplicar gravedad y mover el sprite en vertical
	velocity_y += GRAVITY * delta
	position.y += velocity_y * delta

	# En el aire y solo si es salto con flecha: girar hacia delante (sentido horario)
	if flipping and position.y < ground_y:
		rotation += spin_speed * delta

	# Al tocar el suelo, se queda ahí y se endereza
	if position.y >= ground_y:
		position.y = ground_y
		velocity_y = 0.0
		rotation = 0.0
		flipping = false
