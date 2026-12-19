extends SceneTree
## Pure rules, content, board invariants, hints/undo/reset, chapter flow,
## two endings, save/load and meta persistence checks for The Signal House.

const Data = preload("res://scripts/data.gd")
const LevelData = preload("res://scripts/level_data.gd")
const SignalState = preload("res://scripts/signal_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	_test_data()
	_test_level_data()
	_test_taps_and_cross()
	_test_rewind_and_reset()
	_test_hints_and_scoring()
	_test_progression_and_endings()
	_test_save_load_and_corruption()
	_test_meta_state()
	print("RULES ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)


func _test_data() -> void:
	check(Data.CHAPTERS.size() == 6, "six chapters")
	check(Data.LEVEL_STORY.size() == 24, "24 board stories")
	check(Data.LEVEL_AFTER.size() == 24, "24 aftermath lines")
	check(Data.LEVELS_PER_CHAPTER == 4 and Data.TOTAL_LEVELS == 24, "four boards per chapter")
	check(Data.GRID == 7 and Data.CELLS == 49, "7x7 constants")
	check(Data.OPEN_NEEDED == 4, "four open choices needed")
	check(Data.CHARACTERS.size() == 4, "four named characters")
	for cid in ["clara", "pike", "muriel", "craye"]:
		var ch: Dictionary = Data.CHARACTERS[cid]
		check(ch.has("name") and ch.has("role") and ch.has("bio"), "cast fields " + cid)
		check(str(ch["name"]).length() >= 8, "cast name " + cid)
		check(str(ch["role"]).length() >= 14, "cast role " + cid)
		check(str(ch["bio"]).length() >= 100, "cast bio substantial " + cid)
		check(ch["coat"] is Color and ch["skin"] is Color and ch["hair"] is Color and ch["hat"] is Color and ch["color"] is Color, "cast palette " + cid)
	check(Data.ENDINGS.has("develop") and Data.ENDINGS.has("dark"), "two endings")
	check(str(Data.ENDINGS["develop"]["title"]) == "LIGHT THE SIGNAL HOUSE", "clean ending title")
	check(str(Data.ENDINGS["dark"]["title"]) == "DARKEN THE SIGNAL HOUSE", "sealed ending title")
	for eid in ["develop", "dark"]:
		check(str(Data.ENDINGS[eid]["sub"]).length() >= 18, "ending subtitle " + eid)
		check(str(Data.ENDINGS[eid]["body"]).length() >= 500, "ending body substantial " + eid)
	check(str(Data.STORE_COPY["tagline"]) == "Every lamp keeps a shadow of the night it burned.", "store tagline")
	check(str(Data.STORE_COPY["line"]).find("story-rich") >= 0, "store line")
	check(SignalState.CELLS == 49 and SignalState.GRID == 7, "state constants")
	var expected_titles := ["The Watch Room", "The Oil Cellar", "The Clockwork Gallery", "The Relay Floor", "The Chart Store", "The Great Lamp"]
	var expected_nums := ["I", "II", "III", "IV", "V", "VI"]
	for ci in range(6):
		var ch: Dictionary = Data.CHAPTERS[ci]
		check(str(ch["num"]) == expected_nums[ci], "chapter numeral %d" % ci)
		check(str(ch["title"]) == expected_titles[ci], "chapter title %d" % ci)
		check(ch.has("room") and str(ch["room"]).length() >= 12, "chapter room %d" % ci)
		check(ch["tint"] is Color and ch["accent"] is Color, "chapter palette %d" % ci)
		check(ch["intro"].size() == 4, "four intro lines %d" % ci)
		var choice: Dictionary = ch["choice"]
		check(choice.has("prompt") and choice.has("left") and choice.has("right"), "choice fields %d" % ci)
		check(choice["left"].has("label") and choice["left"].has("desc"), "choice left %d" % ci)
		check(choice["right"].has("label") and choice["right"].has("desc"), "choice right %d" % ci)
		check(str(choice["left"]["label"]) != str(choice["right"]["label"]), "choice labels differ %d" % ci)
		check(str(choice["left"]["desc"]).length() >= 60, "choice left desc %d" % ci)
		check(str(choice["right"]["desc"]).length() >= 60, "choice right desc %d" % ci)
		check(ch["outro"].has("develop") and ch["outro"].has("dark"), "outro branches %d" % ci)
		for line in ch["intro"]:
			check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "intro speaker valid %d" % ci)
			check(str(line[1]).length() > 20, "intro line substantial %d" % ci)
		for branch in ["develop", "dark"]:
			check(ch["outro"][branch].size() >= 2, "outro branch count %d %s" % [ci, branch])
			for line in ch["outro"][branch]:
				check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "outro speaker valid %d %s" % [ci, branch])
				check(str(line[1]).length() > 20, "outro line substantial %d %s" % [ci, branch])
	var seen_names := {}
	for g in range(24):
		var info: Dictionary = Data.level(g / 4, g % 4)
		check(int(info["number"]) == g + 1, "level number %d" % g)
		check(str(info["name"]).length() > 3 and not seen_names.has(str(info["name"])), "unique level name %d" % g)
		seen_names[str(info["name"])] = true
		check(str(info["after"]).length() > 40, "after line substantial %d" % g)
		check(str(info["line"][1]).length() > 40, "board line substantial %d" % g)
		check(info["cast"].size() == 2, "board cast two %d" % g)
		for cid in info["cast"]:
			check(Data.CHARACTERS.has(str(cid)), "board cast valid %d %s" % [g, str(cid)])
	check(Data.speaker_name("narrator") == "THE SIGNAL HOUSE", "narrator label")
	for cid in ["clara", "pike", "muriel", "craye"]:
		check(Data.speaker_name(cid) == str(Data.CHARACTERS[cid]["name"]), "speaker name " + cid)
	check(Data.speaker_color("narrator") is Color, "narrator colour")


