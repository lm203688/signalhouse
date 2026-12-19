extends RefCounted
## Pure, deterministic 7x7 signal-lamp rules for Hidden Ones: The Signal House.
## Every board is a 7x7 grid of lamps. Tap a lamp to toggle it and its
## orthogonal neighbours (a plus-shaped cross). The board is restored when all
## 49 lamps burn. HINT presses one lamp from the unique optimal solution of the
## current board. UNDO and RESET are free; there is no timer or fail state.

const Data = preload("res://scripts/data.gd")
const LevelData = preload("res://scripts/level_data.gd")

const GRID := 7
const CELLS := 49
const FULL := (1 << 49) - 1
const LEVELS_PER_CHAPTER := 4
const TOTAL_LEVELS := 24
const CHOICE_REQUIRED := 4

var initial_mask: int = 0
var solution_mask: int = 0
var mask: int = 0                 # 49-bit lit state: bit i = 1 when lamp i burns
var lit: Array = []               # 49 ints: 1 when lit, 0 when dark (read by views)
var lit_count: int = 0
var signal_done: bool = false
var moves: int = 0
var par: int = 0
var hints_used: int = 0
var level_hints: int = 0
var score: int = 0
var clean_flow: bool = false
var chapter_complete: bool = false
var level_complete: bool = false
var chapter_index: int = 0
var level_index: int = 0
var choices: Array = []
var ending: String = ""
var history: Array = []           # cells pressed in order; each press is its own inverse
var stuck: bool = false


func _init() -> void:
	start_new_game()


func start_new_game() -> void:
	chapter_index = 0
	level_index = 0
	choices = []
	ending = ""
	hints_used = 0
	chapter_complete = false
	level_complete = false
	_load_level()


func start_chapter(ci: int) -> void:
	chapter_index = clampi(ci, 0, Data.CHAPTERS.size() - 1)
	level_index = 0
	chapter_complete = false
	level_complete = false
	_load_level()


