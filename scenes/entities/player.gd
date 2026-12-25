extends Node2D

# export all stats from previous save
@export var projectile_scene: PackedScene
@export var attack_range: float = 200.0
@export var attack_speed: float = 1 # Attacks per second
@export var damage: float = 10.0

var enemies_in_range: Array[Node2D] = []

@onready var range_shape: CircleShape2D = $RangeArea/CollisionShape2D.shape
@onready var attack_timer: Timer = $AttackTimer

# _ before a function to signal private

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Connect signals ONLY ONCE in _ready()
	$RangeArea.area_entered.connect(_on_range_area_entered)
	$RangeArea.area_exited.connect(_on_range_area_exited)
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	
	# Apply initial stats
	update_stats()

#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass

func update_stats() -> void:
	range_shape.radius = attack_range
	attack_timer.wait_time = 1 / max(attack_speed, 0.01)
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 24.0, Color.CADET_BLUE)
	draw_arc(Vector2.ZERO, attack_range, 0, TAU, 64, Color.WHITE_SMOKE, 2.0)

func _on_range_area_entered(area: Area2D) -> void:
	if area not in enemies_in_range:
		enemies_in_range.append(area)
		
func _on_range_area_exited(area: Area2D) -> void:
	enemies_in_range.erase(area)
		
func _on_attack_timer_timeout() -> void:
	var target := get_closest_enemy()
	if target != null and projectile_scene != null:
		shoot(target)

func get_closest_enemy() -> Node2D:
	# Clean out any freed/dead enemies first
	enemies_in_range = enemies_in_range.filter(func(e): return is_instance_valid(e))
	
	var closest: Node2D = null
	var min_dist := INF
	for enemy in enemies_in_range:
		var dist := global_position.distance_squared_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			closest = enemy
	return closest

func shoot(target: Node2D) -> void:
	var proj := projectile_scene.instantiate()
	proj.global_position = global_position
	proj.direction = global_position.direction_to(target.global_position)
	proj.damage = damage
	# Add projectile to the main scene tree so it moves independently
	get_tree().current_scene.add_child(proj)