func _apply_mask(st: SignalState, press_mask: int) -> void:
	for i in range(SignalState.CELLS):
		if ((press_mask >> i) & 1) != 0:
			st.tap(i)


func _solve_clean(st: SignalState) -> void:
	var opt: int = st.optimal_press(st.mask)
	for i in range(SignalState.CELLS):
		if st.level_complete:
			break
		if ((opt >> i) & 1) != 0:
			st.tap(i)


func _test_level_data() -> void:
	check(LevelData.LEVELS.size() == 24, "24 generated boards")
	var pars: Array = []
	for g in range(24):
		var raw: Dictionary = LevelData.LEVELS[g]
		var initial := int(raw["initial"])
		var solution := int(raw["solution"])
		var par := int(raw["par"])
		check(int(raw["number"]) == g + 1, "raw number %d" % g)
		check(initial >= 0 and initial <= SignalState.FULL, "initial in range %d" % g)
		check(solution >= 0 and solution <= SignalState.FULL, "solution in range %d" % g)
		check(SignalState.popcount(solution) == par, "par equals solution weight %d" % g)
		check(initial != solution, "initial not solved %d" % g)
		# Applying solution crosses to initial yields the all-lit board.
		var m := initial
		for i in range(49):
			if ((solution >> i) & 1) != 0:
				m ^= SignalState.cross_mask(i)
		check(m == SignalState.FULL, "solution lights all 49 %d" % g)
		# Optimal press on initial equals solution (unique nullity-zero solution).
		check(SignalState.optimal_press(initial) == solution, "optimal unique solution %d" % g)
		check(SignalState.optimal_press(SignalState.FULL) == 0, "full board needs no press")
		pars.append(par)
		var st = SignalState.new()
		st.start_level(g / 4, g % 4)
		check(not st.signal_done and not st.level_complete, "board starts unsolved %d" % g)
		check(st.par == par, "state par loaded %d" % g)
		check(st.lit.size() == 49 and st.lit_count == SignalState.popcount(initial), "initial lit count %d" % g)
		check(st.optimal_remaining() == par, "initial optimal remaining equals par %d" % g)
		_solve_clean(st)
		check(st.level_complete and st.signal_done, "clean solve completes %d" % g)
		check(st.lit_count == 49, "all lamps lit after solve %d" % g)
		check(st.clean_flow and st.score == 100 and st.moves == st.par, "clean solution scores 100 at par %d" % g)
	check(int(pars[0]) == 10 and int(pars[23]) == 37, "par ramps 10 to 37 across campaign")
	for g in range(1, 24):
		check(int(pars[g]) >= int(pars[g - 1]), "par non-decreasing %d" % g)


