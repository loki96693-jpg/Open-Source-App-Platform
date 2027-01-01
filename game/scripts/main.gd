extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const SAVE_PATH := "user://progress.cfg"

var player: CharacterBody3D
var health_label: Label
var stage_label: Label
var status_label: Label
var progress_label: Label
var auto_button: Button
var stage := 1
var enemies_alive := 0
var spawn_timer := 0.0
var stage_cleared := false
var total_kills := 0
var best_stage := 1
var gold := 0
var exp_points := 0
var player_level := 1
var inventory := {"aether_shard": 0, "slime_core": 0, "boss_crystal": 0}
var loot_nodes: Array[Dictionary] = []
var _loaded_attack_power := 28

func _ready() -> void:
	add_to_group("game")
	_load_progress()
	_setup_input()
	_build_world()
	_build_player()
	_build_hud()
	_start_stage()

func _process(delta: float) -> void:
	spawn_timer += delta
	_collect_nearby_loot()
	if enemies_alive <= 0 and not stage_cleared and spawn_timer > 2.5:
		_complete_stage()
	_update_hud()

func _setup_input() -> void:
	var keys := {"move_left": KEY_A, "move_right": KEY_D, "move_forward": KEY_W, "move_back": KEY_S, "attack": KEY_SPACE, "special": KEY_E, "dash": KEY_SHIFT}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = keys[action]
		InputMap.action_add_event(action, event)

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.055, 0.11)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.9)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)

	var floor_body := StaticBody3D.new()
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	floor_mesh.mesh = plane
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.10, 0.15, 0.22)
	floor_mesh.material_override = floor_mat
	floor_body.add_child(floor_mesh)
	floor_body.add_to_group("arena_floor")
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(30, 0.4, 30)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.2
	floor_body.add_child(floor_collision)
	add_child(floor_body)

	for i in range(12):
		var pillar_body := StaticBody3D.new()
		var mesh_instance := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.28
		mesh.bottom_radius = 0.38
		mesh.height = 1.8
		mesh_instance.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.25, 0.38)
		mesh_instance.material_override = mat
		pillar_body.add_child(mesh_instance)
		var pillar_collision := CollisionShape3D.new()
		var pillar_shape := CylinderShape3D.new()
		pillar_shape.radius = 0.38
		pillar_shape.height = 1.8
		pillar_collision.shape = pillar_shape
		pillar_body.add_child(pillar_collision)
		var angle := TAU * float(i) / 12.0
		pillar_body.position = Vector3(cos(angle) * 12.0, 0.9, sin(angle) * 12.0)
		pillar_body.add_to_group("arena_pillars")
		add_child(pillar_body)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -25, 0)
	light.light_energy = 1.4
	add_child(light)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 19.0
	camera.position = Vector3(0, 15, 17)
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3.ZERO, Vector3.UP)


func _get_world_name() -> String:
	var world_names := ["ANCIENT RUINS", "CURSED FOREST", "DRAGON ABYSS", "FROZEN KINGDOM", "LAST ARCANE"]
	return world_names[mini(int((stage - 1) / 10), world_names.size() - 1)]

func _apply_stage_theme() -> void:
	var floor_colors := [Color(0.10, 0.15, 0.22), Color(0.07, 0.16, 0.12), Color(0.17, 0.08, 0.19), Color(0.10, 0.17, 0.23), Color(0.18, 0.10, 0.12)]
	var pillar_colors := [Color(0.18, 0.25, 0.38), Color(0.12, 0.28, 0.20), Color(0.31, 0.12, 0.28), Color(0.30, 0.40, 0.52), Color(0.42, 0.18, 0.20)]
	var sky_colors := [Color(0.035, 0.055, 0.11), Color(0.025, 0.09, 0.065), Color(0.10, 0.025, 0.12), Color(0.035, 0.08, 0.14), Color(0.12, 0.025, 0.045)]
	var theme_index := mini(int((stage - 1) / 10), 4)
	for floor_node in get_tree().get_nodes_in_group("arena_floor"):
		var floor_mesh := floor_node.get_child(0) as MeshInstance3D
		if floor_mesh:
			var floor_material := StandardMaterial3D.new()
			floor_material.albedo_color = floor_colors[theme_index]
			floor_material.roughness = 0.82
			floor_mesh.material_override = floor_material
	for pillar_node in get_tree().get_nodes_in_group("arena_pillars"):
		var pillar_mesh := pillar_node.get_child(0) as MeshInstance3D
		if pillar_mesh:
			var pillar_material := StandardMaterial3D.new()
			pillar_material.albedo_color = pillar_colors[theme_index]
			pillar_material.metallic = 0.28
			pillar_mesh.material_override = pillar_material
	for world_node in get_tree().get_nodes_in_group("world_environment"):
		pass
	var env_node := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if env_node and env_node.environment:
		env_node.environment.background_color = sky_colors[theme_index]

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "AetherHero"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 0.9, 0)
	player.add_to_group("player")
	add_child(player)
	player.set("auto_mode", true)
	player.set("max_health", 100 + (player_level - 1) * 12)
	player.set("health", int(player.get("max_health")))
	player.set("attack_power", _loaded_attack_power)
	stage = maxi(stage, int(best_stage))

