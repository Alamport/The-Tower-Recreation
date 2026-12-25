extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 100
var damage: float = 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("shot")
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)
	area_entered.connect(_on_area_entered)

func _draw() -> void:
	# Draws a small yellow bullet (radius 5) with a white core
	draw_circle(Vector2.ZERO, 5.0, Color.YELLOW)
	draw_circle(Vector2.ZERO, 2.5, Color.WHITE)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += direction * speed * delta

# once collided with another
func _on_area_entered(area: Area2D) -> void:
	# if it's an enemy
	if area.has_method("take_damage"):
		area.take_damage(damage)
		queue_free()