func _test_taps_and_cross() -> void:
	check(SignalState.cross_mask(0) == ((1 << 0) | (1 << 1) | (1 << 7)), "corner cross has three lamps")
	check(SignalState.cross_mask(48) == ((1 << 48) | (1 << 47) | (1 << 41)), "bottom-right corner cross")
	check(SignalState.cross_mask(24) == ((1 << 24) | (1 << 23) | (1 << 25) | (1 << 17) | (1 << 31)), "centre cross has five lamps")
	check(SignalState.cross_mask(3) == ((1 << 3) | (1 << 2) | (1 << 4) | (1 << 10)), "top edge cross has four lamps")
	check(SignalState.cross_mask(-1) == 0 and SignalState.cross_mask(49) == 0, "out of range cross empty")
	check(SignalState.popcount(0) == 0 and SignalState.popcount(255) == 8, "popcount")
	var st = SignalState.new()
	check(st.chapter_index == 0 and st.level_index == 0 and st.moves == 0, "new game starts at board 1")
	check(st.lit.size() == 49, "lit array")
	var before: int = st.mask
	var lit_before: int = st.lit_count
	var res: Dictionary = st.tap(24)
	check(str(res.get("result", "")) == "ok" and int(res.get("cell", -1)) == 24, "tap accepted")
	check(st.mask == (before ^ SignalState.cross_mask(24)), "tap XORs cross")
	check(st.moves == 1, "tap increments moves")
	check(st.lit_count == SignalState.popcount(st.mask), "lit count matches mask")
	var delta := 0
	for i in range(49):
		if ((SignalState.cross_mask(24) >> i) & 1) != 0:
			delta += -1 if ((before >> i) & 1) != 0 else 1
	check(st.lit_count == lit_before + delta and int(res.get("gained", 0)) == delta, "gained matches flipped lamps")
	# Tapping the same lamp twice returns to the start.
	st.tap(24)
	check(st.mask == before and st.moves == 2 and not st.level_complete, "two taps cancel")
	# Repeating all presses of a solution solves the board; a fifth accidental
	# press of the same lamp is impossible because the board locks on completion.
	var s2 = SignalState.new()
	_solve_clean(s2)
	check(s2.level_complete and s2.signal_done and s2.lit_count == 49, "route lights all lamps")
	check(s2.clean_flow and s2.score == 100 and s2.level_hints == 0, "clean signal 100 no hints")
	var m_after: int = s2.moves
	check(str(s2.tap(0).get("result", "")) == "invalid", "completed board rejects taps")
	check(s2.moves == m_after, "moves frozen after completion")
	# Invalid index rejected.
	var s3 = SignalState.new()
	var m3: int = s3.moves
	var bad: Dictionary = s3.tap(99)
	check(str(bad.get("result", "")) == "invalid" and s3.moves == m3, "invalid tap rejected")


func _test_rewind_and_reset() -> void:
	var st = SignalState.new()
	st.tap(0)
	st.tap(8)
	st.tap(24)
	check(st.moves == 3 and st.history == [0, 8, 24], "three presses recorded")
	check(st.rewind() and st.moves == 2 and st.history == [0, 8], "rewind one press")
	check(st.rewind() and st.moves == 1 and st.history == [0], "rewind two presses")
	check(st.rewind() and st.moves == 0 and st.history.is_empty(), "rewind three presses")
	check(not st.rewind(), "rewind on empty history returns false")
	# Rewind locked after completion.
	var s3 = SignalState.new()
	_solve_clean(s3)
	check(s3.level_complete and not s3.rewind() and s3.level_complete, "rewind locked once board completes")
	# Reset clears board, hints, history on this board only.
	var s4 = SignalState.new()
	s4.start_level(2, 1)
	for _k in range(3):
		var h: Dictionary = s4.find_hint()
		if int(h.get("cell", -1)) < 0:
			break
		s4.apply_hint(int(h["cell"]))
	check(s4.level_hints == 3 and s4.hints_used == 3 and s4.moves == 3, "hints counted while solving")
	s4.reset_scene()
	check(s4.moves == 0 and s4.history.is_empty() and s4.hints_used == 0 and s4.level_hints == 0, "reset clears board state")
	check(s4.chapter_index == 2 and s4.level_index == 1, "reset keeps chapter and board index")
	check(s4.mask == s4.initial_mask and not s4.level_complete, "reset restores exact initial lamps")
	# Reset on a solved board reopens it without advancing.
	var s5 = SignalState.new()
	_solve_clean(s5)
	s5.reset_scene()
	check(not s5.level_complete and s5.moves == 0 and s5.chapter_index == 0 and s5.level_index == 0, "reset reopens solved board")


