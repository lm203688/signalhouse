extends Control
## 7x7 brass signal-lamp board for The Signal House. Renders each lamp as a
## glass lens in a brass socket; burning lamps glow warm amber. Tap a lamp to
## flip its cross (it and up to four orthogonal neighbours).
## Also hosts lightweight sparks/ring effects used on completion and hints.

signal cell_clicked(flat: int)

var state: RefCounted = null
var chapter_index := 0
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var hint_anchor := -1
var particles: Array = []
var rings: Array = []

const PAD := 9.0
const GAP := 4.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = false


func set_chapter(ci: int) -> void:
	chapter_index = ci
	queue_redraw()


func _sync_level() -> void:
	hint_anchor = -1
	queue_redraw()


func clear_fx() -> void:
	hint_anchor = -1
	particles.clear()
	rings.clear()
	queue_redraw()


func clear_hint() -> void:
	hint_anchor = -1
	queue_redraw()


func play_hint(cell: int, _rot: int = 0) -> void:
	hint_anchor = cell
	rings.append({"pos": cell_center(cell), "age": 0.0, "life": 0.9, "color": Color(0.96, 0.80, 0.46, 0.95), "r": 0.46})
	_spawn_sparks(cell, 5, Color(1.0, 0.84, 0.52, 0.9))
	queue_redraw()


func play_result(res: Dictionary) -> void:
	var cell := int(res.get("cell", -1))
	if cell < 0 or cell >= 49:
		return
	var result := str(res.get("result", ""))
	if result == "level_complete":
		rings.append({"pos": cell_center(cell), "age": 0.0, "life": 1.1, "color": Color(1.0, 0.86, 0.52, 0.98), "r": 0.62})
		_spawn_sparks(cell, 14, Color(1.0, 0.82, 0.48, 0.95))
	else:
		rings.append({"pos": cell_center(cell), "age": 0.0, "life": 0.42, "color": Color(0.72, 0.90, 0.94, 0.72), "r": 0.34})
		_spawn_sparks(cell, 4, Color(1.0, 0.82, 0.48, 0.85))
	queue_redraw()


func _spawn_sparks(cell: int, count: int, color: Color) -> void:
	var c := cell_center(cell)
	for i in range(count):
		var a := TAU * float(i) / float(count) + float(cell) * 0.37
		var sp := 22.0 + 12.0 * float((i + cell) % 3)
		particles.append({
			"pos": c + Vector2(cos(a), sin(a)) * 5.0,
			"vel": Vector2(cos(a), sin(a)) * sp,
			"life": 0.42 + 0.10 * float(i % 3),
			"max_life": 0.52,
			"color": color,
			"size": 1.6 + 0.5 * float(i % 2),
		})


func cell_center(flat: int) -> Vector2:
	var m := _metrics()
	var r := flat / 7
	var c := flat % 7
	return Vector2(m["ox"] + c * m["step"] + m["cell"] * 0.5, m["oy"] + r * m["step"] + m["cell"] * 0.5)


func _metrics() -> Dictionary:
	var w := size.x
	var h := size.y
	var side := minf(w, h)
	var usable := maxf(side - PAD * 2.0, 40.0)
	var cell := (usable - GAP * 6.0) / 7.0
	var step := cell + GAP
	var ox := (w - (step * 6.0 + cell)) * 0.5
	var oy := (h - (step * 6.0 + cell)) * 0.5
	return {"cell": cell, "step": step, "ox": ox, "oy": oy}


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	var alive: Array = []
	for p in particles:
		var d: Dictionary = p
		d["pos"] = d["pos"] + d["vel"] * delta
		d["vel"] = d["vel"] * 0.94
		d["life"] = float(d["life"]) - delta
		if float(d["life"]) > 0.0:
			alive.append(d)
	particles = alive
	var alive_r: Array = []
	for r in rings:
		var rr: Dictionary = r
		rr["age"] = float(rr["age"]) + delta
		if float(rr["age"]) < float(rr["life"]):
			alive_r.append(rr)
	rings = alive_r
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_tap(event.position)
		accept_event()
	elif event is InputEventScreenTouch and event.pressed:
		_handle_tap(event.position)
		accept_event()


func _handle_tap(pos: Vector2) -> void:
	var m := _metrics()
	var cell := float(m["cell"])
	var step := float(m["step"])
	var col := int(floor((pos.x - float(m["ox"]) + GAP * 0.5) / step))
	var row := int(floor((pos.y - float(m["oy"]) + GAP * 0.5) / step))
	if row < 0 or row > 6 or col < 0 or col > 6:
		return
	var local := Vector2(pos.x - (float(m["ox"]) + col * step), pos.y - (float(m["oy"]) + row * step))
	if local.x < -GAP * 0.5 or local.y < -GAP * 0.5 or local.x > cell + GAP * 0.5 or local.y > cell + GAP * 0.5:
		return
	cell_clicked.emit(row * 7 + col)


