extends Sprite2D

var speed = 400
var angular_speed = PI


func _process(delta):
	var direction = 0
	#a
	if Input.is_action_pressed("move_left"):
		direction = -1
	#d
	if Input.is_action_pressed("move_right"):
		direction = 1

	rotation += angular_speed * direction * delta

	var velocity = Vector2.ZERO
	#w
	if Input.is_action_pressed("arriba"):
		velocity = Vector2.UP.rotated(rotation) * speed

	position += velocity * delta