func _test_hints_and_scoring() -> void:
	var st = SignalState.new()
	st.start_level(3, 2)
	var safety := 0
	while not st.level_complete and safety < 100:
		var h: Dictionary = st.find_hint()
		var cell := int(h.get("cell", -1))
		check(cell >= 0 and cell < 49, "hint cell valid %d" % safety)
		if cell < 0:
			break
		var before_mask: int = st.mask
		var res: Dictionary = st.apply_hint(cell)
		check(str(res.get("result", "")) in ["hinted", "level_complete"], "hint result type %d" % safety)
		check(st.mask == (before_mask ^ SignalState.cross_mask(cell)), "hint applies the cross %d" % safety)
		safety += 1
	check(st.level_complete and st.signal_done and st.lit_count == 49, "hint chain completes board")
	check(st.level_hints == st.hints_used and st.level_hints > 0, "hint counters equal")
	check(st.level_hints == st.par, "hint chain takes par presses from fresh board")
	check(not st.clean_flow, "hinted board is not clean")
	check(st.score == maxi(50, 100 - st.level_hints * 8), "hint score formula")
	check(st.find_hint().get("cell", -1) == -1, "completed board has no hint")
	# Hint refuses a lamp outside the unique optimal press set.
	var s2 = SignalState.new()
	check(str(s2.apply_hint(99).get("result", "")) == "invalid", "invalid hint rejected")
	var opt2: int = s2.optimal_press(s2.mask)
	var wrong := -1
	for i in range(49):
		if ((opt2 >> i) & 1) == 0:
			wrong = i
			break
	if wrong >= 0:
		check(str(s2.apply_hint(wrong).get("result", "")) == "invalid" and s2.level_hints == 0, "hint refuses lamp outside optimal set")
	# Hint recalculates after a detour: optimal_press(mask) still solves the board.
	var s3 = SignalState.new()
	s3.tap(7)
	s3.tap(15)
	var opt3: int = s3.optimal_press(s3.mask)
	check(SignalState.popcount(opt3) == s3.remaining_turns(), "optimal remaining after detour")
	var m3: int = s3.mask
	for i in range(49):
		if ((opt3 >> i) & 1) != 0:
			m3 ^= SignalState.cross_mask(i)
	check(m3 == SignalState.FULL, "recomputed optimal set finishes from detour")
	# Rewind after hint restores lamps but keeps total hints used.
	var s4 = SignalState.new()
	var h4: Dictionary = s4.find_hint()
	var c4 := int(h4["cell"])
	var mask4: int = s4.mask
	s4.apply_hint(c4)
	check(s4.mask != mask4 and s4.level_hints == 1 and s4.moves == 1, "hint pressed lamp")
	check(s4.rewind() and s4.mask == mask4 and s4.hints_used == 1 and s4.level_hints == 1, "undo after hint restores lamps, keeps hint counts")
	# Final hint reports level_complete and hinted flag, not clean.
	var s5 = SignalState.new()
	var guard := 0
	while not s5.level_complete and guard < 100:
		var h5: Dictionary = s5.find_hint()
		if int(h5.get("cell", -1)) < 0:
			break
		var res5: Dictionary = s5.apply_hint(int(h5["cell"]))
		guard += 1
		if s5.level_complete:
			check(str(res5.get("result", "")) == "level_complete" and bool(res5.get("hinted", false)), "final hint flags completion")
	check(s5.level_complete and not s5.clean_flow, "full hint run not clean")
	# A wasteful detour still completes but loses clean signal (no hint => score 100 still).
	var s6 = SignalState.new()
	for _k in range(2):
		s6.tap(0)
	check(s6.mask == s6.initial_mask and s6.moves == 2 and s6.level_hints == 0, "double tap wastes two moves")
	_solve_clean(s6)
	check(s6.level_complete and not s6.clean_flow and s6.moves > s6.par, "wasteful solve completes without clean flow")
	check(s6.score == 100, "no-hint solve keeps full score even above par")
	# One hint then clean-tail: score 92, not clean.
	var s7 = SignalState.new()
	var h7: Dictionary = s7.find_hint()
	s7.apply_hint(int(h7["cell"]))
	_solve_clean(s7)
	check(s7.level_complete and s7.level_hints == 1 and not s7.clean_flow and s7.score == 92, "one hint yields score 92")


