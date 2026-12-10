extends Control

const DESIGN := Vector2(720.0, 1280.0)
const BOARD_X := 48.0
const BOARD_Y := 344.0
const CELL := 78.0
const SIZE := 8
const EMPTY := -1
const MAX_LEVEL := 10
const LEVEL_GOALS := [18, 20, 22, 24, 26, 28, 30, 32, 34, 36]
const LEVEL_MOVES := [24, 24, 23, 23, 22, 22, 21, 21, 20, 20]
const LEVEL_SAVE_PATH := "user://gem_garden_save.cfg"
const TILE_FILES := [
	"res://assets/tiles/ruby.svg",
	"res://assets/tiles/sunfruit.svg",
	"res://assets/tiles/clover.svg",
	"res://assets/tiles/moonstone.svg",
	"res://assets/tiles/starflower.svg",
	"res://assets/tiles/berry.svg"
]
const COLORS := [
	Color("#ff536b"), Color("#ffbd42"), Color("#56d69a"),
	Color("#56c8ed"), Color("#bd82ff"), Color("#ff78c7")
]
const AUDIO_FILES := {
	"swap": "res://audio/swap.wav",
	"match": "res://audio/match.wav",
	"special": "res://audio/special.wav",
	"win": "res://audio/win.wav",
	"fail": "res://audio/fail.wav"
}

var rng := RandomNumberGenerator.new()
var textures: Array[Texture2D] = []
var board: Array = []
var specials: Array = []
var obstacles: Array = []
var selected := Vector2i(-1, -1)
var moves := 24
var goal := 30
var collected := 0
var score := 0
var level := 1
var busy := false
var game_over := false
var won := false
var level_awarded := false
var booster_mode := ""
var sound_on := true
var shuffle_used := false
var elapsed := 0.0
var pulse := 0.0
var shake := 0.0
var toast_text := ""
var toast_time := 0.0
var particles: Array[Dictionary] = []
var ui_scale := 1.0
var ui_offset := Vector2.ZERO
var screen := "home"
var language := "ar"
var unlocked_level := 1
var level_stars: Array[int] = []
var total_stars := 0
var spent_stars := 0
var room_stage := 0
var game_font: Font
var style_panel: StyleBoxFlat
var style_cell: StyleBoxFlat
var style_tile: StyleBoxFlat

func _ready() -> void:
	rng.randomize()
	game_font = load("res://assets/fonts/NotoSansArabic.ttf") as Font
	_load_progress()
	for path in TILE_FILES:
		textures.append(load(path) as Texture2D)
	style_panel = _make_style(Color("#15354b"), 28, Color("#73d6dc"), 3)
	style_cell = _make_style(Color("#21475c"), 16, Color("#397084"), 1)
	style_tile = _make_style(Color.WHITE, 20, Color("#ffffff"), 2)
	_start_level(1)
	screen = "home"
	set_process(true)
	queue_redraw()

func _make_style(fill: Color, radius: int, border: Color, border_width: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.border_color = border
	s.set_border_width_all(border_width)
	s.shadow_color = Color(0.01, 0.04, 0.09, 0.35)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 5)
	return s

func _tr(key: String) -> String:
	var strings := {
		"ar": {"title":"حديقة الجواهر", "subtitle":"حكاية قصر بين النجوم", "level":"المرحلة %d", "collect":"اجمع الجواهر", "moves":"حركات  %02d", "levels":"المراحل", "boosters":"المعززات", "shuffle":"خلط", "hammer":"مطرقة", "sound":"الصوت", "moves_hint":"بقي %d حركات — خطط لمطابقة كبيرة!", "match_hint":"طابق 3 جواهر أو أكثر — 4+ تصنع معززاً!", "won":"أحسنت!", "lost":"انتهت الحركات", "collected":"جمعت %d من %d جوهرة", "continue":"متابعة", "campaign_done":"اكتملت الرحلة — الخريطة", "retry":"حاول مرة أخرى", "level_start":"المرحلة %d — اجمع %d جوهرة!", "home_blurb":"طابق الجواهر، اجمع النجوم، وأعد البريق إلى قصر لُجين.", "play":"ابدأ اللعب", "castle":"غرفة القصر", "language":"English", "progress":"مرحلة مفتوحة: %d    النجوم: %d", "level_map":"خريطة المراحل", "map_help":"اختر مرحلة مفتوحة، ثم بدّل الجواهر المتجاورة.", "home":"الرئيسية", "room_title":"قاعة النجوم", "room_desc":"استخدم النجوم المكتسبة لإعادة ترميم القاعة.", "repair_1":"ترميم النوافذ", "repair_2":"إعادة الأثاث والزينة", "repair_3":"إضاءة القاعة الملكية", "complete":"مكتمل", "star_balance":"رصيد النجوم: %d", "toast_shuffle":"اختر خلطاً مجانياً", "toast_hammer":"اختر جوهرة لإزالتها", "toast_sound_on":"الصوت مفعّل", "toast_sound_off":"الصوت مكتوم", "toast_retry":"حاول تكوين صف من 3!", "toast_level_done":"اكتملت المرحلة!", "toast_hammer_once":"المطرقة تزيل جوهرة واحدة.", "toast_shuffle_once":"الخلط متاح مرة واحدة", "toast_board_shuffled":"تم خلط اللوحة", "toast_no_match":"حاول تكوين صف من 3!"},
		"en": {"title":"Gem Garden", "subtitle":"A starlit palace tale", "level":"Level %d", "collect":"Collect gems", "moves":"MOVES  %02d", "levels":"LEVELS", "boosters":"BOOSTERS", "shuffle":"Shuffle", "hammer":"Hammer", "sound":"Sound", "moves_hint":"%d moves left — plan a big match!", "match_hint":"Match 3 or more gems — 4+ creates a booster!", "won":"Wonderful!", "lost":"Out of moves", "collected":"Collected %d of %d gems", "continue":"Continue", "campaign_done":"Campaign complete — map", "retry":"Try again", "level_start":"Level %d — collect %d gems!", "home_blurb":"Match gems, earn stars, and restore Lujain's palace.", "play":"PLAY", "castle":"Palace room", "language":"العربية", "progress":"Unlocked level: %d    Stars: %d", "level_map":"Level map", "map_help":"Choose an unlocked level, then swap adjacent gems.", "home":"Home", "room_title":"Starlight Hall", "room_desc":"Spend earned stars to restore the hall.", "repair_1":"Restore the windows", "repair_2":"Replace furniture and decor", "repair_3":"Light the royal hall", "complete":"Complete", "star_balance":"Star balance: %d", "toast_shuffle":"Tap a tile to shuffle", "toast_hammer":"Tap a gem to remove it", "toast_sound_on":"Sound on", "toast_sound_off":"Sound muted", "toast_retry":"Try to make a row of 3!", "toast_level_done":"Level complete!", "toast_hammer_once":"The hammer removes one gem.", "toast_shuffle_once":"Shuffle is available once per level.", "toast_board_shuffled":"Board shuffled.", "toast_no_match":"Try to make a row of 3!"}
	}
	return strings[language].get(key, key)

