extends CanvasLayer
class_name GameHUD

# UI UX Pro Max: Claymorphism + vibrant block-based educational game HUD.
const COLOR_PRIMARY := Color("#4F46E5")
const COLOR_PRIMARY_DARK := Color("#312E81")
const COLOR_SURFACE := Color("#F8FAFF")
const COLOR_SURFACE_SOFT := Color("#EEF2FF")
const COLOR_BORDER := Color("#C7D2FE")
const COLOR_PANEL_HEADER := Color("#E0E7FF")
const COLOR_PANEL_SHADOW := Color(0.05, 0.08, 0.18, 0.24)
const COLOR_ACCENT := Color("#EA580C")
const COLOR_REWARD := Color("#FACC15")
const COLOR_SUCCESS := Color("#16A34A")
const COLOR_DANGER := Color("#DC2626")
const COLOR_TEXT := Color("#1E1B4B")
const COLOR_MUTED_TEXT := Color("#475569")
const MIN_TOUCH_TARGET := 56
const PANEL_RADIUS := 18

var database
var player
var discovered := {}
var element_observation: Dictionary = {}

var root: Control
var mission_label: Label
var observation_title: Label
var observation_symbol: Label
var observation_facts: Label
var progress_label: Label
var quickbar_container: HBoxContainer
var quickbar_slots: Array = []
var periodic_map_panel: PanelContainer
var periodic_map_grid: GridContainer
var level_select_panel: PanelContainer
var center_reticle: Label


func setup(player_ref, element_database) -> void:
	player = player_ref
	database = element_database
	name = "GameHUD"
	player.focused_element_changed.connect(_on_focused_element_changed)
	player.mined_element.connect(_on_mined_element)
	_build_ui()
	_update_progress()


func _build_ui() -> void:
	root = Control.new()
	root.name = "HUDRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_build_top_mission()
	_build_observation_panel()
	_build_progress_chip()
	_build_action_buttons()
	_build_touch_controls()
	_build_center_reticle()
	_build_quickbar()
	_build_periodic_map_panel()
	_build_level_select_panel()


func _build_top_mission() -> void:
	var panel := _make_panel(Vector2(24, 18), Vector2(520, 124), COLOR_SURFACE)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)

	var title := _make_label("宸宸任务", 22, COLOR_PRIMARY_DARK, true)
	box.add_child(title)

	mission_label = _make_label("进入元素新手岛，收集 H、O、Fe、Cu 四种元素方块。先观察分类和原子序数，再决定怎么用。", 18, COLOR_TEXT, false)
	mission_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(mission_label)


func _build_observation_panel() -> void:
	var panel := _make_panel(Vector2(900, 92), Vector2(340, 300), COLOR_SURFACE)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	observation_title = _make_label("元素观察面板", 22, COLOR_PRIMARY_DARK, true)
	box.add_child(observation_title)

	observation_symbol = _make_label("对准元素方块", 38, COLOR_ACCENT, true)
	box.add_child(observation_symbol)

	observation_facts = _make_label("宸宸提示：先看分类，再猜用途。线索不会直接给答案。", 17, COLOR_TEXT, false)
	observation_facts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(observation_facts)

	var evidence := _make_label("观察 -> 采集 -> 比较 -> 解释", 16, COLOR_MUTED_TEXT, false)
	box.add_child(evidence)


func _build_progress_chip() -> void:
	var panel := _make_panel(Vector2(942, 18), Vector2(298, 58), COLOR_PRIMARY)
	progress_label = _make_label("118元素进度：0/118", 22, Color.WHITE, true)
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	panel.add_child(progress_label)


func _build_action_buttons() -> void:
	var map_button := _make_button("118元素地图", Vector2(24, 636), Vector2(170, MIN_TOUCH_TARGET), Callable(self, "toggle_periodic_map"), COLOR_PRIMARY)
	root.add_child(map_button)

	var mine_button := _make_button("挖取", Vector2(210, 636), Vector2(108, MIN_TOUCH_TARGET), Callable(player, "mine_button_pressed"), COLOR_ACCENT)
	root.add_child(mine_button)

	var place_button := _make_button("放置", Vector2(1132, 636), Vector2(108, MIN_TOUCH_TARGET), Callable(player, "place_button_pressed"), COLOR_SUCCESS)
	root.add_child(place_button)

	var previous_button := _make_button("上一步", Vector2(24, 570), Vector2(108, MIN_TOUCH_TARGET), Callable(self, "_show_previous_hint"), COLOR_SURFACE)
	root.add_child(previous_button)

	var next_button := _make_button("下一步", Vector2(144, 570), Vector2(108, MIN_TOUCH_TARGET), Callable(self, "_show_next_hint"), COLOR_SURFACE)
	root.add_child(next_button)

	var reset_button := _make_button("清空重玩", Vector2(264, 570), Vector2(132, MIN_TOUCH_TARGET), Callable(self, "_reset_session"), COLOR_SURFACE)
	root.add_child(reset_button)

	var level_button := _make_button("选择关卡", Vector2(410, 570), Vector2(132, MIN_TOUCH_TARGET), Callable(self, "toggle_level_select"), COLOR_SURFACE)
	root.add_child(level_button)


