extends CharacterBody3D

var target: Node3D
var defeated_callback: Callable
var health := 55
var speed := 2.2
var attack_timer := 0.0
var is_boss := false

func _ready() -> void:
	add_to_group("enemies")
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.36 if not is_boss else 0.72
	mesh.height = 1.2 if not is_boss else 2.3
	body.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.62, 0.16, 0.28) if not is_boss else Color(0.35, 0.08, 0.55)
	mat.emission_enabled = true
	mat.emission = Color(0.35, 0.02, 0.08) if not is_boss else Color(0.55, 0.04, 0.9)
	mat.emission_energy_multiplier = 1.0 if not is_boss else 1.8
	body.material_override = mat
	body.position.y = 0.62 if not is_boss else 1.15
	add_child(body)
	var eye := MeshInstance3D.new()
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.11 if not is_boss else 0.2
	eye_mesh.height = 0.22 if not is_boss else 0.4
	eye.mesh = eye_mesh
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.35, 0.18)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.08, 0.02)
	eye_mat.emission_energy_multiplier = 2.0
	eye.material_override = eye_mat
	eye.position = Vector3(0, 1.05 if not is_boss else 1.9, -0.3)
	add_child(eye)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38 if not is_boss else 0.75
	shape.height = 1.25 if not is_boss else 2.4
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
		if attack_timer <= 0.0:
			target.call("take_damage", 18 if is_boss else 8)
			attack_timer = 1.0 if is_boss else 1.25
	velocity.y = 0
	move_and_slide()
	global_position.x = clampf(global_position.x, -13.5, 13.5)
	global_position.z = clampf(global_position.z, -13.5, 13.5)

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		if defeated_callback.is_valid():
			defeated_callback.call(global_position, is_boss)
		queue_free()
