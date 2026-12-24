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
var building_levels := {"Town Hall": 1, "Gold Mine": 1, "Wood Camp": 1, "Barracks": 1, "Archer Tower": 1, "Farm": 1}
var troops := 0
var army := {"Swordsman": 0, "Archer": 0, "Giant": 0}
var save_path := "user://silver_clash_save.cfg"
var production_tick := 0.0
var last_save_time := 0
var status_label: Label
var resources_label: Label
var buildings_box: VBoxContainer
var map_grid: GridContainer
var selected_building := ""
var placement_positions := {"Town Hall": Vector2i(1, 1), "Gold Mine": Vector2i(0, 0), "Wood Camp": Vector2i(2, 0), "Barracks": Vector2i(0, 2), "Archer Tower": Vector2i(2, 2), "Farm": Vector2i(1, 0)}
var upgrade_finish_times := {}
var appwrite_service: Node
var account_status_label: Label
var endpoint_input: LineEdit
var project_input: LineEdit
var database_input: LineEdit
var collection_input: LineEdit
var email_input: LineEdit
var password_input: LineEdit
var player_name_input: LineEdit
var matchmaking_function_input: LineEdit
var matchmaking_service: Node
var matchmaking_status_label: Label

func _ready() -> void:
	_load_game()
	appwrite_service = load("res://scripts/appwrite_service.gd").new()
	add_child(appwrite_service)
	appwrite_service.completed.connect(_on_appwrite_completed)
	matchmaking_service = load("res://scripts/matchmaking_service.gd").new()
	add_child(matchmaking_service)
	matchmaking_service.completed.connect(_on_matchmaking_completed)
	_build_interface()
	_refresh()

func _process(delta: float) -> void:
	production_tick += delta
	if production_tick >= 10.0:
		production_tick = 0.0
		_collect_production(10)
		_save_game()
	_complete_upgrades()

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
	config.set_value("village", "army", army)
	config.set_value("village", "town_hall_level", town_hall_level)
	config.set_value("village", "building_levels", building_levels)
	config.set_value("village", "placement_positions", placement_positions)
	config.set_value("village", "upgrade_finish_times", upgrade_finish_times)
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
	army = config.get_value("village", "army", {"Swordsman": troops, "Archer": 0, "Giant": 0})
	troops = _army_total()
	town_hall_level = int(config.get_value("village", "town_hall_level", town_hall_level))
	building_levels = config.get_value("village", "building_levels", building_levels)
	for building in ["Town Hall", "Gold Mine", "Wood Camp", "Barracks", "Archer Tower", "Farm"]:
		if not building_levels.has(building):
			building_levels[building] = 1
	placement_positions = config.get_value("village", "placement_positions", placement_positions)
	upgrade_finish_times = config.get_value("village", "upgrade_finish_times", {})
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

	map_grid = GridContainer.new()
	map_grid.columns = 3
	map_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_grid.add_theme_constant_override("h_separation", 8)
	map_grid.add_theme_constant_override("v_separation", 8)
	village_content.add_child(map_grid)
	_refresh_map()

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
	army_content.add_child(_label("Choose units to build your attack force.", 14, MUTED))
	var train_swords := _button("Train Swordsman  •  30 food")
	train_swords.pressed.connect(_train_unit.bind("Swordsman"))
	army_content.add_child(train_swords)
	var train_archer := _button("Train Archer  •  45 food")
	train_archer.pressed.connect(_train_unit.bind("Archer"))
	army_content.add_child(train_archer)
	var train_giant := _button("Train Giant  •  100 food + 20 gold")
	train_giant.pressed.connect(_train_unit.bind("Giant"))
	army_content.add_child(train_giant)
	var battle_button := _button("⚔  SIMULATE RAID")
	battle_button.pressed.connect(_start_battle)
	army_content.add_child(battle_button)

	status_label = _label("Welcome, Chief! Your village is ready.", 15, GREEN)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(status_label)
	_add_account_panel(side)