func _test_progression_and_endings() -> void:
	check(Data.OPEN_NEEDED == 4, "needed open choices is 4")
	var st = SignalState.new()
	var plan := ["develop", "develop", "develop", "develop", "dark", "dark"]
	for ci in range(6):
		check(st.chapter_index == ci and st.level_index == 0, "chapter start %d" % ci)
		for li in range(4):
			check(st.level_index == li, "board index %d %d" % [ci, li])
			_solve_clean(st)
			check(st.level_complete, "board %d completed via solve" % (ci * 4 + li + 1))
			var ended: bool = st.advance_level()
			check(ended == (li == 3), "chapter ends only after fourth board %d %d" % [ci, li])
		check(st.chapter_complete and not st.level_complete, "chapter complete flag %d" % ci)
		check(st.choose("bogus") == "invalid", "invalid choice rejected %d" % ci)
		var got: String = st.choose(plan[ci])
		check(got != "invalid" and st.choice_made(), "choice accepted %d" % ci)
		check(st.choose("dark") == "invalid", "choice locked after first pick %d" % ci)
		var nxt: String = st.advance_after_choice()
		if ci < 5:
			check(nxt == "next_chapter" and st.chapter_index == ci + 1, "advance to next chapter %d" % ci)
		else:
			check(nxt == "ending" and st.is_finished(), "advance to ending after chapter 6")
	check(st.develop_count() == 4, "four lit choices counted")
	check(st.ending == "develop", "light ending with four lit choices")
	check(st.is_finished() and st.is_last_chapter(), "finished flags")
	for dev_count in [0, 1, 2, 3]:
		var s2 = SignalState.new()
		for ci in range(6):
			s2.start_level(ci, 3)
			_solve_clean(s2)
			s2.advance_level()
			check(s2.chapter_complete, "fast chapter complete %d %d" % [dev_count, ci])
			var pick := "develop" if ci < dev_count else "dark"
			s2.choose(pick)
			var nx: String = s2.advance_after_choice()
			if ci == 5:
				check(nx == "ending" and s2.ending == "dark", "dark ending for %d lit choices" % dev_count)
				check(s2.develop_count() == dev_count, "lit count matches %d" % dev_count)
	st.start_new_game()
	check(st.choices.is_empty() and st.ending == "" and not st.is_finished() and st.chapter_index == 0, "new game resets ending state")
	check(st.total_levels() == 24 and st.current_level_number() == 1, "total boards and numbering")