func _load_progress() -> void:
	level_stars.resize(MAX_LEVEL)
	level_stars.fill(0)
	var config := ConfigFile.new()
	if config.load(LEVEL_SAVE_PATH) != OK:
		return
	language = str(config.get_value("save", "language", "ar"))
	if language != "ar" and language != "en":
		language = "ar"
	unlocked_level = clampi(int(config.get_value("save", "unlocked_level", 1)), 1, MAX_LEVEL)
	room_stage = clampi(int(config.get_value("save", "room_stage", 0)), 0, 3)
	spent_stars = maxi(0, int(config.get_value("save", "spent_stars", 0)))
	var saved_stars: Variant = config.get_value("save", "level_stars", [])
	if saved_stars is Array:
		for i in range(mini(MAX_LEVEL, saved_stars.size())):
			level_stars[i] = clampi(int(saved_stars[i]), 0, 3)
	total_stars = 0
	for value in level_stars:
		total_stars += value
	total_stars = maxi(0, total_stars - spent_stars)

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("save", "language", language)
	config.set_value("save", "unlocked_level", unlocked_level)
	config.set_value("save", "room_stage", room_stage)
	config.set_value("save", "spent_stars", spent_stars)
	config.set_value("save", "level_stars", level_stars)
	config.save(LEVEL_SAVE_PATH)

func _stars_for_win() -> int:
	if moves >= 9:
		return 3
	if moves >= 4:
		return 2
	return 1

func _award_level() -> void:
	var earned := _stars_for_win()
	var previous := level_stars[level - 1]
	if earned > previous:
		level_stars[level - 1] = earned
		total_stars += earned - previous
		_save_progress()
	unlocked_level = maxi(unlocked_level, mini(MAX_LEVEL, level + 1))
	_save_progress()

func _place_obstacles() -> void:
	if level >= 3:
		var vines := [Vector2i(2, 2), Vector2i(5, 5), Vector2i(2, 5), Vector2i(5, 2), Vector2i(3, 1), Vector2i(4, 6)]
		for i in range(mini(level - 1, vines.size())):
			var p: Vector2i = vines[i]
			obstacles[p.y][p.x] = 1
	if level >= 6:
		var crates := [Vector2i(1, 3), Vector2i(6, 4), Vector2i(3, 6), Vector2i(4, 1)]
		for i in range(mini(level - 5, crates.size())):
			var p: Vector2i = crates[i]
			obstacles[p.y][p.x] = 2

func _damage_obstacle(cell: Vector2i) -> void:
	if obstacles[cell.y][cell.x] > 0:
		obstacles[cell.y][cell.x] -= 1

func _complete_level() -> void:
	if level_awarded:
		return
	won = true
	game_over = true
	level_awarded = true
	_award_level()
	_play_sound("win")
	_show_toast(_tr("toast_level_done"))

