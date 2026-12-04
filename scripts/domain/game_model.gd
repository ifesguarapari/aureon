class_name GameModel
extends RefCounted
# gdlint: disable=max-returns
## Economia da revisão PDF/XLSX. Inteiros em centésimos; apresentação separada.

const SCHEMA_VERSION := 2
const SETTINGS_DEFAULT := {"volume": 0.65, "muted": false, "reduced_effects": false}
const EVENT_DAYS := {
	1: "intro", 2: "isolation", 10: "storm", 15: "inflation", 20: "tax", 30: "road_open"
}

var balance: Balance
var catalog: TradeCatalog
var state: Dictionary = {}
var settings: Dictionary = SETTINGS_DEFAULT.duplicate()
var best_score: int = 0


func _init(config: Balance = null) -> void:
	balance = config if config != null else load("res://data/balance.tres")
	catalog = load("res://data/trade_catalog.tres")
	catalog.load_content()


func new_game(role: String = "carpenter", seed_value: int = 1550) -> bool:
	if role not in TradeCatalog.ROLES or not catalog.error.is_empty():
		return false
	state = {
		"role": role,
		"seed": seed_value,
		"day": 1,
		"resources": balance.initial_indicator,
		"wellbeing": balance.initial_indicator,
		"prestige": balance.initial_indicator,
		"money": balance.initial_money,
		"npc_money": {},
		"agenda": CampaignSchedule.agenda(catalog, seed_value),
		"purchases": [],
		"intentions": {},
		"completed": [],
		"ledger": [],
		"events": [],
		"boost_until": 0,
		"status": "active",
		"reason": "",
		"position": [470.0, 510.0],
		"trades": 0,
		"npc_trades": 0,
		"taxes": 0
	}
	for other in TradeCatalog.ROLES:
		if other != role:
			state.npc_money[other] = balance.initial_money
			state.intentions[other] = []
	_enter_day()
	return true


func offers(kind: String) -> Array:
	var result: Array = []
	if state.is_empty():
		return result
	var ids: Array = state.purchases.duplicate()
	if kind == "sell":
		ids.clear()
		for buyer in TradeCatalog.ROLES:
			if state.intentions.has(buyer):
				ids.append_array(state.intentions[buyer])
	for id in ids:
		result.append(quote(kind, id))
	return result


func quote(kind: String, id: String) -> Dictionary:
	var item := catalog.event(id)
	if item.is_empty() or state.is_empty():
		return {}
	var price := market_price(int(item.price_minor), int(state.day))
	var tax := _percent(price, balance.tax_percent) if int(state.day) >= balance.tax_day else 0
	var buying := kind == "buy"
	return {
		"id": id,
		"kind": kind,
		"title": item.product,
		"role": item.seller if buying else item.buyer,
		"narrative": item.narrative,
		"base_price": int(item.price_minor),
		"market_price": price,
		"tax": tax,
		"amount": price + tax if buying else price - tax,
		"wellbeing": int(item.wellbeing_units) if buying else 0,
		"resources": 0 if buying else int(item.resource_cost_units),
		"replenishment": int(item.resource_cost_units) if not buying and resource_boost() else 0,
		"catalog_resources": int(item.resource_cost_units),
		"day": int(state.day)
	}


func market_price(base: int, day: int) -> int:
	return _percent(base, 100 + balance.inflation_percent) if day >= balance.inflation_day else base


func resource_boost() -> bool:
	return not state.is_empty() and int(state.boost_until) >= int(state.day)


func transact(kind: String, id: String) -> Dictionary:
	if state.is_empty() or state.status != "active":
		return _result(false, "Esta partida já terminou.")
	if kind not in ["buy", "sell"]:
		return _result(false, "Negociação desconhecida.")
	var ids: Array = state.purchases if kind == "buy" else _intention_ids()
	if id not in ids or id in state.completed:
		return _result(false, "Esta negociação não está pendente ou já foi atendida.")
	var bill := quote(kind, id)
	if kind == "buy" and int(state.money) < int(bill.amount):
		return _result(false, "Réis insuficientes para esta compra.")
	if kind == "sell" and int(state.resources) < int(bill.resources):
		return _result(false, "Recursos insuficientes. O comprador continuará esperando.")
	# Nenhum saldo NPC bloqueia uma operação. Todos os efeitos seguem a validação.
	_book(id, kind, bill)
	if kind == "buy":
		state.wellbeing = mini(10000, int(state.wellbeing) + int(bill.wellbeing))
		state.purchases.erase(id)
	else:
		state.resources = 10000 if resource_boost() else int(state.resources) - int(bill.resources)
		state.intentions[bill.role].erase(id)
	state.trades = int(state.trades) + 1
	_evaluate_failure()
	return _result(
		true,
		"%s: %s%s réis." % [bill.title, "−" if kind == "buy" else "+", number(int(bill.amount))]
	)


func advance_day() -> Dictionary:
	if state.is_empty() or state.status != "active":
		return _result(false, "Inicie outra jornada para continuar.")
	var previous_day := int(state.day)
	for id in CampaignSchedule.hidden_events(state, catalog):
		_book(id, "hidden", quote("buy", id))
		state.npc_trades = int(state.npc_trades) + 1
	state.resources = (
		10000
		if resource_boost()
		else clampi(int(state.resources) + balance.daily_resources, 0, 10000)
	)
	state.wellbeing = maxi(0, int(state.wellbeing) + balance.daily_wellbeing)
	state.prestige = maxi(0, int(state.prestige) + balance.daily_prestige)
	_evaluate_failure()
	if state.status == "active" and int(state.day) == balance.campaign_days:
		state.status = "won"
		state.reason = "Você atravessou os 30 dias. A estrada aberta traz uma nova etapa para a vila."
		best_score = maxi(best_score, score())
	elif state.status == "active":
		state.day = int(state.day) + 1
		_enter_day()
	var result := _result(
		true,
		"Dia encerrado. Recursos e necessidades foram atualizados; suas pendências continuam disponíveis."
	)
	result["news"] = (
		current_news() if int(state.day) != previous_day and EVENT_DAYS.has(int(state.day)) else ""
	)
	return result