func _draw() -> void:
	if state == null:
		return
	var w := size.x
	var h := size.y
	if w < 40.0 or h < 40.0:
		return
	var accent: Color = Color(0.98, 0.74, 0.40)
	var m := _metrics()
	var cell := float(m["cell"])
	var step := float(m["step"])
	var ox := float(m["ox"])
	var oy := float(m["oy"])
	var pulse := 0.5 + 0.5 * sin(anim_time * 2.4 if not reduce_motion else 0.0)
	# Outer brass frame with shadow and inner bevel.
	var outer := Rect2(1.5, 1.5, w - 3.0, h - 3.0)
	draw_rect(Rect2(3.0, 5.0, w - 6.0, h - 4.0), Color(0.0, 0.0, 0.0, 0.35))
	draw_rect(outer, Color(0.075, 0.070, 0.060, 0.98))
	draw_rect(outer, Color(0.72, 0.52, 0.28, 0.96), false, 2.4)
	draw_rect(outer.grow(-5.0), Color(0.42, 0.30, 0.16, 0.72), false, 1.0)
	for i in range(4):
		var corner := Vector2(ox - 4.0, oy - 4.0) if i == 0 else (Vector2(ox + step * 6.0 + cell + 4.0, oy - 4.0) if i == 1 else (Vector2(ox - 4.0, oy + step * 6.0 + cell + 4.0) if i == 2 else Vector2(ox + step * 6.0 + cell + 4.0, oy + step * 6.0 + cell + 4.0)))
		draw_circle(corner, 2.4, Color(0.86, 0.66, 0.36, 0.92))
	for flat in range(49):
		var r := flat / 7
		var c := flat % 7
		var rect := Rect2(ox + c * step, oy + r * step, cell, cell)
		var cx := rect.position.x + cell * 0.5
		var cy := rect.position.y + cell * 0.5
		var lit: bool = state.is_lit(flat)
		# Socket: dark lacquer square with brass rim.
		draw_rect(rect, Color(0.050, 0.056, 0.064, 0.98))
		draw_rect(rect, Color(0.46, 0.34, 0.18, 0.82), false, 1.6 if high_contrast else 1.1)
		draw_circle(Vector2(cx, cy), cell * 0.36, Color(0.14, 0.12, 0.10, 1.0))
		draw_arc(Vector2(cx, cy), cell * 0.36, 0.0, TAU, 22, Color(0.62, 0.46, 0.26, 0.85), 1.4, true)
		if lit:
			var flick := 1.0 + 0.05 * sin(anim_time * 3.0 + float(flat) * 0.7) if not reduce_motion else 1.0
			# Warm layered glow (drawn over the socket, kept inside the tile).
			draw_circle(Vector2(cx, cy), cell * 0.42 * flick, Color(1.0, 0.68, 0.28, 0.10))
			draw_circle(Vector2(cx, cy), cell * 0.31 * flick, Color(1.0, 0.72, 0.32, 0.22))
			draw_circle(Vector2(cx, cy), cell * 0.23 * flick, Color(1.0, 0.80, 0.44, 0.62))
			draw_circle(Vector2(cx, cy), cell * 0.145, Color(1.0, 0.91, 0.66, 0.98))
			draw_circle(Vector2(cx - cell * 0.035, cy - cell * 0.04), cell * 0.055, Color(1.0, 0.99, 0.90, 1.0))
			# Tiny filament cross.
			draw_line(Vector2(cx - cell * 0.10, cy), Vector2(cx + cell * 0.10, cy), Color(0.86, 0.52, 0.20, 0.36), 1.0)
			draw_line(Vector2(cx, cy - cell * 0.10), Vector2(cx, cy + cell * 0.10), Color(0.86, 0.52, 0.20, 0.36), 1.0)
		else:
			draw_circle(Vector2(cx, cy), cell * 0.24, Color(0.082, 0.092, 0.108, 0.98))
			draw_circle(Vector2(cx - cell * 0.07, cy - cell * 0.08), cell * 0.055, Color(0.30, 0.36, 0.40, 0.28))
		# Four small brass contact rivets at the socket edges hint at the cross.
		for k in range(4):
			var off := Vector2(0, -1) if k == 0 else (Vector2(1, 0) if k == 1 else (Vector2(0, 1) if k == 2 else Vector2(-1, 0)))
			draw_circle(Vector2(cx, cy) + off * cell * 0.40, 1.25, Color(0.72, 0.56, 0.32, 0.80))
		if hint_anchor == flat:
			var rad := cell * (0.44 + 0.05 * pulse)
			draw_arc(Vector2(cx, cy), rad, 0.0, TAU, 26, Color(0.56, 0.92, 0.98, 0.90), 2.0, true)
			draw_arc(Vector2(cx, cy), rad + 3.0, 0.0, TAU, 26, Color(0.56, 0.92, 0.98, 0.30 + 0.25 * pulse), 1.2, true)
	# Rings.
	for rr in rings:
		var age := float(rr["age"])
		var life := float(rr["life"])
		var k := clampf(age / life, 0.0, 1.0)
		var col: Color = rr["color"]
		var rad := float(rr.get("r", 0.4)) * cell * (0.75 + 1.15 * k)
		draw_arc(rr["pos"], rad, 0.0, TAU, 30, Color(col.r, col.g, col.b, col.a * (1.0 - k)), 2.2, true)
	# Particles.
	for pp in particles:
		var p: Dictionary = pp
		var t := clampf(float(p["life"]) / float(p.get("max_life", 0.5)), 0.0, 1.0)
		var pc: Color = p["color"]
		draw_circle(p["pos"], float(p.get("size", 1.6)) * t, Color(pc.r, pc.g, pc.b, pc.a * t))
	# Bottom caption strip inside the frame.
	var chapter_titles := ["I  THE WATCH ROOM", "II  THE OIL CELLAR", "III  THE CLOCKWORK GALLERY", "IV  THE RELAY FLOOR", "V  THE CHART STORE", "VI  THE GREAT LAMP"]
	var label: String = str(chapter_titles[clampi(chapter_index, 0, 5)])
	draw_string(ThemeDB.fallback_font, Vector2(ox, h - 6.0), "SIGNAL MATRIX  ·  " + label, HORIZONTAL_ALIGNMENT_CENTER, step * 6.0 + cell, 8, Color(0.72, 0.64, 0.50, 0.0))