func _handle_screen_tap(p: Vector2) -> bool:
	if screen == "home":
		if Rect2(120, 728, 480, 86).has_point(p):
			screen = "map"
		elif Rect2(120, 835, 230, 64).has_point(p):
			screen = "room"
		elif Rect2(370, 835, 230, 64).has_point(p):
			language = "en" if language == "ar" else "ar"
			_save_progress()
		queue_redraw()
		return true
	if screen == "map":
		if Rect2(72, 1024, 240, 70).has_point(p):
			screen = "home"
		elif Rect2(408, 1024, 240, 70).has_point(p):
			screen = "room"
		else:
			for i in range(MAX_LEVEL):
				var rect := Rect2(86 + (i % 2) * 292, 250 + int(i / 2) * 150, 240, 112)
				if rect.has_point(p) and i + 1 <= unlocked_level:
					_start_level(i + 1)
					return true
		queue_redraw()
		return true
	if screen == "room":
		if Rect2(72, 1050, 240, 62).has_point(p):
			screen = "home"
		elif Rect2(408, 1050, 240, 62).has_point(p):
			screen = "map"
		else:
			var costs := [3, 8, 15]
			for i in range(3):
				var rect := Rect2(78, 772 + i * 86, 564, 66)
				if rect.has_point(p) and i == room_stage and total_stars >= costs[i]:
					room_stage += 1
					spent_stars += costs[i]
					total_stars -= costs[i]
					_save_progress()
					_show_toast(_tr("complete"))
					break
		queue_redraw()
		return true
	return false

func _start_level(new_level: int) -> void:
	level = clampi(new_level, 1, MAX_LEVEL)
	screen = "game"
	moves = LEVEL_MOVES[level - 1]
	goal = LEVEL_GOALS[level - 1]
	collected = 0
	score = 0
	game_over = false
	won = false
	level_awarded = false
	busy = false
	shuffle_used = false
	booster_mode = ""
	selected = Vector2i(-1, -1)
	board.clear()
	specials.clear()
	obstacles.clear()
	for y in range(SIZE):
		var row: Array = []
		var special_row: Array = []
		var obstacle_row: Array = []
		for x in range(SIZE):
			row.append(_random_safe_tile(x, y, row, board))
			special_row.append(-1)
			obstacle_row.append(0)
		board.append(row)
		specials.append(special_row)
		obstacles.append(obstacle_row)
	_place_obstacles()
	_show_toast(_tr("level_start") % [level, goal])
	queue_redraw()

func _random_safe_tile(x: int, y: int, row: Array, previous_rows: Array) -> int:
	var choice := rng.randi_range(0, TILE_FILES.size() - 1)
	var tries := 0
	while tries < 20:
		var makes_row: bool = x >= 2 and row[x - 1] == choice and row[x - 2] == choice
		var makes_column: bool = y >= 2 and previous_rows[y - 1][x] == choice and previous_rows[y - 2][x] == choice
		if not makes_row and not makes_column:
			return choice
		choice = rng.randi_range(0, TILE_FILES.size() - 1)
		tries += 1
	return choice

func _process(delta: float) -> void:
	elapsed += delta
	pulse += delta * 3.2
	shake = maxf(0.0, shake - delta * 18.0)
	if toast_time > 0.0:
		toast_time -= delta
	if not particles.is_empty():
		for i in range(particles.size() - 1, -1, -1):
			var p: Dictionary = particles[i]
			p.life -= delta
			p.pos += p.vel * delta
			p.vel.y += 230.0 * delta
			particles[i] = p
			if p.life <= 0.0:
				particles.remove_at(i)
	queue_redraw()

func _draw() -> void:
	var viewport_size := get_viewport_rect().size
	ui_scale = minf(viewport_size.x / DESIGN.x, viewport_size.y / DESIGN.y)
	ui_offset = (viewport_size - DESIGN * ui_scale) * 0.5
	draw_set_transform(ui_offset, 0.0, Vector2(ui_scale, ui_scale))
	_draw_background()
	match screen:
		"home":
			_draw_home()
		"map":
			_draw_map()
		"room":
			_draw_room()
		_:
			_draw_header()
			_draw_board()
			_draw_footer()
			_draw_particles()
			if toast_time > 0.0:
				_draw_text(toast_text, Vector2(50, 1060), 25, Color("#fff4c2"), 620)
			if game_over:
				_draw_overlay()
	draw_set_transform(Vector2.ZERO)

func _draw_background() -> void:
	draw_rect(Rect2(Vector2.ZERO, DESIGN), Color("#102c43"))
	for i in range(18):
		var y := float(i) * 82.0
		var c := Color("#16384c").lerp(Color("#102c43"), float(i) / 18.0)
		draw_rect(Rect2(0, y, DESIGN.x, 83), c)
	for i in range(24):
		var x := fposmod(float(i) * 137.0 + 40.0, DESIGN.x)
		var y := fposmod(float(i) * 211.0 + 30.0, DESIGN.y)
		draw_circle(Vector2(x, y), 1.5 + float(i % 3), Color(0.7, 0.9, 1.0, 0.05 + float(i % 4) * 0.018))
	# Decorative garden leaves
	for i in range(5):
		var x := float(i) * 177.0 - 20.0
		var y := 210.0 + sin(elapsed * 0.7 + i) * 8.0
		draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + 52, y - 15), Vector2(x + 77, y), Vector2(x + 54, y + 17)]), Color(0.21, 0.68, 0.47, 0.12))

