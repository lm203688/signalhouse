extends Control
## Title crest for The Signal House: a brass lighthouse lens over a seven-by-seven
## lamp matrix, with a warm turning beam and slow ripples of light.

var anim_time := 0.0
var reduce_motion := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var c := Vector2(w * 0.5, h * 0.5)
	var s := minf(w, h) / 112.0
	var pulse := 0.5 + 0.5 * sin(anim_time * 1.7 if not reduce_motion else 0.0)
	var brass := Color(0.80, 0.60, 0.30)
	var brass_hi := Color(0.98, 0.84, 0.52)
	var amber := Color(1.0, 0.80, 0.44)
	# Dark disc and outer glow.
	draw_circle(c, 54.0 * s, Color(0.030, 0.055, 0.075, 0.96))
	draw_arc(c, 53.0 * s, 0.0, TAU, 64, Color(0.78, 0.58, 0.28, 0.85), 1.4 * s, true)
	draw_arc(c, 49.0 * s, 0.0, TAU, 64, Color(0.98, 0.84, 0.52, 0.24 + 0.14 * pulse), 1.0 * s, true)
	# Seven-by-seven signal lamp matrix behind the tower.
	for r in range(7):
		for col in range(7):
			var x := c.x + (col - 3) * 8.2 * s
			var y := c.y + (r - 3) * 8.2 * s
			var lit := ((r * 3 + col * 5) % 4) == 0
			draw_circle(Vector2(x, y), 2.1 * s, Color(amber.r, amber.g, amber.b, 0.62 if lit else 0.16))
	# Turning light beams from the lamp room.
	var sweep := sin(anim_time * 0.8 if not reduce_motion else 0.4) * 0.22
	for k in range(2):
		var a := sweep + (0.0 if k == 0 else PI)
		var o := c + Vector2(0, -20) * s
		draw_colored_polygon(PackedVector2Array([
			o, o + Vector2(cos(a - 0.09), sin(a - 0.09)) * 50 * s, o + Vector2(cos(a + 0.09), sin(a + 0.09)) * 50 * s,
		]), Color(amber.r, amber.g, amber.b, 0.16 + 0.08 * pulse))
	# Lighthouse: tapered tower, gallery, lantern room, cap.
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-11, 38) * s, c + Vector2(-7, -2) * s, c + Vector2(7, -2) * s, c + Vector2(11, 38) * s,
	]), Color(0.94, 0.88, 0.76, 0.95))
	draw_rect(Rect2(c.x - 10 * s, c.y + 8 * s, 20 * s, 6 * s), Color(0.62, 0.24, 0.20, 0.92))
	draw_rect(Rect2(c.x - 9 * s, c.y + 23 * s, 18 * s, 5 * s), Color(0.62, 0.24, 0.20, 0.92))
	draw_rect(Rect2(c.x - 10.5 * s, c.y - 4 * s, 21 * s, 3.2 * s), brass)
	draw_rect(Rect2(c.x - 7.0 * s, c.y - 16 * s, 14 * s, 12 * s), Color(1.0, 0.86, 0.52, 0.95))
	draw_rect(Rect2(c.x - 7.0 * s, c.y - 16 * s, 14 * s, 12 * s), Color(0.30, 0.20, 0.10, 0.95), false, 2.0 * s)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-10, -16) * s, c + Vector2(0, -25) * s, c + Vector2(10, -16) * s,
	]), brass)
	draw_rect(Rect2(c.x - 1.2 * s, c.y - 4 * s, 2.4 * s, 12 * s), Color(0.32, 0.22, 0.12, 0.9))
	draw_rect(Rect2(c.x - 2.2 * s, c.y + 22 * s, 4.4 * s, 11 * s), Color(0.26, 0.16, 0.10, 0.95))
	# Lamp-room core glow.
	draw_circle(c + Vector2(0, -10) * s, 13.0 * s, Color(1.0, 0.80, 0.44, 0.18 + 0.12 * pulse))
	draw_circle(c + Vector2(0, -10) * s, 4.2 * s, Color(1.0, 0.95, 0.76, 0.98))
	# Ground line and water ripples under the tower.
	draw_line(c + Vector2(-30, 39) * s, c + Vector2(30, 39) * s, brass, 2.0 * s, true)
	for k in range(3):
		var rr := (24.0 + k * 9.0) * s
		var a := 0.18 - k * 0.04 + pulse * 0.04
		draw_arc(c + Vector2(0, 39) * s, rr, PI * 0.10, PI * 0.90, 20, Color(amber.r, amber.g, amber.b, maxf(0.0, a)), 0.9 * s, true)