func _build_touch_controls() -> void:
	var panel := _make_panel(Vector2(24, 382), Vector2(248, 170), COLOR_SURFACE)
	var touch_pad_root := Control.new()
	touch_pad_root.custom_minimum_size = Vector2(216, 142)
	panel.add_child(touch_pad_root)

	var title := _make_label("触屏移动", 16, COLOR_MUTED_TEXT, true)
	title.position = Vector2(12, 8)
	touch_pad_root.add_child(title)

	var forward_button := _make_hold_button("前", Vector2(96, 38), Vector2(56, 50), Vector2(0, -1), COLOR_PRIMARY)
	touch_pad_root.add_child(forward_button)

	var left_button := _make_hold_button("左", Vector2(36, 92), Vector2(56, 50), Vector2(-1, 0), COLOR_SURFACE)
	touch_pad_root.add_child(left_button)

	var back_button := _make_hold_button("后", Vector2(96, 92), Vector2(56, 50), Vector2(0, 1), COLOR_SURFACE)
	touch_pad_root.add_child(back_button)

	var right_button := _make_hold_button("右", Vector2(156, 92), Vector2(56, 50), Vector2(1, 0), COLOR_SURFACE)
	touch_pad_root.add_child(right_button)

	var auto_button := _make_button("自动靠近", Vector2(282, 448), Vector2(132, MIN_TOUCH_TARGET), Callable(player, "auto_approach_button_pressed"), COLOR_ACCENT)
	root.add_child(auto_button)


func _build_center_reticle() -> void:
	center_reticle = Label.new()
	center_reticle.name = "center_reticle"
	center_reticle.text = "+"
	center_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_reticle.set_anchors_preset(Control.PRESET_CENTER)
	center_reticle.offset_left = -8
	center_reticle.offset_top = -18
	center_reticle.offset_right = 24
	center_reticle.offset_bottom = 18
	center_reticle.add_theme_font_size_override("font_size", 30)
	center_reticle.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	center_reticle.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	center_reticle.add_theme_constant_override("shadow_offset_x", 2)
	center_reticle.add_theme_constant_override("shadow_offset_y", 2)
	root.add_child(center_reticle)


func _build_quickbar() -> void:
	var panel := _make_panel(Vector2(360, 620), Vector2(552, 82), COLOR_SURFACE)
	quickbar_container = HBoxContainer.new()
	quickbar_container.add_theme_constant_override("separation", 8)
	panel.add_child(quickbar_container)
	quickbar_slots.clear()

	var symbols: Array = ["H", "O", "C", "Fe", "Cu", "Na", "Cl"]
	for index in range(symbols.size()):
		var symbol = symbols[index]
		var slot := _make_quickbar_slot(symbol, index + 1)
		quickbar_container.add_child(slot)
		quickbar_slots.append(slot)


func _build_periodic_map_panel() -> void:
	periodic_map_panel = _make_panel(Vector2(150, 70), Vector2(980, 545), COLOR_SURFACE)
	periodic_map_panel.name = "periodic_map"
	periodic_map_panel.visible = false

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	periodic_map_panel.add_child(box)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)

	var title := _make_label("118元素地图", 28, COLOR_PRIMARY_DARK, true)
	header.add_child(title)

	var hint := _make_label("已点亮元素会显示高亮；危险元素进入安全观察。", 17, COLOR_MUTED_TEXT, false)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(hint)

	var close_button := _make_button("关闭", Vector2.ZERO, Vector2(96, MIN_TOUCH_TARGET), Callable(self, "toggle_periodic_map"), COLOR_ACCENT)
	header.add_child(close_button)

	var legend := _make_label("分类颜色：非金属 / 金属 / 卤素 / 稀有气体 / 镧系 / 锕系", 16, COLOR_MUTED_TEXT, false)
	box.add_child(legend)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(940, 410)
	box.add_child(scroll)

	periodic_map_grid = _build_periodic_map_grid()
	scroll.add_child(periodic_map_grid)


