extends SceneTree

const MODEL_PATH := "res://art/characters/aether/Aether.glb"

func _initialize() -> void:
	call_deferred("_validate_model")

func _validate_model() -> void:
	if not ResourceLoader.exists(MODEL_PATH):
		print("AETHER_MODEL_CHECK: no custom GLB uploaded; procedural fallback is expected.")
		quit(0)
		return

	var resource := load(MODEL_PATH)
	if not resource is PackedScene:
		push_error("AETHER_MODEL_CHECK: GLB did not import as PackedScene.")
		quit(1)
		return

	var instance := (resource as PackedScene).instantiate()
	if not instance is Node3D:
		push_error("AETHER_MODEL_CHECK: model root must inherit Node3D.")
		instance.free()
		quit(1)
		return

	var meshes := instance.find_children("*", "MeshInstance3D", true, false)
	if meshes.is_empty():
		push_error("AETHER_MODEL_CHECK: model contains no MeshInstance3D nodes.")
		instance.free()
		quit(1)
		return

	var animation_players := instance.find_children("*", "AnimationPlayer", true, false)
	var has_idle := false
	for player in animation_players:
		for animation_name in (player as AnimationPlayer).get_animation_list():
			if String(animation_name).to_lower().contains("idle"):
				has_idle = true
				break

	if not animation_players.is_empty() and not has_idle:
		push_error("AETHER_MODEL_CHECK: AnimationPlayer exists but no animation contains 'idle'.")
		instance.free()
		quit(1)
		return

	print("AETHER_MODEL_CHECK: OK; meshes=%d; animation_players=%d; idle=%s" % [meshes.size(), animation_players.size(), str(has_idle)])
	instance.free()
	quit(0)
