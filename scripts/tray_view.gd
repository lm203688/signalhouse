extends Control
## Below-board status tray: signal pressure (lit lamps), optimal/turn counters
## and a 24-lamp campaign strip. Purely informational; no input handling.

const FONT_SERIF = preload("res://assets/fonts/DejaVuSerif.ttf")
const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")

var state: RefCounted = null
var accent: Color = Color(0.98, 0.74, 0.40)
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func clear_hint() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 40.0 or h < 20.0 or state == null:
		return
	var pulse := 0.5 + 0.5 * sin(anim_time * 2.2 if not reduce_motion else 0.0)
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(0.040, 0.048, 0.060, 0.97))
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(accent.r, accent.g, accent.b, 0.50), false, 1.2)
	# Left: large lit count and pressure bar.
	var lit := int(state.lit_count)
	draw_string(FONT_BOLD, Vector2(10, 16), "LIGHT PRESSURE", HORIZONTAL_ALIGNMENT_LEFT, 130, 7, Color(0.72, 0.68, 0.58, 0.86))
	draw_string(FONT_BOLD, Vector2(10, 32), "%d / 49" % lit, HORIZONTAL_ALIGNMENT_LEFT, 92, 14, Color(0.98, 0.94, 0.82, 0.98))
	var bar_x := 10.0
	var bar_y := 39.0
	var bar_w := 116.0
	var bar_h := 5.0
	draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color(0.12, 0.12, 0.12, 0.95))
	var frac := float(lit) / 49.0
	if frac > 0.0:
		draw_rect(Rect2(bar_x, bar_y, bar_w * frac, bar_h), Color(1.0, 0.80, 0.42, 0.96))
	if lit == 49:
		var glow := 0.22 + 0.20 * pulse
		draw_rect(Rect2(bar_x - 1.0, bar_y - 1.0, bar_w + 2.0, bar_h + 2.0), Color(1.0, 0.84, 0.46, glow), false, 1.2)
	draw_string(FONT_SERIF, Vector2(136, 16), "PAR %d  ·  PRESSES %d  ·  HINTS %d" % [int(state.par), int(state.moves), int(state.level_hints)], HORIZONTAL_ALIGNMENT_LEFT, maxf(w - 146.0, 100.0), 8, Color(0.82, 0.80, 0.72, 0.94))
	# Mini 24-lamp chapter strip.
	var total := 24
	var lit_levels := int(state.current_level_number()) - 1
	if state.level_complete:
		lit_levels += 1
	var sx := 136.0
	var sy := 27.0
	var bulb_gap := minf(6.0, maxf((w - 146.0 - 6.0 * float(total - 1)) / float(total), 3.0))
	for i in range(total):
		var c := Vector2(sx + i * bulb_gap + 3.0, sy + 8.0)
		var done: bool = i < lit_levels
		var cur: bool = (i == clampi(lit_levels, 0, total - 1)) and not bool(state.is_finished())
		if done:
			draw_circle(c, 3.4, Color(1.0, 0.80, 0.44, 0.88))
			draw_circle(c, 1.5, Color(1.0, 0.95, 0.78, 0.98))
		elif cur:
			draw_circle(c, 3.6, Color(accent.r, accent.g, accent.b, 0.45 + 0.35 * pulse))
			draw_circle(c, 2.0, Color(0.10, 0.12, 0.14, 1.0))
		else:
			draw_circle(c, 3.2, Color(0.11, 0.13, 0.15, 0.95))
			draw_arc(c, 3.2, 0.0, TAU, 12, Color(0.42, 0.36, 0.26, 0.72), 1.0, true)
	draw_string(FONT_BOLD, Vector2(10, h - 7.0), "BOARD %02d OF 24" % int(state.current_level_number()), HORIZONTAL_ALIGNMENT_LEFT, 118, 7, Color(0.62, 0.60, 0.54, 0.84))