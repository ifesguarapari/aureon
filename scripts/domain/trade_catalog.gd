class_name TradeCatalog
extends Resource
# gdlint: disable=max-returns
## Catálogo imutável importado da planilha, com origem de cada registro.

const ROLES := ["farmer", "smith", "tailor", "carpenter"]
const ROLE_LABELS := {
	"farmer": "Fazendeiro", "smith": "Ferreiro", "tailor": "Alfaiate", "carpenter": "Carpinteiro"
}

@export_file("*.json") var source_path := "res://data/transactions.json"
var entries: Array = []
var error := ""
var _by_id: Dictionary = {}


func load_content() -> bool:
	if not entries.is_empty():
		return true
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(source_path))
	if not data is Dictionary or not data.get("events") is Array:
		error = "Catálogo de transações inválido."
		return false
	if data.events.size() != 120:
		error = "O catálogo deve conter as 120 transações da planilha."
		return false
	var pairs: Dictionary = {}
	var products: Dictionary = {}
	for item in data.events:
		if not _valid_event(item) or _by_id.has(item.id):
			error = "Registro ou ID inválido no catálogo."
			return false
		var values := [item.price_minor, item.wellbeing_units, item.resource_cost_units]
		if products.has(item.product) and products[item.product] != values:
			error = "Produto repetido com valores inconsistentes."
			return false
		products[item.product] = values
		var pair: String = item.buyer + "/" + item.seller
		pairs[pair] = int(pairs.get(pair, 0)) + 1
		_by_id[item.id] = item
	if pairs.size() != 12 or pairs.values().any(func(count): return count != 10):
		error = "A distribuição deve ser de dez compras por par de moradores."
		return false
	entries = data.events
	return true


func event(id: String) -> Dictionary:
	return _by_id.get(id, {}).duplicate(true)


func ids_for_buyer(role: String) -> Array:
	var ids: Array = []
	for item in entries:
		if item.buyer == role:
			ids.append(item.id)
	return ids


func _valid_event(item: Variant) -> bool:
	if not item is Dictionary:
		return false
	for key in ["id", "buyer", "seller", "product", "narrative"]:
		if not item.get(key) is String or item[key].is_empty():
			return false
	if item.buyer not in ROLES or item.seller not in ROLES or item.buyer == item.seller:
		return false
	for key in ["price_minor", "wellbeing_units", "resource_cost_units", "ordinal", "source_row"]:
		var value: Variant = item.get(key)
		if not (value is float or value is int) or not is_finite(float(value)):
			return false
		if float(value) != floorf(float(value)) or float(value) <= 0:
			return false
	return int(item.resource_cost_units) * 2 == int(item.wellbeing_units) * 3