func _draw_header() -> void:
	_draw_text(_tr("title"), Vector2(40, 78), 40, Color("#fff2bb"), 450, HORIZONTAL_ALIGNMENT_LEFT, true)
	_draw_text(_tr("subtitle"), Vector2(42, 116), 23, Color("#9fe4df"), 420)
	_draw_pill(Rect2(510, 36, 166, 68), Color("#154d57"), Color("#54d4ba"))
	_draw_text("✦  %d" % score, Vector2(510, 80), 27, Color("#ffe990"), 166)
	_draw_panel(Rect2(40, 143, 640, 142))
	_draw_text(_tr("level") % level, Vector2(68, 190), 25, Color("#c9f8ee"), 220, HORIZONTAL_ALIGNMENT_LEFT)
	_draw_text(_tr("collect"), Vector2(68, 228), 21, Color("#91bfca"), 200, HORIZONTAL_ALIGNMENT_LEFT)
	_draw_text("%d / %d" % [collected, goal], Vector2(525, 212), 34, Color("#fff0aa"), 110, HORIZONTAL_ALIGNMENT_RIGHT, true)
	var bar := Rect2(68, 246, 584, 17)
	_draw_round_rect(bar, Color("#0c2435"), 8)
	var progress := clampf(float(collected) / float(goal), 0.0, 1.0)
	if progress > 0.0:
		_draw_round_rect(Rect2(bar.position, Vector2(bar.size.x * progress, bar.size.y)), Color("#55dab5"), 8)
	_draw_pill(Rect2(268, 300, 184, 60), Color("#e8ae46"), Color("#ffe18a"))
	_draw_text(_tr("moves") % moves, Vector2(268, 340), 27, Color("#382c27"), 184, HORIZONTAL_ALIGNMENT_CENTER, true)
	_draw_pill(Rect2(40, 298, 138, 42), Color("#1d5260"), Color("#70d6ce"))
	_draw_text(_tr("levels"), Vector2(40, 326), 19, Color("#e1fff6"), 138)

func _draw_board() -> void:
	_draw_panel(Rect2(28, 330, 664, 664))
	for y in range(SIZE):
		for x in range(SIZE):
			var pos := Vector2(BOARD_X + x * CELL, BOARD_Y + y * CELL)
			var rect := Rect2(pos + Vector2(3, 3), Vector2(CELL - 6, CELL - 6))
			draw_style_box(style_cell, rect)
			var tile: int = board[y][x]
			if tile == EMPTY:
				continue
			var chosen := selected == Vector2i(x, y)
			var icon_rect := Rect2(pos + Vector2(8, 8), Vector2(CELL - 16, CELL - 16))
			if chosen:
				var halo := 2.0 + sin(pulse) * 2.0
				_draw_round_rect(Rect2(pos + Vector2(2 - halo, 2 - halo), Vector2(CELL - 4 + halo * 2, CELL - 4 + halo * 2)), Color(1.0, 0.88, 0.45, 0.22), 18)
				draw_style_box(style_tile, Rect2(pos + Vector2(5, 5), Vector2(CELL - 10, CELL - 10)))
			var icon: Texture2D = textures[tile]
			draw_texture_rect(icon, icon_rect, false)
			if specials[y][x] >= 0:
				_draw_special(pos + Vector2(CELL * 0.5, CELL * 0.5), specials[y][x])
			if obstacles[y][x] == 1:
				var vine_color := Color("#53b96c")
				draw_line(pos + Vector2(17, 58), pos + Vector2(33, 39), vine_color, 5, true)
				draw_line(pos + Vector2(33, 39), pos + Vector2(51, 49), vine_color, 5, true)
				draw_colored_polygon(PackedVector2Array([pos + Vector2(27, 38), pos + Vector2(23, 27), pos + Vector2(36, 31)]), Color("#8be27c"))
				draw_colored_polygon(PackedVector2Array([pos + Vector2(43, 47), pos + Vector2(49, 35), pos + Vector2(53, 50)]), Color("#8be27c"))
			elif obstacles[y][x] == 2:
				var crate := Rect2(pos + Vector2(13, 13), Vector2(CELL - 26, CELL - 26))
				draw_rect(crate, Color("#a96d43"), false, 5.0, true)
				draw_line(crate.position + Vector2(3, 3), crate.end - Vector2(3, 3), Color("#d59a61"), 4, true)
				draw_line(Vector2(crate.end.x - 3, crate.position.y + 3), Vector2(crate.position.x + 3, crate.end.y - 3), Color("#d59a61"), 4, true)

func _draw_special(center: Vector2, kind: int) -> void:
	draw_circle(center, 13, Color("#fff3b1"))
	if kind == 0:
		draw_line(center + Vector2(-7, 0), center + Vector2(7, 0), Color("#ff713e"), 4, true)
		draw_line(center + Vector2(0, -7), center + Vector2(0, 7), Color("#ff713e"), 4, true)
	else:
		for i in range(8):
			var a := TAU * float(i) / 8.0
			draw_line(center, center + Vector2(cos(a), sin(a)) * 8.0, Color("#a04ce8"), 3, true)

