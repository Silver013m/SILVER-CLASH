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
var troop_levels := {"Swordsman": 1, "Archer": 1, "Giant": 1}
var hero_unlocked := false
var hero_level := 1
var campaign_stage := 1
var max_campaign_stage := 1
var campaign_stage_label: Label
var defense_walls := 0
var defense_traps := 0
var placed_walls: Array = []
var placed_traps: Array = []
var selected_defense_piece := ""
var defense_info_label: Label
var spells := {"Healing": 0, "Fireball": 0}
var battle_healing_used := false
var battle_fireball_used := false
var battle_hero_skill_used := false
var battle_hero_deployed := false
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
var battle_overlay: PanelContainer
var battle_grid: GridContainer
var battle_selected_unit := "Swordsman"
var battle_deployments: Dictionary = {}
var battle_enemy_power := 0
var battle_stage := 1
var battle_tower_hp := 100
var battle_hq_hp := 220
var battle_status_label: Label
var battle_healing_button: Button
var battle_fireball_button: Button
var battle_unit_hp: Dictionary = {}
var battle_casualties := 0
var battle_enemy_deployments: Dictionary = {}
var battle_enemy_hp: Dictionary = {}
var battle_enemy_kills := 0
var battle_target_mode := "Auto"
var defense_overlay: PanelContainer
var defense_grid: GridContainer
var defense_report: Label
var defense_enemy_positions: Array[Vector2i] = []
var defense_enemy_hp: Array[int] = []
var defense_hq_hp := 250
var defense_turn := 0
var defense_finished := false
var defense_wave := 1
var defense_total_waves := 3
var defense_history: Array = []
var wall_upgrade_level := 1
var trap_upgrade_level := 1
var village_hq_damage := 0
var village_tower_damage := 0
var defense_breaches := 0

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
	config.set_value("village", "troop_levels", troop_levels)
	config.set_value("village", "hero_unlocked", hero_unlocked)
	config.set_value("village", "hero_level", hero_level)
	config.set_value("campaign", "stage", campaign_stage)
	config.set_value("campaign", "max_stage", max_campaign_stage)
	config.set_value("village", "spells", spells)
	config.set_value("defense", "walls", defense_walls)
	config.set_value("defense", "traps", defense_traps)
	config.set_value("defense", "placed_walls", placed_walls)
	config.set_value("defense", "placed_traps", placed_traps)
	config.set_value("defense", "wall_upgrade_level", wall_upgrade_level)
	config.set_value("defense", "trap_upgrade_level", trap_upgrade_level)
	config.set_value("defense", "history", defense_history)
	config.set_value("defense", "hq_damage", village_hq_damage)
	config.set_value("defense", "tower_damage", village_tower_damage)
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
	troop_levels = config.get_value("village", "troop_levels", troop_levels)
	hero_unlocked = bool(config.get_value("village", "hero_unlocked", hero_unlocked))
	hero_level = clampi(int(config.get_value("village", "hero_level", hero_level)), 1, 5)
	campaign_stage = clampi(int(config.get_value("campaign", "stage", 1)), 1, 10)
	max_campaign_stage = clampi(int(config.get_value("campaign", "max_stage", 1)), 1, 10)
	campaign_stage = mini(campaign_stage, max_campaign_stage)
	spells = config.get_value("village", "spells", spells)
	defense_walls = maxi(0, int(config.get_value("defense", "walls", 0)))
	defense_traps = maxi(0, int(config.get_value("defense", "traps", 0)))
	placed_walls = config.get_value("defense", "placed_walls", [])
	placed_traps = config.get_value("defense", "placed_traps", [])
	wall_upgrade_level = clampi(int(config.get_value("defense", "wall_upgrade_level", 1)), 1, 5)
	trap_upgrade_level = clampi(int(config.get_value("defense", "trap_upgrade_level", 1)), 1, 5)
	defense_history = config.get_value("defense", "history", [])
	village_hq_damage = maxi(0, int(config.get_value("defense", "hq_damage", 0)))
	village_tower_damage = maxi(0, int(config.get_value("defense", "tower_damage", 0)))
	for spell_name in ["Healing", "Fireball"]:
		spells[spell_name] = maxi(0, int(spells.get(spell_name, 0)))
	for unit in ["Swordsman", "Archer", "Giant"]:
		troop_levels[unit] = clampi(int(troop_levels.get(unit, 1)), 1, 5)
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
	var description := _label("Offline strategy • Build, train and battle AI villages.", 15, MUTED)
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
	campaign_stage_label = _label("", 15, GOLD)
	army_content.add_child(campaign_stage_label)
	var previous_stage := _button("◀ PREVIOUS STAGE")
	previous_stage.pressed.connect(_change_campaign_stage.bind(-1))
	army_content.add_child(previous_stage)
	var next_stage := _button("NEXT STAGE ▶")
	next_stage.pressed.connect(_change_campaign_stage.bind(1))
	army_content.add_child(next_stage)
	var battle_button := _button("⚔  RAID CAMPAIGN STAGE")
	battle_button.pressed.connect(_start_battle)
	army_content.add_child(battle_button)

	var defense_panel := _panel()
	side.add_child(defense_panel)
	var defense_content := VBoxContainer.new()
	defense_content.add_theme_constant_override("separation", 7)
	defense_panel.add_child(defense_content)
	defense_content.add_child(_label("VILLAGE DEFENSE", 18, GOLD))
	defense_info_label = _label("", 14, MUTED)
	defense_content.add_child(defense_info_label)
	var wall_button := _button("Build Wall • 80 wood / 30 stone")
	wall_button.pressed.connect(_build_defense_piece.bind("Wall"))
	defense_content.add_child(wall_button)
	var trap_button := _button("Build Trap • 100 wood / 60 gold")
	trap_button.pressed.connect(_build_defense_piece.bind("Trap"))
	defense_content.add_child(trap_button)
	var wall_upgrade_button := _button("Upgrade Walls • %d wood / %d stone" % [160 * wall_upgrade_level, 70 * wall_upgrade_level])
	wall_upgrade_button.disabled = wall_upgrade_level >= 5
	wall_upgrade_button.pressed.connect(_upgrade_village_defense.bind("Wall"))
	defense_content.add_child(wall_upgrade_button)
	var trap_upgrade_button := _button("Upgrade Traps • %d gold / %d wood" % [140 * trap_upgrade_level, 120 * trap_upgrade_level])
	trap_upgrade_button.disabled = trap_upgrade_level >= 5
	trap_upgrade_button.pressed.connect(_upgrade_village_defense.bind("Trap"))
	defense_content.add_child(trap_upgrade_button)
	var repair_button := _button("Repair Village • %d gold / %d wood" % [village_hq_damage * 2 + village_tower_damage, village_hq_damage + village_tower_damage])
	repair_button.pressed.connect(_repair_village_defenses)
	defense_content.add_child(repair_button)
	var history_button := _button("DEFENSE HISTORY")
	history_button.pressed.connect(_show_defense_history)
	defense_content.add_child(history_button)
	var test_defense_button := _button("🛡 TEST VILLAGE DEFENSE")
	test_defense_button.pressed.connect(_start_village_defense_test)
	defense_content.add_child(test_defense_button)

	status_label = _label("Offline mode ready! Defend your village and raid AI opponents.", 15, GREEN)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(status_label)

