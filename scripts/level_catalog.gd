extends RefCounted
class_name LevelCatalog

const LEVELS := [
	{
		"id": "starter_island",
		"name": "新手岛",
		"spawn": Vector3(-4.0, 2.5, 6.0),
		"look_at": Vector3(-4.0, 1.45, 2.0),
		"target_symbol": "H",
		"hint": "新手岛：先对准 H、O、Fe、Cu，观察右侧证据。"
	},
	{
		"id": "metal_slope",
		"name": "金属矿坡",
		"spawn": Vector3(3.0, 2.5, 1.4),
		"look_at": Vector3(3.0, 1.45, -3.0),
		"target_symbol": "Fe",
		"hint": "金属矿坡：比较 Fe 和 Cu 的分类与安全提示。"
	},
	{
		"id": "salt_lake",
		"name": "盐湖边",
		"spawn": Vector3(2.0, 2.5, 7.0),
		"look_at": Vector3(2.0, 1.45, 4.0),
		"target_symbol": "Na",
		"hint": "盐湖边：观察 Na 和 Cl，先看线索再采集。"
	},
	{
		"id": "air_highland",
		"name": "空气高地",
		"spawn": Vector3(-4.0, 2.5, 5.0),
		"look_at": Vector3(-4.0, 1.45, 2.0),
		"target_symbol": "H",
		"hint": "空气高地：比较 H、O、C 的位置和用途线索。"
	},
	{
		"id": "safety_lab",
		"name": "安全实验室",
		"spawn": Vector3(0.0, 2.5, -6.5),
		"look_at": Vector3(0.0, 1.45, -2.0),
		"target_symbol": "",
		"observation_only": true,
		"hint": "安全实验室：危险元素先远程观察，不直接采集。"
	},
]


static func all_levels() -> Array:
	return LEVELS.duplicate(true)


static func playable_target_symbols() -> Array[String]:
	var symbols: Array[String] = []
	for level in LEVELS:
		var symbol: String = level.get("target_symbol", "")
		if symbol != "" and not symbols.has(symbol):
			symbols.append(symbol)
	return symbols