func _add_account_panel(parent: VBoxContainer) -> void:
	var panel := _panel()
	parent.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	panel.add_child(content)
	content.add_child(_label("PLAYER ACCOUNT & CLOUD SAVE", 17, GOLD))
	endpoint_input = _line_edit("Endpoint (e.g. https://fra.cloud.appwrite.io/v1)")
	endpoint_input.text = appwrite_service.endpoint if appwrite_service.endpoint != "https://cloud.appwrite.io/v1" else ""
	content.add_child(endpoint_input)
	project_input = _line_edit("Appwrite Project ID")
	project_input.text = appwrite_service.project_id
	content.add_child(project_input)
	database_input = _line_edit("Database ID")
	database_input.text = appwrite_service.database_id
	content.add_child(database_input)
	collection_input = _line_edit("Collection ID")
	collection_input.text = appwrite_service.collection_id
	content.add_child(collection_input)
	player_name_input = _line_edit("Player name")
	player_name_input.text = appwrite_service.player_name
	content.add_child(player_name_input)
	email_input = _line_edit("Email")
	email_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	content.add_child(email_input)
	password_input = _line_edit("Password")
	password_input.secret = true
	content.add_child(password_input)
	var register_button := _button("CREATE ACCOUNT")
	register_button.pressed.connect(_account_register)
	content.add_child(register_button)
	var login_button := _button("SIGN IN")
	login_button.pressed.connect(_account_login)
	content.add_child(login_button)
	var save_button := _button("UPLOAD VILLAGE SAVE")
	save_button.pressed.connect(_cloud_save)
	content.add_child(save_button)
	var load_button := _button("DOWNLOAD CLOUD SAVE")
	load_button.pressed.connect(_cloud_load)
	content.add_child(load_button)
	content.add_child(_label("ONLINE MATCHMAKING (STAGE 6)", 15, GOLD))
	matchmaking_function_input = _line_edit("Appwrite Matchmaking Function ID")
	content.add_child(matchmaking_function_input)
	var find_opponent_button := _button("FIND ONLINE OPPONENT")
	find_opponent_button.pressed.connect(_find_online_opponent)
	content.add_child(find_opponent_button)
	matchmaking_status_label = _label("Sign in and upload your village save before matchmaking.", 12, MUTED)
	matchmaking_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(matchmaking_status_label)
	account_status_label = _label("Appwrite is not configured yet.", 12, MUTED)
	account_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(account_status_label)

func _line_edit(hint: String) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.custom_minimum_size.y = 38
	return field

func _configure_appwrite() -> bool:
	appwrite_service.configure(endpoint_input.text, project_input.text.strip_edges(), database_input.text.strip_edges(), collection_input.text.strip_edges())
	if not appwrite_service.is_configured():
		account_status_label.text = "Enter endpoint, Project ID, Database ID and Collection ID first."
		return false
	return true

func _account_register() -> void:
	if not _configure_appwrite():
		return
	if email_input.text.strip_edges().is_empty() or password_input.text.length() < 8:
		account_status_label.text = "Enter an email and a password of at least 8 characters."
		return
	appwrite_service.register_account(email_input.text, password_input.text, player_name_input.text)

func _account_login() -> void:
	if not _configure_appwrite():
		return
	if email_input.text.strip_edges().is_empty() or password_input.text.is_empty():
		account_status_label.text = "Enter your email and password."
		return
	appwrite_service.player_name = player_name_input.text.strip_edges()
	appwrite_service.login(email_input.text, password_input.text)

func _cloud_save() -> void:
	if not _configure_appwrite():
		return
	appwrite_service.save_cloud_save(_make_save_data())

func _cloud_load() -> void:
	if not _configure_appwrite():
		return
	appwrite_service.load_cloud_save()

func _find_online_opponent() -> void:
	if not _configure_appwrite():
		return
	if appwrite_service.session_secret.is_empty():
		matchmaking_status_label.text = "Sign in before searching for an opponent."
		return
	matchmaking_service.configure(endpoint_input.text, project_input.text.strip_edges(), matchmaking_function_input.text.strip_edges(), appwrite_service.session_secret)
	matchmaking_status_label.text = "Searching for a nearby village..."
	matchmaking_service.find_opponent(town_hall_level)