func _build_level_select_panel() -> void:
	level_select_panel = _make_panel(Vector2(420, 156), Vector2(440, 356), COLOR_SURFACE)
	level_select_panel.name = "level_select"
	level_select_panel.visible = false

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	level_select_panel.add_child(box)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)

	var title := _make_label("选择关卡", 26, COLOR_PRIMARY_DARK, true)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_button := _make_button("关闭", Vector2.ZERO, Vector2(96, MIN_TOUCH_TARGET), Callable(self, "toggle_level_select"), COLOR_ACCENT)
	header.add_child(close_button)

	var hint := _make_label("测试入口：快速切换到不同元素区域，方便检查孩子能不能顺畅完成观察、采集和点亮。", 16, COLOR_MUTED_TEXT, false)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(hint)

	var levels := [
		{"name": "新手岛", "spawn": Vector3(-4.0, 2.5, 6.0), "look_at": Vector3(-4.0, 1.45, 2.0), "target_symbol": "H", "hint": "新手岛：先对准 H、O、Fe、Cu，观察右侧证据。"},
		{"name": "金属矿坡", "spawn": Vector3(3.0, 2.5, 1.4), "look_at": Vector3(3.0, 1.45, -3.0), "target_symbol": "Fe", "hint": "金属矿坡：比较 Fe 和 Cu 的分类与安全提示。"},
		{"name": "盐湖边", "spawn": Vector3(2.0, 2.5, 7.0), "look_at": Vector3(2.0, 1.45, 4.0), "target_symbol": "Na", "hint": "盐湖边：观察 Na 和 Cl，先看线索再采集。"},
		{"name": "空气高地", "spawn": Vector3(-4.0, 2.5, 5.0), "look_at": Vector3(-4.0, 1.45, 2.0), "target_symbol": "H", "hint": "空气高地：比较 H、O、C 的位置和用途线索。"},
		{"name": "安全实验室", "spawn": Vector3(0, 2.5, -6.5), "look_at": Vector3(0, 1.45, -2.0), "target_symbol": "", "hint": "安全实验室：危险元素只做远程观察，不直接采集。"},
	]
	for level in levels:
		var level_data: Dictionary = level
		var button := _make_button(level_data["name"], Vector2.ZERO, Vector2(396, MIN_TOUCH_TARGET), Callable(), COLOR_SURFACE)
		button.pressed.connect(func(): _select_level(level_data))
		box.add_child(button)


func _build_periodic_map_grid() -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 18
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	for element in database.all_elements():
		var tile := Button.new()
		tile.text = "%s\n%s" % [element["symbol"], element["atomic_number"]]
		tile.custom_minimum_size = Vector2(48, 44)
		tile.focus_mode = Control.FOCUS_ALL
		tile.tooltip_text = "%s %s：%s" % [element["name_zh"], element["symbol"], element["category"]]
		_apply_button_style(tile, _category_color(element["category"]))
		grid.add_child(tile)
	return grid


func _make_panel(position: Vector2, size: Vector2, color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = position
	panel.size = size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_panel_style(panel, color)
	root.add_child(panel)
	return panel


func _apply_panel_style(panel: PanelContainer, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = COLOR_PANEL_HEADER if color == COLOR_SURFACE else color.lightened(0.18)
	style.set_border_width_all(4 if color == COLOR_SURFACE else 3)
	style.set_corner_radius_all(PANEL_RADIUS)
	style.shadow_color = COLOR_PANEL_SHADOW
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 6)
	style.content_margin_left = 16
	style.content_margin_top = 14
	style.content_margin_right = 16
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)


func _make_button(text: String, position: Vector2, size: Vector2, callback: Callable, color: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.position = position
	button.custom_minimum_size = size
	button.size = size
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color.WHITE if color != COLOR_SURFACE else COLOR_PRIMARY_DARK)
	_apply_button_style(button, color)
	if callback.is_valid():
		button.pressed.connect(callback)
	return button


func _make_hold_button(text: String, position: Vector2, size: Vector2, vector: Vector2, color: Color) -> Button:
	var button := _make_button(text, position, size, Callable(), color)
	button.button_down.connect(func(): player.set_touch_move_vector(vector))
	button.button_up.connect(func(): player.set_touch_move_vector(Vector2.ZERO))
	return button


func _apply_button_style(button: Button, color: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = color
	normal.border_color = COLOR_BORDER if color == COLOR_SURFACE else color.darkened(0.25)
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(14)
	normal.shadow_color = Color(0, 0, 0, 0.2)
	normal.shadow_size = 5
	normal.shadow_offset = Vector2(0, 3)
	button.add_theme_stylebox_override("normal", normal)

	var pressed := normal.duplicate()
	pressed.shadow_size = 1
	pressed.shadow_offset = Vector2(0, 1)
	pressed.bg_color = color.darkened(0.08)
	button.add_theme_stylebox_override("pressed", pressed)

	var hover := normal.duplicate()
	hover.bg_color = color.lightened(0.06)
	button.add_theme_stylebox_override("hover", hover)


func _make_header_label(text: String, font_size: int = 22) -> Label:
	var label := _make_label(text, font_size, COLOR_PRIMARY_DARK, true)
	label.custom_minimum_size = Vector2(0, 34)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_PANEL_HEADER
	style.border_color = COLOR_BORDER
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	label.add_theme_stylebox_override("normal", style)
	return label


func _make_status_pill(text: String, color: Color) -> Label:
	var label := _make_label(text, 18, Color.WHITE, true)
	label.custom_minimum_size = Vector2(112, 36)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = color.lightened(0.22)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.shadow_color = COLOR_PANEL_SHADOW
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 2)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	label.add_theme_stylebox_override("normal", style)
	return label


