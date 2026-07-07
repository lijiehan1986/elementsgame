extends CanvasLayer
class_name GameHUD

var database: ElementDatabase
var player: PlayerController
var discovered := {}
var element_observation: Dictionary = {}
var mission_label: Label
var observation_label: Label
var progress_label: Label
var quickbar_label: Label
var periodic_map_panel: PanelContainer


func setup(player_ref: PlayerController, element_database: ElementDatabase) -> void:
	player = player_ref
	database = element_database
	name = "GameHUD"
	player.focused_element_changed.connect(_on_focused_element_changed)
	player.mined_element.connect(_on_mined_element)
	_build_ui()
	_update_progress()


func _build_ui() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	mission_label = Label.new()
	mission_label.position = Vector2(24, 18)
	mission_label.size = Vector2(460, 96)
	mission_label.text = "宸宸任务：进入元素新手岛，收集 H、O、Fe、Cu 四种元素方块。线索：先观察方块的分类和原子序数。"
	mission_label.add_theme_font_size_override("font_size", 20)
	root.add_child(mission_label)

	observation_label = Label.new()
	observation_label.position = Vector2(900, 110)
	observation_label.size = Vector2(330, 260)
	observation_label.text = "元素观察面板\n对准元素方块查看信息"
	observation_label.add_theme_font_size_override("font_size", 19)
	root.add_child(observation_label)

	progress_label = Label.new()
	progress_label.position = Vector2(950, 24)
	progress_label.size = Vector2(260, 64)
	progress_label.add_theme_font_size_override("font_size", 22)
	root.add_child(progress_label)

	quickbar_label = Label.new()
	quickbar_label.position = Vector2(320, 650)
	quickbar_label.size = Vector2(620, 48)
	quickbar_label.text = "快捷栏  1:H  2:O  3:C  4:Fe  5:Cu  6:Na  7:Cl   左键挖取  右键放置"
	quickbar_label.add_theme_font_size_override("font_size", 19)
	root.add_child(quickbar_label)

	var map_button := Button.new()
	map_button.position = Vector2(24, 640)
	map_button.size = Vector2(160, 52)
	map_button.text = "118元素地图"
	map_button.pressed.connect(toggle_periodic_map)
	root.add_child(map_button)

	var mine_button := Button.new()
	mine_button.position = Vector2(198, 640)
	mine_button.size = Vector2(96, 52)
	mine_button.text = "挖取"
	mine_button.pressed.connect(player.mine_button_pressed)
	root.add_child(mine_button)

	var place_button := Button.new()
	place_button.position = Vector2(1050, 640)
	place_button.size = Vector2(96, 52)
	place_button.text = "放置"
	place_button.pressed.connect(player.place_button_pressed)
	root.add_child(place_button)

	periodic_map_panel = PanelContainer.new()
	periodic_map_panel.name = "periodic_map"
	periodic_map_panel.position = Vector2(170, 78)
	periodic_map_panel.size = Vector2(940, 540)
	periodic_map_panel.visible = false
	var map_label := Label.new()
	map_label.text = _build_periodic_map_text()
	map_label.add_theme_font_size_override("font_size", 13)
	periodic_map_panel.add_child(map_label)
	root.add_child(periodic_map_panel)


func _build_periodic_map_text() -> String:
	var lines: Array[String] = ["宸宸记录：118元素地图（已点亮元素会显示 *）"]
	var row := ""
	for element in database.all_elements():
		var marker := "*" if discovered.has(element["symbol"]) else "-"
		row += "%s%s%03d " % [marker, element["symbol"], element["atomic_number"]]
		if element["atomic_number"] % 10 == 0:
			lines.append(row)
			row = ""
	if row != "":
		lines.append(row)
	lines.append("安全提醒：放射性/强毒/强腐蚀元素在安全实验室远程观察。")
	return "\n".join(lines)


func _on_focused_element_changed(element: Dictionary) -> void:
	element_observation = element
	if element.is_empty():
		observation_label.text = "元素观察面板\n对准元素方块查看信息\n宸宸提示：先看分类，再猜用途。"
		return
	observation_label.text = "元素观察面板\n%s %s\n原子序数：%s\n分类：%s\n周期：%s  族：%s\n安全：%s\n宸宸线索：这块方块属于哪个家族？" % [
		element["name_zh"],
		element["symbol"],
		element["atomic_number"],
		element["category"],
		element["period"],
		element["group"],
		element["safety"],
	]


func _on_mined_element(element: Dictionary) -> void:
	discovered[element["symbol"]] = true
	mission_label.text = "宸宸：加油，你真棒！你发现了 %s %s。继续收集 H、O、Fe、Cu，点亮 118 元素地图。" % [element["name_zh"], element["symbol"]]
	_update_progress()


func _update_progress() -> void:
	progress_label.text = "118元素进度：%d/118" % database.discovered_count(discovered)


func toggle_periodic_map() -> void:
	periodic_map_panel.visible = not periodic_map_panel.visible
	if periodic_map_panel.visible:
		var label := periodic_map_panel.get_child(0) as Label
		label.text = _build_periodic_map_text()