func _refresh() -> void:
	if campaign_stage_label != null:
		campaign_stage_label.text = "CAMPAIGN: STAGE %d / 10  •  UNLOCKED: %d" % [campaign_stage, max_campaign_stage]
	resources_label.text = "🪙 %d     🪵 %d     🪨 %d     🌾 %d" % [gold, wood, stone, food]
	if defense_info_label != null:
		defense_info_label.text = "Ready: %d walls / %d traps | Placed: %d / %d | Wall Lv.%d / Trap Lv.%d | HQ damage %d" % [defense_walls, defense_traps, placed_walls.size(), placed_traps.size(), wall_upgrade_level, trap_upgrade_level, village_hq_damage]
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
	buildings_box.add_child(_label("HERO", 16, GOLD))
	var hero_info := _label("Guardian Lv.%d — %s" % [hero_level, "Unlocked" if hero_unlocked else "Not recruited"], 14, TEXT)
	buildings_box.add_child(hero_info)
	if not hero_unlocked:
		var recruit_hero := _button("Recruit Guardian • 500 gold / 300 wood / 250 food")
		recruit_hero.pressed.connect(_recruit_hero)
		buildings_box.add_child(recruit_hero)
	else:
		var hero_upgrade := _button("Upgrade Guardian • %d gold / %d wood / %d food" % [200 * hero_level, 150 * hero_level, 100 * hero_level])
		hero_upgrade.disabled = hero_level >= 5
		hero_upgrade.pressed.connect(_upgrade_hero)
		buildings_box.add_child(hero_upgrade)
	buildings_box.add_child(_label("BATTLE SPELLS", 16, GOLD))
	buildings_box.add_child(_label("Healing: %d  |  Fireball: %d" % [int(spells.get("Healing", 0)), int(spells.get("Fireball", 0))], 14, MUTED))
	var buy_healing := _button("Prepare Healing • 180 gold / 120 food")
	buy_healing.pressed.connect(_buy_spell.bind("Healing"))
	buildings_box.add_child(buy_healing)
	var buy_fireball := _button("Prepare Fireball • 220 gold / 100 wood")
	buy_fireball.pressed.connect(_buy_spell.bind("Fireball"))
	buildings_box.add_child(buy_fireball)
	buildings_box.add_child(_label("TROOP TRAINING UPGRADES", 16, GOLD))
	for unit in ["Swordsman", "Archer", "Giant"]:
		var troop_row := HBoxContainer.new()
		var troop_label := _label("%s Lv.%d" % [unit, int(troop_levels.get(unit, 1))], 14, TEXT)
		troop_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		troop_row.add_child(troop_label)
		var troop_upgrade := _button("Improve")
		troop_upgrade.disabled = int(troop_levels.get(unit, 1)) >= 5
		troop_upgrade.pressed.connect(_upgrade_troop.bind(unit))
		troop_row.add_child(troop_upgrade)
		buildings_box.add_child(troop_row)

func _recruit_hero() -> void:
	if hero_unlocked:
		return
	if gold < 500 or wood < 300 or food < 250:
		status_label.text = "Guardian recruitment needs 500 gold, 300 wood and 250 food."
		return
	gold -= 500
	wood -= 300
	food -= 250
	hero_unlocked = true
	hero_level = 1
	status_label.text = "Guardian recruited! Deploy the hero in your next raid."
	_save_game()
	_refresh()

func _upgrade_hero() -> void:
	if not hero_unlocked or hero_level >= 5:
		return
	var cost_gold := 200 * hero_level
	var cost_wood := 150 * hero_level
	var cost_food := 100 * hero_level
	if gold < cost_gold or wood < cost_wood or food < cost_food:
		status_label.text = "Not enough resources to upgrade the Guardian."
		return
	gold -= cost_gold
	wood -= cost_wood
	food -= cost_food
	hero_level += 1
	status_label.text = "Guardian upgraded to level %d!" % hero_level
	_save_game()
	_refresh()

func _hero_max_hp() -> int:
	return int(round(220.0 * (1.0 + 0.20 * (hero_level - 1))))

func _hero_damage() -> int:
	return int(round(42.0 * (1.0 + 0.20 * (hero_level - 1))))

func _use_hero_skill() -> void:
	if battle_hero_skill_used:
		battle_status_label.text = "Guardian skill has already been used this raid."
		return
	if not battle_hero_deployed or not battle_deployments.values().has("Guardian"):
		battle_status_label.text = "Deploy the Guardian before using the skill."
		return
	for cell in battle_deployments.keys():
		var unit := str(battle_deployments[cell])
		var max_hp := _hero_max_hp() if unit == "Guardian" else _troop_max_hp(unit)
		battle_unit_hp[cell] = mini(max_hp, int(battle_unit_hp.get(cell, 0)) + int(max_hp * 0.35))
	battle_hero_skill_used = true
	battle_status_label.text = "Guardian used Rally! All deployed troops recovered 35% HP."
	_refresh_battlefield()

func _buy_spell(spell_name: String) -> void:
	var cost_gold := 180 if spell_name == "Healing" else 220
	var cost_wood := 0 if spell_name == "Healing" else 100
	var cost_food := 120 if spell_name == "Healing" else 0
	if gold < cost_gold or wood < cost_wood or food < cost_food:
		status_label.text = "Not enough resources to prepare %s." % spell_name
		return
	gold -= cost_gold
	wood -= cost_wood
	food -= cost_food
	spells[spell_name] = int(spells.get(spell_name, 0)) + 1
	status_label.text = "%s prepared. Inventory: %d." % [spell_name, int(spells[spell_name])]
	_save_game()
	_refresh()

func _upgrade_troop(unit: String) -> void:
	var level := int(troop_levels.get(unit, 1))
	if level >= 5:
		status_label.text = "%s has reached the maximum level." % unit
		return
	var cost_gold := 120 * level
	var cost_wood := 80 * level
	var cost_food := 50 * level
	if gold < cost_gold or wood < cost_wood or food < cost_food:
		status_label.text = "Not enough resources. Need %d gold, %d wood and %d food." % [cost_gold, cost_wood, cost_food]
		return
	gold -= cost_gold
	wood -= cost_wood
	food -= cost_food
	troop_levels[unit] = level + 1
	status_label.text = "%s upgraded to level %d: +15%% HP and +20%% damage." % [unit, level + 1]
	_save_game()
	_refresh()

func _troop_max_hp(unit: String) -> int:
	var base_hp := _hero_max_hp() if unit == "Guardian" else int({"Swordsman": 80, "Archer": 55, "Giant": 160}.get(unit, 70))
	return int(round(float(base_hp) * (1.0 + 0.15 * (int(troop_levels.get(unit, 1)) - 1))))

