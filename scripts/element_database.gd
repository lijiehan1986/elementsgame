extends Node
class_name ElementDatabase

const ELEMENTS_PATH := "res://data/elements.json"

var elements: Array = []
var by_symbol: Dictionary = {}


func load_elements() -> void:
	var file := FileAccess.open(ELEMENTS_PATH, FileAccess.READ)
	if file == null:
		push_error("Cannot open element data: %s" % ELEMENTS_PATH)
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_ARRAY:
		push_error("Element data must be an array")
		return
	elements = parsed
	by_symbol.clear()
	for element in elements:
		by_symbol[element["symbol"]] = element


func all_elements() -> Array:
	return elements


func get_element(symbol: String) -> Dictionary:
	return by_symbol.get(symbol, {})


func starter_symbols() -> Array[String]:
	return ["H", "O", "C", "Fe", "Cu", "Na", "Cl"]


func starter_elements() -> Array:
	var result: Array = []
	for symbol in starter_symbols():
		if by_symbol.has(symbol):
			result.append(by_symbol[symbol])
	return result


func discovered_count(discovered: Dictionary) -> int:
	var count := 0
	for symbol in discovered.keys():
		if by_symbol.has(symbol):
			count += 1
	return count
