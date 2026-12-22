extends Control

const BG := Color("#182334")
const PANEL := Color("#26384d")
const PANEL_DARK := Color("#1e2d40")
const GOLD := Color("#f4c76b")
const TEXT := Color("#f5f2e9")
const MUTED := Color("#b7c3d1")
const GREEN := Color("#79c99a")

var gold := 650
var wood := 900
var stone := 500
var food := 700
var town_hall_level := 1
var building_levels := {"Gold Mine": 1, "Wood Camp": 1, "Barracks": 1, "Archer Tower": 1}
var troops := 0
var save_path := "user://silver_clash_save.cfg"
var production_tick := 0.0
var last_save_time := 0
var status_label: Label
var resources_label: Label
var buildings_box: VBoxContainer

func _ready() -> void:
	_load_game()
	_build_interface()
	_refresh()

func _process(delta: float) -> void:
	production_tick += delta
	if production_tick >= 10.0:
		production_tick = 0.0
		_collect_production(10)
		_save_game()

func _collect_production(seconds: int) -> void:
	gold += int(building_levels.get("Gold Mine", 1)) * 5 * seconds / 10
	wood += int(building_levels.get("Wood Camp", 1)) * 4 * seconds / 10
	food += 3 * seconds / 10
	_refresh()

func _save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("village", "gold", gold)
	config.set_value("village", "wood", wood)
	config.set_value("village", "stone", stone)
	config.set_value("village", "food", food)
	config.set_value("village", "troops", troops)
	config.set_value("village", "town_hall_level", town_hall_level)
	config.set_value("village", "building_levels", building_levels)
	config.set_value("village", "saved_at", int(Time.get_unix_time_from_system()))
	config.save(save_path)

func _load_game() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	gold = int(config.get_value("village", "gold", gold))
	wood = int(config.get_value("village", "wood", wood))
	stone = int(config.get_value("village", "stone", stone))
	food = int(config.get_value("village", "food", food))
	troops = int(config.get_value("village", "troops", troops))
	town_hall_level = int(config.get_value("village", "town_hall_level", town_hall_level))
	building_levels = config.get_value("village", "building_levels", building_levels)
	last_save_time = int(config.get_value("village", "saved_at", Time.get_unix_time_from_system()))
	var away_seconds := clampi(int(Time.get_unix_time_from_system()) - last_save_time, 0, 28800)
	if away_seconds > 0:
		gold += int(building_levels.get("Gold Mine", 1)) * 5 * away_seconds / 10
		wood += int(building_levels.get("Wood Camp", 1)) * 4 * away_seconds / 10
		food += 3 * away_seconds / 10

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 14)
	root.add_theme_constant_override("margin_left", 24)
	root.add_theme_constant_override("margin_right", 24)
	root.add_theme_constant_override("margin_top", 20)
	root.add_theme_constant_override("margin_bottom", 20)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new()
	title.text = "⚔  SILVER CLASH"
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_font_size_override("font_size",  thirty_two())
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	resources_label = Label.new()
	resources_label.add_theme_color_override("font_color", TEXT)
	resources_label.add_theme_font_size_override("font_size", 20)
	header.add_child(resources_label)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	root.add_child(body)

	var village_panel := _panel()
	village_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	village_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(village_panel)
	var village_content := VBoxContainer.new()
	village_content.add_theme_constant_override("separation", 12)
	village_panel.add_child(village_content)
	var village_title := _label("YOUR VILLAGE", 24, GOLD)
	village_content.add_child(village_title)
	var description := _label("Build your settlement, collect resources and prepare your army.", 15, MUTED)
	village_content.add_child(description)

	var map := GridContainer.new()
	map.columns = 2
	map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map.add_theme_constant_override("h_separation", 12)
	map.add_theme_constant_override("v_separation", 12)
	village_content.add_child(map)
	_add_map_tile(map, "🏰", "Town Hall", "Core of your village")
	_add_map_tile(map, "🪙", "Gold Mine", "Produces gold")
	_add_map_tile(map, "🪵", "Wood Camp", "Produces wood")
	_add_map_tile(map, "⚔", "Barracks", "Train your troops")
	_add_map_tile(map, "🏹", "Archer Tower", "Protect your village")
	_add_map_tile(map, "🌾", "Farm", "Food supplies")

	var side := VBoxContainer.new()
	side.custom_minimum_size.x = 340
	side.add_theme_constant_override("separation", 12)
	body.add_child(side)

	var upgrade_panel := _panel()
	side.add_child(upgrade_panel)
	var upgrade_content := VBoxContainer.new()
	upgrade_content.add_theme_constant_override("separation", 8)
	upgrade_panel.add_child(upgrade_content)
	upgrade_content.add_child(_label("BUILDINGS & UPGRADES", 19, GOLD))
	buildings_box = VBoxContainer.new()
	buildings_box.add_theme_constant_override("separation", 6)
	upgrade_content.add_child(buildings_box)

	var army_panel := _panel()
	side.add_child(army_panel)
	var army_content := VBoxContainer.new()
	army_content.add_theme_constant_override("separation", 8)
	army_panel.add_child(army_content)
	army_content.add_child(_label("ARMY CAMP", 19, GOLD))
	army_content.add_child(_label("Train troops before attacking another village.", 14, MUTED))
	var train_button := _button("Train 5 warriors  •  120 food")
	train_button.pressed.connect(_train_troops)
	army_content.add_child(train_button)
	var battle_button := _button("⚔  TEST BATTLE")
	battle_button.pressed.connect(_start_battle)
	army_content.add_child(battle_button)

	status_label = _label("Welcome, Chief! Your village is ready.", 15, GREEN)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(status_label)