func _troop_damage(unit: String) -> int:
	var base_damage := _hero_damage() if unit == "Guardian" else int({"Swordsman": 24, "Archer": 18, "Giant": 55}.get(unit, 12))
	return int(round(float(base_damage) * (1.0 + 0.20 * (int(troop_levels.get(unit, 1)) - 1))))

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
	if selected_defense_piece != "":
		for building in placement_positions.keys():
			if placement_positions[building] == cell:
				status_label.text = "That tile is occupied by a building."
				return
		if placed_walls.has(cell) or placed_traps.has(cell):
			status_label.text = "That tile already contains a defense."
			return
		if selected_defense_piece == "Wall":
			if defense_walls <= 0:
				status_label.text = "No wall is ready to place."
				return
			placed_walls.append(cell)
			defense_walls -= 1
		else:
			if defense_traps <= 0:
				status_label.text = "No trap is ready to place."
				return
			placed_traps.append(cell)
			defense_traps -= 1
		status_label.text = "%s placed at tile %d, %d." % [selected_defense_piece, cell.x + 1, cell.y + 1]
		selected_defense_piece = ""
		_save_game()
		_refresh_map()
		_refresh()
		return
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
			if occupant != "":
				tile.text = "%s\n%s Lv.%d" % [icons[occupant], occupant, int(building_levels.get(occupant, 1))]
				tile.add_theme_color_override("font_color", TEXT)
			elif placed_walls.has(cell):
				tile.text = "🧱\nWALL"
				tile.add_theme_color_override("font_color", GOLD)
			elif placed_traps.has(cell):
				tile.text = "⚠\nTRAP"
				tile.add_theme_color_override("font_color", Color("#ff9b82"))
			else:
				tile.text = "+\nEmpty"
				tile.add_theme_color_override("font_color", MUTED)
			tile.pressed.connect(_place_building.bind(cell))
			map_grid.add_child(tile)

func _army_total() -> int:
	var total := 0
	for unit in ["Swordsman", "Archer", "Giant"]:
		total += int(army.get(unit, 0))
	return total

func _build_defense_piece(kind: String) -> void:
	if kind == "Wall":
		if wood < 80 or stone < 30:
			status_label.text = "A Wall costs 80 wood and 30 stone."
			return
		wood -= 80
		stone -= 30
		defense_walls += 1
	else:
		if wood < 100 or gold < 60:
			status_label.text = "A Trap costs 100 wood and 60 gold."
			return
		wood -= 100
		gold -= 60
		defense_traps += 1
	selected_defense_piece = kind
	status_label.text = "%s purchased. Tap an empty village tile to place it." % kind
	_save_game()
	_refresh()

func _start_village_defense_test() -> void:
	if defense_overlay != null and is_instance_valid(defense_overlay):
		defense_overlay.queue_free()
	defense_enemy_positions.clear()
	defense_enemy_hp.clear()
	defense_wave = 1
	defense_turn = 0
	defense_breaches = 0
	defense_finished = false
	defense_hq_hp = maxi(1, 250 + (int(building_levels.get("Town Hall", 1)) - 1) * 40 - village_hq_damage)
	var overlay := PanelContainer.new()
	defense_overlay = overlay
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.offset_left = 24
	overlay.offset_top = 24
	overlay.offset_right = -24
	overlay.offset_bottom = -24
	overlay.z_index = 80
	overlay.add_theme_stylebox_override("panel", _style(PANEL_DARK, 16))
	add_child(overlay)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	overlay.add_child(content)
	content.add_child(_label("VILLAGE DEFENSE  •  WAVE 1 / %d  •  OFFLINE" % defense_total_waves, 22, GOLD))
	defense_report = _label("Survive three increasingly difficult waves to earn resources.", 14, TEXT)
	defense_report.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(defense_report)
	defense_grid = GridContainer.new()
	defense_grid.columns = 5
	defense_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	defense_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defense_grid.add_theme_constant_override("h_separation", 5)
	defense_grid.add_theme_constant_override("v_separation", 5)
	content.add_child(defense_grid)
	var controls := HBoxContainer.new()
	content.add_child(controls)
	var next_turn := _button("NEXT TURN ▶")
	next_turn.pressed.connect(_advance_village_defense)
	controls.add_child(next_turn)
	var close := _button("CLOSE")
	close.pressed.connect(_close_village_defense_test)
	controls.add_child(close)
	_spawn_defense_wave()
	_refresh_village_defense_board()


func _spawn_defense_wave() -> void:
	defense_enemy_positions.clear()
	defense_enemy_hp.clear()
	var count := 3 + defense_wave
	for i in range(count):
		var spawn_x: int = [0, 1, 3, 4][i % 4]
		var spawn_y := int(i / 4)
		defense_enemy_positions.append(Vector2i(spawn_x, spawn_y))
		defense_enemy_hp.append(55 + defense_wave * 18)


func _advance_village_defense() -> void:
	if defense_finished or defense_overlay == null or not is_instance_valid(defense_overlay):
		return
	defense_turn += 1
	var survivors: Array[Vector2i] = []
	var survivor_hp: Array[int] = []
	var trap_cells: Array[Vector2i] = []
	for trap in placed_traps:
		if trap is Vector2i:
			trap_cells.append(trap + Vector2i(1, 1))
	var wall_cells: Array[Vector2i] = []
	for wall in placed_walls:
		if wall is Vector2i:
			wall_cells.append(wall + Vector2i(1, 1))
	var hq_cell := Vector2i(2, 4)
	var tower_cell: Vector2i = placement_positions.get("Archer Tower", Vector2i(2, 2)) + Vector2i(1, 1)
	var escaped := 0
	var reserved_cells: Array[Vector2i] = []
	var trap_damage := 45 + (trap_upgrade_level - 1) * 18
	for i in range(defense_enemy_positions.size()):
		var enemy: Vector2i = defense_enemy_positions[i]
		var hp := defense_enemy_hp[i]
		if absi(enemy.x - hq_cell.x) + absi(enemy.y - hq_cell.y) == 1:
			var breach_damage := maxi(6, 20 - (wall_upgrade_level - 1) * 3) + defense_wave * 3
			defense_hq_hp -= breach_damage
			village_hq_damage += breach_damage
			escaped += 1
			defense_breaches += 1
			continue
		var candidates: Array[Vector2i] = [enemy + Vector2i(0, 1), enemy + Vector2i(-1, 0), enemy + Vector2i(1, 0), enemy + Vector2i(0, -1)]
		var forward := enemy
		var best_distance := 999
		for candidate in candidates:
			if candidate.x < 0 or candidate.x > 4 or candidate.y < 0 or candidate.y > 4:
				continue
			if candidate == hq_cell or candidate == tower_cell:
				continue
			if wall_cells.has(candidate) or reserved_cells.has(candidate):
				continue
			var occupied_by_enemy := false
			for other_index in range(defense_enemy_positions.size()):
				if other_index != i and defense_enemy_positions[other_index] == candidate:
					occupied_by_enemy = true
					break
			if occupied_by_enemy:
				continue
			var distance := absi(candidate.x - hq_cell.x) + absi(candidate.y - hq_cell.y)
			if distance < best_distance:
				best_distance = distance
				forward = candidate
		if forward == enemy:
			hp -= 4 + wall_upgrade_level * 2
		if trap_cells.has(forward):
			hp -= trap_damage
			trap_cells.erase(forward)
			placed_traps.erase(Vector2i(forward.x - 1, forward.y - 1))
		if hp > 0:
			survivors.append(forward)
			survivor_hp.append(hp)
			reserved_cells.append(forward)
	defense_enemy_positions = survivors
	defense_enemy_hp = survivor_hp
	var tower_max_hp := 120 + int(building_levels.get("Archer Tower", 1)) * 35
	for enemy_cell in defense_enemy_positions:
		if absi(enemy_cell.x - tower_cell.x) + absi(enemy_cell.y - tower_cell.y) == 1:
			village_tower_damage += 8 + defense_wave * 2
	var tower_hp := maxi(0, tower_max_hp - village_tower_damage)
	if tower_hp > 0 and not defense_enemy_positions.is_empty():
		var target_index := 0
		var nearest := 999
		for i in range(defense_enemy_positions.size()):
			var distance := absi(tower_cell.x - defense_enemy_positions[i].x) + absi(tower_cell.y - defense_enemy_positions[i].y)
			if distance < nearest:
				nearest = distance
				target_index = i
		defense_enemy_hp[target_index] -= 24 * int(building_levels.get("Archer Tower", 1))
		if defense_enemy_hp[target_index] <= 0:
			defense_enemy_positions.remove_at(target_index)
			defense_enemy_hp.remove_at(target_index)
	var report := "Wave %d/%d • Turn %d • Raiders %d • HQ %d HP • Breached %d" % [defense_wave, defense_total_waves, defense_turn, defense_enemy_positions.size(), maxi(0, defense_hq_hp), escaped]
	if escaped > 0:
		report += " • HQ took damage."
	if defense_hq_hp <= 0:
		defense_finished = true
		report += " • VILLAGE BREACHED!"
	elif defense_enemy_positions.is_empty():
		if defense_wave < defense_total_waves:
			defense_wave += 1
			_spawn_defense_wave()
			report += " • WAVE CLEARED — NEXT WAVE!"
		else:
			defense_finished = true
			var gold_reward := 120 + defense_wave * 70 + maxi(0, 100 - defense_breaches * 10)
			var wood_reward := 80 + defense_wave * 45
			var food_reward := 35 + defense_wave * 15
			gold += gold_reward
			wood += wood_reward
			food += food_reward
			defense_history.push_front("Victory • 3 waves • %d turns • %d breaches • +%d gold / +%d wood / +%d food" % [defense_turn, defense_breaches, gold_reward, wood_reward, food_reward])
			report += " • DEFENSE VICTORY! +%d gold, +%d wood, +%d food" % [gold_reward, wood_reward, food_reward]
	if defense_finished and defense_hq_hp <= 0:
		defense_history.push_front("Defeat • wave %d/3 • %d turns • %d breaches" % [defense_wave, defense_turn, defense_breaches])
	if defense_history.size() > 10:
		defense_history.resize(10)
	defense_report.text = report
	_save_game()
	_refresh_map()
	_refresh()
	_refresh_village_defense_board()