func start_level(ci: int, li: int) -> void:
	chapter_index = clampi(ci, 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(li, 0, LEVELS_PER_CHAPTER - 1)
	chapter_complete = false
	level_complete = false
	_load_level()


func _load_level() -> void:
	var lv: Dictionary = Data.level(chapter_index, level_index)
	par = int(lv["par"])
	initial_mask = int(lv["initial"])
	solution_mask = int(lv["solution"])
	mask = initial_mask
	history = []
	moves = 0
	hints_used = 0
	level_hints = 0
	score = 0
	clean_flow = false
	level_complete = false
	stuck = false
	_recompute()


static func cross_mask(flat: int) -> int:
	if flat < 0 or flat >= CELLS:
		return 0
	var r := flat / GRID
	var c := flat % GRID
	var m := 1 << flat
	if r > 0:
		m |= 1 << (flat - GRID)
	if r < GRID - 1:
		m |= 1 << (flat + GRID)
	if c > 0:
		m |= 1 << (flat - 1)
	if c < GRID - 1:
		m |= 1 << (flat + 1)
	return m


static func popcount(m: int) -> int:
	var n := 0
	var v := m
	while v != 0:
		v &= v - 1
		n += 1
	return n


## Unique minimum press mask that turns every lamp on from `state_mask`.
## Row-chase over all 128 first-row patterns; 7x7 Lights Out has nullity zero,
## so the clearing press pattern is unique and therefore optimal.
static func optimal_press(state_mask: int) -> int:
	var deficit := FULL ^ state_mask
	var rows: Array = []
	for r in range(GRID):
		rows.append((deficit >> (r * GRID)) & 0x7F)
	for first in range(1 << GRID):
		var press: Array = [first, 0, 0, 0, 0, 0, 0]
		for r in range(1, GRID):
			var prev := int(press[r - 1])
			var residual := int(rows[r - 1]) ^ prev ^ ((prev << 1) & 0x7F) ^ (prev >> 1)
			if r >= 2:
				residual ^= int(press[r - 2])
			press[r] = residual
		var lastp := int(press[GRID - 1])
		var last := int(rows[GRID - 1]) ^ lastp ^ ((lastp << 1) & 0x7F) ^ (lastp >> 1) ^ int(press[GRID - 2])
		if last == 0:
			var pm := 0
			for r in range(GRID):
				for c in range(GRID):
					if (int(press[r]) >> c) & 1:
						pm |= 1 << (r * GRID + c)
			return pm
	return 0


func _recompute() -> void:
	lit = []
	lit_count = 0
	for i in range(CELLS):
		var on := 1 if ((mask >> i) & 1) != 0 else 0
		lit.append(on)
		lit_count += on
	signal_done = lit_count == CELLS


func is_lit(flat: int) -> bool:
	return flat >= 0 and flat < CELLS and int(lit[flat]) == 1


func optimal_remaining() -> int:
	return popcount(optimal_press(mask))


func tap(flat: int) -> Dictionary:
	if flat < 0 or flat >= CELLS or level_complete or chapter_complete or ending != "":
		return {"result": "invalid", "cell": flat}
	var prev_lit := lit_count
	history.append(flat)
	mask ^= cross_mask(flat)
	moves += 1
	_recompute()
	if signal_done:
		level_complete = true
		clean_flow = level_hints == 0 and moves <= par
		score = 100 if clean_flow else maxi(50, 100 - level_hints * 8)
		return {"result": "level_complete", "cell": flat, "lit": lit_count, "gained": lit_count - prev_lit, "clean": clean_flow}
	return {"result": "ok", "cell": flat, "lit": lit_count, "gained": lit_count - prev_lit}


func rewind() -> bool:
	if history.is_empty() or level_complete or chapter_complete or ending != "":
		return false
	var last: Variant = history.pop_back()
	var flat := -1
	if last is int or last is float:
		flat = int(last)
	elif last is Dictionary:
		flat = int(last.get("cell", -1))
	if flat < 0 or flat >= CELLS:
		return false
	mask ^= cross_mask(flat)
	moves = maxi(0, moves - 1)
	level_complete = false
	clean_flow = false
	_recompute()
	return true


func reset_scene() -> void:
	_load_level()


func find_hint() -> Dictionary:
	if level_complete or chapter_complete or ending != "":
		return {"cell": -1, "remaining": 0}
	var opt := optimal_press(mask)
	if opt == 0:
		return {"cell": -1, "remaining": 0}
	var first := -1
	for i in range(CELLS):
		if ((opt >> i) & 1) != 0:
			first = i
			break
	return {"cell": first, "remaining": popcount(opt), "press_mask": opt}


func apply_hint(flat: int) -> Dictionary:
	if flat < 0 or flat >= CELLS or level_complete or chapter_complete or ending != "":
		return {"result": "invalid", "cell": flat}
	var opt := optimal_press(mask)
	if ((opt >> flat) & 1) == 0:
		return {"result": "invalid", "cell": flat}
	var prev_lit := lit_count
	history.append(flat)
	mask ^= cross_mask(flat)
	level_hints += 1
	hints_used += 1
	moves += 1
	_recompute()
	if signal_done:
		level_complete = true
		clean_flow = false
		score = maxi(50, 100 - level_hints * 8)
		return {"result": "level_complete", "cell": flat, "lit": lit_count, "gained": lit_count - prev_lit, "clean": false, "hinted": true}
	return {"result": "hinted", "cell": flat, "lit": lit_count, "gained": lit_count - prev_lit}


func remaining_turns() -> int:
	return optimal_remaining()


func advance_level() -> bool:
	if level_index < LEVELS_PER_CHAPTER - 1:
		level_index += 1
		chapter_complete = false
		_load_level()
		return false
	chapter_complete = true
	level_complete = false
	return true


func choose(choice_id: String) -> String:
	if not (choice_id == "develop" or choice_id == "dark"):
		return "invalid"
	if not chapter_complete or choices.size() > chapter_index:
		return "invalid"
	choices.append(choice_id)
	return choice_id


func choice_made() -> bool:
	return choices.size() > chapter_index


func develop_count() -> int:
	var n := 0
	for c in choices:
		if str(c) == "develop":
			n += 1
	return n


func advance_after_choice() -> String:
	if ending != "" or not chapter_complete or not choice_made():
		return "invalid"
	if chapter_index >= Data.CHAPTERS.size() - 1:
		ending = "develop" if develop_count() >= CHOICE_REQUIRED else "dark"
		return "ending"
	chapter_index += 1
	level_index = 0
	chapter_complete = false
	level_complete = false
	_load_level()
	return "next_chapter"


func current_chapter() -> Dictionary:
	return Data.chapter(chapter_index)


func current_level() -> Dictionary:
	return Data.level(chapter_index, level_index)


func current_level_number() -> int:
	return chapter_index * LEVELS_PER_CHAPTER + level_index + 1


func total_levels() -> int:
	return TOTAL_LEVELS


func is_finished() -> bool:
	return ending != ""


func is_last_chapter() -> bool:
	return chapter_index >= Data.CHAPTERS.size() - 1


func goal_progress_text() -> String:
	if level_complete:
		if clean_flow:
			return "CLEAN SIGNAL · 0 HINTS · %d PRESSES" % par
		return "ALL LAMPS BURNING · %d HINT%s" % [level_hints, "" if level_hints == 1 else "S"]
	if level_hints > 0:
		return "LIT %d / 49 · OPTIMAL %d PRESSES · %d HINT%s" % [lit_count, optimal_remaining(), level_hints, "" if level_hints == 1 else "S"]
	return "LIT %d / 49 · OPTIMAL %d PRESSES" % [lit_count, optimal_remaining()]


func serialize() -> Dictionary:
	return {
		"chapter_index": chapter_index,
		"level_index": level_index,
		"history": history.duplicate(),
		"choices": choices.duplicate(),
		"ending": ending,
		"level_hints": level_hints,
		"chapter_complete": chapter_complete,
		"level_complete": level_complete,
	}


func load_dict(d: Dictionary) -> void:
	var raw_ci: Variant = d.get("chapter_index", 0)
	var raw_li: Variant = d.get("level_index", 0)
	chapter_index = clampi(int(raw_ci) if (raw_ci is int or raw_ci is float) else 0, 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(int(raw_li) if (raw_li is int or raw_li is float) else 0, 0, LEVELS_PER_CHAPTER - 1)
	choices = []
	var raw_choices: Variant = d.get("choices", [])
	if raw_choices is Array:
		for c in raw_choices:
			if str(c) == "develop" or str(c) == "dark":
				choices.append(str(c))
			if choices.size() > Data.CHAPTERS.size():
				break
	var raw_ending: Variant = d.get("ending", "")
	ending = str(raw_ending) if (raw_ending is String and Data.ENDINGS.has(raw_ending)) else ""
	_load_level()
	var raw_hints: Variant = d.get("level_hints", 0)
	level_hints = maxi(0, int(raw_hints) if (raw_hints is int or raw_hints is float) else 0)
	hints_used = level_hints
	var raw_history: Variant = d.get("history", [])
	var saved_history: Array = raw_history if raw_history is Array else []
	for raw in saved_history:
		var flat := -1
		if raw is Dictionary:
			flat = int(raw.get("cell", -1))
		elif raw is int or raw is float:
			flat = int(raw)
		if flat < 0 or flat >= CELLS:
			continue
		history.append(flat)
		mask ^= cross_mask(flat)
	moves = history.size()
	_recompute()
	chapter_complete = bool(d.get("chapter_complete", false)) and choices.size() > chapter_index
	level_complete = bool(d.get("level_complete", false)) and signal_done
	clean_flow = level_complete and level_hints == 0 and moves <= par
	score = 0
	if level_complete:
		score = 100 if clean_flow else maxi(50, 100 - level_hints * 8)