func _refresh() -> void:
	resources_label.text = "🪙 %d     🪵 %d     🪨 %d     🌾 %d" % [gold, wood, stone, food]
	if buildings_box == null:
		return
	for child in buildings_box.get_children():
		child.queue_free()
	for building in building_levels.keys():
		var level: int = building_levels[building]
		var row := HBoxContainer.new()
		var info := Label.new()
		info.text = "%s  Lv.%d" % [building, level]
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_color_override("font_color", TEXT)
		row.add_child(info)
		var upgrade := _button("Upgrade")
		upgrade.pressed.connect(_upgrade_building.bind(building))
		row.add_child(upgrade)
		buildings_box.add_child(row)
	var troop_info := _label("Warriors ready: %d" % troops, 14, MUTED)
	buildings_box.add_child(troop_info)

func _upgrade_building(building: String) -> void:
	var cost_gold := 100 * int(building_levels[building])
	var cost_wood := 80 * int(building_levels[building])
	if gold < cost_gold or wood < cost_wood:
		status_label.text = "Not enough resources. Collect more gold and wood."
		return
	gold -= cost_gold
	wood -= cost_wood
	building_levels[building] += 1
	status_label.text = "%s upgraded to level %d!" % [building, building_levels[building]]
	_save_game()
	_refresh()

func _train_troops() -> void:
	if food < 120:
		status_label.text = "Not enough food to train warriors."
		return
	food -= 120
	troops += 5
	status_label.text = "Five warriors joined your army."
	_save_game()
	_refresh()

func _start_battle() -> void:
	if troops < 5:
		status_label.text = "Train at least 5 warriors before battle."
		return
	troops -= 5
	gold += 90
	food += 35
	status_label.text = "Training battle complete! You earned 90 gold and 35 food. (Prototype battle)"
	_save_game()
	_refresh()

func _add_map_tile(parent: GridContainer, emoji: String, building: String, detail: String) -> void:
	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(180, 105)
	tile.add_theme_stylebox_override("panel", _style(PANEL, 12))
	parent.add_child(tile)
	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 3)
	tile.add_child(content)
	var icon_label := _label(emoji, 27, GOLD)
	icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(icon_label)
	var name_label := _label(building, 17, TEXT)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(name_label)
	var detail_label := _label(detail, 12, MUTED)
	detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(detail_label)

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(PANEL_DARK, 14))
	panel.add_theme_constant_override("margin_left", 16)
	panel.add_theme_constant_override("margin_right", 16)
	panel.add_theme_constant_override("margin_top", 14)
	panel.add_theme_constant_override("margin_bottom", 14)
	return panel

func _style(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_width_bottom = 1
	style.border_color = Color("#40536a")
	return style

func _label(value: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label

func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 38
	button.add_theme_color_override("font_color", Color("#172333"))
	button.add_theme_color_override("font_hover_color", Color("#172333"))
	button.add_theme_stylebox_override("normal", _style(GOLD, 8))
	button.add_theme_stylebox_override("hover", _style(Color("#ffda8a"), 8))
	button.add_theme_stylebox_override("pressed", _style(Color("#d5a94f"), 8))
	return button

func thirty_two() -> int:
	return 32
