class_name SaveValidator
extends RefCounted
# gdlint: disable=max-returns
## Valida todo o envelope antes de permitir mutação ou retomada.


static func valid(data: Variant, catalog: TradeCatalog, balance: Balance) -> bool:
	if not data is Dictionary or data.get("schema_version") != 2:
		return false
	if not data.get("state") is Dictionary or not preferences(data.get("settings")):
		return false
	if not integer(data.get("best_score"), 0, 1000000):
		return false
	var saved: Dictionary = data.state
	if saved.is_empty():
		return true
	if saved.get("role") not in TradeCatalog.ROLES:
		return false
	if not integer(saved.get("seed"), 0, 2147483647) or not integer(saved.get("day"), 1, 30):
		return false
	for key in ["resources", "wellbeing", "prestige"]:
		if not integer(saved.get(key), 0, 10000):
			return false
	for key in ["money", "trades", "npc_trades", "taxes"]:
		if not integer(saved.get(key), 0, 100000000):
			return false
	if saved.get("status") not in ["active", "lost", "won"] or not saved.get("reason") is String:
		return false
	var depleted: bool = int(saved.resources) == 0 or int(saved.wellbeing) == 0
	if (saved.status == "lost") != depleted:
		return false
	if saved.status == "won" and int(saved.day) != balance.campaign_days:
		return false
	if not _position(saved.get("position")) or not _agendas(saved, catalog):
		return false
	if not _queues(saved, catalog, balance) or not _events(saved):
		return false
	var until := balance.storm_day + balance.resource_boost_days - 1
	var boosted: bool = (
		saved.role != "carpenter"
		and int(saved.day) >= balance.storm_day
		and int(saved.day) <= until
	)
	if saved.get("boost_until") != (until if boosted else 0):
		return false
	if boosted and int(saved.resources) != 10000:
		return false
	return _ledger(saved, catalog, balance)


static func preferences(prefs: Variant) -> bool:
	if not prefs is Dictionary:
		return false
	var value: Variant = prefs.get("volume")
	return (
		(value is int or value is float)
		and is_finite(float(value))
		and (
			float(value) >= 0
			and float(value) <= 1
			and prefs.get("muted") is bool
			and prefs.get("reduced_effects") is bool
		)
	)


static func integer(value: Variant, low: int, high: int) -> bool:
	return (
		(value is float or value is int)
		and is_finite(float(value))
		and (float(value) == floorf(float(value)) and float(value) >= low and float(value) <= high)
	)


static func _position(value: Variant) -> bool:
	if not value is Array or value.size() != 2:
		return false
	for coordinate in value:
		if not (coordinate is int or coordinate is float) or not is_finite(float(coordinate)):
			return false
	return (
		float(value[0]) >= 75
		and float(value[0]) <= 825
		and (float(value[1]) >= 240 and float(value[1]) <= 680)
	)


static func _agendas(saved: Dictionary, catalog: TradeCatalog) -> bool:
	if not saved.get("agenda") is Dictionary or saved.agenda.size() != 4:
		return false
	for role in TradeCatalog.ROLES:
		if not saved.agenda.get(role) is Array or saved.agenda[role].size() != 30:
			return false
		var seen: Dictionary = {}
		for id in saved.agenda[role]:
			if not id is String or seen.has(id) or catalog.event(id).get("buyer") != role:
				return false
			seen[id] = true
	return true


static func _queues(saved: Dictionary, catalog: TradeCatalog, balance: Balance) -> bool:
	for key in ["purchases", "completed", "ledger", "events"]:
		if not saved.get(key) is Array:
			return false
	if saved.purchases.size() > balance.max_purchases or saved.completed.size() > 120:
		return false
	if not saved.get("intentions") is Dictionary or saved.intentions.size() != 3:
		return false
	var seen: Dictionary = {}
	for id in saved.completed:
		if not id is String or seen.has(id) or catalog.event(id).is_empty():
			return false
		seen[id] = true
	for id in saved.purchases:
		if not id is String or seen.has(id) or catalog.event(id).get("buyer") != saved.role:
			return false
		seen[id] = true
	for buyer in TradeCatalog.ROLES:
		if buyer == saved.role:
			continue
		if not saved.intentions.get(buyer) is Array:
			return false
		if saved.intentions[buyer].size() > balance.max_intentions:
			return false
		for id in saved.intentions[buyer]:
			if not id is String or seen.has(id):
				return false
			var item := catalog.event(id)
			if item.get("buyer") != buyer or item.get("seller") != saved.role:
				return false
			seen[id] = true
	return true


static func _events(saved: Dictionary) -> bool:
	var expected: Array = ["intro"]
	for pair in [
		[2, "isolation"], [10, "storm"], [15, "inflation"], [20, "tax"], [30, "road_open"]
	]:
		if int(saved.day) >= int(pair[0]):
			expected.append(pair[1])
	return saved.events == expected


static func _ledger(saved: Dictionary, catalog: TradeCatalog, balance: Balance) -> bool:
	if not saved.get("npc_money") is Dictionary or saved.npc_money.size() != 3:
		return false
	var money: Dictionary = {}
	for role in TradeCatalog.ROLES:
		money[role] = balance.initial_money
		if role != saved.role and not integer(saved.npc_money.get(role), -100000000, 100000000):
			return false
	if saved.ledger.size() != saved.completed.size():
		return false
	var taxes := 0
	var player_trades := 0
	var previous_day := 1
	for index in range(saved.ledger.size()):
		var record: Variant = saved.ledger[index]
		if not record is Dictionary or record.get("id") != saved.completed[index]:
			return false
		if not integer(record.get("day"), previous_day, int(saved.day)):
			return false
		previous_day = int(record.day)
		var item := catalog.event(record.id)
		var kind: String = (
			"buy"
			if item.buyer == saved.role
			else ("sell" if item.seller == saved.role else "hidden")
		)
		if record.get("kind") != kind:
			return false
		var price := int(item.price_minor)
		if int(record.day) >= balance.inflation_day:
			price = _percent(price, 100 + balance.inflation_percent)
		var tax := _percent(price, balance.tax_percent) if int(record.day) >= balance.tax_day else 0
		var debit := price + tax if kind != "sell" else price
		var credit := price - tax if kind == "sell" else price
		for pair in [
			["base_price", item.price_minor],
			["market_price", price],
			["tax", tax],
			["buyer_debit", debit],
			["seller_credit", credit]
		]:
			if record.get(pair[0]) != pair[1]:
				return false
		money[item.buyer] = int(money[item.buyer]) - debit
		money[item.seller] = int(money[item.seller]) + credit
		taxes += tax
		if kind != "hidden":
			player_trades += 1
	for role in TradeCatalog.ROLES:
		if money[role] != (saved.money if role == saved.role else saved.npc_money[role]):
			return false
	return (
		taxes == int(saved.taxes)
		and player_trades == int(saved.trades)
		and (saved.ledger.size() - player_trades == int(saved.npc_trades))
	)


@warning_ignore("integer_division")
static func _percent(value: int, percentage: int) -> int:
	return (value * percentage + 50) / 100