func _book(id: String, kind: String, bill: Dictionary) -> void:
	var item := catalog.event(id)
	var debit: int = bill.market_price + bill.tax if kind != "sell" else bill.market_price
	var credit: int = bill.market_price - bill.tax if kind == "sell" else bill.market_price
	if item.buyer == state.role:
		state.money = int(state.money) - debit
	else:
		state.npc_money[item.buyer] = int(state.npc_money[item.buyer]) - debit
	if item.seller == state.role:
		state.money = int(state.money) + credit
	else:
		state.npc_money[item.seller] = int(state.npc_money[item.seller]) + credit
	state.taxes = int(state.taxes) + int(bill.tax)
	state.completed.append(id)
	state.ledger.append(
		{
			"id": id,
			"kind": kind,
			"day": int(state.day),
			"base_price": bill.base_price,
			"market_price": bill.market_price,
			"tax": bill.tax,
			"buyer_debit": debit,
			"seller_credit": credit
		}
	)


func _enter_day() -> void:
	var id: String = EVENT_DAYS.get(int(state.day), "")
	if not id.is_empty() and id not in state.events:
		state.events.append(id)
	if int(state.day) == balance.storm_day and state.role != "carpenter":
		state.boost_until = balance.storm_day + balance.resource_boost_days - 1
		state.resources = 10000
	if int(state.boost_until) < int(state.day):
		state.boost_until = 0
	CampaignSchedule.fill(state, catalog, balance)


func _evaluate_failure() -> void:
	if int(state.resources) <= 0 or int(state.wellbeing) <= 0:
		state.status = "lost"
		state.reason = (
			"Seus recursos chegaram a zero."
			if int(state.resources) <= 0
			else ("Seu bem-estar chegou a zero. Reserve parte da renda para atender às necessidades.")
		)


func _intention_ids() -> Array:
	var ids: Array = []
	for queue in state.intentions.values():
		ids.append_array(queue)
	return ids


func current_news() -> String:
	if state.is_empty():
		return ""
	var day := int(state.day)
	if day == 1:
		return (
			"Bem-vindo à vila! Recursos, bem-estar, prestígio e dinheiro acompanham sua jornada. "
			+ "A aba Compras reúne suas necessidades; compradores esperam no poço para negociar. "
			+ "Atenda aos desejos quando achar melhor e equilibre o seu ofício durante 30 dias."
		)
	if day == 2:
		return (
			"As chuvas fecharam a estrada para animais de carga. O abastecimento "
			+ "terrestre foi interrompido. Precisaremos dos estoques da vila."
		)
	if day == 10:
		return {
			"carpenter":
			"A grande chuva danificou telhados. Mais moradores procuram o seu trabalho de carpintaria.",
			"farmer":
			"A chuva favoreceu as plantações e os animais. Há boa produção de ovos, leite e legumes.",
			"smith": "O rio subiu e pequenas embarcações trouxeram sua encomenda de metais.",
			"tailor":
			"A elevação do rio permitiu a chegada de sua encomenda de tecidos e materiais de costura."
		}[state.role]
	if day == 15:
		return (
			"Os estoques diminuíram com o isolamento. A inflação local elevou os "
			+ "preços das mercadorias."
		)
	if day == 20:
		return (
			"O governo português determinou a cobrança de impostos sobre as "
			+ "negociações para financiar uma nova estrada."
		)
	if day == 30:
		return (
			"A estrada foi liberada! O transporte poderá ser retomado e novas "
			+ "oportunidades virão depois desta jornada."
		)
	return (
		"Os moradores continuam negociando. Compare suas necessidades com o "
		+ "trabalho que consegue oferecer."
	)


func score() -> int:
	return (
		roundi((int(state.money) + int(state.wellbeing) + int(state.prestige)) / 100.0)
		+ int(state.trades) * 10
	)


func snapshot() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"state": state.duplicate(true),
		"settings": settings.duplicate(),
		"best_score": best_score
	}


func restore(data: Variant) -> bool:
	if not SaveValidator.valid(data, catalog, balance):
		return false
	state = data.state.duplicate(true)
	settings = data.settings.duplicate()
	best_score = int(data.best_score)
	return true


func restore_preferences(data: Variant) -> void:
	if data is Dictionary and SaveValidator.preferences(data.get("settings")):
		settings = data.settings.duplicate()
		if SaveValidator.integer(data.get("best_score"), 0, 1000000):
			best_score = int(data.best_score)


static func number(value: int) -> String:
	var absolute := absi(value)
	var whole := int(absolute / 100.0)
	var fraction := absolute % 100
	var result := str(whole)
	if fraction > 0:
		result += ",%02d" % fraction
		if fraction % 10 == 0:
			result = result.left(-1)
	return ("−" if value < 0 else "") + result


@warning_ignore("integer_division")
func _percent(value: int, percentage: int) -> int:
	return (value * percentage + 50) / 100


func _result(ok: bool, message: String) -> Dictionary:
	return {"ok": ok, "message": message}
