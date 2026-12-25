extends Node2D

@export var health: float = 20
@export var speed: float = 30.0
@export var size: float = 14.0

var target_position: Vector2 = Vector2.ZERO


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var direction := global_position.direction_to(target_position)
	global_position += direction * speed * delta
	
	# Optional: Rotate the square to face the tower
	rotation = direction.angle()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 10.0, Color.RED)

func take_damage(damage: float) -> void:
	health -= damage
	if health <= 0:
		print("ENEMY DEAD")
		queue_free()
	else:
		print("HIT -> Health: " + str(health))
