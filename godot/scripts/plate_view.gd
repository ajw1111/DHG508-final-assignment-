extends Control
## The historical plates of one scene, stacked the way template.html stacks
## its `sceneArt` images, and never taller than a share of the stage.

const MAX_HEIGHT := 430.0

var textures: Array = []
var _slots: Array = []


func set_plates(list: Array) -> void:
	textures = list
	relayout()


var _last_w := -1.0


func relayout() -> void:
	_slots.clear()
	var w := maxf(size.x, 300.0)
	_last_w = w
	var heights: Array = []
	var total := 0.0
	for tex in textures:
		var h: float = w * float(tex.get_height()) / maxf(float(tex.get_width()), 1.0)
		heights.append(h)
		total += h
	var squeeze: float = minf(1.0, MAX_HEIGHT / maxf(total, 1.0))
	var y := 0.0
	for i in textures.size():
		var h: float = maxf(heights[i] * squeeze, 40.0)
		_slots.append({"tex": textures[i], "y": y, "h": h, "w": w})
		y += h
	custom_minimum_size = Vector2(0, y)
	queue_redraw()


func _draw() -> void:
	for slot in _slots:
		var tex: Texture2D = slot["tex"]
		var slot_rect := Rect2(0.0, float(slot["y"]), float(slot["w"]), float(slot["h"]))
		var tex_w := float(tex.get_width())
		var tex_h := float(tex.get_height())
		var fit: float = minf(slot_rect.size.x / tex_w, slot_rect.size.y / tex_h)
		var size := Vector2(tex_w * fit, tex_h * fit)
		var at := slot_rect.position + (slot_rect.size - size) * 0.5
		draw_texture_rect(tex, Rect2(at, size), false)


## Where each plate actually sits, in this control's coordinates — the
## hotspots of index.html are placed on the picture, not on the slot.
func image_rects() -> Array:
	var out: Array = []
	for slot in _slots:
		var tex: Texture2D = slot["tex"]
		var slot_rect := Rect2(0.0, float(slot["y"]), float(slot["w"]), float(slot["h"]))
		var tex_w := float(tex.get_width())
		var tex_h := float(tex.get_height())
		var fit: float = minf(slot_rect.size.x / tex_w, slot_rect.size.y / tex_h)
		var size := Vector2(tex_w * fit, tex_h * fit)
		var at := slot_rect.position + (slot_rect.size - size) * 0.5
		out.append(Rect2(at, size))
	return out


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		if absf(size.x - _last_w) > 0.5:
			relayout()
