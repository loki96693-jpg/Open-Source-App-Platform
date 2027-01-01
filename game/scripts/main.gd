extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")

var player: CharacterBody3D
var health_label: Label
var wave_label: Label
var message_label: Label
var kills := 0
var wave := 1
var enemies_alive := 0
var spawn_timer := 0.0
var best_wave := 1
const SAVE_PATH := "user://progress.cfg"

func _ready() -> void:
	add_to_group("game")
	_load_progress()
	_setup_input()
	_build_world()
	_build_player()
	_build_hud()
	_start_wave()

func _process(delta: float) -> void:
	spawn_timer += delta
	if enemies_alive == 0 and spawn_timer > 2.0:
		wave += 1
		_start_wave()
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

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "AetherHero"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 0.9, 0)
	player.add_to_group("player")
	add_child(player)

func _start_wave() -> void:
	spawn_timer = 0.0
	var count := mini(3 + wave, 12)
	best_wave = maxi(best_wave, wave)
	_save_progress()
	message_label.text = "WAVE %d  •  ENEMIES INCOMING" % wave if message_label else ""
	for i in range(count):
		var enemy := CharacterBody3D.new()
		enemy.name = "Voidling_%d" % i
		enemy.set_script(ENEMY_SCRIPT)
		var angle := TAU * float(i) / float(count)
		enemy.position = Vector3(cos(angle) * 7.0, 0.8, sin(angle) * 7.0)
		enemy.set("target", player)
		enemy.set("defeated_callback", Callable(self, "_on_enemy_defeated"))
		add_child(enemy)
		enemies_alive += 1

func _on_enemy_defeated() -> void:
	enemies_alive = maxi(0, enemies_alive - 1)
	kills += 1
	_save_progress()
	message_label.text = "VOIDLING DEFEATED  +1"

func _on_player_respawn() -> void:
	enemies_alive = 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	spawn_timer = 2.0

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	health_label = Label.new()
	health_label.position = Vector2(28, 22)
	health_label.add_theme_font_size_override("font_size", 28)
	health_label.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
	root.add_child(health_label)

	wave_label = Label.new()
	wave_label.position = Vector2(28, 60)
	wave_label.add_theme_font_size_override("font_size", 22)
	wave_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
	root.add_child(wave_label)

	message_label = Label.new()
	message_label.position = Vector2(400, 24)
	message_label.size = Vector2(480, 42)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 22)
	message_label.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	root.add_child(message_label)

	_add_hold_button(root, "▲", Vector2(100, 500), "move_forward")
	_add_hold_button(root, "▼", Vector2(100, 620), "move_back")
	_add_hold_button(root, "◀", Vector2(35, 560), "move_left")
	_add_hold_button(root, "▶", Vector2(165, 560), "move_right")
	_add_action_button(root, "ATTACK", Vector2(1040, 550), "attack")
	_add_action_button(root, "BURST", Vector2(1130, 440), "special")
	_add_action_button(root, "DODGE", Vector2(940, 440), "dash")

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

func _update_hud() -> void:
	if not is_instance_valid(player):
		return
	health_label.text = "HP  %d / %d     KILLS  %d" % [int(player.get("health")), int(player.get("max_health")), kills]
	wave_label.text = "WAVE  %d     VOIDLINGS  %d     BEST  %d" % [wave, enemies_alive, best_wave]

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_wave = int(config.get_value("progress", "best_wave", 1))
		kills = int(config.get_value("progress", "total_kills", 0))

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "best_wave", best_wave)
	config.set_value("progress", "total_kills", kills)
	config.save(SAVE_PATH)
