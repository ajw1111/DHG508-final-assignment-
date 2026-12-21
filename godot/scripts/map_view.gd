extends Control
## The route map of template.html's left column: the coast, the canal, the
## three roads north, and your own mark upon them.

const PAPER := Color("f4ecd8")
const SEA := Color("cdd9d3")
const INK := Color("2b2622")
const INK2 := Color("4a423a")
const RIVER := Color("61897b")
const WALL := Color("8a7a55")
const VERM := Color("a63a2a")
const CREAM := Color("f6ecd9")

var data: Dictionary = {}
var route := ""
var marker := Vector2(-1, -1)

var _clock := 0.0
var _draw_clock := 0.0


func _ready() -> void:
	var f := FileAccess.open("res://data/map.json", FileAccess.READ)
	if f:
		var parsed = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			data = parsed
	set_process(true)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_clock += delta
	_draw_clock -= delta
	if _draw_clock <= 0.0:
		_draw_clock = 0.05
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_VISIBILITY_CHANGED:
		queue_redraw()


func _draw() -> void:
	if data.is_empty():
		return
	var w := float(data.get("width", 760))
	var h := float(data.get("height", 620))
	var scale := minf(size.x / w, size.y / h)
	var origin := Vector2((size.x - w * scale) * 0.5, (size.y - h * scale) * 0.5)
	draw_rect(Rect2(origin, Vector2(w, h) * scale), PAPER)
	draw_set_transform(origin, 0.0, Vector2(scale, scale))

	for sub in data.get("sea", []):
		draw_colored_polygon(_points(sub), Color(SEA, 0.5))
	for sub in data.get("rivers", []):
		draw_polyline(_points(sub), Color(RIVER, 0.6), 2.0, true)
	for sub in data.get("coast", []):
		draw_polyline(_points(sub), INK, 2.0, true)
	for isl in data.get("islands", []):
		_ellipse(Vector2(float(isl["cx"]), float(isl["cy"])), float(isl["rx"]), float(isl["ry"]))
	for sub in data.get("canals", []):
		_dashed(sub, Color(INK2, 0.55), 1.4, 2.0, 3.0)
	for sub in data.get("walls", []):
		_dashed(sub, Color(WALL, 0.7), 2.0, 6.0, 3.0)

	var routes: Dictionary = data.get("routes", {})
	for key in ["sea", "canal", "mule"]:
		var active: bool = route == key
		for sub in routes.get(key, []):
			if active:
				draw_polyline(_points(sub), VERM, 3.0, true)
			else:
				draw_polyline(_points(sub), Color(INK2, 0.28), 1.6, true)
	for sub in data.get("imperial", []):
		_dashed(sub, Color(VERM, 0.85), 1.4, 5.0, 4.0)

	for dot in data.get("dots", []):
		var c := Vector2(float(dot[0]), float(dot[1]))
		var r := float(dot[2])
		draw_circle(c, r, INK)
		draw_arc(c, r, 0, TAU, 16, CREAM, 1.0)

	draw_set_transform(origin, 0.0, Vector2.ONE)
	var font := get_theme_default_font()
	if font:
		for label in data.get("labels", []):
			var col := Color(INK2, float(label.get("opacity", 1.0)))
			var at := origin + Vector2(float(label["x"]), float(label["y"])) * scale
			var px := clampf(float(label.get("size", 10.5)) * scale, 7.0, 11.5)
			draw_string(font, at, str(label["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)
	draw_set_transform(origin, 0.0, Vector2(scale, scale))

	if marker.x >= 0:
		var pulse := fmod(_clock * 0.55, 1.0)
		draw_arc(marker, 4.0 + pulse * 12.0, 0, TAU, 32, Color(VERM, 0.9 * (1.0 - pulse)), 1.2)
		draw_circle(marker, 4.5, VERM)
		draw_arc(marker, 4.5, 0, TAU, 20, CREAM, 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _points(sub: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in sub:
		out.append(Vector2(float(p[0]), float(p[1])))
	return out


func _ellipse(c: Vector2, rx: float, ry: float) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, Color("e8dcbf"))
	pts.append(pts[0])
	draw_polyline(pts, INK, 1.0, true)


func _dashed(sub: Array, colour: Color, width: float, dash: float, gap: float) -> void:
	var pts := _points(sub)
	var drawing := true
	var left := dash
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var seg := a.distance_to(b)
		var pos := 0.0
		while pos < seg:
			var step := minf(left, seg - pos)
			if drawing:
				var p1 := a.lerp(b, pos / maxf(seg, 0.001))
				var p2 := a.lerp(b, (pos + step) / maxf(seg, 0.001))
				draw_line(p1, p2, colour, width, true)
			pos += step
			left -= step
			if left <= 0.0001:
				drawing = not drawing
				left = dash if drawing else gap
