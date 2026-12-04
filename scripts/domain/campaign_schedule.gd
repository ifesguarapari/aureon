class_name CampaignSchedule
extends RefCounted
## Sorteios reproduzíveis sem reposição, respeitando as filas já salvas.


static func agenda(catalog: TradeCatalog, seed_value: int) -> Dictionary:
	var result: Dictionary = {}
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for role in TradeCatalog.ROLES:
		var ids := catalog.ids_for_buyer(role)
		for index in range(ids.size() - 1, 0, -1):
			var other := rng.randi_range(0, index)
			var previous: Variant = ids[index]
			ids[index] = ids[other]
			ids[other] = previous
		result[role] = ids
	return result


static func fill(state: Dictionary, catalog: TradeCatalog, balance: Balance) -> void:
	if state.purchases.size() < balance.max_purchases:
		var own := _next(state, catalog, state.role, "any")
		if not own.is_empty():
			state.purchases.append(own)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.seed) * 1009 + int(state.day) * 37
	var count := (
		balance.storm_intentions
		if (state.role == "carpenter" and int(state.day) == balance.storm_day)
		else 1
	)
	for attempt in range(count):
		var eligible: Array = []
		for buyer in TradeCatalog.ROLES:
			if buyer == state.role or state.intentions[buyer].size() >= balance.max_intentions:
				continue
			if not _next(state, catalog, buyer, state.role).is_empty():
				eligible.append(buyer)
		if eligible.is_empty():
			break
		var chosen: String = eligible[rng.randi_range(0, eligible.size() - 1)]
		state.intentions[chosen].append(_next(state, catalog, chosen, state.role))


static func hidden_events(state: Dictionary, catalog: TradeCatalog) -> Array:
	var result: Array = []
	for buyer in TradeCatalog.ROLES:
		if buyer == state.role:
			continue
		for id in state.agenda[buyer]:
			var item := catalog.event(id)
			if item.seller != state.role and id not in state.completed:
				result.append(id)
				break
	return result


static func _next(
	state: Dictionary, catalog: TradeCatalog, buyer: String, seller: String
) -> String:
	for id in state.agenda[buyer]:
		if id in state.completed or id in state.purchases:
			continue
		if state.intentions.has(buyer) and id in state.intentions[buyer]:
			continue
		if seller == "any" or catalog.event(id).seller == seller:
			return id
	return ""
