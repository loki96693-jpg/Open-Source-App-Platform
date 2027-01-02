extends CharacterBody3D

const SPEED := 6.2
var health := 100
var max_health := 100
var attack_power := 28
var auto_mode := true
var attack_cooldown := 0.0
var special_cooldown := 0.0
var invulnerable := 0.0
var dash_cooldown := 0.0
var dash_time := 0.0
var last_move_direction := Vector3.FORWARD
var auto_decision_timer := 0.0
var visual_root: Node3D

func _ready() -> void:
	visual_root = Node3D.new()
	visual_root.name = "HeroVisuals"
	add_child(visual_root)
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
	visual_root.add_child(body)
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
	visual_root.add_child(core)

	# Layered adventurer silhouette: shoulder guards, a flowing cape and an aether blade.
	var armor_mat := StandardMaterial3D.new()
	armor_mat.albedo_color = Color(0.10, 0.22, 0.38)
	armor_mat.metallic = 0.72
	armor_mat.roughness = 0.28
	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color(0.92, 0.62, 0.20)
	trim_mat.metallic = 0.8
	for side in [-1.0, 1.0]:
		var shoulder := MeshInstance3D.new()
		var shoulder_mesh := SphereMesh.new()
		shoulder_mesh.radius = 0.29
		shoulder_mesh.height = 0.38
		shoulder.mesh = shoulder_mesh
		shoulder.material_override = armor_mat
		shoulder.position = Vector3(side * 0.38, 1.18, 0.0)
		shoulder.scale = Vector3(1.2, 0.8, 1.0)
		visual_root.add_child(shoulder)
		var trim := MeshInstance3D.new()
		var trim_mesh := SphereMesh.new()
		trim_mesh.radius = 0.12
		trim_mesh.height = 0.16
		trim.mesh = trim_mesh
		trim.material_override = trim_mat
		trim.position = Vector3(side * 0.42, 1.27, -0.12)
		visual_root.add_child(trim)
	var cape := MeshInstance3D.new()
	var cape_mesh := BoxMesh.new()
	cape_mesh.size = Vector3(0.82, 1.05, 0.12)
	cape.mesh = cape_mesh
	var cape_mat := StandardMaterial3D.new()
	cape_mat.albedo_color = Color(0.48, 0.055, 0.12)
	cape_mat.roughness = 0.78
	cape.material_override = cape_mat
	cape.position = Vector3(0, 0.78, 0.48)
	cape.rotation.x = -0.16
	visual_root.add_child(cape)
	var blade := MeshInstance3D.new()
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.12, 0.95, 0.055)
	blade.mesh = blade_mesh
	var blade_mat := StandardMaterial3D.new()
	blade_mat.albedo_color = Color(0.35, 0.88, 1.0)
	blade_mat.emission_enabled = true
	blade_mat.emission = Color(0.08, 0.55, 1.0)
	blade_mat.emission_energy_multiplier = 2.2
	blade.material_override = blade_mat
	blade.position = Vector3(0.48, 0.78, -0.18)
	blade.rotation.z = -0.32
	visual_root.add_child(blade)
	var hilt := MeshInstance3D.new()
	var hilt_mesh := BoxMesh.new()
	hilt_mesh.size = Vector3(0.34, 0.09, 0.12)
	hilt.mesh = hilt_mesh
	hilt.material_override = trim_mat
	hilt.position = Vector3(0.48, 0.34, -0.18)
	visual_root.add_child(hilt)
	_load_external_aether_model()

	# Keep gameplay collision independent of whether a custom GLB is present.
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.55
	collision.shape = shape
	add_child(collision)

func _load_external_aether_model() -> void:
	# Drop an animated GLB exported from an Android modeling app at this path.
	# If no model exists, keep the procedural fallback so the game remains playable.
	const MODEL_PATH := "res://art/characters/aether/Aether.glb"
	if not ResourceLoader.exists(MODEL_PATH):
		return
	var model_resource := load(MODEL_PATH)
	if not model_resource is PackedScene:
		push_warning("Aether model exists but is not an importable GLB scene: " + MODEL_PATH)
		return
	var model_instance := (model_resource as PackedScene).instantiate()
	if not model_instance is Node3D:
		push_warning("Aether GLB root must be Node3D.")
		model_instance.queue_free()
		return
	for child in visual_root.get_children():
		child.queue_free()
	model_instance.name = "AetherImportedModel"
	visual_root.add_child(model_instance)
	var animation_player := model_instance.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player:
		for animation_name in animation_player.get_animation_list():
			if String(animation_name).to_lower().contains("idle"):
				animation_player.play(animation_name)
				break


