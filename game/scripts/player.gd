extends CharacterBody3D

const SPEED := 6.2
const MAX_HEALTH := 100
var health := MAX_HEALTH
var max_health := MAX_HEALTH
var attack_cooldown := 0.0
var special_cooldown := 0.0
var invulnerable := 0.0
var dash_cooldown := 0.0
var dash_time := 0.0
var last_move_direction := Vector3.FORWARD

func _ready() -> void:
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.38
	mesh.height = 1.45
	body.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.72, 1.0)
	mat.metallic = 0.25
	mat.emission_enabled = true
	mat.emission = Color(0.04, 0.25, 0.55)
	mat.emission_energy_multiplier = 0.6
	body.material_override = mat
	body.position.y = 0.72
	add_child(body)

	var core := MeshInstance3D.new()
	var orb := SphereMesh.new()
	orb.radius = 0.19
	orb.height = 0.38
	core.mesh = orb
	var core_mat := StandardMaterial3D.new()
	core_mat.albedo_color = Color(0.75, 0.95, 1.0)
	core_mat.emission_enabled = true
	core_mat.emission = Color(0.2, 0.7, 1.0)
	core_mat.emission_energy_multiplier = 2.0
	core.material_override = core_mat
	core.position = Vector3(0, 1.55, -0.12)
	add_child(core)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.55
	collision.shape = shape
	add_child(collision)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	special_cooldown = maxf(0.0, special_cooldown - delta)
	invulnerable = maxf(0.0, invulnerable - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	dash_time = maxf(0.0, dash_time - delta)
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input_dir.x, 0, input_dir.y)
	if direction.length() > 0.1:
		last_move_direction = direction.normalized()
	if Input.is_action_just_pressed("dash"):
		start_dash()
	if dash_time > 0.0:
		velocity.x = last_move_direction.x * 17.0
		velocity.z = last_move_direction.z * 17.0
	else:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	velocity.y = 0
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)
	move_and_slide()
	global_position.x = clampf(global_position.x, -13.5, 13.5)
	global_position.z = clampf(global_position.z, -13.5, 13.5)
	if Input.is_action_just_pressed("attack"):
		_attack(2.5, 28)
	if Input.is_action_just_pressed("special"):
		_special_attack()

func _attack(radius: float, damage: int) -> void:
	if attack_cooldown > 0:
		return
	attack_cooldown = 0.42
	_deal_area_damage(radius, damage)

func _deal_area_damage(radius: float, damage: int) -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and global_position.distance_to(enemy.global_position) <= radius:
			enemy.call("take_damage", damage)

func _special_attack() -> void:
	if special_cooldown > 0:
		return
	special_cooldown = 5.0
	_deal_area_damage(5.5, 55)

func start_dash() -> void:
	if dash_cooldown > 0.0:
		return
	dash_cooldown = 2.4
	dash_time = 0.18
	invulnerable = maxf(invulnerable, 0.28)

func take_damage(amount: int) -> void:
	if invulnerable > 0:
		return
	health = maxi(0, health - amount)
	invulnerable = 0.55
	if health <= 0:
		health = max_health
		global_position = Vector3.ZERO
		get_tree().call_group("game", "_on_player_respawn")
