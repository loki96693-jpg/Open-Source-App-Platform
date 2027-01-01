extends GdUnitTestSuite

const Player = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")


func test_player_starts_with_full_health() -> void:
	var player = Player.new()
	assert_int(player.health).is_equal(100)
	assert_int(player.max_health).is_equal(100)
	player.free()


func test_player_damage_reduces_health_and_grants_invulnerability() -> void:
	var player = Player.new()
	player.take_damage(30)
	assert_int(player.health).is_equal(70)
	assert_float(player.invulnerable).is_equal(0.55)
	player.free()


func test_dash_sets_duration_cooldown_and_invulnerability() -> void:
	var player = Player.new()
	player.start_dash()
	assert_float(player.dash_time).is_equal(0.18)
	assert_float(player.dash_cooldown).is_equal(2.4)
	assert_float(player.invulnerable).is_equal(0.28)
	player.free()


func test_dash_cannot_restart_during_cooldown() -> void:
	var player = Player.new()
	player.start_dash()
	player.dash_time = 0.0
	player.start_dash()
	assert_float(player.dash_time).is_equal(0.0)
	assert_float(player.dash_cooldown).is_equal(2.4)
	player.free()


func test_enemy_takes_damage_without_defeat() -> void:
	var enemy = Enemy.new()
	enemy.take_damage(28)
	assert_int(enemy.health).is_equal(27)
	enemy.free()