func _upgrade_village_defense(kind: String) -> void:
	var level := wall_upgrade_level if kind == "Wall" else trap_upgrade_level
	if level >= 5:
		return
	if kind == "Wall":
		var cost_wood := 160 * level
		var cost_stone := 70 * level
		if wood < cost_wood or stone < cost_stone:
			status_label.text = "Not enough wood and stone to upgrade walls."
			return
		wood -= cost_wood
		stone -= cost_stone
		wall_upgrade_level += 1
	else:
		var cost_gold := 140 * level
		var cost_wood := 120 * level
		if gold < cost_gold or wood < cost_wood:
			status_label.text = "Not enough gold and wood to upgrade traps."
			return
		gold -= cost_gold
		wood -= cost_wood
		trap_upgrade_level += 1
	status_label.text = "%s upgraded to level %d." % [kind, level + 1]
	_save_game()
	_refresh()


func _repair_village_defenses() -> void:
	var cost_gold := village_hq_damage * 2 + village_tower_damage
	var cost_wood := village_hq_damage + village_tower_damage
	if village_hq_damage == 0 and village_tower_damage == 0:
		return
	if gold < cost_gold or wood < cost_wood:
		status_label.text = "Repair needs %d gold and %d wood." % [cost_gold, cost_wood]
		return
	gold -= cost_gold
	wood -= cost_wood
	village_hq_damage = 0
	village_tower_damage = 0
	status_label.text = "Village HQ and Archer Tower fully repaired."
	_save_game()
	_refresh()


func _show_defense_history() -> void:
	var summary := "No defense battles recorded."
	if not defense_history.is_empty():
		var history_lines := PackedStringArray()
		for entry in defense_history:
			history_lines.append(str(entry))
		summary = "RECENT DEFENSES\n" + "\n".join(history_lines)
	status_label.text = summary


func _refresh_village_defense_board() -> void:
	if defense_grid == null or not is_instance_valid(defense_grid):
		return
	for child in defense_grid.get_children():
		child.queue_free()
	var wall_cells: Array[Vector2i] = []
	var trap_cells: Array[Vector2i] = []
	for wall in placed_walls:
		if wall is Vector2i:
			wall_cells.append(wall + Vector2i(1, 1))
	for trap in placed_traps:
		if trap is Vector2i:
			trap_cells.append(trap + Vector2i(1, 1))
	var hq_cell := Vector2i(2, 4)
	var tower_cell: Vector2i = placement_positions.get("Archer Tower", Vector2i(2, 2)) + Vector2i(1, 1)
	for y in range(5):
		for x in range(5):
			var cell := Vector2i(x, y)
			var tile := PanelContainer.new()
			tile.custom_minimum_size = Vector2(0, 52)
			tile.add_theme_stylebox_override("panel", _style(PANEL, 7))
			var label := _label("", 12, TEXT)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			tile.add_child(label)
			if cell == hq_cell:
				label.text = "🏰 HQ\n%d HP" % maxi(0, defense_hq_hp)
			elif cell == tower_cell:
				label.text = "🏹 TOWER\n%d HP" % maxi(0, 120 + int(building_levels.get("Archer Tower", 1)) * 35 - village_tower_damage)
				label.add_theme_color_override("font_color", GOLD)
			elif wall_cells.has(cell):
				label.text = "🧱 WALL"
			elif trap_cells.has(cell):
				label.text = "⚠ TRAP"
				label.add_theme_color_override("font_color", Color("#ff9b82"))
			else:
				var enemy_index := defense_enemy_positions.find(cell)
				if enemy_index >= 0:
					label.text = "👾 RAID\n%d HP" % defense_enemy_hp[enemy_index]
					label.add_theme_color_override("font_color", Color("#ff9b82"))
				else:
					label.text = "·"


func _close_village_defense_test() -> void:
	if defense_overlay != null and is_instance_valid(defense_overlay):
		defense_overlay.queue_free()
	defense_overlay = null
	defense_grid = null
	defense_report = null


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

func _change_campaign_stage(direction: int) -> void:
	campaign_stage = clampi(campaign_stage + direction, 1, max_campaign_stage)
	status_label.text = "Selected campaign stage %d." % campaign_stage
	_save_game()
	_refresh()

func _start_battle() -> void:
	if _army_total() <= 0:
		status_label.text = "Train at least one unit before a raid."
		return
	_open_battlefield()

