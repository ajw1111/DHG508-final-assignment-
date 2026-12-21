extends Control
## The speaker's mark on a first-person plate: a dashed vermilion ring and a
## name, laid over the figure the voice belongs to, the way index.html lights
## `fpFig.speaking`.  Drawn, not a picture, so it can follow any voice.

var label_text := ""
var colour := Color("a63a2a")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 4.0 or h < 4.0:
		return
	var cx: float = w * 0.5
	var cy: float = h * 0.5
	var rx: float = w * 0.5 + 6.0
	var ry: float = h * 0.5 + 6.0
	# a low warm breath around the figure, then the dashed ring
	for i in 3:
		draw_circle(Vector2(cx, cy), minf(rx, ry) * (0.72 + 0.12 * float(i)),
			Color(colour, 0.05))
	var n := 48
	var prev := Vector2.ZERO
	var first := true
	for i in range(n + 1):
		var a := TAU * float(i) / float(n)
		var p := Vector2(cx + cos(a) * rx, cy + sin(a) * ry)
		if not first and i % 2 == 1:
			draw_line(prev, p, colour, 2.0)
		prev = p
		first = false
	if label_text == "":
		return
	var font: Font = get_theme_default_font()
	if font == null:
		return
	var fs := 12
	var tw: float = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x: float = clampf(cx - tw * 0.5, 0.0, maxf(w - tw, 0.0))
	var y: float = -6.0
	if y < fs + 8.0:
		y = fs + 10.0
	draw_rect(Rect2(Vector2(x - 5.0, y - fs - 2.0), Vector2(tw + 10.0, fs + 7.0)),
		Color("f6ecd9"))
	draw_rect(Rect2(Vector2(x - 5.0, y - fs - 2.0), Vector2(tw + 10.0, fs + 7.0)),
		Color(colour, 0.5), false, 1.0)
	draw_string(font, Vector2(x, y), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, colour)
