extends SceneTree
## Estados controlados e validados para testar datas sem jogar trinta dias na UI.


func _initialize() -> void:
	var fixtures: Dictionary = {}
	for role in TradeCatalog.ROLES:
		var game := at_day(role, 10)
		fixtures[role + "-rain"] = game.snapshot()
	for day in [15, 20]:
		var game := at_day("carpenter", day)
		game.state.purchases = ["carpenter-farmer-08"]
		fixtures["buy-%d" % day] = game.snapshot()
	var selling := at_day("farmer", 20)
	for buyer in selling.state.intentions:
		selling.state.intentions[buyer] = []
	selling.state.intentions.carpenter = ["carpenter-farmer-08"]
	fixtures["sell-20"] = selling.snapshot()
	fixtures["finish-30"] = at_day("carpenter", 30).snapshot()
	for name in fixtures:
		if not GameModel.new().restore(fixtures[name]):
			push_error("Fixture inválida: " + name)
			quit(1)
			return
	DirAccess.make_dir_recursive_absolute("res://.test-results")
	var output := FileAccess.open("res://.test-results/revision-fixtures.json", FileAccess.WRITE)
	output.store_string(JSON.stringify(fixtures))
	output.close()
	print("FIXTURES: %d estados validados" % fixtures.size())
	quit(0)


func at_day(role: String, day: int) -> GameModel:
	var game := GameModel.new()
	game.new_game(role, 1550)
	while int(game.state.day) < day:
		# Saúde controlada de fixture; não representa uma trajetória real de sobrevivência.
		game.state.wellbeing = 10000
		game.advance_day()
	return game