func _open_battlefield() -> void:
	if battle_overlay != null and is_instance_valid(battle_overlay):
		battle_overlay.queue_free()
	battle_deployments.clear()
	battle_unit_hp.clear()
	battle_stage = campaign_stage
	var enemy_cells := [Vector2i(0, 1), Vector2i(4, 1), Vector2i(1, 1), Vector2i(3, 1), Vector2i(0, 0), Vector2i(4, 0)]
	var enemy_names := ["Archer", "Swordsman", "Archer", "Swordsman", "Archer", "Swordsman"]
	battle_enemy_deployments.clear()
	battle_enemy_hp.clear()
	var defender_count := mini(6, 2 + int((battle_stage - 1) / 2))
	for enemy_index in range(defender_count):
		var enemy_cell: Vector2i = enemy_cells[enemy_index]
		var enemy_name: String = enemy_names[enemy_index]
		battle_enemy_deployments[enemy_cell] = enemy_name
		var base_enemy_hp := 55 if enemy_name == "Archer" else 80
		battle_enemy_hp[enemy_cell] = base_enemy_hp + (battle_stage - 1) * 8
	battle_enemy_kills = 0
	battle_casualties = 0
	battle_selected_unit = "Swordsman"
	battle_target_mode = "Auto"
	battle_hero_skill_used = false
	battle_healing_used = false
	battle_fireball_used = false
	battle_hero_deployed = false
	var defense_level := int(building_levels.get("Archer Tower", 1))
	battle_enemy_power = 55 + town_hall_level * 14 + defense_level * 18 + (battle_stage - 1) * 22 + randi_range(-8, 12)
	battle_tower_hp = 100 + defense_level * 25 + (battle_stage - 1) * 18
	battle_hq_hp = 220 + town_hall_level * 45 + (battle_stage - 1) * 35

	battle_overlay = PanelContainer.new()
	battle_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	battle_overlay.offset_left = 24
	battle_overlay.offset_top = 24
	battle_overlay.offset_right = -24
	battle_overlay.offset_bottom = -24
	battle_overlay.z_index = 20
	battle_overlay.add_theme_stylebox_override("panel", _style(PANEL_DARK, 18))
	add_child(battle_overlay)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	battle_overlay.add_child(content)
	content.add_child(_label("CAMPAIGN STAGE %d / 10" % battle_stage, 25, GOLD))
	content.add_child(_label("Enemy base: Town Hall at top, defense tower in the center. Deploy troops on the bottom two rows.", 14, MUTED))

	var selectors := HBoxContainer.new()
	for unit in ["Swordsman", "Archer", "Giant"]:
		var choose := _button("%s (%d)" % [unit, int(army.get(unit, 0))])
		choose.pressed.connect(_select_battle_unit.bind(unit))
		selectors.add_child(choose)
	if hero_unlocked:
		var choose_hero := _button("Guardian (Ready)" if not battle_hero_deployed else "Guardian (Deployed)")
		choose_hero.disabled = battle_hero_deployed
		choose_hero.pressed.connect(_select_battle_unit.bind("Guardian"))
		selectors.add_child(choose_hero)
	content.add_child(selectors)

	var target_controls := HBoxContainer.new()
	for mode in ["Auto", "Defenders", "Tower", "HQ"]:
		var target_button := _button("Target: %s" % mode)
		target_button.pressed.connect(_set_battle_target_mode.bind(mode))
		target_controls.add_child(target_button)
	content.add_child(target_controls)

	battle_grid = GridContainer.new()
	battle_grid.columns = 5
	battle_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	battle_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_grid.add_theme_constant_override("h_separation", 6)
	battle_grid.add_theme_constant_override("v_separation", 6)
	content.add_child(battle_grid)
	_refresh_battlefield()

	var actions := HBoxContainer.new()
	var advance := _button("▶  ADVANCE TURN")
	advance.pressed.connect(_advance_battle_turn)
	actions.add_child(advance)
	var hero_skill := _button("✚ GUARDIAN RALLY")
	hero_skill.disabled = not hero_unlocked
	hero_skill.pressed.connect(_use_hero_skill)
	actions.add_child(hero_skill)
	battle_healing_button = _button("♥ HEAL (%d)" % int(spells.get("Healing", 0)))
	battle_healing_button.disabled = int(spells.get("Healing", 0)) <= 0
	battle_healing_button.pressed.connect(_use_battle_spell.bind("Healing"))
	actions.add_child(battle_healing_button)
	battle_fireball_button = _button("☄ FIREBALL (%d)" % int(spells.get("Fireball", 0)))
	battle_fireball_button.disabled = int(spells.get("Fireball", 0)) <= 0
	battle_fireball_button.pressed.connect(_use_battle_spell.bind("Fireball"))
	actions.add_child(battle_fireball_button)
	var resolve := _button("END RAID")
	resolve.pressed.connect(_resolve_battle)
	actions.add_child(resolve)
	var retreat := _button("RETREAT")
	retreat.pressed.connect(_close_battlefield)
	actions.add_child(retreat)
	content.add_child(actions)
	battle_status_label = _label("Deploy troops, then press ADVANCE TURN to move and attack.", 14, GREEN)
	content.add_child(battle_status_label)
	content.add_child(_label("Select a troop, then tap a tile in the bottom two rows to deploy it.", 14, MUTED))

func _use_battle_spell(spell_name: String) -> void:
	if spell_name == "Healing":
		if battle_healing_used:
			battle_status_label.text = "Healing Spell has already been used this raid."
			return
		if battle_deployments.is_empty():
			battle_status_label.text = "Deploy troops before using Healing Spell."
			return
		if int(spells.get("Healing", 0)) <= 0:
			battle_status_label.text = "No Healing Spell available. Prepare one in your village."
			return
		for cell in battle_deployments.keys():
			var unit_name := str(battle_deployments[cell])
			var max_hp := _troop_max_hp(unit_name)
			battle_unit_hp[cell] = mini(max_hp, int(battle_unit_hp.get(cell, 0)) + int(round(max_hp * 0.40)))
		spells["Healing"] = int(spells["Healing"]) - 1
		battle_healing_used = true
		battle_healing_button.text = "♥ HEAL (%d)" % int(spells["Healing"])
		battle_healing_button.disabled = true
		battle_status_label.text = "Healing Spell restored up to 40% HP to all deployed troops."
	elif spell_name == "Fireball":
		if battle_fireball_used:
			battle_status_label.text = "Fireball has already been used this raid."
			return
		if int(spells.get("Fireball", 0)) <= 0:
			battle_status_label.text = "No Fireball available. Prepare one in your village."
			return
		if battle_enemy_deployments.is_empty() and battle_tower_hp <= 0:
			battle_status_label.text = "No valid Fireball targets remain."
			return
		var tower_hp_before := battle_tower_hp
		var hit_count := 0
		for enemy_cell in battle_enemy_deployments.keys().duplicate():
			var remaining_hp := int(battle_enemy_hp.get(enemy_cell, 0)) - 45
			_play_siege_impact(enemy_cell, "Fireball", "Defender")
			if remaining_hp <= 0:
				battle_enemy_deployments.erase(enemy_cell)
				battle_enemy_hp.erase(enemy_cell)
				battle_enemy_kills += 1
				hit_count += 1
			else:
				battle_enemy_hp[enemy_cell] = remaining_hp
		if battle_tower_hp > 0:
			battle_tower_hp = maxi(0, battle_tower_hp - 35)
			_play_siege_impact(Vector2i(2, 1), "Fireball", "Tower")
		spells["Fireball"] = int(spells["Fireball"]) - 1
		battle_fireball_used = true
		battle_fireball_button.text = "☄ FIREBALL (%d)" % int(spells["Fireball"])
		battle_fireball_button.disabled = true
		battle_status_label.text = "Fireball dealt 45 damage to defenders (defeated %d) and 35 damage to the tower." % hit_count
		if tower_hp_before > 0 and battle_tower_hp <= 0:
			_play_building_destruction(Vector2i(2, 1), "Tower destroyed!")
	_save_game()
	_refresh_battlefield()

func _select_battle_unit(unit: String) -> void:
	battle_selected_unit = unit

func _set_battle_target_mode(mode: String) -> void:
	battle_target_mode = mode
	if battle_status_label != null:
		battle_status_label.text = "Attack focus changed to %s." % mode