func _test_save_load_and_corruption() -> void:
	var st = SignalState.new()
	st.start_level(2, 2)
	var h: Dictionary = st.find_hint()
	st.apply_hint(int(h["cell"]))
	h = st.find_hint()
	st.apply_hint(int(h["cell"]))
	st.tap(16)
	var snap: Dictionary = st.serialize()
	var s2 = SignalState.new()
	s2.load_dict(snap)
	check(s2.chapter_index == 2 and s2.level_index == 2, "load restores position")
	check(s2.moves == st.moves and s2.hints_used == st.hints_used and s2.level_hints == st.level_hints, "load restores counts")
	check(s2.mask == st.mask and s2.lit_count == st.lit_count, "load restores lamps")
	check(s2.history.size() == st.history.size(), "load restores history length")
	check(s2.rewind() and s2.moves == st.moves - 1, "rewind after load works")
	var txt := JSON.stringify(s2.serialize())
	var parsed: Variant = JSON.parse_string(txt)
	check(parsed is Dictionary, "serialized JSON parses")
	var s3 = SignalState.new()
	s3.load_dict(parsed)
	check(s3.chapter_index == s2.chapter_index and s3.level_index == s2.level_index and s3.history.size() == s2.history.size() and s3.mask == s2.mask, "JSON round-trip preserves state")
	var s4 = SignalState.new()
	s4.load_dict({"chapter_index": "x", "level_index": -5, "history": "broken", "choices": 9, "ending": "bogus"})
	check(s4.lit.size() == 49 and s4.chapter_index >= 0 and s4.chapter_index <= 5 and s4.ending == "", "corrupt save degrades safely")
	# Solved board saved: reload stays complete and does not double-apply.
	var s5 = SignalState.new()
	_solve_clean(s5)
	var s5b = SignalState.new()
	s5b.load_dict(s5.serialize())
	check(s5b.level_complete and s5b.lit_count == 49 and s5b.moves == s5.moves, "solved board round-trips")
	# Mid-choice save.
	var s6 = SignalState.new()
	s6.start_level(0, 3)
	_solve_clean(s6)
	s6.advance_level()
	s6.choose("develop")
	var s6b = SignalState.new()
	s6b.load_dict(s6.serialize())
	check(s6b.chapter_complete and s6b.choice_made() and str(s6b.choices[0]) == "develop", "completed chapter round-trips")
	check(s6b.advance_after_choice() == "next_chapter" and s6b.chapter_index == 1, "loaded chapter can advance")
	# Finished ending round-trips.
	var s7 = SignalState.new()
	s7.start_level(5, 3)
	_solve_clean(s7)
	s7.advance_level()
	for _i in range(6):
		s7.choose("dark")
	s7.advance_after_choice()
	check(s7.ending == "dark", "dark ending staged")
	var s8 = SignalState.new()
	s8.load_dict(s7.serialize())
	check(s8.is_finished() and s8.ending == "dark" and s8.develop_count() == 0, "ending state survives save")


func _test_meta_state() -> void:
	var test_path := "user://signalhouse_meta_test.json"
	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	var m = MetaState.new(test_path)
	check(not m.has_progress() and m.endings_seen.is_empty(), "fresh meta empty")
	check(m.get_setting("sound_on") and not m.get_setting("reduce_motion"), "default settings")
	m.set_setting("reduce_motion", true)
	m.set_setting("large_text", true)
	check(m.get_setting("reduce_motion") and m.get_setting("large_text"), "setting toggles")
	var st = SignalState.new()
	_solve_clean(st)
	m.save_progress(st)
	check(m.has_progress(), "progress saved")
	check(m.seen_characters.has("clara") and m.seen_characters.has("pike"), "clara and pike unlocked at start")
	check(not m.seen_characters.has("muriel") and not m.seen_characters.has("craye"), "later cast locked in chapter 1")
	m.mark_character("muriel")
	check(m.seen_characters.has("muriel"), "mark character unlocks")
	m.mark_character("nobody")
	check(not m.seen_characters.has("nobody"), "unknown character ignored")
	m.mark_ending("develop")
	check(m.has_ending("develop") and not m.has_ending("dark"), "mark ending")
	m.mark_ending("bogus")
	check(not m.has_ending("bogus"), "unknown ending ignored")
	var m2 = MetaState.new(test_path)
	m2.load_save()
	check(m2.get_setting("reduce_motion") and m2.get_setting("large_text"), "settings persisted")
	check(m2.has_progress(), "progress persisted")
	check(m2.seen_characters.has("muriel") and m2.endings_seen.has("develop"), "characters and endings persisted")
	var st2 = SignalState.new()
	st2.load_dict(m2.load_progress())
	check(st2.level_complete and st2.lit_count == 49, "progress reload usable")
	var f := FileAccess.open(test_path, FileAccess.WRITE)
	f.store_string("{not json at all")
	f.close()
	var m3 = MetaState.new(test_path)
	m3.load_save()
	check(not m3.has_progress() and m3.settings.has("sound_on"), "corrupt save ignored")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	var s_b = SignalState.new()
	s_b.chapter_index = 1
	m3.save_progress(s_b)
	check(m3.seen_characters.has("muriel") and not m3.seen_characters.has("craye"), "muriel unlocks in chapter 2")
	var s_c = SignalState.new()
	s_c.chapter_index = 2
	m3.save_progress(s_c)
	check(not m3.seen_characters.has("craye"), "craye still locked in chapter 3")
	var s_t = SignalState.new()
	s_t.chapter_index = 3
	m3.save_progress(s_t)
	check(m3.seen_characters.has("craye"), "craye unlocks in chapter 4")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))