func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	special_cooldown = maxf(0.0, special_cooldown - delta)
	invulnerable = maxf(0.0, invulnerable - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	dash_time = maxf(0.0, dash_time - delta)
	auto_decision_timer = maxf(0.0, auto_decision_timer - delta)

	var direction := Vector3.ZERO
	if auto_mode:
		direction = _get_auto_direction()
	else:
		var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		direction = Vector3(input_dir.x, 0, input_dir.y)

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
	if is_instance_valid(visual_root):
		visual_root.position.y = sin(Time.get_ticks_msec() * 0.006) * 0.035
		visual_root.rotation.z = lerpf(visual_root.rotation.z, -0.045 if direction.length() > 0.1 else 0.0, delta * 5.0)
	move_and_slide()
	global_position.x = clampf(global_position.x, -13.5, 13.5)
	global_position.z = clampf(global_position.z, -13.5, 13.5)

	if auto_mode:
		_auto_combat()
	if Input.is_action_just_pressed("attack"):
		_attack(2.5, attack_power)
	if Input.is_action_just_pressed("special"):
		_special_attack()

func _get_auto_direction() -> Vector3:
	var nearest: Node3D = null
	var nearest_distance := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy
	if nearest == null:
		return Vector3.ZERO
	var offset := nearest.global_position - global_position
	offset.y = 0
	if nearest_distance > 2.0:
		return offset.normalized()
	return Vector3.ZERO

func _auto_combat() -> void:
	var nearest_distance := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			nearest_distance = minf(nearest_distance, global_position.distance_to(enemy.global_position))
	if nearest_distance <= 2.7:
		_attack(2.8, attack_power)
	if nearest_distance <= 5.2 and special_cooldown <= 0.0:
		_special_attack()
	if nearest_distance <= 1.8 and dash_cooldown <= 0.0 and health < max_health * 0.4:
		start_dash()

func _attack(radius: float, damage: int) -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.42
	_spawn_slash_effect(radius, false)
	_deal_area_damage(radius, damage)

func _deal_area_damage(radius: float, damage: int) -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and global_position.distance_to(enemy.global_position) <= radius:
			enemy.call("take_damage", damage)

func _special_attack() -> void:
	if special_cooldown > 0.0:
		return
	special_cooldown = 5.0
	_spawn_slash_effect(5.5, true)
	_deal_area_damage(5.5, attack_power * 2)

func _spawn_slash_effect(radius: float, burst: bool) -> void:
	var ring := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = radius * (0.72 if burst else 0.78)
	ring_mesh.outer_radius = radius * (0.76 if burst else 0.82)
	ring.mesh = ring_mesh
	var ring_mat := StandardMaterial3D.new()
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.albedo_color = Color(0.22, 0.82, 1.0, 0.9) if not burst else Color(0.72, 0.35, 1.0, 0.95)
	ring_mat.emission_enabled = true
	ring_mat.emission = ring_mat.albedo_color
	ring_mat.emission_energy_multiplier = 3.0
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = ring_mat
	ring.position = Vector3(0, 0.12, 0)
	add_child(ring)
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector3.ONE * (1.35 if burst else 1.18), 0.22)
	tween.parallel().tween_property(ring_mat, "albedo_color:a", 0.0, 0.22)
	tween.tween_callback(ring.queue_free)
	if burst:
		for i in range(12):
			var spark := MeshInstance3D.new()
			var spark_mesh := SphereMesh.new()
			spark_mesh.radius = 0.07
			spark_mesh.height = 0.14
			spark.mesh = spark_mesh
			var spark_mat := StandardMaterial3D.new()
			spark_mat.albedo_color = Color(0.55, 0.9, 1.0)
			spark_mat.emission_enabled = true
			spark_mat.emission = Color(0.2, 0.65, 1.0)
			spark_mat.emission_energy_multiplier = 3.0
			spark.material_override = spark_mat
			add_child(spark)
			var angle := TAU * float(i) / 12.0
			var destination := Vector3(cos(angle) * radius, 0.35, sin(angle) * radius)
			var spark_tween := create_tween()
			spark_tween.tween_property(spark, "position", destination, 0.28)
			spark_tween.parallel().tween_property(spark, "scale", Vector3.ZERO, 0.28)
			spark_tween.tween_callback(spark.queue_free)

func start_dash() -> void:
	if dash_cooldown > 0.0:
		return
	dash_cooldown = 2.4
	dash_time = 0.18
	invulnerable = maxf(invulnerable, 0.28)

func take_damage(amount: int) -> void:
	if invulnerable > 0.0:
		return
	health = maxi(0, health - amount)
	invulnerable = 0.55
	if health <= 0:
		health = max_health
		global_position = Vector3.ZERO
		get_tree().call_group("game", "_on_player_respawn")
