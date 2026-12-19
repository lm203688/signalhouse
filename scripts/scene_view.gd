extends Control
## Illustrated stage band and paper-cut portraits for The Signal House.
## Six chapter interiors behind two portrait busts; the speaker is lit.

const Data = preload("res://scripts/data.gd")

var left_id := "clara"
var right_id := "pike"
var active_speaker := ""
var chapter_index := 0
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func set_cast(left: String, right: String, speaker: String = "") -> void:
	left_id = left
	right_id = right
	active_speaker = speaker
	queue_redraw()


func _glow(c: Vector2, r: float, col: Color, steps: int = 3) -> void:
	for i in range(steps, 0, -1):
		var f := float(i) / float(steps)
		draw_circle(c, r * f, Color(col.r, col.g, col.b, 0.05 + 0.05 * (1.0 - f)))


func _wheel(c: Vector2, r: float, col: Color, spokes: int = 6, width: float = 2.0) -> void:
	draw_arc(c, r, 0.0, TAU, 32, col, width, true)
	draw_arc(c, r * 0.68, 0.0, TAU, 24, Color(col.r, col.g, col.b, col.a * 0.55), width * 0.55, true)
	for i in range(spokes):
		var a := TAU * float(i) / float(spokes) + (anim_time * 0.10 if not reduce_motion else 0.0)
		draw_line(c + Vector2(cos(a), sin(a)) * r * 0.18, c + Vector2(cos(a), sin(a)) * r, col, width, true)
	draw_circle(c, r * 0.18, col)


func _draw_stage(w: float, h: float, tint: Color, accent: Color) -> void:
	draw_rect(Rect2(0, 0, w, h), Color(tint.r * 0.65, tint.g * 0.65, tint.b * 0.65, 0.98))
	for i in range(5):
		var f := float(i) / 4.0
		draw_rect(Rect2(0, h * f * 0.75, w, h * 0.20), Color(tint.r + 0.02 * f, tint.g + 0.03 * f, tint.b + 0.03 * f, 0.22))
	draw_line(Vector2(0, 11), Vector2(w, 11), Color(0.50, 0.38, 0.22, 0.45), 1.4)
	for i in range(7):
		var x := w * float(i) / 6.0
		draw_line(Vector2(x, 0), Vector2(x + 12, 12), Color(0.50, 0.38, 0.22, 0.28), 1.0)
	draw_rect(Rect2(0, h - 24, w, 24), Color(0.020, 0.040, 0.052, 0.94))
	draw_line(Vector2(0, h - 24), Vector2(w, h - 24), Color(0.55, 0.42, 0.24, 0.45), 1.0)
	if chapter_index == 0:
		_stage_watch(w, h, accent)
	elif chapter_index == 1:
		_stage_oil(w, h, accent)
	elif chapter_index == 2:
		_stage_clock(w, h, accent)
	elif chapter_index == 3:
		_stage_relay(w, h, accent)
	elif chapter_index == 4:
		_stage_store(w, h, accent)
	else:
		_stage_great(w, h, accent)


