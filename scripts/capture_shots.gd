extends SceneTree
## Deterministic screenshot lane for README, store pages and visual QA.
## Run: xvfb-run -a godot --path . --resolution 720x1280 --rendering-driver opengl3 -s res://scripts/capture_shots.gd -- --capture

var main: Node
var out_dir := ""
var anim := 0.0


func _initialize() -> void:
	OS.set_environment("DECK_CAPTURE", "1")
	out_dir = OS.get_environment("DECK_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	_capture.call_deferred()


func _freeze_views() -> void:
	main.backdrop.set_process(false)
	main.scene_view.set_process(false)
	main.board_view.set_process(false)
	main.tray_view.set_process(false)


func _tick_views() -> void:
	anim += 0.7
	if main.backdrop != null:
		main.backdrop.anim_time = anim * 0.6
		main.backdrop.queue_redraw()
	if main.scene_view != null:
		main.scene_view.anim_time = anim
		main.scene_view.queue_redraw()
	if main.board_view != null:
		main.board_view.anim_time = anim
		main.board_view.queue_redraw()
	if main.tray_view != null:
		main.tray_view.anim_time = anim
		main.tray_view.queue_redraw()


func _snap(file_name: String) -> void:
	_tick_views()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var path := out_dir.path_join(file_name)
	var err := img.save_png(path)
	print("SHOT ", path, " ", img.get_size(), " err=", err)


func _reset_fx() -> void:
	main.board_view.clear_fx()
	if main.tray_view != null:
		main.tray_view.clear_hint()
	main.complete_delay = 0.0


func _apply_hint_steps(steps: int) -> void:
	for _k in range(steps):
		if main.state.level_complete or main.state.chapter_complete:
			break
		var cell := int(main.state.find_hint().get("cell", -1))
		if cell < 0:
			break
		# Advance the fixture with ordinary taps so the HUD does not show a
		# wall of hint counters; the dedicated hint shot presses HINT once.
		main._on_cell_pressed(cell)
		await create_timer(0.015).timeout
		main.board_view.particles.clear()
		main.board_view.rings.clear()
		main.board_view.hint_anchor = -1
	main.complete_delay = 0.0


func _open_chapter_board(ci: int, li: int = 0) -> void:
	main.complete_delay = 0.0
	main.overlay_kind = ""
	main._clear_overlay()
	main.screen = "game"
	main.state.start_level(ci, li)
	main._set_gameplay_visible(true)
	main._board_enable()
	main._refresh_game_ui()
	_reset_fx()
	main._set_info(main._default_info())


func _solve_current_board_clean() -> void:
	var safety := 0
	var st = main.state
	while not st.level_complete and safety < 60:
		var opt: int = st.optimal_press(st.mask)
		if opt == 0:
			break
		var pressed := false
		for flat in range(49):
			if ((opt >> flat) & 1) != 0:
				main._on_cell_pressed(flat)
				pressed = true
				safety += 1
				break
		if not pressed:
			break
	main.complete_delay = 0.0
	if st.level_complete:
		# Keep only the final completion sparks and flash for the photo.
		main.board_view.rings.clear()
		var keep: Array = []
		for p in main.board_view.particles:
			if float(p.get("life", 0.0)) > 0.18:
				keep.append(p)
		main.board_view.particles = keep
		if main.overlay_kind != "level_complete":
			main._on_level_completed()
	else:
		print("CAPTURE_SOLVE_INCOMPLETE board=", main.state.current_level_number(), " remaining=", st.remaining_turns())


func _capture() -> void:
	var cap_save := "user://signalhouse_capture_save.json"
	if FileAccess.file_exists(cap_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cap_save))
	main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.25).timeout
	_freeze_views()
	main.backdrop.anim_time = 2.0
	main.scene_view.anim_time = 2.0
	main.board_view.anim_time = 2.0
	main.tray_view.anim_time = 2.0

	await _snap("01-title.png")

	main._on_open_howto()
	await _snap("02-howto.png")
	main._on_sub_back()

	# Campaign roster as seen late in the story, all four lives unlocked.
	for cid in ["clara", "pike", "muriel", "craye"]:
		main.meta.mark_character(cid)
	main._on_open_characters()
	await _snap("03-characters.png")
	main._on_sub_back()

	main._on_open_settings()
	await _snap("04-settings.png")
	main._on_sub_back()

	main._on_title_primary()
	await _snap("05-ch1-intro.png")

	main._on_chapter_begin()
	await _apply_hint_steps(6)
	await _snap("06-ch1-watch-room.png")

	main._on_hint_pressed()
	await _snap("07-ch1-hint.png")

	# Action feedback: press a second lamp so a ring, flip and sparks are visible.
	var anchor := int(main.board_view.hint_anchor)
	var feedback_cell := (anchor + 9) % 49
	if feedback_cell == anchor:
		feedback_cell = (anchor + 1) % 49
	main._on_cell_pressed(feedback_cell)
	for r in main.board_view.rings:
		r["age"] = 0.10
	for p in main.board_view.particles:
		p["pos"] = p["pos"] + p["vel"] * 0.10
		p["life"] = float(p["life"]) * 0.72
	await _snap("08-lamp-feedback.png")

	await _solve_current_board_clean()
	await _snap("09-board-awake.png")
	main._on_complete_next()
	for _p in range(3):
		await _solve_current_board_clean()
		main._on_complete_next()
	await _snap("10-ch1-choice.png")

	main._on_choice("develop")
	await _snap("11-ch1-outro.png")
	main._on_outro_continue()
	main._on_chapter_begin()

	# Chapter II: The Oil Cellar.
	_open_chapter_board(1, 1)
	await _apply_hint_steps(8)
	main._on_hint_pressed()
	await _snap("12-ch2-oil-cellar.png")

	# Chapter III: The Clockwork Gallery.
	_open_chapter_board(2, 2)
	await _apply_hint_steps(10)
	main._on_hint_pressed()
	await _snap("13-ch3-clockwork-gallery.png")

	# Chapter IV: The Relay Floor.
	_open_chapter_board(3, 2)
	await _apply_hint_steps(12)
	main._on_hint_pressed()
	await _snap("14-ch4-relay-floor.png")

	# Chapter V: The Chart Store.
	_open_chapter_board(4, 1)
	await _apply_hint_steps(12)
	main._on_hint_pressed()
	await _snap("15-ch5-chart-store.png")

	# Chapter VI: The Great Lamp, final board mid-solve.
	_open_chapter_board(5, 3)
	await _apply_hint_steps(14)
	main._on_hint_pressed()
	await _snap("16-ch6-great-lamp.png")

	main.overlay_kind = ""
	main._clear_overlay()
	main.screen = "game"
	main._set_gameplay_visible(true)
	main.state.chapter_index = 5
	main.state.level_index = 3
	main.state.chapter_complete = true
	main.state.choices = ["develop", "develop", "develop", "develop", "dark", "dark"]
	main.state.ending = "develop"
	main.meta.mark_ending("develop")
	main._refresh_game_ui()
	main._open_overlay("ending")
	await _snap("17-ending-light.png")

	if FileAccess.file_exists(cap_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cap_save))
	main.queue_free()
	await process_frame
	quit(0)