func _make_label(text: String, font_size: int, color: Color, bold: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_color_override("font_shadow_color", Color(1, 1, 1, 0.4))
	return label


func _make_quickbar_slot(symbol: String, slot_number: int) -> Button:
	var element: Dictionary = database.get_element(symbol)
	var slot := Button.new()
	slot.custom_minimum_size = Vector2(68, 58)
	slot.text = "%d\n%s" % [slot_number, symbol]
	slot.tooltip_text = "%s %s" % [element.get("name_zh", symbol), symbol]
	slot.add_theme_font_size_override("font_size", 17)
	slot.add_theme_color_override("font_color", COLOR_PRIMARY_DARK)
	_apply_button_style(slot, _category_color(element.get("category", "nonmetal")).lightened(0.28))
	slot.pressed.connect(func(): player.current_symbol = symbol)
	return slot


func _category_color(category: String) -> Color:
	match category:
		"nonmetal":
			return Color("#5CC8FF")
		"noble_gas":
			return Color("#A78BFA")
		"alkali_metal":
			return Color("#FDBA74")
		"alkaline_earth_metal":
			return Color("#FDE68A")
		"transition_metal":
			return Color("#CBD5E1")
		"post_transition_metal":
			return Color("#86EFAC")
		"metalloid":
			return Color("#67E8F9")
		"halogen":
			return Color("#FDA4AF")
		"lanthanide":
			return Color("#D8B4FE")
		"actinide":
			return Color("#FDBA74")
		_:
			return COLOR_SURFACE_SOFT


func _on_focused_element_changed(element: Dictionary) -> void:
	element_observation = element
	if element.is_empty():
		observation_symbol.text = "观察中"
		observation_facts.text = "对准元素方块查看信息。\n宸宸提示：先看分类，再猜用途。"
		return
	observation_symbol.text = "%s %s" % [element["symbol"], element["name_zh"]]
	observation_facts.text = "原子序数：%s\n分类：%s\n周期：%s  族：%s\n安全：%s\n宸宸线索：它在周期表的哪个区域？" % [
		element["atomic_number"],
		element["category"],
		element["period"],
		element["group"],
		element["safety"],
	]


func _on_mined_element(element: Dictionary) -> void:
	discovered[element["symbol"]] = true
	mission_label.text = "加油，你真棒！发现 %s %s。继续收集 H、O、Fe、Cu，点亮更多元素。" % [element["name_zh"], element["symbol"]]
	_update_progress()


func _update_progress() -> void:
	progress_label.text = "118元素进度：%d/118" % database.discovered_count(discovered)


func toggle_periodic_map() -> void:
	periodic_map_panel.visible = not periodic_map_panel.visible
	if periodic_map_panel.visible:
		level_select_panel.visible = false
		_refresh_periodic_map_grid()


func toggle_level_select() -> void:
	level_select_panel.visible = not level_select_panel.visible
	if level_select_panel.visible:
		periodic_map_panel.visible = false


func _select_level(level_data: Dictionary) -> void:
	player.move_to_region(level_data["spawn"], level_data["look_at"], level_data["target_symbol"])
	level_select_panel.visible = false
	mission_label.text = level_data["hint"]


func _refresh_periodic_map_grid() -> void:
	if periodic_map_grid == null:
		return
	for child in periodic_map_grid.get_children():
		var button := child as Button
		if button == null:
			continue
		var symbol := button.text.split("\n")[0]
		if discovered.has(symbol):
			_apply_button_style(button, COLOR_REWARD)


func _show_previous_hint() -> void:
	mission_label.text = "宸宸回看：先移动到元素方块前，对准它，观察右侧面板。"


func _show_next_hint() -> void:
	mission_label.text = "宸宸下一步：挖取一个元素方块，再打开 118 元素地图看看它被点亮。"


func _reset_session() -> void:
	discovered.clear()
	mission_label.text = "宸宸任务：重新开始。先收集 H、O、Fe、Cu 四种元素方块。"
	_update_progress()
	_refresh_periodic_map_grid()