func _start_stage() -> void:
	_apply_stage_theme()
	stage_cleared = false
	spawn_timer = 0.0
	var count := mini(3 + stage * 2, 18)
	best_stage = maxi(best_stage, stage)
	status_label.text = "%s • STAGE %d" % [_get_world_name(), stage] if status_label else ""
	for i in range(count):
		_spawn_enemy(i, count, false)
	if stage % 5 == 0:
		_spawn_enemy(count, count + 1, true)
	_save_progress()

func _spawn_enemy(index: int, count: int, boss: bool) -> void:
	var enemy := CharacterBody3D.new()
	enemy.name = "AetherBoss_%d" % stage if boss else "Voidling_%d" % index
	enemy.set_script(ENEMY_SCRIPT)
	var angle := TAU * float(index) / float(count)
	var radius := 7.0 if not boss else 9.0
	enemy.position = Vector3(cos(angle) * radius, 0.8, sin(angle) * radius)
	enemy.set("target", player)
	enemy.set("is_boss", boss)
	enemy.set("health", 180 + stage * 30 if boss else 45 + stage * 9)
	enemy.set("speed", 1.8 + minf(float(stage) * 0.035, 1.1))
	enemy.set("defeated_callback", Callable(self, "_on_enemy_defeated"))
	add_child(enemy)
	enemies_alive += 1

func _on_enemy_defeated(position: Vector3, boss: bool) -> void:
	enemies_alive = maxi(0, enemies_alive - 1)
	total_kills += 1
	var exp_reward := 35 + stage * 5 if boss else 10 + stage * 2
	exp_points += exp_reward
	gold += 35 + stage * 5 if boss else 5 + stage * 2
	_spawn_loot(position, "boss_crystal" if boss else ("aether_shard" if total_kills % 3 == 0 else "slime_core"), 2 if boss else 1)
	_check_level_up()
	status_label.text = "BOSS DEFEATED! +%d EXP" % exp_reward if boss else "ENEMY DEFEATED +%d EXP" % exp_reward
	_save_progress()

func _spawn_loot(position: Vector3, item_id: String, amount: int) -> void:
	var pickup := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.22
	mesh.height = 0.44
	pickup.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.3, 0.9, 1.0) if item_id == "aether_shard" else (Color(1.0, 0.72, 0.2) if item_id == "boss_crystal" else Color(0.5, 1.0, 0.45))
	material.emission_enabled = true
	material.emission = material.albedo_color
	material.emission_energy_multiplier = 1.2
	pickup.material_override = material
	pickup.position = position + Vector3(0, 0.45, 0)
	add_child(pickup)
	loot_nodes.append({"node": pickup, "item": item_id, "amount": amount})

func _collect_nearby_loot() -> void:
	if not is_instance_valid(player):
		return
	for i in range(loot_nodes.size() - 1, -1, -1):
		var loot: Dictionary = loot_nodes[i]
		var node: Node3D = loot["node"]
		if not is_instance_valid(node):
			loot_nodes.remove_at(i)
			continue
		node.rotate_y(2.0 * get_process_delta_time())
		var loot_distance := player.global_position.distance_to(node.global_position)
		if bool(player.get("auto_mode")) and loot_distance < 7.0 and loot_distance > 0.05:
			node.global_position = node.global_position.move_toward(player.global_position + Vector3.UP * 0.5, get_process_delta_time() * 5.5)
		if loot_distance < 1.65:
			var item_id: String = loot["item"]
			inventory[item_id] = int(inventory.get(item_id, 0)) + int(loot["amount"])
			node.queue_free()
			loot_nodes.remove_at(i)
			status_label.text = "PICKED UP: %s" % item_id.to_upper()

func _check_level_up() -> void:
	while exp_points >= player_level * 100:
		exp_points -= player_level * 100
		player_level += 1
		player.set("max_health", int(player.get("max_health")) + 12)
		player.set("health", int(player.get("max_health")))
		player.set("attack_power", int(player.get("attack_power")) + 4)
		status_label.text = "LEVEL UP! LEVEL %d" % player_level

func _complete_stage() -> void:
	stage_cleared = true
	gold += 25 + stage * 5
	status_label.text = "STAGE %d CLEAR! BONUS GOLD +%d" % [stage, 25 + stage * 5]
	_save_progress()
	spawn_timer = -1.0
	stage += 1
	_start_stage()

