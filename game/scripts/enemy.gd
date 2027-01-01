extends CharacterBody3D

var target: Node3D
var defeated_callback: Callable
var health := 55
var speed := 2.2
var attack_timer := 0.0
var is_boss := false
var body_visual: MeshInstance3D
var body_material: StandardMaterial3D

func _ready() -> void:
	add_to_group("enemies")
	body_visual = MeshInstance3D.new()
	var body := body_visual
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
	body_material = mat
	body.position.y = 0.62 if not is_boss else 1.15
	add_child(body)
	if is_boss:
		var aura := MeshInstance3D.new()
		var aura_mesh := TorusMesh.new()
		aura_mesh.inner_radius = 0.95
		aura_mesh.outer_radius = 1.02
		aura.mesh = aura_mesh
		var aura_mat := StandardMaterial3D.new()
		aura_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		aura_mat.albedo_color = Color(0.72, 0.16, 1.0, 0.8)
		aura_mat.emission_enabled = true
		aura_mat.emission = Color(0.55, 0.05, 1.0)
		aura_mat.emission_energy_multiplier = 3.0
		aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		aura.material_override = aura_mat
		aura.position.y = 0.12
		aura.rotation.x = PI * 0.5
		add_child(aura)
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
	# Jagged crown and armored shoulders distinguish elite enemies from the hero.
	var horn_mat := StandardMaterial3D.new()
	horn_mat.albedo_color = Color(0.12, 0.055, 0.19) if is_boss else Color(0.22, 0.07, 0.12)
	horn_mat.metallic = 0.42
	var horn_count := 4 if is_boss else 2
	for i in range(horn_count):
		var horn := MeshInstance3D.new()
		var horn_mesh := CylinderMesh.new()
		horn_mesh.top_radius = 0.0
		horn_mesh.bottom_radius = 0.22 if is_boss else 0.13
		horn_mesh.height = 0.9 if is_boss else 0.48
		horn.mesh = horn_mesh
		horn.material_override = horn_mat
		var side := -1.0 if i % 2 == 0 else 1.0
		var row := floori(float(i) / 2.0)
		horn.position = Vector3(side * (0.42 if is_boss else 0.23), (2.12 if is_boss else 1.1) - float(row) * 0.16, -0.08)
		horn.rotation.z = side * -0.42
		add_child(horn)
	var armor_mat := StandardMaterial3D.new()
	armor_mat.albedo_color = Color(0.16, 0.055, 0.24) if is_boss else Color(0.30, 0.09, 0.16)
	armor_mat.metallic = 0.65
	for side in [-1.0, 1.0]:
		var shoulder := MeshInstance3D.new()
		var shoulder_mesh := SphereMesh.new()
		shoulder_mesh.radius = 0.42 if is_boss else 0.22
		shoulder_mesh.height = 0.5 if is_boss else 0.28
		shoulder.mesh = shoulder_mesh
		shoulder.material_override = armor_mat
		shoulder.position = Vector3(side * (0.68 if is_boss else 0.34), 1.48 if is_boss else 0.82, 0.0)
		shoulder.scale = Vector3(1.25, 0.8, 1.0)
		add_child(shoulder)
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
	if is_instance_valid(body_visual) and is_instance_valid(body_material):
		body_visual.scale = Vector3(1.16, 0.88, 1.16)
		var hit_tween := create_tween()
		hit_tween.tween_property(body_visual, "scale", Vector3.ONE, 0.12)
		var original_color := Color(0.35, 0.08, 0.55) if is_boss else Color(0.62, 0.16, 0.28)
		body_material.albedo_color = Color(1.0, 0.82, 0.72)
		hit_tween.parallel().tween_property(body_material, "albedo_color", original_color, 0.16)
	if health <= 0:
		if defeated_callback.is_valid():
			defeated_callback.call(global_position, is_boss)
		queue_free()