func _on_matchmaking_completed(ok: bool, message: String, opponent: Dictionary) -> void:
	matchmaking_status_label.text = message
	if ok and not opponent.is_empty():
		matchmaking_status_label.text += "\nTown Hall Lv.%d  •  Estimated army: %d" % [int(opponent.get("townHallLevel", 1)), int(opponent.get("power", 0))]

func _make_save_data() -> Dictionary:
	return {
		"gold": gold, "wood": wood, "stone": stone, "food": food,
		"troops": troops, "army": army, "town_hall_level": town_hall_level,
		"building_levels": building_levels, "placement_positions": _positions_to_json(),
		"upgrade_finish_times": upgrade_finish_times,
		"saved_at": int(Time.get_unix_time_from_system())
	}

func _positions_to_json() -> Dictionary:
	var result := {}
	for building in placement_positions.keys():
		var cell: Vector2i = placement_positions[building]
		result[building] = [cell.x, cell.y]
	return result

func _on_appwrite_completed(ok: bool, message: String, payload: Dictionary) -> void:
	if account_status_label != null:
		account_status_label.text = message
	if not ok:
		return
	if message.begins_with("Cloud save loaded") and not payload.is_empty():
		_apply_cloud_save(payload)

func _apply_cloud_save(data: Dictionary) -> void:
	gold = int(data.get("gold", gold))
	wood = int(data.get("wood", wood))
	stone = int(data.get("stone", stone))
	food = int(data.get("food", food))
	army = data.get("army", army)
	troops = _army_total()
	town_hall_level = int(data.get("town_hall_level", town_hall_level))
	building_levels = data.get("building_levels", building_levels)
	var positions: Dictionary = data.get("placement_positions", {})
	for building in positions.keys():
		var pair = positions[building]
		if pair is Array and pair.size() == 2:
			placement_positions[building] = Vector2i(int(pair[0]), int(pair[1]))
	upgrade_finish_times = data.get("upgrade_finish_times", upgrade_finish_times)
	_save_game()
	_refresh()
	_refresh_map()
	status_label.text = "Cloud village loaded successfully."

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
		var actions := HBoxContainer.new()
		var move := _button("Move")
		move.pressed.connect(_select_building_for_placement.bind(building))
		actions.add_child(move)
		var upgrade := _button("Upgrade")
		if upgrade_finish_times.has(building):
			upgrade.text = "Upgrading"
			upgrade.disabled = true
		upgrade.pressed.connect(_upgrade_building.bind(building))
		actions.add_child(upgrade)
		row.add_child(actions)
		buildings_box.add_child(row)
	var troop_info := _label("Army: Swordsmen %d  |  Archers %d  |  Giants %d" % [int(army.get("Swordsman", 0)), int(army.get("Archer", 0)), int(army.get("Giant", 0))], 13, MUTED)
	buildings_box.add_child(troop_info)

func _upgrade_building(building: String) -> void:
	if upgrade_finish_times.has(building):
		status_label.text = "Upgrade already in progress."
		return
	var level := int(building_levels.get(building, 1))
	var cost_gold := 100 * level
	var cost_wood := 80 * level
	if gold < cost_gold or wood < cost_wood:
		status_label.text = "Not enough resources. Collect more gold and wood."
		return
	gold -= cost_gold
	wood -= cost_wood
	var duration := 20 * level
	upgrade_finish_times[building] = int(Time.get_unix_time_from_system()) + duration
	status_label.text = "%s upgrade started (%d sec)." % [building, duration]
	_save_game()
	_refresh()

func _complete_upgrades() -> void:
	var now := int(Time.get_unix_time_from_system())
	var completed: Array = []
	for building in upgrade_finish_times.keys():
		if now >= int(upgrade_finish_times[building]):
			building_levels[building] = int(building_levels.get(building, 1)) + 1
			completed.append(building)
	for building in completed:
		upgrade_finish_times.erase(building)
		status_label.text = "%s upgrade completed!" % building
		_save_game()
		_refresh()