func _draw_footer() -> void:
	_draw_text(_tr("boosters"), Vector2(40, 1040), 24, Color("#b9e8e2"), 220, HORIZONTAL_ALIGNMENT_LEFT)
	var labels := [_tr("shuffle"), _tr("hammer"), _tr("sound")]
	var symbols := ["⟳", "◆", "♫"]
	for i in range(3):
		var r := Rect2(45 + i * 165, 1070, 145, 105)
		var active := (i == 0 and booster_mode == "shuffle") or (i == 1 and booster_mode == "hammer")
		_draw_pill(r, Color("#246578") if active else Color("#193f55"), Color("#6de0d0") if active else Color("#4e8a9a"))
		_draw_text(symbols[i], Vector2(r.position.x, 1128), 36, Color("#ffe392"), r.size.x)
		_draw_text(labels[i], Vector2(r.position.x, 1160), 19, Color("#d5f7ed"), r.size.x)
	if moves <= 5 and not game_over:
		_draw_text(_tr("moves_hint") % moves, Vector2(38, 1225), 19, Color("#ffd78b"), 644)
	else:
		_draw_text(_tr("match_hint"), Vector2(38, 1225), 18, Color("#88b8c5"), 644)

func _draw_overlay() -> void:
	draw_rect(Rect2(Vector2.ZERO, DESIGN), Color(0.02, 0.07, 0.12, 0.78))
	_draw_panel(Rect2(62, 405, 596, 430))
	_draw_text("✦" if won else "☘", Vector2(100, 520), 82, Color("#ffe28a"), 520)
	_draw_text(_tr("won") if won else _tr("lost"), Vector2(88, 602), 46, Color("#fff0b0"), 544, HORIZONTAL_ALIGNMENT_CENTER, true)
	_draw_text(_tr("collected") % [collected, goal], Vector2(100, 657), 25, Color("#bfeee5"), 520)
	_draw_pill(Rect2(150, 710, 420, 78), Color("#55c9a7"), Color("#a3f4d0"))
	var end_label := _tr("campaign_done") if won and level >= MAX_LEVEL else _tr("continue") if won else _tr("retry")
	_draw_text(end_label, Vector2(150, 761), 30, Color("#143a42"), 420, HORIZONTAL_ALIGNMENT_CENTER, true)
	if won:
		var stars_earned := _stars_for_win()
		_draw_text("★".repeat(stars_earned) + "☆".repeat(3 - stars_earned), Vector2(150, 700), 34, Color("#ffe17b"), 420)

func _draw_home() -> void:
	_draw_panel(Rect2(36, 112, 648, 770))
	_draw_text(_tr("title"), Vector2(76, 222), 62, Color("#fff0ad"), 568, HORIZONTAL_ALIGNMENT_CENTER, true)
	_draw_text(_tr("subtitle"), Vector2(80, 275), 31, Color("#9fe4df"), 560)
	_draw_castle_illustration(Rect2(138, 330, 444, 260), room_stage)
	_draw_text(_tr("home_blurb"), Vector2(92, 648), 24, Color("#c9eee4"), 536)
	_draw_pill(Rect2(120, 728, 480, 86), Color("#e9b64d"), Color("#ffea9c"))
	_draw_text(_tr("play"), Vector2(120, 784), 34, Color("#392d28"), 480, HORIZONTAL_ALIGNMENT_CENTER, true)
	_draw_pill(Rect2(120, 835, 230, 64), Color("#216272"), Color("#72ded4"))
	_draw_text(_tr("castle"), Vector2(120, 875), 23, Color("#e3fff6"), 230)
	_draw_pill(Rect2(370, 835, 230, 64), Color("#216272"), Color("#72ded4"))
	_draw_text(_tr("language"), Vector2(370, 875), 23, Color("#e3fff6"), 230)
	_draw_text(_tr("progress") % [unlocked_level, total_stars], Vector2(80, 958), 21, Color("#a8ced5"), 560)

func _draw_map() -> void:
	_draw_panel(Rect2(32, 90, 656, 1040))
	_draw_text(_tr("level_map"), Vector2(80, 160), 42, Color("#fff0ad"), 560, HORIZONTAL_ALIGNMENT_CENTER, true)
	_draw_text(_tr("map_help"), Vector2(72, 207), 22, Color("#b9e8e2"), 576)
	for i in range(MAX_LEVEL):
		var column := i % 2
		var row := int(i / 2)
		var rect := Rect2(86 + column * 292, 250 + row * 150, 240, 112)
		var is_open := i + 1 <= unlocked_level
		var fill := Color("#216b69") if is_open else Color("#1b3445")
		_draw_pill(rect, fill, Color("#72ded4") if is_open else Color("#466070"))
		_draw_text(_tr("level") % (i + 1), Vector2(rect.position.x, rect.position.y + 43), 28, Color("#fff1b1") if is_open else Color("#9babb0"), rect.size.x)
		var earned := level_stars[i] if i < level_stars.size() else 0
		_draw_text("★".repeat(earned) + "☆".repeat(3 - earned), Vector2(rect.position.x, rect.position.y + 82), 23, Color("#ffdf77"), rect.size.x)
	_draw_pill(Rect2(72, 1024, 240, 70), Color("#1e5361"), Color("#71d8ce"))
	_draw_text(_tr("home"), Vector2(72, 1068), 24, Color("#e2fff7"), 240)
	_draw_pill(Rect2(408, 1024, 240, 70), Color("#1e5361"), Color("#71d8ce"))
	_draw_text(_tr("castle"), Vector2(408, 1068), 24, Color("#e2fff7"), 240)