func _stage_watch(w: float, h: float, accent: Color) -> void:
	# Arched watch-room window with rain and a distant dark tower.
	draw_rect(Rect2(w * 0.30, 12, w * 0.40, h - 36), Color(0.018, 0.030, 0.038, 0.95))
	draw_arc(Vector2(w * 0.50, 46), w * 0.20, PI, TAU, 24, Color(0.42, 0.44, 0.42, 0.9), 3.0, true)
	for i in range(6):
		var gx := w * 0.34 + i * w * 0.062
		draw_line(Vector2(gx, 36), Vector2(gx, h - 25), Color(0.22, 0.30, 0.32, 0.9), 1.6)
	for i in range(3):
		var gy := 52 + i * 19
		draw_line(Vector2(w * 0.31, gy), Vector2(w * 0.69, gy), Color(0.22, 0.30, 0.32, 0.9), 1.4)
	for i in range(8):
		var rx := w * 0.05 + fmod(i * 41.0 + anim_time * 14.0, w * 0.22)
		draw_line(Vector2(rx, 14 + i * 5), Vector2(rx - 2, 23 + i * 5), Color(0.60, 0.82, 0.90, 0.28), 1.0)
	# Brass switch bank on the right.
	for i in range(5):
		var sx := w * 0.76 + i * 13
		draw_rect(Rect2(sx, 42, 9, 38), Color(0.20, 0.14, 0.08, 0.95))
		var on := sin(anim_time * 1.6 + i) > -0.2 if not reduce_motion else (i % 2 == 0)
		draw_circle(Vector2(sx + 4, 46), 4, Color(0.98, 0.72, 0.34, 0.95 if on else 0.24))
		if on:
			_glow(Vector2(sx + 4, 46), 12, accent, 2)
	# A great lamp key at left.
	_wheel(Vector2(w * 0.83, h * 0.58), 18, Color(0.78, 0.58, 0.30), 6, 2.6)


func _stage_oil(w: float, h: float, accent: Color) -> void:
	# Copper reservoir with glass sight-tubes.
	draw_rect(Rect2(w * 0.27, 44, w * 0.46, h - 70), Color(0.28, 0.16, 0.08, 0.97))
	draw_rect(Rect2(w * 0.27, 44, w * 0.46, 8), Color(0.62, 0.42, 0.22, 0.95))
	draw_rect(Rect2(w * 0.29, 58, w * 0.42, 6), Color(accent.r, accent.g, accent.b, 0.22))
	for i in range(4):
		var tx := w * 0.34 + i * w * 0.09
		draw_rect(Rect2(tx, 28, 8, h - 62), Color(0.07, 0.10, 0.10, 0.95))
		draw_rect(Rect2(tx + 1, 34 + i * 4, 6, 58), Color(0.98, 0.76, 0.36, 0.78))
		draw_arc(Vector2(tx + 4, 30), 5, 0, TAU, 12, Color(0.78, 0.58, 0.30, 0.9), 1.3, true)
	_glow(Vector2(w * 0.50, 76), 42, accent, 3)
	# Drips.
	for i in range(5):
		var dy := 54 + fmod(i * 19.0 + anim_time * 12.0 if not reduce_motion else i * 15.0, 54.0)
		draw_circle(Vector2(w * 0.50 + sin(i * 2.1) * 36, dy), 1.4, Color(1.0, 0.82, 0.48, 0.56))


func _stage_clock(w: float, h: float, accent: Color) -> void:
	# Brass gear train behind glass.
	_wheel(Vector2(w * 0.50, h * 0.48), 40, Color(0.82, 0.64, 0.34), 10, 3.8)
	_wheel(Vector2(w * 0.30, 44), 22, Color(0.64, 0.52, 0.32), 8, 2.6)
	_wheel(Vector2(w * 0.71, 68), 18, Color(0.70, 0.56, 0.34), 6, 2.4)
	draw_line(Vector2(w * 0.50, 12), Vector2(w * 0.50, h * 0.48 - 20), Color(0.56, 0.48, 0.34, 0.7), 1.6)
	draw_rect(Rect2(w * 0.47, h * 0.48 - 31, 14, 20), Color(0.32, 0.24, 0.14, 0.96))
	_glow(Vector2(w * 0.50, h * 0.48), 52, accent, 3)
	# Bell cupola shape at right.
	draw_arc(Vector2(w * 0.86, 54), 12, PI, TAU, 18, Color(0.78, 0.62, 0.34, 0.95), 4.0, true)