func _refresh_battlefield() -> void:
	if battle_grid == null:
		return
	for child in battle_grid.get_children():
		child.queue_free()
	for y in range(5):
		for x in range(5):
			var cell := Vector2i(x, y)
			var tile := _button("")
			tile.custom_minimum_size = Vector2(0, 76)
			if cell == Vector2i(2, 0) and battle_hq_hp > 0:
				tile.text = "🏰\nHQ %d HP\n%s" % [battle_hq_hp, _health_bar(battle_hq_hp, 220 + town_hall_level * 45 + (battle_stage - 1) * 35)]
				tile.disabled = true
			elif cell == Vector2i(2, 1) and battle_tower_hp > 0:
				tile.text = "🏹\nTower %d HP\n%s" % [battle_tower_hp, _health_bar(battle_tower_hp, 100 + int(building_levels.get("Archer Tower", 1)) * 25 + (battle_stage - 1) * 18)]
				tile.disabled = true
			elif battle_enemy_deployments.has(cell):
				var enemy_name := str(battle_enemy_deployments[cell])
				var enemy_hp := int(battle_enemy_hp.get(cell, 1))
				var enemy_base_hp := 55 if enemy_name == "Archer" else 80
				var enemy_max_hp := enemy_base_hp + (battle_stage - 1) * 8
				tile.text = "🔴 %s\n%d HP\n%s" % [enemy_name, enemy_hp, _health_bar(enemy_hp, enemy_max_hp)]
				tile.add_theme_color_override("font_color", Color("#ff9b82"))
				tile.disabled = true
			elif battle_deployments.has(cell):
				var unit_name := str(battle_deployments[cell])
				var unit_hp := int(battle_unit_hp.get(cell, 0))
				var unit_max_hp := _hero_max_hp() if unit_name == "Guardian" else _troop_max_hp(unit_name)
				tile.text = "%s\n%s %dHP\n%s" % [_unit_icon(unit_name), unit_name, unit_hp, _health_bar(unit_hp, unit_max_hp)]
				if unit_hp * 3 <= unit_max_hp:
					tile.add_theme_color_override("font_color", Color("#ff8b82"))
				elif unit_hp * 3 <= unit_max_hp * 2:
					tile.add_theme_color_override("font_color", Color("#ffd27a"))
				tile.disabled = true
			elif y >= 3:
				tile.text = "＋\nDeploy"
				tile.pressed.connect(_deploy_battle_unit.bind(cell))
			else:
				tile.text = "🌲\nField"
				tile.disabled = true
			battle_grid.add_child(tile)