func _draw_room() -> void:
	_draw_panel(Rect2(32, 90, 656, 1040))
	_draw_text(_tr("room_title"), Vector2(72, 160), 42, Color("#fff0ad"), 576, HORIZONTAL_ALIGNMENT_CENTER, true)
	_draw_castle_illustration(Rect2(74, 224, 572, 438), room_stage)
	_draw_text(_tr("room_desc"), Vector2(80, 710), 23, Color("#c9eee4"), 560)
	var costs := [3, 8, 15]
	var labels := [_tr("repair_1"), _tr("repair_2"), _tr("repair_3")]
	for i in range(3):
		var rect := Rect2(78, 772 + i * 86, 564, 66)
		var complete := i < room_stage
		var affordable: bool = total_stars >= costs[i]
		_draw_pill(rect, Color("#286d61") if complete else Color("#d5a846") if affordable else Color("#294454"), Color("#9bf1c4") if complete or affordable else Color("#577583"))
		var suffix := _tr("complete") if complete else ("✓" if affordable else "★ %d" % costs[i])
		_draw_text(labels[i] + "   " + suffix, Vector2(rect.position.x + 8, rect.position.y + 42), 22, Color("#fff6d5"), rect.size.x - 16)
	_draw_pill(Rect2(72, 1050, 240, 62), Color("#1e5361"), Color("#71d8ce"))
	_draw_text(_tr("home"), Vector2(72, 1090), 23, Color("#e2fff7"), 240)
	_draw_pill(Rect2(408, 1050, 240, 62), Color("#1e5361"), Color("#71d8ce"))
	_draw_text(_tr("level_map"), Vector2(408, 1090), 23, Color("#e2fff7"), 240)
	_draw_text(_tr("star_balance") % total_stars, Vector2(96, 1170), 22, Color("#ffdf77"), 528)

func _draw_castle_illustration(rect: Rect2, stage: int) -> void:
	var origin := rect.position
	var w := rect.size.x
	var h := rect.size.y
	_draw_round_rect(Rect2(origin, rect.size), Color("#ead6a4"), 28)
	_draw_round_rect(Rect2(origin + Vector2(18, 18), Vector2(w - 36, h - 36)), Color("#f4e7c7"), 22)
	# Tall arched windows and a view of the garden beyond them.
	for i in range(3):
		var wx := origin.x + 50 + i * (w - 100) / 2.0
		_draw_round_rect(Rect2(wx, origin.y + 46, 64, h * 0.53), Color("#398b8b") if stage >= 1 else Color("#9aa7a0"), 28)
		draw_rect(Rect2(wx + 7, origin.y + 95, 50, h * 0.53 - 49), Color("#8ed0b1") if stage >= 2 else Color("#536a6c"))
		draw_line(Vector2(wx + 32, origin.y + 53), Vector2(wx + 32, origin.y + h * 0.53 + 40), Color("#f7e6be"), 5)
		draw_line(Vector2(wx + 5, origin.y + h * 0.31), Vector2(wx + 59, origin.y + h * 0.31), Color("#f7e6be"), 5)
	# A long banquet table with stage-based decoration.
	draw_rect(Rect2(origin.x + w * 0.19, origin.y + h * 0.69, w * 0.62, h * 0.1), Color("#916141") if stage >= 1 else Color("#7d786b"))
	for x in [0.27, 0.72]:
		draw_rect(Rect2(origin.x + w * x, origin.y + h * 0.78, 13, h * 0.12), Color("#76513e"))
	if stage >= 2:
		for i in range(5):
			draw_circle(origin + Vector2(w * (0.25 + 0.12 * i), h * 0.69), 8, Color("#e3ae49"))
	if stage >= 3:
		draw_circle(origin + Vector2(w * 0.5, h * 0.47), 19, Color("#f5cb59"))
		draw_circle(origin + Vector2(w * 0.5, h * 0.47), 9, Color("#fff2ad"))

func _draw_panel(rect: Rect2) -> void:
	draw_style_box(style_panel, rect)

func _draw_pill(rect: Rect2, fill: Color, border: Color) -> void:
	var s := _make_style(fill, int(rect.size.y * 0.42), border, 2)
	draw_style_box(s, rect)

func _draw_round_rect(rect: Rect2, fill: Color, radius: int) -> void:
	var s := _make_style(fill, radius, fill, 0)
	s.shadow_size = 0
	draw_style_box(s, rect)

func _draw_text(text: String, baseline: Vector2, size: int, color: Color, width: float = -1.0, align: int = HORIZONTAL_ALIGNMENT_CENTER, bold: bool = false) -> void:
	var font: Font = game_font if game_font != null else ThemeDB.fallback_font
	var font_size := size + (1 if bold else 0)
	draw_string(font, baseline, text, align, width, font_size, color)

func _draw_particles() -> void:
	for p in particles:
		var alpha := clampf(p.life / p.max_life, 0.0, 1.0)
		draw_circle(p.pos, p.radius * alpha, Color(p.color.r, p.color.g, p.color.b, alpha))

