extends SceneTree
## Regressão contra regras revisadas e todas as linhas da planilha.

var _checks := 0
var _failures := 0


func _initialize() -> void:
	for pair in [
		["move_left", KEY_LEFT],
		["move_right", KEY_RIGHT],
		["move_up", KEY_UP],
		["move_down", KEY_DOWN]
	]:
		check(
			InputMap.action_get_events(pair[0]).any(
				func(event): return event is InputEventKey and event.physical_keycode == pair[1]
			),
			"mapeamento da seta: " + str(pair[0])
		)
	_test_catalog_transactions()
	_test_prices_and_failure()
	_test_queues_and_calendar()
	_test_save()
	_test_campaigns()
	print("DOMÍNIO REVISADO: %d verificações, %d falhas" % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_transactions() -> void:
	var reference := GameModel.new()
	check(reference.catalog.entries.size() == 120, "120 registros importados")
	for row in reference.catalog.entries:
		var buyer := GameModel.new()
		check(buyer.new_game(row.buyer), "profissão compradora selecionável")
		buyer.state.purchases = [row.id]
		check(buyer.transact("buy", row.id).ok, "compra da linha %d" % int(row.source_row))
		check(buyer.state.money == 2500 - int(row.price_minor), "preço exato XLSX")
		check(buyer.state.wellbeing == 5000 + int(row.wellbeing_units), "efeito exato XLSX")
		check(
			buyer.state.resources == 5000 and buyer.state.prestige == 5000,
			"compra não concede recursos/prestígio"
		)
		var before := buyer.snapshot()
		check(
			not buyer.transact("buy", row.id).ok and buyer.snapshot() == before,
			"compra idempotente e atômica"
		)
		var seller := GameModel.new()
		seller.new_game(row.seller)
		for role in seller.state.intentions:
			seller.state.intentions[role] = []
		seller.state.intentions[row.buyer] = [row.id]
		check(seller.transact("sell", row.id).ok, "venda derivada da compra de outro morador")
		check(seller.state.money == 2500 + int(row.price_minor), "receita da linha XLSX")
		check(
			seller.state.resources == 5000 - int(row.resource_cost_units), "custo de conversão 1,5"
		)
		check(
			seller.state.wellbeing == 5000 and seller.state.prestige == 5000,
			"venda não altera bem-estar/prestígio"
		)
		before = seller.snapshot()
		check(
			not seller.transact("sell", row.id).ok and seller.snapshot() == before,
			"recompensa única"
		)
		check(total(seller) == 10000, "circulação conserva 100 réis")
	check(GameModel.number(450) == "4,5" and GameModel.number(50) == "0,5", "frações exibidas")


func _test_prices_and_failure() -> void:
	var game := GameModel.new()
	game.new_game("carpenter")
	var id := "carpenter-farmer-08"
	game.state.purchases = [id]
	game.state.day = 14
	check(game.quote("buy", id).amount == 50, "véspera da inflação")
	game.state.day = 15
	check(game.quote("buy", id).amount == 60, "20% sem arredondar réis inteiros")
	game.state.day = 20
	var bill := game.quote("buy", id)
	check(
		bill.market_price == 60 and bill.tax == 6 and bill.amount == 66,
		"compra 0,50 × 1,20 × 1,10 = 0,66"
	)
	check(game.transact("buy", id).ok and game.state.money == 2434, "cobrança fracionária")
	var historical: Array = game.state.ledger.duplicate(true)
	game.state.day = 30
	check(game.state.ledger == historical, "histórico não muda retroativamente")
	game.new_game("farmer")
	game.state.day = 20
	game.state.intentions.carpenter = [id]
	bill = game.quote("sell", id)
	check(
		bill.market_price == 60 and bill.amount == 54 and bill.tax == 6,
		"venda 0,50 × 1,20 × 0,90 = 0,54"
	)
	game.state.npc_money.carpenter = 0
	check(game.transact("sell", id).ok, "saldo NPC não bloqueia venda")
	check(
		game.state.npc_money.carpenter == -60 and game.state.resources == 4550,
		"saldo de referência e perda de 4,5 pontos"
	)
	game.new_game("carpenter")
	game.state.purchases = [id]
	game.state.money = 0
	var before := game.snapshot()
	check(
		not game.transact("buy", id).ok and game.snapshot() == before, "saldo insuficiente atômico"
	)
	game.state.money = 50
	game.transact("buy", id)
	check(game.state.money == 0 and game.state.status == "active", "dinheiro zero não derrota")
	game.new_game("carpenter")
	game.state.purchases = [
		"carpenter-smith-08", "carpenter-tailor-09", "carpenter-tailor-04", "carpenter-tailor-01"
	]
	for purchase in game.state.purchases.duplicate():
		game.transact("buy", purchase)
	var cashless := GameModel.new()
	check(
		game.state.money == 0 and cashless.restore(game.snapshot()),
		"partida sem dinheiro continua válida para salvar e retomar"
	)
	game.new_game("farmer")
	game.state.intentions.carpenter = [id]
	game.state.resources = 450
	game.transact("sell", id)
	check(game.state.status == "lost" and game.state.resources == 0, "recursos zero derrota")
	game.new_game("farmer")
	game.state.intentions.carpenter = [id]
	game.state.resources = 400
	before = game.snapshot()
	check(
		not game.transact("sell", id).ok and game.snapshot() == before,
		"falta de recursos não remove intenção"
	)
	game.new_game()
	game.state.wellbeing = 500
	game.advance_day()
	check(game.state.status == "lost", "bem-estar zero derrota")
	game.new_game()
	game.state.prestige = 0
	game.advance_day()
	check(game.state.status == "active", "prestígio zero não derrota")
	check(not game.new_game("courier"), "carteiro não jogável")


func _test_queues_and_calendar() -> void:
	var game := GameModel.new()
	game.new_game("carpenter", 18)
	var oldest: String = game.state.purchases[0]
	for day in range(15):
		game.state.wellbeing = 10000
		game.advance_day()
		check(game.state.purchases.size() <= 5, "limite cinco desejos")
		for queue in game.state.intentions.values():
			check(queue.size() <= 3, "limite três intenções por comprador")
	check(oldest in game.state.purchases, "desejo persiste através dos dias e inflação")
	check(game.state.purchases.size() == 5 and game.offers("sell").size() == 9, "filas acumulam")
	check(game.state.npc_trades > 0 and total(game) == 10000, "simulação oculta e circulação")
	var pending: Dictionary = game.state.intentions.duplicate(true)
	var first: Dictionary = game.offers("sell")[0]
	game.state.resources = 10000
	game.transact("sell", first.id)
	check(
		game.state.intentions[first.role].size() == pending[first.role].size() - 1,
		"atender uma intenção preserva as outras"
	)
	game.state.wellbeing = 10000
	game.advance_day()
	check(
		game.state.intentions[first.role].size() == 3 and game.offers("sell").size() == 9,
		"comprador não lotado continua elegível enquanto outros estão cheios"
	)
	var consecutive := false
	for seed_value in range(1, 31):
		var trial := GameModel.new()
		trial.new_game("smith", seed_value)
		var initial: Dictionary = trial.offers("sell")[0]
		trial.advance_day()
		for item in trial.offers("sell"):
			if item.id != initial.id and item.role == initial.role:
				consecutive = true
	check(consecutive, "mesmo morador pode gerar intenção em dias consecutivos")
	for role in TradeCatalog.ROLES:
		var rain := GameModel.new()
		rain.new_game(role, 22)
		reach_day(rain, 9)
		for buyer in rain.state.intentions:
			rain.state.intentions[buyer] = []
		rain.advance_day()
		check(rain.state.day == 10 and "storm" in rain.state.events, "marco dia 10")
		if role == "carpenter":
			check(
				rain.offers("sell").size() == 3 and not rain.resource_boost(),
				"mais encomendas na chuva"
			)
		else:
			check(
				rain.state.resources == 10000 and rain.state.boost_until == 14,
				"recursos por cinco dias"
			)
			for day in range(10, 15):
				if not rain.offers("sell").is_empty():
					var order: Dictionary = rain.offers("sell")[0]
					check(
						(
							order.resources == order.catalog_resources
							and order.replenishment == order.resources
						),
						"chuva preserva conversão 1,5 e repõe o consumo"
					)
					rain.transact("sell", order.id)
				check(
					rain.state.resources == 10000, "venda durante reposição mantém recursos máximos"
				)
				rain.state.wellbeing = 10000
				rain.advance_day()
			check(not rain.resource_boost() and rain.state.day == 15, "reposição termina no dia 15")
	var another := GameModel.new()
	var identical := GameModel.new()
	another.new_game("smith", 77)
	identical.new_game("smith", 77)
	check(another.snapshot() == identical.snapshot(), "mesma semente reproduz sorteio")
	var variation := GameModel.new()
	variation.new_game("smith", 78)
	check(another.state.agenda != variation.state.agenda, "sementes diferentes variam eventos")
	check(another.state.events == ["intro"], "tutorial dia 1")
	another.advance_day()
	check(another.state.events == ["intro", "isolation"], "isolamento apenas dia 2")
	reach_day(another, 20)
	var money: int = another.state.money
	another.advance_day()
	check(another.state.money == money, "sem tributo diário fixo")
	reach_day(another, 30)
	check(
		"road_open" in another.state.events and another.state.status == "active",
		"abertura anunciada durante dia 30"
	)
	another.state.wellbeing = 500
	another.advance_day()
	check(another.state.status == "lost", "derrota precede vitória no dia 30")


func _test_save() -> void:
	var game := GameModel.new()
	game.new_game("tailor", 101)
	game.transact("buy", game.state.purchases[0])
	game.transact("sell", game.offers("sell")[0].id)
	game.advance_day()
	var data: Variant = JSON.parse_string(JSON.stringify(game.snapshot()))
	var resumed := GameModel.new()
	check(resumed.restore(data), "save v2 com filas e histórico restaura")
	check(JSON.parse_string(JSON.stringify(resumed.snapshot())) == data, "retomada exata")
	game.advance_day()
	resumed.advance_day()
	check(
		(
			JSON.parse_string(JSON.stringify(game.snapshot()))
			== JSON.parse_string(JSON.stringify(resumed.snapshot()))
		),
		"sorteio futuro e economia preservados"
	)
	var before := resumed.snapshot()
	data.state.intentions["carpenter"].append("smith-farmer-01")
	check(
		not resumed.restore(data) and resumed.snapshot() == before,
		"fila inválida recusada sem mutar"
	)
	data = game.snapshot()
	data.state.money += 1
	check(not resumed.restore(data), "dinheiro adulterado não confere com histórico")
	data = game.snapshot()
	data.schema_version = 1
	check(not resumed.restore(data), "formato legado não é convertido silenciosamente")
	var empty := GameModel.new()
	check(empty.restore(empty.snapshot()), "preferências sem campanha também persistem")


func _test_campaigns() -> void:
	for role in TradeCatalog.ROLES:
		var game := GameModel.new()
		game.new_game(role, 1550)
		for day in range(30):
			# Política de teste: vender com margem de recursos; comprar pelo benefício/preço.
			var sales := game.offers("sell")
			sales.sort_custom(
				func(a, b): return a.amount * b.catalog_resources > b.amount * a.catalog_resources
			)
			for sale in sales:
				if int(game.state.resources) > int(sale.resources) + 3000:
					game.transact("sell", sale.id)
			var purchases := game.offers("buy")
			purchases.sort_custom(
				func(a, b): return a.wellbeing * b.amount > b.wellbeing * a.amount
			)
			for purchase in purchases:
				if (
					int(game.state.wellbeing) <= 5500
					and int(game.state.money) >= int(purchase.amount)
				):
					game.transact("buy", purchase.id)
			game.advance_day()
			if game.state.status == "lost":
				break
		check(game.state.status == "won", "campanha jogável de 30 dias: " + role)
		check(total(game) == 10000, "circulação preservada até encerramento")
		var resumed := GameModel.new()
		check(
			resumed.restore(JSON.parse_string(JSON.stringify(game.snapshot()))),
			"resultado final válido: " + role
		)


func reach_day(game: GameModel, target: int) -> void:
	while int(game.state.day) < target and game.state.status == "active":
		game.state.wellbeing = 10000
		game.advance_day()


func total(game: GameModel) -> int:
	var sum: int = game.state.money + game.state.taxes
	for amount in game.state.npc_money.values():
		sum += int(amount)
	return sum


func check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("FALHOU: " + label)
