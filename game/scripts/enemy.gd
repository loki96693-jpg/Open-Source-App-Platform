extends CharacterBody3D

var target: Node3D
var defeated_callback: Callable
var health := 55
var speed := 2.2
var attack_timer := 0.0

func _ready() -> void:
	add_to_group("enemies")
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.36
	mesh.height = 1.2
	body.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.62, 0.16, 0.28)
	mat.emission_enabled = true
	mat.emission = Color(0.35, 0.02, 0.08)
	mat.emission_energy_multiplier = 0.8
	body.material_override = mat
	body.position.y = 0.62
	add_child(body)

	var eye := MeshInstance3D.new()
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.11
	eye_mesh.height = 0.22
	eye.mesh = eye_mesh
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.35, 0.18)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.08, 0.02)
	eye_mat.emission_energy_multiplier = 2.0
	eye.material_override = eye_mat
	eye.position = Vector3(0, 1.05, -0.3)
	add_child(eye)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.25
	collision.shape = shape
	add_child(collision)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	attack_timer = maxf(0.0, attack_timer - delta)
	var offset := target.global_position - global_position
	offset.y = 0
	var distance := offset.length()
	if distance > 1.15:
		var direction := offset.normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		look_at(global_position + direction, Vector3.UP)
	else:
		velocity.x = 0
		velocity.z = 0
		if attack_timer <= 0:
			target.call("take_damage", 8)
			attack_timer = 1.25
	velocity.y = 0
	move_and_slide()
	global_position.x = clampf(global_position.x, -13.5, 13.5)
	global_position.z = clampf(global_position.z, -13.5, 13.5)

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		if defeated_callback.is_valid():
			defeated_callback.call()
		queue_free()