func _input(event: InputEvent) -> void:
	var point := Vector2.ZERO
	var pressed := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		point = event.position
		pressed = true
	elif event is InputEventScreenTouch and event.pressed:
		point = event.position
		pressed = true
	if not pressed:
		return
	var p := (point - ui_offset) / ui_scale
	if screen != "game":
		_handle_screen_tap(p)
		return
	if Rect2(40, 298, 138, 42).has_point(p):
		screen = "map"
		queue_redraw()
		return
	if game_over:
		if Rect2(150, 710, 420, 90).has_point(p):
			if won and level >= MAX_LEVEL:
				game_over = false
				screen = "map"
				queue_redraw()
			elif won:
				_start_level(level + 1)
			else:
				_start_level(level)
		return
	if p.y >= 1070.0 and p.y <= 1180.0:
		if p.x < 190.0:
			booster_mode = "" if booster_mode == "shuffle" else "shuffle"
			_show_toast(_tr("toast_shuffle") if booster_mode == "shuffle" else "")
		elif p.x < 355.0:
			booster_mode = "" if booster_mode == "hammer" else "hammer"
			_show_toast(_tr("toast_hammer") if booster_mode == "hammer" else "")
		elif p.x < 520.0:
			sound_on = not sound_on
			_show_toast(_tr("toast_sound_on") if sound_on else _tr("toast_sound_off"))
		return
	if p.x < BOARD_X or p.x >= BOARD_X + SIZE * CELL or p.y < BOARD_Y or p.y >= BOARD_Y + SIZE * CELL:
		return
	var cell := Vector2i(int((p.x - BOARD_X) / CELL), int((p.y - BOARD_Y) / CELL))
	if busy:
		return
	if booster_mode == "shuffle":
		if not shuffle_used:
			_shuffle_board()
			shuffle_used = true
		else:
			_show_toast(_tr("toast_shuffle_once"))
		booster_mode = ""
		return
	if booster_mode == "hammer":
		booster_mode = ""
		_hammer_tile(cell)
		return
	if selected.x < 0:
		selected = cell
		if specials[cell.y][cell.x] >= 0:
			_trigger_special(cell)
	else:
		if selected == cell:
			selected = Vector2i(-1, -1)
		elif abs(selected.x - cell.x) + abs(selected.y - cell.y) == 1:
			var first := selected
			selected = Vector2i(-1, -1)
			_swap_and_resolve(first, cell)
		else:
			selected = cell
			if specials[cell.y][cell.x] >= 0:
				_trigger_special(cell)
	queue_redraw()

func _swap_cells(a: Vector2i, b: Vector2i) -> void:
	var temp: int = board[a.y][a.x]
	board[a.y][a.x] = board[b.y][b.x]
	board[b.y][b.x] = temp
	var spec: int = specials[a.y][a.x]
	specials[a.y][a.x] = specials[b.y][b.x]
	specials[b.y][b.x] = spec

func _swap_and_resolve(a: Vector2i, b: Vector2i) -> void:
	busy = true
	_swap_cells(a, b)
	_play_sound("swap")
	queue_redraw()
	await get_tree().create_timer(0.12).timeout
	var matches := _find_matches()
	if matches.is_empty():
		_swap_cells(a, b)
		_play_sound("fail")
		_show_toast(_tr("toast_retry"))
		await get_tree().create_timer(0.12).timeout
		busy = false
		queue_redraw()
		return
	moves -= 1
	await _resolve_matches(matches)
	if collected >= goal:
		_complete_level()
	elif moves <= 0:
		game_over = true
		_play_sound("fail")
	else:
		busy = false
	queue_redraw()

func _resolve_matches(matches: Array) -> void:
	var chain := 0
	while not matches.is_empty() and chain < 12:
		chain += 1
		var special_cell := Vector2i(-1, -1)
		var special_kind := -1
		if matches.size() >= 5:
			special_cell = matches[int(matches.size() / 2)]
			special_kind = 1
		elif matches.size() >= 4:
			special_cell = matches[int(matches.size() / 2)]
			special_kind = 0
		for cell in matches:
			_damage_obstacle(cell)
			if cell == special_cell:
				continue
			var tile: int = board[cell.y][cell.x]
			if tile >= 0:
				collected += 1
				score += 10 * chain
				_emit_burst(BOARD_X + cell.x * CELL + CELL * 0.5, BOARD_Y + cell.y * CELL + CELL * 0.5, COLORS[tile])
			board[cell.y][cell.x] = EMPTY
			specials[cell.y][cell.x] = -1
		if special_cell.x >= 0:
			specials[special_cell.y][special_cell.x] = special_kind
		_play_sound("special" if special_kind >= 0 else "match")
		shake = 4.0 if matches.size() >= 5 else 1.5
		queue_redraw()
		await get_tree().create_timer(0.17).timeout
		_gravity_and_refill()
		queue_redraw()
		await get_tree().create_timer(0.18).timeout
		matches = _find_matches()