func _stage_relay(w: float, h: float, accent: Color) -> void:
	# Copper relay matrix with blinking posts.
	for r in range(3):
		for c in range(7):
			var px := w * 0.22 + c * w * 0.092
			var py := 34 + r * 27
			draw_rect(Rect2(px - 8, py - 6, 16, 16), Color(0.12, 0.14, 0.18, 0.96))
			var lit := ((r * 3 + c * 5 + int(anim_time * 2.0)) % 4) == 0 if not reduce_motion else ((r + c) % 3 == 0)
			draw_circle(Vector2(px, py + 1), 3.6, Color(accent.r, accent.g, accent.b, 0.95 if lit else 0.28))
			if lit:
				_glow(Vector2(px, py + 1), 10, accent, 2)
	draw_line(Vector2(w * 0.16, 28), Vector2(w * 0.16, 114), Color(0.74, 0.50, 0.26, 0.9), 4.0)
	draw_line(Vector2(w * 0.18, 112), Vector2(w * 0.86, 112), Color(0.74, 0.50, 0.26, 0.8), 3.0)


func _stage_store(w: float, h: float, accent: Color) -> void:
	# Chart rolls and an open signal book on a long table.
	for i in range(5):
		var rx := w * 0.08 + i * 16
		draw_rect(Rect2(rx, 26, 11, 58), Color(0.30, 0.24, 0.16, 0.95))
		draw_arc(Vector2(rx + 5.5, 26), 5.5, 0, TAU, 14, Color(0.72, 0.58, 0.34, 0.9), 1.4, true)
	draw_rect(Rect2(w * 0.34, 66, w * 0.44, 42), Color(0.10, 0.13, 0.15, 0.98))
	draw_line(Vector2(w * 0.56, 66), Vector2(w * 0.56, 108), Color(0.58, 0.44, 0.24, 0.9), 2.0)
	for i in range(5):
		var ly := 74 + i * 6
		draw_line(Vector2(w * 0.37, ly), Vector2(w * 0.53, ly), Color(0.88, 0.84, 0.72, 0.50), 1.0)
		draw_line(Vector2(w * 0.59, ly), Vector2(w * 0.73, ly), Color(0.88, 0.84, 0.72, 0.50), 1.0)
	_glow(Vector2(w * 0.56, 60), 30, accent, 3)
	# Wall telephone.
	draw_rect(Rect2(w * 0.84, 34, 20, 44), Color(0.12, 0.09, 0.07, 0.96))
	draw_circle(Vector2(w * 0.84 + 10, 48), 5, Color(0.78, 0.60, 0.32, 0.9))
	draw_arc(Vector2(w * 0.84 + 10, 66), 8, PI, TAU, 12, Color(0.78, 0.60, 0.32, 0.9), 2.4, true)


func _stage_great(w: float, h: float, accent: Color) -> void:
	# Glass lantern room with the Great Lamp and its turning beams.
	var c := Vector2(w * 0.50, h * 0.48)
	var sweep := sin(anim_time * 0.8 if not reduce_motion else 0.4) * 0.35
	for k in range(2):
		var a := sweep + (0.0 if k == 0 else PI)
		var p1 := c + Vector2(cos(a), sin(a) - 0.12) * 190
		var p2 := c + Vector2(cos(a), sin(a) + 0.12) * 190
		draw_colored_polygon(PackedVector2Array([c, p1, p2]), Color(accent.r, accent.g, accent.b, 0.12))
	_glow(c, 62, accent, 4)
	_wheel(c, 38, Color(0.86, 0.66, 0.34), 12, 4.2)
	draw_circle(c, 14, Color(1.0, 0.92, 0.66, 0.96))
	draw_circle(c, 6, Color(1.0, 0.98, 0.86, 1.0))
	# Lantern glass mullions.
	for i in range(5):
		var mx := w * 0.10 + i * w * 0.20
		draw_line(Vector2(mx, 8), Vector2(mx, h - 20), Color(0.36, 0.46, 0.48, 0.55), 2.0)
	# Brass rail below.
	draw_rect(Rect2(w * 0.06, h - 46, w * 0.88, 4), Color(0.72, 0.54, 0.30, 0.85))
	for i in range(8):
		draw_line(Vector2(w * 0.08 + i * w * 0.12, h - 46), Vector2(w * 0.08 + i * w * 0.12, h - 24), Color(0.56, 0.42, 0.24, 0.72), 1.6)