func _select_building_for_placement(building: String) -> void:
	selected_building = building
	status_label.text = "Tap an empty map tile to move %s." % building

func _place_building(cell: Vector2i) -> void:
	if selected_building == "":
		status_label.text = "Choose Move beside a building first."
		return
	for building in placement_positions.keys():
		if building != selected_building and placement_positions[building] == cell:
			status_label.text = "That tile is occupied. Choose an empty tile."
			return
	placement_positions[selected_building] = cell
	status_label.text = "%s moved to tile %d, %d." % [selected_building, cell.x + 1, cell.y + 1]
	selected_building = ""
	_save_game()
	_refresh_map()

func _refresh_map() -> void:
	if map_grid == null:
		return
	for child in map_grid.get_children():
		child.queue_free()
	var names := ["Town Hall", "Gold Mine", "Wood Camp", "Barracks", "Archer Tower", "Farm"]
	var icons := {"Town Hall": "🏰", "Gold Mine": "🪙", "Wood Camp": "🪵", "Barracks": "⚔", "Archer Tower": "🏹", "Farm": "🌾"}
	for y in range(3):
		for x in range(3):
			var cell := Vector2i(x, y)
			var occupant := ""
			for building in names:
				if placement_positions.get(building, Vector2i(-1, -1)) == cell:
					occupant = building
					break
			var tile := _button("")
			tile.custom_minimum_size = Vector2(0, 92)
			if occupant == "":
				tile.text = "+\nEmpty"
				tile.add_theme_color_override("font_color", MUTED)
			else:
				tile.text = "%s\n%s Lv.%d" % [icons[occupant], occupant, int(building_levels.get(occupant, 1))]
				tile.add_theme_color_override("font_color", TEXT)
			tile.pressed.connect(_place_building.bind(cell))
			map_grid.add_child(tile)

func _army_total() -> int:
	var total := 0
	for unit in ["Swordsman", "Archer", "Giant"]:
		total += int(army.get(unit, 0))
	return total

func _train_unit(unit: String) -> void:
	var food_cost := {"Swordsman": 30, "Archer": 45, "Giant": 100}
	var gold_cost := {"Swordsman": 0, "Archer": 0, "Giant": 20}
	if food < int(food_cost[unit]) or gold < int(gold_cost[unit]):
		status_label.text = "Not enough resources to train %s." % unit
		return
	food -= int(food_cost[unit])
	gold -= int(gold_cost[unit])
	army[unit] = int(army.get(unit, 0)) + 1
	troops = _army_total()
	status_label.text = "%s recruited. Your army now has %d units." % [unit, troops]
	_save_game()
	_refresh()

func _start_battle() -> void:
	var total := _army_total()
	if total <= 0:
		status_label.text = "Train at least one unit before a raid."
		return
	var attack_power := int(army.get("Swordsman", 0)) * 12 + int(army.get("Archer", 0)) * 10 + int(army.get("Giant", 0)) * 32
	var enemy_power := 75 + town_hall_level * 12
	var victory := attack_power >= enemy_power
	var losses := 0
	if victory:
		losses = mini(total, maxi(1, int(round(float(enemy_power) / 55.0))))
		gold += 120 + attack_power
		wood += 70
		food += 25
		status_label.text = "Victory! Power %d vs %d. Lost %d units; loot: %d gold, 70 wood." % [attack_power, enemy_power, losses, 120 + attack_power]
	else:
		losses = mini(total, maxi(1, int(ceil(float(enemy_power - attack_power) / 25.0))))
		status_label.text = "Raid failed. Power %d vs %d. Lost %d units. Train a stronger army." % [attack_power, enemy_power, losses]
	_lose_units(losses)
	troops = _army_total()
	_save_game()
	_refresh()

func _lose_units(amount: int) -> void:
	var remaining := amount
	for unit in ["Swordsman", "Archer", "Giant"]:
		var count := int(army.get(unit, 0))
		var lost := mini(count, remaining)
		army[unit] = count - lost
		remaining -= lost
		if remaining <= 0:
			break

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
