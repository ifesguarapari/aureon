extends SceneTree
## Regressão: NPC carpinteiro não pode ocupar o início de outra profissão.

var _checks := 0
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var path := "user://spawn-test-%d.json" % Time.get_ticks_usec()
	game.repository.native_path = path
	for index in range(TradeCatalog.ROLES.size()):
		var role: String = TradeCatalog.ROLES[index]
		game.get_node("%RoleSelect").select(index)
		game._new_game()
		game.get_node("%NewsDialog").hide()
		game._playing = false
		game._set_actor_activity(false)
		# Inclui o caso em que todos os compradores já foram atendidos e voltaram para casa.
		for buyer in game.model.state.intentions:
			game.model.state.intentions[buyer] = []
		game._sync_buyers()
		check(game.player.role == role and game.player.is_player, "controle da profissão " + role)
		var others: Array = game.residents.values()
		others.append(game.get_node("World/Depth/Courier"))
		var clear := true
		for actor in others:
			if actor != game.player and game.player.position.distance_to(actor.position) < 24:
				clear = false
		check(clear, "início sem NPC sobreposto: " + role)
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	print("APRESENTAÇÃO: %d verificações, %d falhas" % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("FALHOU: " + label)