func _animate_unit_moves(records: Array[Dictionary]) -> void:
	if battle_grid == null or battle_overlay == null:
		return
	for record in records:
		var from_cell: Vector2i = record["from"]
		var to_cell: Vector2i = record["to"]
		var unit_name := str(record["unit"])
		if not battle_deployments.has(to_cell) or str(battle_deployments[to_cell]) != unit_name:
			continue
		var from_index := from_cell.y * battle_grid.columns + from_cell.x
		var to_index := to_cell.y * battle_grid.columns + to_cell.x
		if from_index >= battle_grid.get_child_count() or to_index >= battle_grid.get_child_count():
			continue
		var from_tile := battle_grid.get_child(from_index) as Control
		var to_tile := battle_grid.get_child(to_index) as Control
		var start_point: Vector2 = battle_overlay.to_local(from_tile.get_global_rect().get_center())
		var end_point: Vector2 = battle_overlay.to_local(to_tile.get_global_rect().get_center())
		var mover := Label.new()
		mover.text = _unit_icon(unit_name)
		mover.add_theme_font_size_override("font_size", 27)
		mover.add_theme_color_override("font_color", GOLD)
		mover.size = Vector2(40, 40)
		mover.position = start_point - Vector2(20, 20)
		mover.z_index = 31
		battle_overlay.add_child(mover)
		var tween := create_tween()
		tween.tween_property(mover, "position", end_point - Vector2(20, 20), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		tween.tween_callback(mover.queue_free)

func _animate_enemy_moves(records: Array[Dictionary]) -> void:
	if battle_grid == null or battle_overlay == null:
		return
	for record in records:
		var from_cell: Vector2i = record["from"]
		var to_cell: Vector2i = record["to"]
		var unit_name := str(record["unit"])
		if not battle_enemy_deployments.has(to_cell) or str(battle_enemy_deployments[to_cell]) != unit_name:
			continue
		var from_index := from_cell.y * battle_grid.columns + from_cell.x
		var to_index := to_cell.y * battle_grid.columns + to_cell.x
		if from_index >= battle_grid.get_child_count() or to_index >= battle_grid.get_child_count():
			continue
		var from_tile := battle_grid.get_child(from_index) as Control
		var to_tile := battle_grid.get_child(to_index) as Control
		var start_point: Vector2 = battle_overlay.to_local(from_tile.get_global_rect().get_center())
		var end_point: Vector2 = battle_overlay.to_local(to_tile.get_global_rect().get_center())
		var mover := Label.new()
		mover.text = "🔴"
		mover.add_theme_font_size_override("font_size", 25)
		mover.size = Vector2(40, 40)
		mover.position = start_point - Vector2(20, 20)
		mover.z_index = 33
		battle_overlay.add_child(mover)
		var tween := create_tween()
		tween.tween_property(mover, "position", end_point - Vector2(20, 20), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		tween.tween_callback(mover.queue_free)

func _play_tower_shot(target_cell: Vector2i) -> void:
	if battle_grid == null or battle_overlay == null:
		return
	var tower_index := 1 * battle_grid.columns + 2
	var target_index := target_cell.y * battle_grid.columns + target_cell.x
	if tower_index >= battle_grid.get_child_count() or target_index >= battle_grid.get_child_count():
		return
	var tower_tile := battle_grid.get_child(tower_index) as Control
	var target_tile := battle_grid.get_child(target_index) as Control
	var start_point: Vector2 = battle_overlay.to_local(tower_tile.get_global_rect().get_center())
	var end_point: Vector2 = battle_overlay.to_local(target_tile.get_global_rect().get_center())
	var projectile := Label.new()
	projectile.text = "➶"
	projectile.add_theme_font_size_override("font_size", 28)
	projectile.add_theme_color_override("font_color", GOLD)
	projectile.size = Vector2(32, 32)
	projectile.position = start_point - Vector2(16, 16)
	projectile.z_index = 30
	battle_overlay.add_child(projectile)
	var tween := create_tween()
	tween.tween_property(projectile, "position", end_point - Vector2(16, 16), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(projectile, "modulate:a", 0.15, 0.24)
	tween.tween_callback(projectile.queue_free)

func _health_bar(current: int, maximum: int) -> String:
	var ratio := clampf(float(current) / float(maximum), 0.0, 1.0) if maximum > 0 else 0.0
	var filled := roundi(ratio * 10.0)
	return "[%s%s]" % ["█".repeat(filled), "░".repeat(10 - filled)]

func _unit_icon(unit: String) -> String:
	return {"Swordsman": "⚔", "Archer": "🏹", "Giant": "🛡", "Guardian": "👑"}.get(unit, "•")

func _deploy_battle_unit(cell: Vector2i) -> void:
	if battle_selected_unit == "Guardian":
		if not hero_unlocked or battle_hero_deployed:
			status_label.text = "Guardian is not available for deployment."
			return
	elif int(army.get(battle_selected_unit, 0)) <= 0:
		status_label.text = "No %s available in your army." % battle_selected_unit
		return
	if battle_deployments.size() >= 10:
		status_label.text = "Deployment area is full."
		return
	battle_deployments[cell] = battle_selected_unit
	battle_unit_hp[cell] = _hero_max_hp() if battle_selected_unit == "Guardian" else _troop_max_hp(battle_selected_unit)
	if battle_selected_unit == "Guardian":
		battle_hero_deployed = true
	else:
		army[battle_selected_unit] = int(army.get(battle_selected_unit, 0)) - 1
		troops = _army_total()
	_refresh_battlefield()

func _advance_battle_turn() -> void:
	if battle_deployments.is_empty():
		battle_status_label.text = "Deploy troops before advancing."
		return
	if battle_hq_hp <= 0:
		battle_status_label.text = "Enemy HQ is already destroyed. End the raid."
		return
	var moved: Dictionary = {}
	var moved_hp: Dictionary = {}
	var movement_records: Array[Dictionary] = []
	var attack_records: Array[Dictionary] = []
	var tower_hit := 0
	var hq_hit := 0
	var tower_hp_before := battle_tower_hp
	var hq_hp_before := battle_hq_hp
	var defenders_defeated_this_turn := 0
	for cell in battle_deployments.keys():
		var unit := str(battle_deployments[cell])
		var next_cell: Vector2i = cell
		var damage := _troop_damage(unit)
		var attack_range := 2 if unit == "Archer" else 1
		var defender_target := Vector2i(-1, -1)
		var nearest_defender_distance := 999
		if battle_target_mode == "Auto" or battle_target_mode == "Defenders":
			for enemy_cell in battle_enemy_deployments.keys():
				var distance := absi(cell.x - enemy_cell.x) + absi(cell.y - enemy_cell.y)
				if distance <= attack_range and distance < nearest_defender_distance:
					nearest_defender_distance = distance
					defender_target = enemy_cell
		if defender_target != Vector2i(-1, -1):
			var enemy_remaining_hp := int(battle_enemy_hp.get(defender_target, 0)) - damage
			if enemy_remaining_hp <= 0:
				battle_enemy_deployments.erase(defender_target)
				battle_enemy_hp.erase(defender_target)
				battle_enemy_kills += 1
				defenders_defeated_this_turn += 1
			else:
				battle_enemy_hp[defender_target] = enemy_remaining_hp
			next_cell = cell
		elif (battle_target_mode == "Auto" or battle_target_mode == "Tower" or battle_target_mode == "HQ") and battle_tower_hp > 0 and cell == Vector2i(2, 2):
			tower_hit += damage
			attack_records.append({"target": Vector2i(2, 1), "unit": unit, "building": "Tower"})
		elif (battle_target_mode == "Auto" or battle_target_mode == "HQ") and battle_tower_hp <= 0 and cell == Vector2i(2, 1):
			hq_hit += damage
			attack_records.append({"target": Vector2i(2, 0), "unit": unit, "building": "HQ"})
		else:
			if cell.y > (2 if battle_tower_hp > 0 else 1):
				next_cell.y -= 1
			elif cell.x < 2:
				next_cell.x += 1
			elif cell.x > 2:
				next_cell.x -= 1
			if moved.has(next_cell):
				next_cell = cell
		moved[next_cell] = unit
		moved_hp[next_cell] = int(battle_unit_hp.get(cell, 50))
		if next_cell != cell:
			movement_records.append({"from": cell, "to": next_cell, "unit": unit})
	battle_deployments = moved
	battle_unit_hp = moved_hp
	if tower_hit > 0:
		battle_tower_hp = maxi(0, battle_tower_hp - tower_hit)
	if hq_hit > 0:
		battle_hq_hp = maxi(0, battle_hq_hp - hq_hit)
	var report := "Troops advanced. "
	if tower_hit > 0:
		report += "Tower took %d damage. " % tower_hit
	if hq_hit > 0:
		report += "HQ took %d damage. " % hq_hit
	if battle_tower_hp > 0 and not battle_deployments.is_empty():
		var target_cell: Vector2i = battle_deployments.keys()[0]
		for candidate in battle_deployments.keys():
			if candidate.y < target_cell.y:
				target_cell = candidate
		var target_unit := str(battle_deployments[target_cell])
		_play_tower_shot(target_cell)
		var tower_damage := (10 + battle_stage * 2) * int(building_levels.get("Archer Tower", 1))
		var remaining_hp := int(battle_unit_hp.get(target_cell, 50)) - tower_damage
		if remaining_hp <= 0:
			battle_deployments.erase(target_cell)
			battle_unit_hp.erase(target_cell)
			battle_casualties += 1
			report += "Tower fired at %s and defeated it! " % target_unit
		else:
			battle_unit_hp[target_cell] = remaining_hp
			report += "Tower hit %s for %d damage. " % [target_unit, tower_damage]
	var enemy_movement_records: Array[Dictionary] = []
	var enemy_next_positions: Dictionary = {}
	var enemy_next_hp: Dictionary = {}
	for enemy_cell in battle_enemy_deployments.keys():
		var enemy_name := str(battle_enemy_deployments[enemy_cell])
		var enemy_hp := int(battle_enemy_hp.get(enemy_cell, 1))
		var target_cell := Vector2i(-1, -1)
		var nearest_distance := 999
		for player_cell in battle_deployments.keys():
			var distance := absi(player_cell.x - enemy_cell.x) + absi(player_cell.y - enemy_cell.y)
			if distance < nearest_distance:
				nearest_distance = distance
				target_cell = player_cell
		var enemy_range := 2 if enemy_name == "Archer" else 1
		var enemy_next_cell: Vector2i = enemy_cell
		if target_cell != Vector2i(-1, -1) and nearest_distance <= enemy_range:
			var enemy_damage := (8 + battle_stage * 2) if enemy_name == "Archer" else (10 + battle_stage * 3)
			var remaining_hp := int(battle_unit_hp.get(target_cell, 0)) - enemy_damage
			if remaining_hp <= 0:
				battle_deployments.erase(target_cell)
				battle_unit_hp.erase(target_cell)
				battle_casualties += 1
				report += "%s defeated a troop! " % enemy_name
			else:
				battle_unit_hp[target_cell] = remaining_hp
				report += "%s hit your %s for %d. " % [enemy_name, str(battle_deployments[target_cell]), enemy_damage]
		elif target_cell != Vector2i(-1, -1):
			var best_distance := nearest_distance
			for step in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
				var candidate: Vector2i = enemy_cell + step
				if candidate.x < 0 or candidate.x > 4 or candidate.y < 0 or candidate.y > 4:
					continue
				if candidate == Vector2i(2, 0) or candidate == Vector2i(2, 1):
					continue
				if battle_deployments.has(candidate) or battle_enemy_deployments.has(candidate) or enemy_next_positions.has(candidate):
					continue
				var candidate_distance := absi(candidate.x - target_cell.x) + absi(candidate.y - target_cell.y)
				if candidate_distance < best_distance:
					best_distance = candidate_distance
					enemy_next_cell = candidate
		if enemy_next_positions.has(enemy_next_cell):
			enemy_next_cell = enemy_cell
		enemy_next_positions[enemy_next_cell] = enemy_name
		enemy_next_hp[enemy_next_cell] = enemy_hp
		if enemy_next_cell != enemy_cell:
			enemy_movement_records.append({"from": enemy_cell, "to": enemy_next_cell, "unit": enemy_name})
	battle_enemy_deployments = enemy_next_positions
	battle_enemy_hp = enemy_next_hp
	if defenders_defeated_this_turn > 0:
		report += "Enemy defenders defeated: %d. " % defenders_defeated_this_turn
	report += "Defenders left: %d | Tower: %d HP | HQ: %d HP | Fallen troops: %d" % [battle_enemy_deployments.size(), battle_tower_hp, battle_hq_hp, battle_casualties]
	battle_status_label.text = report
	_refresh_battlefield()
	_animate_unit_moves(movement_records)
	_animate_enemy_moves(enemy_movement_records)
	for attack in attack_records:
		_play_siege_impact(attack["target"], str(attack["unit"]), str(attack["building"]))
	if tower_hp_before > 0 and battle_tower_hp <= 0:
		_play_building_destruction(Vector2i(2, 1), "Tower destroyed!")
	if hq_hp_before > 0 and battle_hq_hp <= 0:
		_play_building_destruction(Vector2i(2, 0), "Enemy HQ destroyed!")


func _play_siege_impact(target_cell: Vector2i, unit_name: String, building_name: String) -> void:
	if battle_grid == null or battle_overlay == null:
		return
	var target_index := target_cell.y * battle_grid.columns + target_cell.x
	if target_index >= battle_grid.get_child_count():
		return
	var target_tile := battle_grid.get_child(target_index) as Control
	var impact := Label.new()
	impact.text = "💥" if building_name == "HQ" else ("⚔" if unit_name == "Swordsman" else "✦")
	impact.add_theme_font_size_override("font_size", 38)
	impact.add_theme_color_override("font_color", Color("#ffcf72"))
	impact.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	impact.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	impact.size = Vector2(58, 58)
	impact.pivot_offset = impact.size / 2.0
	impact.position = battle_overlay.to_local(target_tile.get_global_rect().get_center()) - impact.size / 2.0
	impact.z_index = 32
	battle_overlay.add_child(impact)
	var tween := create_tween()
	tween.tween_property(impact, "scale", Vector2(1.7, 1.7), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(impact, "modulate:a", 0.0, 0.32)
	tween.tween_callback(impact.queue_free)


func _play_building_destruction(target_cell: Vector2i, message: String) -> void:
	if battle_grid == null or battle_overlay == null:
		return
	var target_index := target_cell.y * battle_grid.columns + target_cell.x
	if target_index >= battle_grid.get_child_count():
		return
	var target_tile := battle_grid.get_child(target_index) as Control
	var original_position := target_tile.position
	var shake := create_tween()
	shake.tween_property(target_tile, "position", original_position + Vector2(5, -2), 0.045)
	shake.tween_property(target_tile, "position", original_position + Vector2(-5, 2), 0.045)
	shake.tween_property(target_tile, "position", original_position + Vector2(3, 0), 0.045)
	shake.tween_property(target_tile, "position", original_position, 0.045)
	var center: Vector2 = battle_overlay.to_local(target_tile.get_global_rect().get_center())
	var burst := Label.new()
	burst.text = "💥"
	burst.add_theme_font_size_override("font_size", 44)
	burst.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	burst.size = Vector2(64, 64)
	burst.pivot_offset = burst.size / 2.0
	burst.position = center - burst.size / 2.0
	burst.z_index = 40
	battle_overlay.add_child(burst)
	var burst_tween := create_tween()
	burst_tween.tween_property(burst, "scale", Vector2(1.8, 1.8), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	burst_tween.parallel().tween_property(burst, "modulate:a", 0.0, 0.48)
	burst_tween.tween_callback(burst.queue_free)
	for i in range(4):
		var debris := Label.new()
		debris.text = "▪" if i % 2 == 0 else "✦"
		debris.add_theme_font_size_override("font_size", 19)
		debris.add_theme_color_override("font_color", Color("#d8b17a"))
		debris.size = Vector2(24, 24)
		debris.position = center - Vector2(12, 12)
		debris.z_index = 39
		battle_overlay.add_child(debris)
		var direction := Vector2(float(i - 1.5) * 19.0, -float(18 + (i % 2) * 12))
		var debris_tween := create_tween()
		debris_tween.tween_property(debris, "position", debris.position + direction, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		debris_tween.parallel().tween_property(debris, "modulate:a", 0.0, 0.42)
		debris_tween.tween_callback(debris.queue_free)


func _resolve_battle() -> void:
	if battle_deployments.is_empty() and battle_hq_hp > 0:
		status_label.text = "No surviving troops remain. The raid has failed."
		_close_battlefield()
		return
	var deployed_counts := {"Swordsman": 0, "Archer": 0, "Giant": 0, "Guardian": 0}
	var attack_power := 0
	for unit in battle_deployments.values():
		deployed_counts[unit] = int(deployed_counts.get(unit, 0)) + 1
		attack_power += int({"Swordsman": 12, "Archer": 10, "Giant": 32, "Guardian": 38}.get(unit, 0))
	var victory := battle_hq_hp <= 0
	var unlocked_next_stage := false
	if victory:
		var stars := 1
		if battle_tower_hp <= 0:
			stars = 2
		if stars == 2 and attack_power >= battle_enemy_power * 1.35:
			stars = 3
		var gold_loot := 90 + battle_enemy_power + attack_power / 3 + battle_stage * 25
		var wood_loot := 55 + battle_enemy_power / 2 + battle_stage * 15
		gold += gold_loot
		wood += wood_loot
		food += 20 + battle_stage * 3
		if battle_stage >= max_campaign_stage and max_campaign_stage < 10:
			max_campaign_stage += 1
			unlocked_next_stage = true
		campaign_stage = max_campaign_stage if unlocked_next_stage else battle_stage
		var unlock_message := " Next stage unlocked!" if unlocked_next_stage else " Replay cleared; choose any unlocked stage."
		status_label.text = "CAMPAIGN VICTORY! Stage %d cleared • %d stars | Defenders %d | Fallen %d | Loot %d gold, %d wood.%s" % [battle_stage, stars, battle_enemy_kills, battle_casualties, gold_loot, wood_loot, unlock_message]
	else:
		status_label.text = "RAID ENDED. Defenders defeated %d | Tower %d HP | HQ %d HP | Fallen %d." % [battle_enemy_kills, battle_tower_hp, battle_hq_hp, battle_casualties]
	for unit in battle_deployments.values():
		if unit != "Guardian":
			army[unit] = int(army.get(unit, 0)) + 1
	battle_hero_deployed = false
	troops = _army_total()
	battle_deployments.clear()
	battle_unit_hp.clear()
	_save_game()
	_refresh()
	_close_battlefield()


func _close_battlefield() -> void:
	# Retreat returns every deployed unit; only resolving a battle can cause losses.
	for unit in battle_deployments.values():
		if unit != "Guardian":
			army[unit] = int(army.get(unit, 0)) + 1
	battle_hero_deployed = false
	if not battle_deployments.is_empty():
		troops = _army_total()
		_save_game()
		_refresh()
	battle_deployments.clear()
	battle_unit_hp.clear()
	battle_enemy_deployments.clear()
	battle_enemy_hp.clear()
	if battle_overlay != null and is_instance_valid(battle_overlay):
		battle_overlay.queue_free()
	battle_overlay = null
	battle_grid = null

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