func _find_matches() -> Array:
	var found: Array = []
	var marks := {}
	for y in range(SIZE):
		var start := 0
		while start < SIZE:
			var tile: int = board[y][start]
			var finish := start + 1
			while tile != EMPTY and finish < SIZE and board[y][finish] == tile:
				finish += 1
			if tile != EMPTY and finish - start >= 3:
				for x in range(start, finish):
					marks[Vector2i(x, y)] = true
			start = finish
	for x in range(SIZE):
		var start := 0
		while start < SIZE:
			var tile: int = board[start][x]
			var finish := start + 1
			while tile != EMPTY and finish < SIZE and board[finish][x] == tile:
				finish += 1
			if tile != EMPTY and finish - start >= 3:
				for y in range(start, finish):
					marks[Vector2i(x, y)] = true
			start = finish
	for cell in marks.keys():
		found.append(cell)
	return found

func _gravity_and_refill() -> void:
	for x in range(SIZE):
		var write_y := SIZE - 1
		for y in range(SIZE - 1, -1, -1):
			if board[y][x] != EMPTY:
				board[write_y][x] = board[y][x]
				specials[write_y][x] = specials[y][x]
				write_y -= 1
		while write_y >= 0:
			board[write_y][x] = rng.randi_range(0, TILE_FILES.size() - 1)
			specials[write_y][x] = -1
			write_y -= 1

func _trigger_special(cell: Vector2i) -> void:
	if busy:
		return
	var kind: int = specials[cell.y][cell.x]
	if kind < 0:
		return
	busy = true
	moves -= 1
	var affected: Array = []
	if kind == 0:
		for x in range(SIZE): affected.append(Vector2i(x, cell.y))
		for y in range(SIZE): affected.append(Vector2i(cell.x, y))
	else:
		for y in range(maxi(0, cell.y - 1), mini(SIZE, cell.y + 2)):
			for x in range(maxi(0, cell.x - 1), mini(SIZE, cell.x + 2)):
				affected.append(Vector2i(x, y))
	var unique_affected := {}
	for pos in affected:
		unique_affected[pos] = true
	for pos in unique_affected.keys():
		_damage_obstacle(pos)
		var tile: int = board[pos.y][pos.x]
		if tile >= 0:
			collected += 1
			score += 20
			_emit_burst(BOARD_X + pos.x * CELL + CELL * 0.5, BOARD_Y + pos.y * CELL + CELL * 0.5, COLORS[tile])
		board[pos.y][pos.x] = EMPTY
		specials[pos.y][pos.x] = -1
	_play_sound("special")
	queue_redraw()
	await get_tree().create_timer(0.2).timeout
	_gravity_and_refill()
	await get_tree().create_timer(0.18).timeout
	var matches := _find_matches()
	if not matches.is_empty():
		await _resolve_matches(matches)
	if collected >= goal:
		_complete_level()
	elif moves <= 0:
		game_over = true
		_play_sound("fail")
	else:
		busy = false
	queue_redraw()

func _hammer_tile(cell: Vector2i) -> void:
	busy = true
	_damage_obstacle(cell)
	var tile: int = board[cell.y][cell.x]
	if tile >= 0:
		collected += 1
		score += 15
		_emit_burst(BOARD_X + cell.x * CELL + CELL * 0.5, BOARD_Y + cell.y * CELL + CELL * 0.5, COLORS[tile])
	board[cell.y][cell.x] = EMPTY
	specials[cell.y][cell.x] = -1
	_play_sound("special")
	await get_tree().create_timer(0.12).timeout
	_gravity_and_refill()
	if collected >= goal:
		_complete_level()
	else:
		busy = false
	queue_redraw()

func _shuffle_board() -> void:
	for y in range(SIZE):
		for x in range(SIZE):
			board[y][x] = rng.randi_range(0, TILE_FILES.size() - 1)
			specials[y][x] = -1
	var found := _find_matches()
	var tries := 0
	while not found.is_empty() and tries < 10:
		for y in range(SIZE):
			for x in range(SIZE):
				board[y][x] = rng.randi_range(0, TILE_FILES.size() - 1)
		found = _find_matches()
		tries += 1
	_show_toast(_tr("toast_board_shuffled"))
	_play_sound("swap")
	queue_redraw()

func _emit_burst(x: float, y: float, color: Color) -> void:
	for i in range(7):
		var angle := TAU * float(i) / 7.0 + rng.randf_range(-0.2, 0.2)
		var speed := rng.randf_range(70.0, 190.0)
		particles.append({"pos": Vector2(x, y), "vel": Vector2(cos(angle), sin(angle)) * speed, "life": 0.38, "max_life": 0.38, "radius": rng.randf_range(3.0, 7.0), "color": color})

func _show_toast(text: String) -> void:
	toast_text = text
	toast_time = 1.8 if not text.is_empty() else 0.0
	queue_redraw()

func _play_sound(key: String) -> void:
	if not sound_on or not AUDIO_FILES.has(key):
		return
	var stream := load(AUDIO_FILES[key]) as AudioStream
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = -6.0
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _draw_text_center(text: String, center: Vector2, size: int, color: Color) -> void:
	_draw_text(text, center + Vector2(0, size * 0.35), size, color, 500)

func _point_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(int((p.x - BOARD_X) / CELL), int((p.y - BOARD_Y) / CELL))