func _draw_portrait(center: Vector2, s: float, cid: String, active: bool, accent: Color) -> void:
	if not Data.CHARACTERS.has(cid):
		return
	var ch: Dictionary = Data.CHARACTERS[cid]
	var coat: Color = ch["coat"]
	var skin: Color = ch["skin"]
	var hair: Color = ch["hair"]
	var hat: Color = ch["hat"]
	var dim := 1.0 if active or high_contrast else 0.62
	if active:
		_glow(center + Vector2(0, 4) * s, 32 * s, accent, 3)
		draw_arc(center + Vector2(0, 4) * s, 30 * s, 0.0, TAU, 32, Color(accent.r, accent.g, accent.b, 0.55), 1.4 * s, true)
	var sh := PackedVector2Array([
		center + Vector2(-25, 28) * s, center + Vector2(-16, 10) * s,
		center + Vector2(16, 10) * s, center + Vector2(25, 28) * s,
	])
	draw_colored_polygon(sh, Color(coat.r * dim, coat.g * dim, coat.b * dim, 0.98))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-7, 12) * s, center + Vector2(0, 22) * s, center + Vector2(7, 12) * s,
	]), Color(0.86, 0.82, 0.72, 0.92 * dim))
	draw_rect(Rect2(center.x - 5 * s, center.y + 3 * s, 10 * s, 11 * s), Color(skin.r * dim, skin.g * dim, skin.b * dim, 1.0))
	draw_circle(center + Vector2(0, -5) * s, 15 * s, Color(skin.r * dim, skin.g * dim, skin.b * dim, 1.0))
	if cid == "clara":
		# Wave of dark hair under a snug teal cloche hat with a brass pin.
		draw_circle(center + Vector2(-11, 3) * s, 7 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 1.0))
		draw_circle(center + Vector2(11, 3) * s, 7 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 1.0))
		draw_arc(center + Vector2(0, -10) * s, 17 * s, PI, TAU, 20, Color(hat.r * dim, hat.g * dim, hat.b * dim, 1.0), 8.0 * s, true)
		draw_line(center + Vector2(-17, -9) * s, center + Vector2(17, -9) * s, Color(hat.r, hat.g, hat.b, 0.98), 3.0 * s)
		draw_circle(center + Vector2(12, -16) * s, 2.4 * s, Color(0.90, 0.72, 0.38, 0.95))
		draw_circle(center + Vector2(-5, -4) * s, 1.5 * s, Color(0.12, 0.10, 0.09, 1.0))
		draw_circle(center + Vector2(5, -4) * s, 1.5 * s, Color(0.12, 0.10, 0.09, 1.0))
		draw_line(center + Vector2(-4, 4) * s, center + Vector2(4, 4) * s, Color(0.55, 0.30, 0.24, 0.9), 1.2 * s)
	elif cid == "pike":
		# Wool keeper's cap, grey beard, oil-stained collar.
		draw_arc(center + Vector2(0, -12) * s, 15 * s, PI, TAU, 16, Color(hat.r * dim, hat.g * dim, hat.b * dim, 1.0), 9.0 * s, true)
		draw_line(center + Vector2(-22, -10) * s, center + Vector2(20, -9) * s, Color(hat.r, hat.g, hat.b, 0.98), 4.0 * s)
		draw_rect(Rect2(center.x - 11 * s, center.y + 4 * s, 22 * s, 8 * s), Color(0.76, 0.74, 0.70, 0.90 * dim))
		draw_line(center + Vector2(-9, 7) * s, center + Vector2(-9, 16) * s, Color(0.80, 0.78, 0.74, 0.82), 3.0 * s)
		draw_line(center + Vector2(9, 7) * s, center + Vector2(9, 16) * s, Color(0.80, 0.78, 0.74, 0.82), 3.0 * s)
		draw_circle(center + Vector2(-5, -4) * s, 1.6 * s, Color(0.10, 0.09, 0.08, 1.0))
		draw_circle(center + Vector2(5, -4) * s, 1.6 * s, Color(0.10, 0.09, 0.08, 1.0))
	elif cid == "muriel":
		# Silver-streaked bun and gold spectacles; a green doctor's collar pin.
		draw_circle(center + Vector2(0, -21) * s, 9 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 1.0))
		draw_circle(center + Vector2(0, -21) * s, 4 * s, Color(0.72, 0.72, 0.70, 0.75))
		draw_arc(center + Vector2(0, -7) * s, 16 * s, PI * 0.95, TAU * 1.02, 20, Color(hair.r * dim, hair.g * dim, hair.b * dim, 1.0), 7.0 * s, true)
		draw_arc(center + Vector2(-5, -4) * s, 4.0 * s, 0, TAU, 14, Color(0.82, 0.68, 0.36, 0.95), 1.1 * s, true)
		draw_arc(center + Vector2(5, -4) * s, 4.0 * s, 0, TAU, 14, Color(0.82, 0.68, 0.36, 0.95), 1.1 * s, true)
		draw_line(center + Vector2(-1, -4) * s, center + Vector2(1, -4) * s, Color(0.82, 0.68, 0.36, 0.95), 1.0 * s)
		draw_circle(center + Vector2(-4, -4) * s, 1.3 * s, Color(0.12, 0.10, 0.10, 1.0))
		draw_circle(center + Vector2(4, -4) * s, 1.3 * s, Color(0.12, 0.10, 0.10, 1.0))
		draw_circle(center + Vector2(0, 16) * s, 3.0 * s, Color(0.56, 0.86, 0.74, 0.95))
	else:
		# Sir Edmund Craye: tall hat, silver hair, moustache, gold watch chain.
		draw_rect(Rect2(center.x - 13 * s, center.y - 30 * s, 26 * s, 18 * s), Color(hat.r * dim, hat.g * dim, hat.b * dim, 1.0))
		draw_line(center + Vector2(-19, -13) * s, center + Vector2(19, -13) * s, Color(hat.r, hat.g, hat.b, 0.98), 3.4 * s)
		draw_line(center + Vector2(-20, -16) * s, center + Vector2(20, -16) * s, Color(0.76, 0.58, 0.32, 0.9), 1.3 * s)
		draw_circle(center + Vector2(-13, 0) * s, 5 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 0.95))
		draw_circle(center + Vector2(13, 0) * s, 5 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 0.95))
		draw_line(center + Vector2(-6, 3) * s, center + Vector2(6, 3) * s, Color(0.72, 0.72, 0.70, 0.95), 2.4 * s)
		draw_circle(center + Vector2(-5, -5) * s, 1.5 * s, Color(0.10, 0.10, 0.10, 1.0))
		draw_circle(center + Vector2(5, -5) * s, 1.5 * s, Color(0.10, 0.10, 0.10, 1.0))
		draw_arc(center + Vector2(0, 16) * s, 8 * s, 0, PI, 10, Color(0.86, 0.68, 0.36, 0.95), 1.6 * s, true)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 20.0 or h < 20.0:
		return
	var ch: Dictionary = Data.chapter(chapter_index)
	var tint: Color = ch["tint"]
	var accent: Color = ch["accent"]
	draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.04, 0.05, 0.98))
	_draw_stage(w, h, tint, accent)
	draw_rect(Rect2(0, 0, 42, h), Color(0.01, 0.02, 0.03, 0.24))
	draw_rect(Rect2(w - 42, 0, 42, h), Color(0.01, 0.02, 0.03, 0.24))
	_draw_portrait(Vector2(w * 0.145, h * 0.61), 1.12, left_id, active_speaker == left_id or active_speaker == "", accent)
	_draw_portrait(Vector2(w * 0.855, h * 0.61), 1.12, right_id, active_speaker == right_id or active_speaker == "", accent)
	draw_line(Vector2(8, h - 1), Vector2(w - 8, h - 1), Color(accent.r, accent.g, accent.b, 0.35), 1.0)