func _on_player_respawn() -> void:
	enemies_alive = 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	for loot in loot_nodes:
		if is_instance_valid(loot["node"]):
			loot["node"].queue_free()
	loot_nodes.clear()
	spawn_timer = 0.0
	stage = maxi(1, stage - 1)
	await get_tree().create_timer(1.0).timeout
	_start_stage()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	health_label = Label.new()
	health_label.position = Vector2(24, 18)
	health_label.add_theme_font_size_override("font_size", 24)
	health_label.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
	root.add_child(health_label)
	stage_label = Label.new()
	stage_label.position = Vector2(24, 52)
	stage_label.add_theme_font_size_override("font_size", 19)
	stage_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
	root.add_child(stage_label)
	progress_label = Label.new()
	progress_label.position = Vector2(24, 82)
	progress_label.add_theme_font_size_override("font_size", 16)
	root.add_child(progress_label)
	status_label = Label.new()
	status_label.position = Vector2(390, 20)
	status_label.size = Vector2(500, 40)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	root.add_child(status_label)

	_add_hold_button(root, "▲", Vector2(100, 500), "move_forward")
	_add_hold_button(root, "▼", Vector2(100, 620), "move_back")
	_add_hold_button(root, "◀", Vector2(35, 560), "move_left")
	_add_hold_button(root, "▶", Vector2(165, 560), "move_right")
	_add_action_button(root, "ATTACK", Vector2(1040, 550), "attack")
	_add_action_button(root, "BURST", Vector2(1130, 440), "special")
	_add_action_button(root, "DODGE", Vector2(940, 440), "dash")
	auto_button = Button.new()
	auto_button.text = "AUTO: ON"
	auto_button.position = Vector2(1030, 24)
	auto_button.size = Vector2(180, 58)
	auto_button.pressed.connect(_toggle_auto)
	root.add_child(auto_button)
	var upgrade_button := Button.new()
	upgrade_button.text = "UPGRADE ATK"
	upgrade_button.position = Vector2(1030, 92)
	upgrade_button.size = Vector2(180, 52)
	upgrade_button.pressed.connect(_upgrade_attack)
	root.add_child(upgrade_button)

func _add_hold_button(root: Control, caption: String, pos: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = Vector2(88, 76)
	button.add_theme_font_size_override("font_size", 28)
	button.modulate = Color(0.75, 0.88, 1.0, 0.88)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	root.add_child(button)

func _add_action_button(root: Control, caption: String, pos: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = Vector2(150, 92)
	button.add_theme_font_size_override("font_size", 22)
	button.modulate = Color(0.48, 0.22, 0.72) if action == "special" else (Color(0.18, 0.55, 0.38) if action == "dash" else Color(0.12, 0.48, 0.78))
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	root.add_child(button)

func _toggle_auto() -> void:
	var enabled := not bool(player.get("auto_mode"))
	player.set("auto_mode", enabled)
	auto_button.text = "AUTO: ON" if enabled else "AUTO: OFF"
	status_label.text = "AUTO FARM ENABLED" if enabled else "MANUAL CONTROL"

func _upgrade_attack() -> void:
	var cost := 50 + int(player.get("attack_power")) * 2
	if gold < cost:
		status_label.text = "NEED %d GOLD TO UPGRADE" % cost
		return
	gold -= cost
	player.set("attack_power", int(player.get("attack_power")) + 8)
	status_label.text = "ATTACK POWER UPGRADED!"
	_save_progress()

func _update_hud() -> void:
	if not is_instance_valid(player):
		return
	health_label.text = "HP %d/%d  •  ATK %d" % [int(player.get("health")), int(player.get("max_health")), int(player.get("attack_power"))]
	stage_label.text = "STAGE %d  •  ENEMIES %d  •  BEST %d" % [stage, enemies_alive, best_stage]
	progress_label.text = "LV.%d EXP %d/%d  •  GOLD %d  •  SHARDS %d  CORES %d  CRYSTALS %d" % [player_level, exp_points, player_level * 100, gold, inventory["aether_shard"], inventory["slime_core"], inventory["boss_crystal"]]

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_stage = int(config.get_value("progress", "best_stage", 1))
		stage = int(config.get_value("progress", "current_stage", best_stage))
		total_kills = int(config.get_value("progress", "total_kills", 0))
		gold = int(config.get_value("progress", "gold", 0))
		exp_points = int(config.get_value("progress", "exp", 0))
		player_level = int(config.get_value("progress", "level", 1))
		_loaded_attack_power = int(config.get_value("progress", "attack_power", 28 + (player_level - 1) * 4))
		inventory = config.get_value("progress", "inventory", inventory)

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "best_stage", best_stage)
	config.set_value("progress", "current_stage", stage)
	config.set_value("progress", "total_kills", total_kills)
	config.set_value("progress", "gold", gold)
	config.set_value("progress", "exp", exp_points)
	config.set_value("progress", "level", player_level)
	config.set_value("progress", "attack_power", int(player.get("attack_power")) if is_instance_valid(player) else _loaded_attack_power)
	config.set_value("progress", "inventory", inventory)
	config.save(SAVE_PATH)
