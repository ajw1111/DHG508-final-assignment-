extends Control
## Main — the stage of *The Blue Vase · 藍瓶貢使*, laid out after template.html:
## the seal and the day at the top, the portrait and the road north on the
## left, the plate and the scene in the middle.

const INK := Color("2b2622")
const INK2 := Color("4a423a")
const PAPER := Color("efe4cc")
const PAPER2 := Color("f4ecd8")
const CARD := Color("fffcf0")
const VERM := Color("a63a2a")
const VERM2 := Color("c8402f")
const JADE := Color("4e8f7b")
const INDIGO := Color("3a6b9c")
const GOLD := Color("a8842e")
const MUTED := Color("6a5f52")

var game: Node
var sound: Node
var voice: Node

var font: Font

var title_label: Label
var sub_label: Label
var lang_button: Button
var snd_button: Button
var refs_button: Button
var day_label: Label
var deadline_label: Label
var build_label: Label

var portrait: TextureRect
var aside_root: Control
var seal_holder: Control
var back_button: Button
var stats_button: Button
var compact := false
var portrait_caption: Label
var map_panel: PanelContainer
var map_view: Control
var map_caption: Label
var stat_rows: Dictionary = {}
var gifts_flow: HFlowContainer
var gifts_head: Label
var diary_box: VBoxContainer
var diary_head: Label

var stage_scroll: ScrollContainer
var plate_view: Control
var plate_panel: PanelContainer
var plate_caption: Label
var speak_strip: PanelContainer
var speak_label: RichTextLabel
var view_row: HBoxContainer
var view_buttons: Array = []
var _view_index := 0
var _view_panel := ""
var hot_layer: Control
var hot_box: VBoxContainer
var gamble_box: VBoxContainer
var scene_title: Label
var scene_zh: Label
var rule: Control
var body_text: RichTextLabel
var note_text: RichTextLabel
var sim_box: VBoxContainer
var errand_box: VBoxContainer
var choices_box: VBoxContainer
var ask_box: VBoxContainer
var ask_input: LineEdit
var ask_button: Button

var ledger_box: VBoxContainer
var ledger_head: Label
var ledger_score: RichTextLabel
var secrets_box: VBoxContainer
var secrets_head: Label
var hot_buttons: Array = []
var figure_layer: Control
var figure_mark: Control
var _figure_role := ""
var _hot_panel := ""
var _hot_gen := 0

var refs_overlay: PanelContainer
var refs_card: PanelContainer
var refs_list: VBoxContainer
var ref_title: Label
var refs_scroll: ScrollContainer
var pop_layer: Control
var pop_panel: PanelContainer
var pop_title: Label
var pop_body: Label
var pop_cite: Label

var frame_margin: MarginContainer
var frame_panel: Control
var stage_inner: VBoxContainer
var header_inner: HBoxContainer
var voice_allowed := true
var _choice_actions: Array = []
var _js_choose
var _js_goto
var _js_aside
var _js_back
var _js_refs
var _js_view
var _js_lang
var _js_state
var _say_after := ""
var _choice_after := -1
var _scene_gen := 0
var _ref_re: RegEx
var _ref_keys: Array = []


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	game = get_node_or_null("/root/Game")
	font = _load_font()
	_build_theme()
	sound = preload("res://scripts/sound.gd").new()
	sound.name = "Sound"
	add_child(sound)
	voice = preload("res://scripts/voice.gd").new()
	voice.name = "Voice"
	add_child(voice)
	# in a browser the voices need a server that is reachable over https;
	# ?voice=https://… names one, otherwise the game paces the lines itself
	if OS.has_feature("web"):
		var url := _web_query("voice")
		if url != "":
			# a TTS server of your own, reachable over https
			voice.server = url
			voice_allowed = true
			voice.enabled = true
			voice.available = true
		elif voice._browser:
			# the reader's own voices, as template.html used
			voice_allowed = true
			voice.enabled = true
			voice.available = true
		else:
			voice_allowed = false
			voice.enabled = false
			voice.available = false

	_build_backdrop()
	var frame := _build_frame()
	add_child(frame)
	_build_refs_modal()
	_build_popup()

	game.changed.connect(_refresh_counters)
	game.diary.connect(_on_diary)
	game.scene_changed.connect(_show_scene)
	game.sound.connect(sound.play)
	game.speech.connect(_on_speech)
	game.sim_started.connect(func(turns): _run_sim(turns, true))
	game.words_replied.connect(_on_words_replied)
	game.choices_changed.connect(_on_choices_changed)
	game.gambled.connect(_on_gambled)
	if OS.has_feature("web") and _web_query("dev") == "1":
		_expose_web_api()

	_build_refs_regex()
	stage_scroll.resized.connect(_resize_plates)
	game.reset_game()
	var start := "intro"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--goto="):
			start = arg.substr(7)
		if arg == "--zh":
			game.lang = "zh"
	if OS.has_feature("web"):
		# a shared link can open a scene: ?goto=endB&lang=zh
		var deep := _web_query("goto")
		if deep != "" and OS.get_cmdline_user_args().is_empty():
			start = deep
		if _web_query("lang") == "zh":
			game.lang = "zh"
	_apply_compact()
	game.go(start)
	_refresh_counters()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--say="):
			_say_after = arg.substr(6)
		if arg.begins_with("--choice="):
			_choice_after = int(arg.substr(9)) - 1
	if _say_after != "" or _choice_after >= 0:
		_debug_act.call_deferred()

	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--view="):
			var want := arg.substr(7)
			var views: Array = (game.meta.get("views", {}) as Dictionary).get(game.panel_of(game.node_of(game.current_id)), [])
			for i in views.size():
				if str((views[i] as Dictionary).get("id", "")) == want or str(i + 1) == want:
					_set_view(i)
					break
	back_button.visible = false
	if "--refs" in OS.get_cmdline_user_args():
		_show_refs()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--pop="):
			_open_popup_at(str(arg.substr(6)), get_viewport_rect().size * 0.5)
	if "--shot" in OS.get_cmdline_user_args():
		_take_shot()


## The page keeps a 1100-pixel measure, centred, whatever the window does.
func _fit_frame() -> void:
	if frame_margin == null:
		return
	var phys := DisplayServer.window_get_size()
	var dpr := 1.0
	if OS.has_feature("web"):
		var raw = JavaScriptBridge.eval("window.devicePixelRatio || 1", true)
		if raw != null:
			dpr = maxf(float(raw), 0.5)
	var w := float(phys.x) / dpr
	var h := float(phys.y) / dpr
	var narrow := w < 900.0 or h > w * 1.2
	var was := compact
	compact = narrow
	var win := get_window()
	if narrow:
		# a phone: a 460-unit page keeps 16-pixel type legible
		win.content_scale_size = Vector2i(520, int(round(520.0 * h / maxf(w, 1.0))))
		frame_margin.add_theme_constant_override("margin_left", 6)
		frame_margin.add_theme_constant_override("margin_right", 6)
	else:
		win.content_scale_size = Vector2i(1440, 900)
		var extra := maxf(0.0, (w - 36.0 - 1100.0) * 0.5)
		frame_margin.add_theme_constant_override("margin_left", int(18.0 + extra))
		frame_margin.add_theme_constant_override("margin_right", int(18.0 + extra))
	if was != compact:
		_apply_compact()


func _apply_compact() -> void:
	if aside_root == null:
		return
	aside_root.visible = not compact or stats_button.button_pressed
	stats_button.visible = compact
	stats_button.button_pressed = aside_root.visible if compact else true
	sub_label.visible = not compact
	build_label.visible = not compact
	deadline_label.visible = not compact
	seal_holder.visible = not compact
	title_label.add_theme_font_size_override("font_size", 16 if compact else 21)
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	day_label.add_theme_font_size_override("font_size", 15 if compact else 20)
	scene_title.add_theme_font_size_override("font_size", 17 if compact else 20)
	scene_zh.visible = not compact
	if ask_input:
		ask_input.custom_minimum_size = Vector2(0, 0)


func _toggle_aside() -> void:
	if aside_root == null:
		return
	aside_root.visible = not aside_root.visible
	stats_button.button_pressed = aside_root.visible
	_push_state()


func _take_shot() -> void:
	DisplayServer.window_move_to_foreground()
	var delay := 1.5
	if _say_after != "" or _choice_after >= 0:
		delay = 8.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--delay="):
			delay = float(arg.substr(8))
	await get_tree().create_timer(delay).timeout
	await get_tree().process_frame
	if "--bottom" in OS.get_cmdline_user_args():
		stage_scroll.scroll_vertical = 100000
		await get_tree().process_frame
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img:
		img.save_png("/tmp/godot_ui.png")
		print("SHOT: saved /tmp/godot_ui.png")
	voice.stop()
	get_tree().quit()


# ----------------------------------------------------------------- theme ---
func _load_font() -> Font:
	for path in ["res://assets/fonts/ArialUnicode.ttf",
			"/System/Library/Fonts/Supplemental/Arial Unicode.ttf"]:
		if path.begins_with("res://"):
			if ResourceLoader.exists(path):
				return load(path)
		elif FileAccess.file_exists(path):
			var f := FontFile.new()
			if f.load_dynamic_font(path) == OK:
				return f
	return null


func _build_theme() -> void:
	var theme := Theme.new()
	if font:
		theme.default_font = font
	theme.default_font_size = 15
	theme.set_color("font_color", "Label", INK)
	theme.set_color("font_color", "Button", INK)
	theme.set_color("font_hover_color", "Button", CARD)
	theme.set_color("font_pressed_color", "Button", CARD)
	theme.set_color("font_disabled_color", "Button", Color(INK, 0.45))
	theme.set_stylebox("normal", "Button", _style(Color(CARD, 0.65), INK, 1))
	theme.set_stylebox("hover", "Button", _style(INK, INK, 1))
	theme.set_stylebox("pressed", "Button", _style(INK, INK, 1))
	theme.set_stylebox("disabled", "Button", _style(Color(CARD, 0.3), Color(INK, 0.4), 1))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme.set_stylebox("normal", "LineEdit", _style(Color("fffaf0"), INK, 1))
	theme.set_stylebox("focus", "LineEdit", _style(Color("fffaf0"), INDIGO, 2))
	self.theme = theme


func _style(bg: Color, border: Color, width: int, margins := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_content_margin_all(margins)
	sb.corner_radius_top_left = 2
	sb.corner_radius_top_right = 2
	sb.corner_radius_bottom_left = 2
	sb.corner_radius_bottom_right = 2
	return sb


# -------------------------------------------------------------- backdrop ---
func _build_backdrop() -> void:
	var bg := ColorRect.new()
	bg.color = PAPER
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var grad := Gradient.new()
	grad.set_color(0, Color("fbf6e8"))
	grad.set_color(1, Color("e6d7b8"))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.2, 0.1)
	tex.fill_to = Vector2(1.0, 1.0)
	tex.width = 512
	tex.height = 512
	var glow := TextureRect.new()
	glow.texture = tex
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.modulate = Color(1, 1, 1, 0.9)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)


# ----------------------------------------------------------------- frame ---
func _build_frame() -> Control:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	margin.add_theme_constant_override("margin_top", 14)
	frame_margin = margin
	resized.connect(_fit_frame)
	_fit_frame()

	var frame := PanelContainer.new()
	frame_panel = frame
	frame.add_theme_stylebox_override("panel", _style(Color(PAPER, 0.96), INK, 2, 0))
	margin.add_child(frame)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	frame.add_child(column)

	column.add_child(_build_header())

	var rule := ColorRect.new()
	rule.color = Color(INK, 0.85)
	rule.custom_minimum_size = Vector2(0, 3)
	column.add_child(rule)

	var main_row := HBoxContainer.new()
	main_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_row.add_theme_constant_override("separation", 0)
	column.add_child(main_row)

	aside_root = _build_aside()
	main_row.add_child(aside_root)
	main_row.add_child(_build_stage())
	return margin


func _build_header() -> Control:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("efe4cc")
	sb.set_content_margin_all(0)
	panel.add_theme_stylebox_override("panel", sb)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)

	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 0)
	pad.add_theme_constant_override("margin_left", 20)
	pad.add_theme_constant_override("margin_right", 20)
	pad.add_theme_constant_override("margin_top", 12)
	pad.add_theme_constant_override("margin_bottom", 12)
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(pad)

	var inner := HBoxContainer.new()
	inner.add_theme_constant_override("separation", 14)
	header_inner = inner
	pad.add_child(inner)

	# the vermilion seal
	seal_holder = Control.new()
	seal_holder.custom_minimum_size = Vector2(70, 66)
	inner.add_child(seal_holder)
	var seal := PanelContainer.new()
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = VERM2
	ssb.border_color = Color("f6ecd9")
	ssb.set_border_width_all(3)
	ssb.set_corner_radius_all(6)
	ssb.content_margin_left = 6
	ssb.content_margin_right = 6
	ssb.content_margin_top = 2
	ssb.content_margin_bottom = 2
	seal.add_theme_stylebox_override("panel", ssb)
	seal.position = Vector2(6, 4)
	seal.size = Vector2(58, 58)
	seal.rotation_degrees = -4
	seal_holder.add_child(seal)
	var seal_label := Label.new()
	seal_label.text = "職\n貢"
	seal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	seal_label.add_theme_color_override("font_color", Color("f6ecd9"))
	seal_label.add_theme_font_size_override("font_size", 15)
	seal_label.add_theme_constant_override("line_spacing", -3)
	seal_label.clip_text = true
	seal.add_child(seal_label)

	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", 2)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_child(titles)
	title_label = Label.new()
	title_label.text = "The Blue Vase · 藍瓶貢使"
	title_label.add_theme_font_size_override("font_size", 21)
	titles.add_child(title_label)
	sub_label = Label.new()
	sub_label.add_theme_font_size_override("font_size", 13)
	sub_label.add_theme_color_override("font_color", INK2)
	sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titles.add_child(sub_label)

	back_button = _head_button(func(): _go_back())
	back_button.text = "←"
	back_button.tooltip_text = "Back one scene · 返回上一幕"
	back_button.visible = false
	back_button.custom_minimum_size = Vector2(38, 32)
	inner.add_child(back_button)
	stats_button = _head_button(func(): _toggle_aside())
	stats_button.toggle_mode = true
	stats_button.text = "☰"
	stats_button.tooltip_text = "Portrait, map, counters, diary"
	stats_button.visible = false
	stats_button.custom_minimum_size = Vector2(38, 32)
	inner.add_child(stats_button)
	lang_button = _head_button(func(): _toggle_lang())
	inner.add_child(lang_button)
	snd_button = _head_button(func(): _toggle_sound())
	inner.add_child(snd_button)
	refs_button = _head_button(func(): _show_refs())
	inner.add_child(refs_button)

	var day_box := VBoxContainer.new()
	day_box.add_theme_constant_override("separation", 1)
	day_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	inner.add_child(day_box)
	var day_row := HBoxContainer.new()
	day_row.alignment = BoxContainer.ALIGNMENT_END
	day_label = Label.new()
	day_label.add_theme_font_size_override("font_size", 20)
	day_label.add_theme_color_override("font_color", VERM)
	day_row.add_child(day_label)
	day_box.add_child(day_row)
	deadline_label = Label.new()
	deadline_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	deadline_label.add_theme_font_size_override("font_size", 12)
	deadline_label.add_theme_color_override("font_color", INK2)
	day_box.add_child(deadline_label)
	build_label = Label.new()
	build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	build_label.add_theme_font_size_override("font_size", 10)
	build_label.add_theme_color_override("font_color", Color(INK2, 0.55))
	build_label.text = "godot port · build 42"
	day_box.add_child(build_label)
	return panel


func _head_button(action: Callable) -> Button:
	var b := Button.new()
	b.pressed.connect(action)
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_stylebox_override("normal", _style(Color(0, 0, 0, 0), INK, 1, 6))
	b.add_theme_stylebox_override("hover", _style(INK, INK, 1, 6))
	# a header button keeps its own shape; the tall seal must not stretch it
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.custom_minimum_size = Vector2(0, 32)
	return b


# ----------------------------------------------------------------- aside ---
func _build_aside() -> Control:
	var margin := MarginContainer.new()
	margin.custom_minimum_size = Vector2(300, 0)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.custom_minimum_size = Vector2(286, 0)
	column.add_theme_constant_override("separation", 12)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(286, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.custom_minimum_size = Vector2(280, 0)
	inner.add_theme_constant_override("separation", 12)
	scroll.add_child(inner)

	inner.add_child(_build_ledger())
	inner.add_child(_build_secrets())
	inner.add_child(_build_portrait())
	inner.add_child(_build_map())
	inner.add_child(_build_stats())
	inner.add_child(_build_gifts())
	inner.add_child(_build_diary())
	var divider := ColorRect.new()
	divider.color = INK
	divider.custom_minimum_size = Vector2(2, 0)
	divider.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.custom_minimum_size = Vector2(286, 0)

	var wrap := HBoxContainer.new()
	wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wrap.custom_minimum_size = Vector2(302, 0)
	wrap.add_child(column)
	wrap.add_child(divider)
	margin.add_child(wrap)
	return margin


func _build_ledger() -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style(Color(CARD, 0.55), INK, 1, 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	card.add_child(box)
	ledger_head = Label.new()
	ledger_head.add_theme_font_size_override("font_size", 12)
	ledger_head.add_theme_color_override("font_color", INK2)
	box.add_child(ledger_head)
	ledger_box = VBoxContainer.new()
	ledger_box.add_theme_constant_override("separation", 3)
	box.add_child(ledger_box)
	ledger_score = RichTextLabel.new()
	ledger_score.bbcode_enabled = true
	ledger_score.fit_content = true
	ledger_score.scroll_active = false
	ledger_score.add_theme_font_size_override("normal_font_size", 11)
	box.add_child(ledger_score)
	return card


func _build_secrets() -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style(Color(CARD, 0.55), INK, 1, 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	secrets_head = Label.new()
	secrets_head.add_theme_font_size_override("font_size", 12)
	secrets_head.add_theme_color_override("font_color", INK2)
	box.add_child(secrets_head)
	secrets_box = VBoxContainer.new()
	secrets_box.add_theme_constant_override("separation", 4)
	box.add_child(secrets_box)
	return card


func _render_ledger() -> void:
	if ledger_box == null:
		return
	var zh: bool = game.lang == "zh"
	ledger_head.text = "朝廷點簿 · The court's ledger" if not zh else "朝廷點簿"
	for c in ledger_box.get_children():
		c.queue_free()
	for row in game.ledger_rows():
		var value := int(row["value"])
		var line := Label.new()
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.add_theme_font_size_override("font_size", 11)
		var label := str(row["labelZh"] if zh else row["label"])
		var unit := "両" if (zh and str(row["key"]) == "silver") else ""
		var head := "%s %d%s" % [label, value, unit]
		var tail := ""
		var next: Dictionary = row["next"]
		if next.is_empty():
			tail = "· 已達最高門檻" if zh else "· the highest threshold reached"
		else:
			tail = "→ %d · %s" % [int(next.get("v", 0)), str(next.get("zh" if zh else "en", ""))]
		line.text = "%s\n%s" % [head, tail]
		if row["done"]:
			line.add_theme_color_override("font_color", Color("3d5c45"))
		else:
			line.add_theme_color_override("font_color", INK2)
		ledger_box.add_child(line)
	var score: int = game.court_score()
	var band: Dictionary = game.next_band()
	var short := ""
	if band.is_empty():
		short = "已是最高的判決" if zh else "the best there is"
	else:
		short = "仲差 %d 分（%s）" % [int(band.get("v", 0)) - score, str(band.get("zh" if zh else "en", ""))] if zh \
			else "%d short of %s" % [int(band.get("v", 0)) - score, str(band.get("en", ""))]
	ledger_score.text = "[color=#2b2622][b]%s[/b][/color][color=#6a5f52]  %s[/color]" % [
		("聖裁之秤 %d / 185" % score) if zh else ("the court's weighing: %d / 185" % score), short]


func _render_secrets() -> void:
	if secrets_box == null:
		return
	var zh: bool = game.lang == "zh"
	secrets_head.text = "%s %d/%d" % [
		("秘辛 · Secrets" if not zh else "秘辛"), game.secrets_found(),
		(game.meta.get("secrets", []) as Array).size()]
	for c in secrets_box.get_children():
		c.queue_free()
	for s in game.meta.get("secrets", []):
		var found: bool = game.secret_found(str(s.get("id", "")))
		var line := Label.new()
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.add_theme_font_size_override("font_size", 11)
		var name := str(s.get("zh" if zh else "t", ""))
		var how := ""
		if found:
			how = "已尋回" if zh else "found"
		else:
			how = str(s.get("howZh" if zh else "how", ""))
		line.text = "%s %s\n%s" % ["◆" if found else "◇", name, how]
		line.add_theme_color_override("font_color", Color("3d5c45") if found else INK2)
		secrets_box.add_child(line)


func _build_portrait() -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style(Color("f4ead6"), INK, 2, 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)

	var pic := Control.new()
	pic.custom_minimum_size = Vector2(264, 300)
	pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pic.clip_contents = true
	var path := str(game.meta.get("portrait", ""))
	portrait = TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if path != "" and ResourceLoader.exists(path):
		portrait.texture = load(path)
	pic.add_child(portrait)
	if portrait.texture:
		portrait.set_anchors_preset(Control.PRESET_FULL_RECT)
		var tex: Texture2D = portrait.texture
		pic.custom_minimum_size = Vector2(264, 264.0 * float(tex.get_height()) / float(tex.get_width()))
	box.add_child(pic)

	# the small vermilion 貢 seal over the picture
	var mark := PanelContainer.new()
	var msb := StyleBoxFlat.new()
	msb.bg_color = VERM2
	msb.border_color = Color("f6ecd9")
	msb.set_border_width_all(2)
	msb.set_corner_radius_all(4)
	mark.add_theme_stylebox_override("panel", msb)
	mark.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	mark.offset_left = -48
	mark.offset_top = 12
	mark.offset_right = -14
	mark.offset_bottom = 46
	mark.rotation_degrees = 6
	mark.pivot_offset = Vector2(17, 17)
	var ml := Label.new()
	ml.text = "貢"
	ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ml.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ml.add_theme_color_override("font_color", Color("f6ecd9"))
	ml.add_theme_font_size_override("font_size", 17)
	mark.add_child(ml)
	pic.add_child(mark)

	portrait_caption = Label.new()
	portrait_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_caption.add_theme_font_size_override("font_size", 12)
	portrait_caption.add_theme_color_override("font_color", INK2)
	portrait_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(portrait_caption)
	return card


func _build_map() -> Control:
	map_panel = PanelContainer.new()
	map_panel.add_theme_stylebox_override("panel", _style(PAPER2, INK, 2, 0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	map_panel.add_child(box)

	map_view = preload("res://scripts/map_view.gd").new()
	map_view.custom_minimum_size = Vector2(0, 235)
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(map_view)

	var bar := PanelContainer.new()
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(CARD, 0.6)
	bsb.border_color = INK
	bsb.border_width_top = 1
	bsb.set_content_margin_all(6)
	bar.add_theme_stylebox_override("panel", bsb)
	map_caption = Label.new()
	map_caption.add_theme_font_size_override("font_size", 12)
	map_caption.add_theme_color_override("font_color", INK2)
	map_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	map_caption.text = "行程圖 · The Road North — Canton to Ch'eng-te"
	bar.add_child(map_caption)
	box.add_child(bar)
	map_panel.visible = false
	return map_panel


func _build_stats() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	for entry in [["silver", "銀兩 Silver 銀両", "silver"], ["face", "面子 Face", "face"],
			["favor", "聖眷 Favor 聖眷", "favor"], ["health", "體力 Health", "health"]]:
		var key: String = entry[0]
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		var head := HBoxContainer.new()
		var cap := Label.new()
		cap.add_theme_font_size_override("font_size", 13)
		head.add_child(cap)
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(spacer)
		var value := Label.new()
		value.add_theme_font_size_override("font_size", 13)
		value.add_theme_color_override("font_color", INK2)
		head.add_child(value)
		row.add_child(head)
		var bar := Panel.new()
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color("f8f0dd")
		bsb.border_color = INK
		bsb.set_border_width_all(1)
		bar.add_theme_stylebox_override("panel", bsb)
		bar.custom_minimum_size = Vector2(0, 12)
		var fill := ColorRect.new()
		fill.color = _bar_colour(key)
		fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		fill.offset_left = 1
		fill.offset_right = 1
		fill.offset_top = 1
		fill.offset_bottom = -1
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(fill)
		bar.resized.connect(func(): _size_fill(bar, fill))
		row.add_child(bar)
		box.add_child(row)
		stat_rows[key] = {"cap": cap, "value": value, "fill": fill, "bar": bar}
	return box


func _size_fill(bar: Panel, fill: ColorRect) -> void:
	var pct := float(bar.get_meta("pct", 50.0))
	fill.offset_right = 1.0 + maxf(bar.size.x - 2.0, 0.0) * pct / 100.0


func _bar_colour(key: String) -> Color:
	match key:
		"silver":
			return Color("c8a94a")
		"face":
			return Color("c05a3c")
		"favor":
			return Color("4b7fb0")
		"health":
			return Color("5f9c82")
	return GOLD


func _build_gifts() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var head := Label.new()
	head.add_theme_font_size_override("font_size", 13)
	gifts_head = head
	box.add_child(head)
	var line := ColorRect.new()
	line.color = Color(INK2, 0.6)
	line.custom_minimum_size = Vector2(0, 1)
	box.add_child(line)
	gifts_flow = HFlowContainer.new()
	gifts_flow.add_theme_constant_override("h_separation", 5)
	gifts_flow.add_theme_constant_override("v_separation", 5)
	box.add_child(gifts_flow)
	return box


func _build_diary() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var head := Label.new()
	head.add_theme_font_size_override("font_size", 13)
	diary_head = head
	box.add_child(head)
	var line := ColorRect.new()
	line.color = Color(INK2, 0.6)
	line.custom_minimum_size = Vector2(0, 1)
	box.add_child(line)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 130)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	diary_box = VBoxContainer.new()
	diary_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	diary_box.add_theme_constant_override("separation", 4)
	scroll.add_child(diary_box)
	return box


# ----------------------------------------------------------------- stage ---
func _build_stage() -> Control:
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 14)

	stage_scroll = ScrollContainer.new()
	stage_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(stage_scroll)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 8)
	stage_inner = inner
	stage_scroll.add_child(inner)

	# the plate
	plate_panel = PanelContainer.new()
	plate_panel.add_theme_stylebox_override("panel", _style(PAPER2, INK, 2, 0))
	var plate_v := VBoxContainer.new()
	plate_v.add_theme_constant_override("separation", 0)
	plate_panel.add_child(plate_v)
	# three ways of seeing a scene: first-person, bird's-eye, scroll
	view_row = HBoxContainer.new()
	view_row.add_theme_constant_override("separation", 6)
	view_row.visible = false
	plate_v.add_child(view_row)
	plate_view = preload("res://scripts/plate_view.gd").new()
	plate_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plate_v.add_child(plate_view)
	hot_layer = Control.new()
	hot_layer.name = "Hotspots"
	hot_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	hot_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate_view.add_child(hot_layer)
	figure_layer = Control.new()
	figure_layer.name = "Speakers"
	figure_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	figure_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate_view.add_child(figure_layer)
	figure_mark = preload("res://scripts/figure_mark.gd").new()
	figure_mark.visible = false
	figure_layer.add_child(figure_mark)
	plate_view.resized.connect(_rehot)
	var cap_bar := PanelContainer.new()
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(CARD, 0.6)
	csb.border_color = INK
	csb.border_width_top = 1
	csb.set_content_margin_all(6)
	cap_bar.add_theme_stylebox_override("panel", csb)
	plate_caption = Label.new()
	plate_caption.add_theme_font_size_override("font_size", 12)
	plate_caption.add_theme_color_override("font_color", INK2)
	plate_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap_bar.add_child(plate_caption)
	plate_v.add_child(cap_bar)
	# a subtitle under the picture: the line being spoken stays beside the
	# face that says it, even when the transcript below has scrolled away
	speak_strip = PanelContainer.new()
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color("fff8e6")
	ssb.border_color = Color("a8842e")
	ssb.border_width_top = 1
	ssb.set_content_margin_all(7)
	speak_strip.add_theme_stylebox_override("panel", ssb)
	speak_label = RichTextLabel.new()
	speak_label.bbcode_enabled = true
	speak_label.fit_content = true
	speak_label.scroll_active = false
	speak_label.add_theme_font_size_override("normal_font_size", 14)
	speak_label.add_theme_color_override("default_color", INK)
	speak_strip.add_child(speak_label)
	speak_strip.visible = false
	plate_v.add_child(speak_strip)
	plate_panel.visible = false
	inner.add_child(plate_panel)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 10)
	scene_title = Label.new()
	scene_title.add_theme_font_size_override("font_size", 20)
	scene_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(scene_title)
	scene_zh = Label.new()
	scene_zh.add_theme_font_size_override("font_size", 16)
	scene_zh.add_theme_color_override("font_color", VERM)
	scene_zh.clip_text = true
	scene_zh.custom_minimum_size = Vector2(0, 0)
	scene_zh.size_flags_horizontal = Control.SIZE_SHRINK_END
	title_row.add_child(scene_zh)
	inner.add_child(title_row)

	rule = Control.new()
	rule.custom_minimum_size = Vector2(0, 3)
	rule.draw.connect(_draw_rule)
	inner.add_child(rule)

	body_text = RichTextLabel.new()
	body_text.bbcode_enabled = true
	body_text.fit_content = true
	body_text.scroll_active = false
	body_text.selection_enabled = false
	body_text.meta_clicked.connect(_on_meta_clicked)
	body_text.add_theme_font_size_override("normal_font_size", 16)
	body_text.add_theme_color_override("default_color", INK)
	body_text.add_theme_constant_override("line_separation", 6)
	body_text.custom_minimum_size = Vector2(0, 120)
	inner.add_child(body_text)

	# what you found by looking closely at the plate
	hot_box = VBoxContainer.new()
	hot_box.add_theme_constant_override("separation", 4)
	hot_box.visible = false
	inner.add_child(hot_box)

	sim_box = VBoxContainer.new()
	sim_box.add_theme_constant_override("separation", 6)
	inner.add_child(sim_box)

	note_text = RichTextLabel.new()
	note_text.bbcode_enabled = true
	note_text.fit_content = true
	note_text.scroll_active = false
	note_text.add_theme_font_size_override("normal_font_size", 13)
	note_text.add_theme_color_override("default_color", INK2)
	note_text.custom_minimum_size = Vector2(0, 0)
	inner.add_child(note_text)

	# the outcome of a side bet, said plainly (won / lost)
	gamble_box = VBoxContainer.new()
	gamble_box.add_theme_constant_override("separation", 4)
	inner.add_child(gamble_box)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 10)
	inner.add_child(spacer)

	errand_box = VBoxContainer.new()
	errand_box.add_theme_constant_override("separation", 6)
	inner.add_child(errand_box)

	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 8)
	inner.add_child(choices_box)

	ask_box = VBoxContainer.new()
	ask_box.add_theme_constant_override("separation", 6)
	var ask_label := Label.new()
	ask_label.name = "lbl"
	ask_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ask_label.add_theme_font_size_override("font_size", 13)
	ask_label.add_theme_color_override("font_color", INK2)
	ask_box.add_child(ask_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	ask_input = LineEdit.new()
	ask_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ask_input.add_theme_font_size_override("font_size", 14)
	ask_input.text_submitted.connect(func(_t): _submit_words())
	row.add_child(ask_input)
	ask_button = Button.new()
	ask_button.add_theme_font_size_override("font_size", 14)
	ask_button.pressed.connect(_submit_words)
	row.add_child(ask_button)
	ask_box.add_child(row)
	ask_box.visible = false
	inner.add_child(ask_box)
	return margin


func _draw_rule() -> void:
	var w := rule.size.x
	var y := 1.0
	var x := 0.0
	while x < w:
		rule.draw_line(Vector2(x, y), Vector2(minf(x + 40, w), y), Color(INK, 0.75), 3.0)
		rule.draw_line(Vector2(minf(x + 46, w), y), Vector2(minf(x + 80, w), y), Color(INK, 0.75), 3.0)
		x += 80.0


# -------------------------------------------------------------- rendering ---
func _refresh_counters() -> void:
	var zh: bool = game.lang == "zh"
	if back_button:
		back_button.visible = game.can_back()
		back_button.tooltip_text = "返回上一幕 Back" if zh else "Back one scene"
	title_label.text = "藍瓶貢使 · The Blue Vase" if zh else "The Blue Vase · 藍瓶貢使"
	sub_label.text = ("英倫商人叩闕紫禁城 — 乾隆五十八年（1793），取材《職貢圖》英吉利國夷人畫像" if zh
		else "An English trader's journey to the Forbidden City — Qianlong 58 (1793), after the 職貢圖 portrait")
	lang_button.text = "EN" if compact and not zh else ("中" if compact else ("English" if zh else "中文"))
	snd_button.text = ("靜" if not sound.enabled else "音") if compact else (_t("sndOff") if not sound.enabled else _t("sndOn"))
	refs_button.text = "註" if compact else _t("refsBtn")
	deadline_label.text = _t("deadline")

	var day := int(game.state["day"])
	day_label.text = ("第 %d 日" % day) if zh else ("Day %d" % day)

	portrait_caption.text = _t("lblCap")
	gifts_head.text = _t("lblGifts")
	diary_head.text = _t("lblDiary")
	ask_box.get_node("lbl").text = _t("askLabel")
	ask_button.text = _t("askBtn")
	ask_input.placeholder_text = _t("askPh")

	for key in stat_rows:
		var row: Dictionary = stat_rows[key]
		var cap: Label = row["cap"]
		var value: Label = row["value"]
		var fill: ColorRect = row["fill"]
		var bar: Panel = row["bar"]
		var v := 0
		match key:
			"silver":
				v = int(game.state["silver"])
				cap.text = _t("lblSilver")
				value.text = ("紋銀%d両" % v) if zh else ("%d taels" % v)
			"face":
				v = int(game.state["face"])
				cap.text = _t("lblFace")
				value.text = str(v)
			"favor":
				v = int(game.state["favor"])
				cap.text = _t("lblFavor")
				value.text = str(v)
			"health":
				v = int(game.state["health"])
				cap.text = _t("lblHealth")
				value.text = str(v)
		var pct := 50.0
		if key == "silver":
			pct = clampf(float(v) / 1200.0 * 100.0, 2.0, 100.0)
		else:
			pct = clampf(float(v), 0.0, 100.0)
		bar.set_meta("pct", pct)
		_size_fill(bar, fill)

	for c in gifts_flow.get_children():
		c.queue_free()
	for g in game.state["gifts"]:
		var chip := PanelContainer.new()
		var spent: bool = g.get("spent", false)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(CARD, 0.7) if not spent else Color(CARD, 0.3)
		sb.border_color = Color(INK2, 0.9) if not spent else Color(INK2, 0.4)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(10)
		sb.set_content_margin_all(4)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		chip.add_theme_stylebox_override("panel", sb)
		var l := Label.new()
		l.text = str(g.get("nZh" if zh else "n", ""))
		l.add_theme_font_size_override("font_size", 11)
		if spent:
			l.add_theme_color_override("font_color", Color(INK2, 0.4))
			l.text = str(g.get("nZh" if zh else "n", "")) + " ✕"
		chip.add_child(l)
		gifts_flow.add_child(chip)
	_render_ledger()
	_render_secrets()


func _t(key: String) -> String:
	var zh: bool = game.lang == "zh"
	match key:
		"sndOn":
			return "音效：開" if zh else "Sound: on"
		"sndOff":
			return "音效：關" if zh else "Sound: off"
		"refsBtn":
			return "史註" if zh else "References"
		"deadline":
			return "日 · 萬壽覲見之限：第 52 日" if zh else "/ audience before Day 52"
		"lblCap":
			return "英吉利國夷人 · 仿乾隆《職貢圖》彩繪絹本" if zh else "英吉利國夷人 · after 職貢圖, Qianlong album"
		"lblGifts":
			return "呈進禮物" if zh else "Presents 禮物"
		"lblDiary":
			return "行紀" if zh else "Diary 日記"
		"lblSilver":
			return "紋銀" if zh else "Silver 銀両"
		"lblFace":
			return "面子" if zh else "Face 面子"
		"lblFavor":
			return "聖眷" if zh else "Imperial Favor 聖眷"
		"lblHealth":
			return "體力" if zh else "Health"
		"askLabel":
			return "……或自陳己見——親自作答（只動儀態；史實不移）" if zh else "…or speak for yourself — type your own answer (manner only; history holds its course)"
		"askBtn":
			return "說" if zh else "Say it"
		"askPh":
			return "用自己的話，寫下你的回答……" if zh else "Write your own answer in your own words…"
		"askContinue":
			return "續" if zh else "Continue"
		"taels":
			return "両銀" if zh else "taels"
		"face":
			return "面子" if zh else "face"
		"favor":
			return "聖眷" if zh else "favor"
		"health":
			return "體力" if zh else "health"
		"days":
			return "日" if zh else "days"
	return key


func _on_diary(en: String, zh: String) -> void:
	_render_diary()
	_refresh_counters()


func _render_diary() -> void:
	for c in diary_box.get_children():
		c.queue_free()
	var zh: bool = game.lang == "zh"
	for pair in game.state.get("logged", []):
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", INK2)
		l.text = ("第 %d 日 — " % int(game.state["day"])) + str(pair[1] if zh else pair[0])
		diary_box.add_child(l)


func _show_scene(scene_id: String) -> void:
	_scene_gen += 1
	var gen := _scene_gen
	var node: Dictionary = game.node_of(scene_id)
	var zh: bool = game.lang == "zh"

	scene_title.text = str(node.get("zh", node.get("t", ""))) if zh else str(node.get("t", ""))
	scene_zh.text = "" if zh else (" · " + str(node.get("zh", "")) if node.has("zh") else "")

	var text := str(node.get("textZh", node.get("text", ""))) if zh else str(node.get("text", ""))
	var echo: Variant = game.state.get("echo")
	if echo is Dictionary and str((echo as Dictionary).get("en", "")) != "":
		text = str((echo as Dictionary).get("zh", "")) if zh else str((echo as Dictionary).get("en", ""))
		if zh:
			text = str((echo as Dictionary).get("zh", text)) + "\n\n" + str(node.get("textZh", node.get("text", "")))
		else:
			text = str((echo as Dictionary).get("en", text)) + "\n\n" + str(node.get("text", ""))
	game.state["echo"] = null
	var reply := ""
	if game.awaiting_continue and not game.pending_reply.is_empty():
		var said := "You said: " if not zh else "你說："
		var heard := str(game.pending_reply.get("zh" if zh else "en", ""))
		reply = "\n\n[color=#a63a2a][b]%s[/b][/color]%s\n[color=#3a6b9c]%s[/color]" % [
			said, _escape(str(game.pending_reply.get("you", ""))), _escape(heard)]
	body_text.text = _rich(text) + reply
	stage_scroll.scroll_vertical = 0

	var note := str(node.get("histZh", node.get("histNote", ""))) if zh else str(node.get("histNote", ""))
	note_text.text = _rich(note) if note != "" else ""
	note_text.visible = note != ""

	_render_plate(node)
	_update_map(node)
	_build_choices(node)
	_push_state()
	for c in sim_box.get_children():
		c.queue_free()
	if speak_strip != null:
		speak_strip.visible = false
	for c in hot_box.get_children():
		c.queue_free()
	hot_box.visible = false
	for c in gamble_box.get_children():
		c.queue_free()
	ask_box.visible = bool(node.get("ask", false)) and not game.awaiting_continue

	var sim: Array = game.sim_turns(node)
	if not sim.is_empty():
		await _run_sim(sim, false, gen)
	elif not game.awaiting_continue:
		game.speak_cue(node)
	_refresh_counters()
	_render_diary()
	_push_state()


func _render_plate(node: Dictionary) -> void:
	var panel: String = game.panel_of(node)
	var views: Array = (game.meta.get("views", {}) as Dictionary).get(panel, [])
	if views.is_empty():
		_build_view_buttons([])
		_show_files((game.meta.get("plates", {}) as Dictionary).get(panel, []))
		plate_caption.text = str((game.meta.get("captions", {}) as Dictionary).get(panel, ""))
		_place_hotspots(panel)
		return
	if panel != _view_panel:
		_view_panel = panel
		_view_index = 0
	_view_index = clampi(_view_index, 0, views.size() - 1)
	_build_view_buttons(views)
	_apply_view(panel, views)


## Load whichever files a view names and put them on the plate.
func _show_files(files: Array) -> void:
	var textures: Array = []
	for path in files:
		if ResourceLoader.exists(str(path)):
			var tex: Texture2D = load(str(path))
			if tex != null and tex.get_width() > 0:
				textures.append(tex)
	plate_panel.visible = not textures.is_empty()
	plate_view.set_plates(textures)


func _build_view_buttons(views: Array) -> void:
	for b in view_buttons:
		if is_instance_valid(b):
			b.queue_free()
	view_buttons.clear()
	view_row.visible = views.size() > 1
	if views.size() <= 1:
		return
	var zh: bool = game.lang == "zh"
	for i in views.size():
		var v: Dictionary = views[i]
		var b := Button.new()
		b.text = str(v.get("zh" if zh else "en", ""))
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 12)
		b.custom_minimum_size = Vector2(0, 26)
		b.button_pressed = i == _view_index
		var target := i
		b.pressed.connect(func(): _set_view(target))
		view_row.add_child(b)
		view_buttons.append(b)


func _set_view(index: int) -> void:
	var node: Dictionary = game.node_of(game.current_id)
	var panel: String = game.panel_of(node)
	var views: Array = (game.meta.get("views", {}) as Dictionary).get(panel, [])
	if index < 0 or index >= views.size():
		return
	_view_index = index
	_apply_view(panel, views)
	sound.emit("click")
	_push_state()


func _apply_view(panel: String, views: Array) -> void:
	var v: Dictionary = views[_view_index]
	_show_files(v.get("files", []))
	plate_caption.text = str(v.get("caption", ""))
	for i in view_buttons.size():
		(view_buttons[i] as Button).button_pressed = i == _view_index
	_hide_figure()
	# the hotspots are drawn on the first-person picture, as in index.html
	_place_hotspots(panel if str(v.get("id", "")) == "fp" else "")


## The hotspots are placed on the picture, in its own coordinates.
func _place_hotspots(panel: String) -> void:
	_hot_panel = panel
	_hot_gen += 1
	for b in hot_buttons:
		if is_instance_valid(b):
			b.queue_free()
	hot_buttons.clear()
	if hot_layer == null:
		return
	var spots: Array = game.hotspots_for(panel)
	if spots.is_empty():
		return
	var rects: Array = plate_view.image_rects()
	if rects.is_empty():
		# the picture has not been laid out yet; ask again next frame
		var gen := _hot_gen
		await get_tree().process_frame
		if gen == _hot_gen:
			_place_hotspots(panel)
		return
	var art: Rect2 = rects[0]
	var zh: bool = game.lang == "zh"
	for h in spots:
		var button := Button.new()
		button.tooltip_text = str(h.get("nameZh", h.get("name", "")))
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.mouse_filter = Control.MOUSE_FILTER_STOP
		button.add_theme_stylebox_override("normal", _style(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0))
		button.add_theme_stylebox_override("hover", _style(Color(0.65, 0.23, 0.16, 0.16), Color(0.65, 0.23, 0.16, 0.7), 1, 0))
		button.add_theme_stylebox_override("pressed", _style(Color(0.65, 0.23, 0.16, 0.24), Color(0.65, 0.23, 0.16, 0.8), 1, 0))
		button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var at := art.position + Vector2(float(h.get("x", 0)) / 100.0 * art.size.x,
			float(h.get("y", 0)) / 100.0 * art.size.y)
		var sz := Vector2(float(h.get("w", 10)) / 100.0 * art.size.x,
			float(h.get("h", 10)) / 100.0 * art.size.y)
		button.position = at
		button.size = Vector2(maxf(sz.x, 18.0), maxf(sz.y, 18.0))
		var spot: Dictionary = h
		button.pressed.connect(func(): _reveal_hotspot(spot))
		hot_layer.add_child(button)
		hot_buttons.append(button)


func _rehot() -> void:
	if _hot_panel != "":
		_place_hotspots(_hot_panel)
	if _figure_role != "" and figure_mark != null and figure_mark.visible:
		_show_figure(_figure_role)


## Which figure in the plate belongs to a voice (index.html lights fpFig).
const FIGURE_ROLES := {
	"yamen": "viceroy", "pun": "punqua", "punYue": "punqua",
	"gloss": "priest", "qianlong": "emperor",
}
const FIGURE_NAMES := {
	"harlow": ["Harlow", "哈洛"], "king": ["King George III", "佐治三世"],
	"dundas": ["Mr Dundas", "鄧達斯"], "eic": ["The Chairman", "主席"],
	"emperor": ["The Emperor", "乾隆"], "priest": ["Father Poirot", "蒲若神父"],
	"viceroy": ["The Viceroy", "總督"], "punqua": ["Punqua", "潘啟官"],
	"macartney": ["Lord Macartney", "馬戛爾尼"],
}


## A dashed ring and a name over the figure who is speaking, so a player can
## tell who in the first-person scene has just said the line.
func _show_figure(role: String) -> void:
	_figure_role = role
	if figure_mark == null:
		return
	var node: Dictionary = game.node_of(game.current_id)
	var panel: String = game.panel_of(node)
	var views: Array = (game.meta.get("views", {}) as Dictionary).get(panel, [])
	if _view_index < 0 or _view_index >= views.size():
		_hide_figure()
		return
	var view: Dictionary = views[_view_index]
	if str(view.get("id", "")) not in ["fp", "plan"]:
		_hide_figure()
		return
	var want := str(FIGURE_ROLES.get(role, role))
	var hit: Dictionary = {}
	for f in view.get("figures", []):
		if str((f as Dictionary).get("role", "")) == want:
			hit = f
			break
	if hit.is_empty():
		_hide_figure()
		return
	var rects: Array = plate_view.image_rects()
	if rects.is_empty():
		return
	var art: Rect2 = rects[0]
	var at := art.position + Vector2(float(hit.get("x", 0)) * art.size.x,
		float(hit.get("y", 0)) * art.size.y)
	var sz := Vector2(float(hit.get("w", 0)) * art.size.x,
		float(hit.get("h", 0)) * art.size.y)
	figure_mark.position = at
	figure_mark.size = Vector2(maxf(sz.x, 24.0), maxf(sz.y, 24.0))
	var names: Array = FIGURE_NAMES.get(want, [want.capitalize(), ""])
	figure_mark.label_text = str(names[0] if game.lang != "zh" else names[1])
	figure_mark.visible = true
	figure_mark.queue_redraw()


func _hide_figure() -> void:
	_figure_role = ""
	if figure_mark != null:
		figure_mark.visible = false


func _reveal_hotspot(h: Dictionary) -> void:
	var found: Dictionary = game.reveal_hotspot(h)
	var zh: bool = game.lang == "zh"
	var line := RichTextLabel.new()
	line.bbcode_enabled = true
	line.fit_content = true
	line.scroll_active = false
	line.add_theme_font_size_override("normal_font_size", 14)
	line.add_theme_color_override("default_color", INK2)
	line.text = "[font_size=10][color=#a8842e]%s[/color][/font_size] %s" % [
		str(h.get("name", "")).to_upper(), _escape(str(found["zh"] if zh else found["en"]))]
	hot_box.add_child(line)
	hot_box.visible = true
	_refresh_counters()
	_push_state()


func _debug_act() -> void:
	for i in 20:
		await get_tree().process_frame
	if _choice_after >= 0:
		game.take_choice(game.current_id, _choice_after)
	if _say_after != "":
		game.submit_words(_say_after)
		await get_tree().create_timer(0.2).timeout
		if game.awaiting_continue and not ("--wait" in OS.get_cmdline_user_args()):
			game.continue_after_words()



func _resize_plates() -> void:
	if plate_view:
		plate_view.relayout()


func _update_map(node: Dictionary) -> void:
	var pos: Variant = node.get("map")
	map_panel.visible = pos is Array
	if not map_panel.visible:
		return
	map_view.route = str(game.state.get("route", ""))
	map_view.marker = Vector2(float(pos[0]), float(pos[1]))
	map_view.queue_redraw()


func _build_choices(node: Dictionary) -> void:
	_choice_actions.clear()
	for c in choices_box.get_children():
		choices_box.remove_child(c)
		c.queue_free()
	for c in errand_box.get_children():
		errand_box.remove_child(c)
		c.queue_free()
	var zh: bool = game.lang == "zh"
	if game.awaiting_continue:
		_add_choice("↻ " + _t("askContinue"), "", "", false, 0,
			func(): game.continue_after_words())
		return
	var index := 0
	for c in node.get("choices", []):
		var label := str(c.get("labelZh", c.get("label", ""))) if zh else str(c.get("label", ""))
		var hint := str(c.get("hintZh", c.get("hint", ""))) if zh else str(c.get("hint", ""))
		if c.has("gamble"):
			var gh: String = game.gamble_hint(c["gamble"])
			hint = gh if hint == "" else hint + " · " + gh
		var fx := ""
		if c.has("diff"):
			fx = _fx_text(c["diff"])
		if str(c.get("fxText", "")) != "":
			fx = str(c["fxText"])
		var ok: bool = game.choice_affordable(c)
		var laid: bool = c.has("gamble") and game.bet_laid(game.current_id, index)
		if laid:
			ok = false
		var i := index
		_add_choice(label, hint, fx, not ok, index + 1,
			func(): game.take_choice(game.current_id, i))
		index += 1
	_build_errands(node)


## "You can send someone": the companions of index.html, as errands.
func _build_errands(node: Dictionary) -> void:
	var comps: Array = node.get("companions", [])
	if comps.is_empty():
		return
	var zh: bool = game.lang == "zh"
	var head := Label.new()
	head.text = "可以差遣 · You can send someone" if not zh else "可以差遣"
	head.add_theme_font_size_override("font_size", 12)
	head.add_theme_color_override("font_color", INK2)
	errand_box.add_child(head)
	for i in comps.size():
		var c: Dictionary = comps[i]
		var done: bool = game.errand_done(game.current_id, i)
		var open: bool = game.companion_available(game.current_id, i)
		var who := str(c.get("whoZh" if zh else "who", ""))
		var what := str(c.get("whatZh" if zh else "what", ""))
		var cost := str(c.get("costText", ""))
		var label := ("請 " if zh else "Send ") + who
		if done:
			label = ("✓ " if zh else "✓ sent ") + who
		var hint := what if cost == "" else "%s · %s" % [what, cost]
		_add_errand(label, hint, done, not open, i)


## A reply: a panel, a button that fills it, and a label that lets the click
## through — the height follows the words, never the other way round.
func _add_choice(label: String, hint: String, fx: String, disabled: bool, number: int, action: Callable) -> void:
	var row := PanelContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var normal := _style(Color(CARD, 0.65), INK, 1, 0)
	var hover := _style(INK, INK, 1, 0)
	var muted := _style(Color(CARD, 0.3), Color(INK, 0.4), 1, 0)
	row.add_theme_stylebox_override("panel", muted if disabled else normal)

	var button := Button.new()
	button.flat = true
	button.disabled = disabled
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	row.add_child(button)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 9)
	margin.add_theme_constant_override("margin_bottom", 9)
	row.add_child(margin)

	var text := RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = true
	text.scroll_active = false
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_theme_font_size_override("normal_font_size", 15)
	text.add_theme_color_override("default_color", Color(INK, 0.45) if disabled else INK)
	text.add_theme_constant_override("line_separation", 2)
	var body := ""
	if number > 0:
		body = "[b]%d.[/b]  %s" % [number, _escape(label)]
	else:
		body = "[b]%s[/b]" % _escape(label)
	if hint != "":
		body += "\n[font_size=12][color=#6a5f52]%s[/color][/font_size]" % _escape(hint)
	if fx != "":
		body += "\n[font_size=12][color=#a8842e]◆ %s[/color][/font_size]" % _escape(fx)
	text.text = body
	margin.add_child(text)

	if not disabled:
		button.mouse_entered.connect(func():
			row.add_theme_stylebox_override("panel", hover)
			text.add_theme_color_override("default_color", PAPER))
		button.mouse_exited.connect(func():
			row.add_theme_stylebox_override("panel", normal)
			text.add_theme_color_override("default_color", INK))
	if not disabled:
		_choice_actions.append(action)
	choices_box.add_child(row)


## An errand: a slighter reply than a choice, and never on the number keys.
func _add_errand(label: String, hint: String, done: bool, disabled: bool, index: int) -> void:
	var row := PanelContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var normal := _style(Color(CARD, 0.35), Color(INK2, 0.55), 1, 0)
	var hover := _style(Color("3d5c45"), Color("3d5c45"), 1, 0)
	var muted := _style(Color(CARD, 0.2), Color(INK2, 0.3), 1, 0)
	row.add_theme_stylebox_override("panel", muted if disabled else normal)
	var button := Button.new()
	button.flat = true
	button.disabled = disabled
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(func(): game.send_companion(game.current_id, index))
	row.add_child(button)
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	row.add_child(margin)
	var text := RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = true
	text.scroll_active = false
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_theme_font_size_override("normal_font_size", 13)
	text.add_theme_color_override("default_color", Color(INK, 0.45) if disabled else INK2)
	text.add_theme_constant_override("line_separation", 1)
	var body := "[b]%s[/b]" % _escape(label)
	if hint != "":
		body += "\n[font_size=11][color=#6a5f52]%s[/color][/font_size]" % _escape(hint)
	text.text = body
	margin.add_child(text)
	if not disabled:
		button.mouse_entered.connect(func():
			row.add_theme_stylebox_override("panel", hover)
			text.add_theme_color_override("default_color", PAPER))
		button.mouse_exited.connect(func():
			row.add_theme_stylebox_override("panel", normal)
			text.add_theme_color_override("default_color", INK2))
	errand_box.add_child(row)


func _fx_text(diff: Dictionary) -> String:
	var bits: Array = []
	if diff.has("silver"):
		bits.append(("%+d " % int(diff["silver"])) + _t("taels"))
	if diff.has("face"):
		bits.append("%+d %s" % [int(diff["face"]), _t("face")])
	if diff.has("favor"):
		bits.append("%+d %s" % [int(diff["favor"]), _t("favor")])
	if diff.has("health"):
		bits.append("%d %s" % [int(diff["health"]), _t("health")])
	if diff.has("day"):
		bits.append("+%d %s" % [int(diff["day"]), _t("days")])
	return " · ".join(bits)


# ------------------------------------------------------------------- sim ---
func _run_sim(turns: Array, blocking: bool, gen := -1) -> void:
	if blocking:
		# a reply spoken now silences whatever the scene was still saying
		_scene_gen += 1
		gen = _scene_gen
	elif gen < 0:
		gen = _scene_gen
	# never speak inside the click that started the scene: hand the frame
	# back first, so the page stays responsive while the voice engine wakes
	await get_tree().process_frame
	if gen != _scene_gen:
		return
	var zh: bool = game.lang == "zh"
	voice.stop()
	for t in turns:
		if gen != _scene_gen:
			return
		var role := str(t.get("role", "harlow"))
		var who := role
		var profile: Dictionary = (game.meta.get("voices", {}) as Dictionary).get(role, {})
		if not profile.is_empty():
			who = str(profile.get("whoZh" if zh else "who", role))
		if str(t.get("whoZh" if zh else "who", "")) != "":
			who = str(t.get("whoZh" if zh else "who"))
		var body := str(t.get("zh", t.get("en", t.get("say", "")))) if zh else str(t.get("en", t.get("zh", t.get("say", ""))))
		if body.strip_edges() == "":
			body = str(t.get("say", ""))
		var say := str(t.get("say", ""))
		if say == "":
			say = body
		game.note_turn(t)
		# the words are on the page at once; only the voice may lag behind
		var line := _add_sim_line(who, body, role)
		_show_figure(role)
		voice.say(say, role, body if body != say else "")
		var heard := false
		if voice.enabled and voice.available:
			heard = await _await_voice_start(role, 1.8)
			if gen != _scene_gen:
				return
		if heard:
			# a voice that begins but never reports its end must not hold the
			# exchange hostage: wait no longer than the line could take
			await _await_voice_end(role, clampf(2.0 + body.length() * 0.08, 3.0, 14.0))
		else:
			await get_tree().create_timer(clampf(1.1 + body.length() * 0.05, 1.1, 8.0)).timeout
		if gen != _scene_gen:
			return
	if gen != _scene_gen:
		return
	_hide_figure()
	if speak_strip != null:
		speak_strip.visible = false
	if blocking:
		game.sim_finished()


func _add_sim_line(who: String, body: String, role: String) -> RichTextLabel:
	var line := RichTextLabel.new()
	line.bbcode_enabled = true
	line.fit_content = true
	line.scroll_active = false
	line.add_theme_font_size_override("normal_font_size", 15)
	line.add_theme_color_override("default_color", _sim_colour(role))
	line.text = "[font_size=10][color=#a8842e]%s[/color][/font_size]\n%s" % [who.to_upper(), _escape(body)]
	sim_box.add_child(line)
	if speak_strip != null:
		speak_label.text = "[font_size=10][color=#a8842e]%s[/color][/font_size]  %s" % [
			who.to_upper(), _escape(body)]
		speak_strip.visible = true
	_push_state()
	return line


## Wait for this role's voice to begin (or for the server to admit it is gone).
func _await_voice_start(role: String, timeout: float) -> bool:
	var heard := {"ok": false}
	var on_start := func(r: String) -> void:
		if r == role:
			heard["ok"] = true
	voice.started.connect(on_start)
	var waited := 0.0
	while not heard["ok"] and waited < timeout and voice.available:
		await get_tree().process_frame
		waited += get_process_delta_time()
	voice.started.disconnect(on_start)
	return bool(heard["ok"])


func _await_voice_end(role: String, timeout: float) -> void:
	# the voice may already have ended while the previous wait was finishing
	if not voice.busy() or voice.current() != role:
		return
	var done := {"ok": false}
	var on_end := func(r: String) -> void:
		if r == role or r == "":
			done["ok"] = true
	voice.finished.connect(on_end)
	var waited := 0.0
	while not done["ok"] and waited < timeout:
		await get_tree().process_frame
		waited += get_process_delta_time()
	voice.finished.disconnect(on_end)


func _sim_colour(role: String) -> Color:
	match role:
		"harlow":
			return VERM
		"emperor", "yamen":
			return Color("6b4a16")
		"priest", "gloss", "pun", "punYue", "gloss ":
			return INDIGO
	return INK


# ---------------------------------------------------------------- words ----
func _submit_words() -> void:
	var words := ask_input.text.strip_edges()
	if words == "":
		return
	ask_input.text = ""
	game.submit_words(words)


func _on_words_replied(_you: String, _npc: String) -> void:
	_show_scene(game.current_id)


func _on_choices_changed() -> void:
	_build_choices(game.node_of(game.current_id))
	_refresh_counters()
	_push_state()


func _on_gambled(_index: int, win: bool, en: String, zh: String) -> void:
	var line := RichTextLabel.new()
	line.bbcode_enabled = true
	line.fit_content = true
	line.scroll_active = false
	line.add_theme_font_size_override("normal_font_size", 14)
	var zh_mode: bool = game.lang == "zh"
	var head := "You won." if win else "You lost."
	if zh_mode:
		head = "你贏了。" if win else "你輸了。"
	line.add_theme_color_override("default_color", Color("3d5c45") if win else VERM)
	line.text = "[b]%s[/b]  %s" % [head, _escape(str(zh if zh_mode else en))]
	gamble_box.add_child(line)
	_push_state()


func _on_speech(line: String, role: String) -> void:
	voice.say(line, role)


# ------------------------------------------------------------------ refs ---
func _build_refs_regex() -> void:
	_ref_re = RegEx.new()
	var terms: Array = []
	_ref_keys.clear()
	var links: Dictionary = game.meta.get("reflinks", {})
	var list: Array = links.get(game.lang, links.get("en", []))
	for entry in list:
		for term in entry.get("terms", []):
			terms.append([str(term), str(entry.get("k", ""))])
	terms.sort_custom(func(a, b): return a[0].length() > b[0].length())
	var pattern := ""
	for pair in terms:
		if pattern != "":
			pattern += "|"
		pattern += _regex_escape(str(pair[0]))
	if pattern == "":
		_ref_re = null
		return
	_ref_re.compile("(" + pattern + ")")
	_ref_keys = terms


func _regex_escape(s: String) -> String:
	var out := ""
	for ch in s:
		if "\\^$.|?*+()[]{}".contains(ch):
			out += "\\" + ch
		else:
			out += ch
	return out


func _rich(text: String) -> String:
	if text == "":
		return ""
	if _ref_re == null:
		return _escape(text)
	var out := ""
	var last := 0
	var n := 0
	for m in _ref_re.search_all(text):
		var start := m.get_start()
		out += _escape(text.substr(last, start - last))
		var hit := m.get_string()
		var key := ""
		for pair in _ref_keys:
			if pair[0] == hit:
				key = pair[1]
				break
		n += 1
		out += "[color=#3a6b9c][url=%s]%s[/url][/color][color=#a63a2a][font_size=9][%d][/font_size][/color]" % [key, _escape(hit), n]
		last = m.get_end()
	out += _escape(text.substr(last))
	return out


func _escape(text: String) -> String:
	return text.replace("[", "[lb]")


func _on_meta_clicked(meta: Variant) -> void:
	_open_popup_at(str(meta), get_global_mouse_position())


func _open_popup_at(key: String, pos: Vector2) -> void:
	var entry: Dictionary = {}
	var refs: Dictionary = game.meta.get("refs", {})
	for r in refs.get(game.lang, refs.get("en", [])):
		if str(r.get("k", "")) == key:
			entry = r
			break
	if entry.is_empty():
		return
	pop_title.text = str(entry.get("t", ""))
	pop_body.text = str(entry.get("b", ""))
	pop_cite.text = str(entry.get("cite", ""))
	pop_layer.visible = true
	pop_panel.position = Vector2(clampf(pos.x + 14, 8, maxf(get_viewport_rect().size.x - 370, 8)),
		clampf(pos.y + 10, 8, maxf(get_viewport_rect().size.y - 320, 8)))


func _build_popup() -> void:
	pop_layer = Control.new()
	pop_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	pop_layer.visible = false
	pop_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	pop_layer.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			pop_layer.visible = false)
	add_child(pop_layer)
	pop_panel = PanelContainer.new()
	pop_panel.custom_minimum_size = Vector2(340, 0)
	pop_panel.add_theme_stylebox_override("panel", _style(PAPER, INK, 2, 14))
	pop_layer.add_child(pop_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	pop_panel.add_child(box)
	pop_title = Label.new()
	pop_title.add_theme_font_size_override("font_size", 14)
	pop_title.add_theme_color_override("font_color", VERM)
	pop_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(pop_title)
	pop_body = Label.new()
	pop_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pop_body.add_theme_font_size_override("font_size", 13)
	pop_body.add_theme_color_override("font_color", INK2)
	pop_body.custom_minimum_size = Vector2(310, 0)
	box.add_child(pop_body)
	pop_cite = Label.new()
	pop_cite.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pop_cite.add_theme_font_size_override("font_size", 11)
	pop_cite.add_theme_color_override("font_color", Color(INK2, 0.75))
	pop_cite.custom_minimum_size = Vector2(310, 0)
	box.add_child(pop_cite)


func _build_refs_modal() -> void:
	refs_overlay = PanelContainer.new()
	refs_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	refs_overlay.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(INK, 0.55)
	refs_overlay.add_theme_stylebox_override("panel", sb)
	add_child(refs_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	refs_overlay.add_child(center)

	var card := PanelContainer.new()
	refs_card = card
	card.custom_minimum_size = Vector2(640, 0)
	card.add_theme_stylebox_override("panel", _style(PAPER, INK, 2, 22))
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	center.add_child(card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)

	var head := HBoxContainer.new()
	ref_title = Label.new()
	ref_title.add_theme_font_size_override("font_size", 19)
	ref_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(ref_title)
	var close := Button.new()
	close.text = "✕"
	close.custom_minimum_size = Vector2(30, 30)
	close.pressed.connect(func():
		refs_overlay.visible = false
		_push_state())
	head.add_child(close)
	box.add_child(head)

	refs_scroll = ScrollContainer.new()
	refs_scroll.custom_minimum_size = Vector2(0, 480)
	refs_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(refs_scroll)
	refs_list = VBoxContainer.new()
	refs_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	refs_list.add_theme_constant_override("separation", 4)
	refs_scroll.add_child(refs_list)


func _show_refs() -> void:
	for c in refs_list.get_children():
		c.queue_free()
	var zh: bool = game.lang == "zh"
	# The card must fit the page it is drawn on: on a phone a fixed 640-pixel
	# card put the close button off-screen and made the panel unusable.
	var vp := get_viewport_rect().size
	refs_card.custom_minimum_size = Vector2(minf(640.0, maxf(vp.x - 28.0, 260.0)), 0)
	refs_scroll.custom_minimum_size = Vector2(0, minf(480.0, maxf(vp.y - 150.0, 200.0)))
	ref_title.text = "史註 · Historical References" if zh else "Historical References · 史註"
	var refs: Dictionary = game.meta.get("refs", {})
	for r in refs.get(game.lang, refs.get("en", [])):
		var h := Label.new()
		h.text = str(r.get("t", ""))
		h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.add_theme_font_size_override("font_size", 15)
		h.add_theme_color_override("font_color", VERM)
		refs_list.add_child(h)
		var p := Label.new()
		p.text = str(r.get("b", ""))
		p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p.add_theme_font_size_override("font_size", 13)
		p.add_theme_color_override("font_color", INK2)
		refs_list.add_child(p)
		var c := Label.new()
		c.text = str(r.get("cite", ""))
		c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.add_theme_font_size_override("font_size", 12)
		c.add_theme_color_override("font_color", Color(INK2, 0.75))
		refs_list.add_child(c)
	_add_about_block(zh)
	refs_overlay.visible = true
	_push_state()


## The About note asked of every project page: the historical setting, the
## three grades of evidence, and the tools that helped make the build.  It sits
## at the foot of the references so it is read where the citations are.
func _add_about_block(zh: bool) -> void:
	var rule := HSeparator.new()
	refs_list.add_child(rule)
	var head := Label.new()
	head.text = "關於本作 · About this game" if zh else "About this game · 關於本作"
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_theme_font_size_override("font_size", 15)
	head.add_theme_color_override("font_color", VERM)
	refs_list.add_child(head)
	var legend := Label.new()
	legend.text = "據 attested · 推斷 inferred · 設 dramatised"
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.add_theme_font_size_override("font_size", 12)
	legend.add_theme_color_override("font_color", Color(INK2, 0.8))
	refs_list.add_child(legend)
	var paragraphs: Array = []
	if zh:
		paragraphs = [
			"《藍瓶貢使》是設定於 1793 年馬戛爾尼使團覲見乾隆期間的歷史小說；其時西洋貿易限於廣州，熱河的一次覲見承載了十年外交的重量。",
			"遊戲背後的每條史實均在證據表中分級：據（有具名出處與頁碼）、推斷（由史料重建，並標明為推斷）、設（為遊戲虛構，不得進入史註）。",
			"故事與程式以 AI 編程代理（OpenCode）協助完成，自由作答的回覆在設有 API key 時使用 OpenAI gpt-4o-mini（否則由遊戲自行判讀語氣），瀏覽器審查使用 Playwright MCP；史學判斷與最終文字均由作者負責。",
		]
	else:
		paragraphs = [
			"The Blue Vase is a work of historical fiction set during Lord Macartney's embassy to the Qianlong Emperor in 1793, when Western trade was confined to Canton and a single audience at Ch'eng-te carried the weight of a decade of diplomacy.",
			"Every historical statement behind the game is graded in the evidence table: 據 (attested, with a named source and locator), 推斷 (inferred from attested material, and marked as inference), and 設 (invented for play, and kept out of the historical notes).",
			"The story and code were built with an AI coding agent (OpenCode), the free-answer replies use OpenAI gpt-4o-mini when a key is configured (otherwise the game reads the tone itself), and the browser audits used Playwright MCP; the historical judgements and the final wording are the author's.",
		]
	for body in paragraphs:
		var p := Label.new()
		p.text = str(body)
		p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p.add_theme_font_size_override("font_size", 12)
		p.add_theme_color_override("font_color", INK2)
		refs_list.add_child(p)


# ---------------------------------------------------------------- toggles --
## The numbered keys pick replies, as they do in template.html.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		if refs_overlay and refs_overlay.visible:
			refs_overlay.visible = false
			_push_state()
		elif pop_layer and pop_layer.visible:
			pop_layer.visible = false
		return
	if event.keycode == KEY_B and game.can_back():
		_go_back()
		return
	var n := int(event.keycode) - int(KEY_1)
	if n >= 0 and n < _choice_actions.size():
		_choice_actions[n].call()


## A tiny JS bridge so the browser tests can drive the game the way a
## player would, and read what the stage is showing.  Only with ?dev=1.
func _expose_web_api() -> void:
	var win = JavaScriptBridge.get_interface("window")
	var api = JavaScriptBridge.create_object("Object")
	# the callbacks must stay referenced on this side, or the browser holds
	# a function that no longer has anything behind it
	_js_choose = JavaScriptBridge.create_callback(func(args): return _web_choose(args))
	_js_goto = JavaScriptBridge.create_callback(func(args): return _web_goto(args))
	_js_lang = JavaScriptBridge.create_callback(func(_args): _toggle_lang(); return game.lang)
	_js_state = JavaScriptBridge.create_callback(func(_args): return JSON.stringify(_state_snapshot()))
	_js_back = JavaScriptBridge.create_callback(func(_args): _go_back(); return null)
	_js_aside = JavaScriptBridge.create_callback(func(_args): _toggle_aside(); return null)
	_js_refs = JavaScriptBridge.create_callback(func(_args): _show_refs(); return refs_overlay.visible)
	_js_view = JavaScriptBridge.create_callback(func(args): return _web_view(args))
	api.choose = _js_choose
	api.goto = _js_goto
	api.lang = _js_lang
	api.state = _js_state
	api.back = _js_back
	api.aside = _js_aside
	api.refs = _js_refs
	api.view = _js_view
	win.bluevase = api
	_push_state()


func _web_choose(args: Array) -> bool:
	var n := int(args[0])
	if n >= 1 and n <= _choice_actions.size():
		_choice_actions[n - 1].call()
		return true
	return false


## ?dev=1: switch the plate between first-person, plan and scroll.
func _web_view(args: Array) -> bool:
	var node: Dictionary = game.node_of(game.current_id)
	var views: Array = (game.meta.get("views", {}) as Dictionary).get(game.panel_of(node), [])
	var want := str(args[0])
	var index := -1
	for i in views.size():
		if str((views[i] as Dictionary).get("id", "")) == want:
			index = i
	if index < 0 and want.is_valid_int():
		index = int(want) - 1
	if index < 0 or index >= views.size():
		return false
	_set_view(index)
	return true


func _web_goto(args: Array) -> bool:
	var id := str(args[0])
	if game.node_of(id).is_empty():
		return false
	game.go(id)
	return true


func _state_snapshot() -> Dictionary:
	var node: Dictionary = game.node_of(game.current_id)
	var zh: bool = game.lang == "zh"
	var views_now: Array = (game.meta.get("views", {}) as Dictionary).get(game.panel_of(node), [])
	var view_id := ""
	if _view_index >= 0 and _view_index < views_now.size():
		view_id = str((views_now[_view_index] as Dictionary).get("id", ""))
	return {
		"scene": game.current_id,
		"lang": game.lang,
		"day": int(game.state["day"]),
		"silver": int(game.state["silver"]),
		"face": int(game.state["face"]),
		"favor": int(game.state["favor"]),
		"health": int(game.state["health"]),
		"route": str(game.state.get("route", "")),
		"choices": _choice_actions.size(),
		"title": str(node.get("zh", node.get("t", ""))) if zh else str(node.get("t", "")),
		"text": str(node.get("textZh", "")) if zh else str(node.get("text", "")),
		"note": str(node.get("histZh", "")) if zh else str(node.get("histNote", "")),
		"spoken": voice.spoken_count if voice else 0,
		"busy": voice.busy() if voice else false,
		"cur": voice.current() if voice else "",
		"voice": "browser" if (voice and voice._browser) else ("server" if (voice and voice.enabled) else "off"),
		"voice_on": voice.enabled if voice else false,
		"say": voice.say_count if voice else 0,
		"compact": compact,
		"head_btn_h": lang_button.size.y if lang_button else 0,
		"design": get_window().content_scale_size.x,
		"css": [int(round(DisplayServer.window_get_size().x / maxf(_web_dpr(), 0.5))), int(round(DisplayServer.window_get_size().y / maxf(_web_dpr(), 0.5)))],
		"minw": [frame_panel.get_combined_minimum_size().x if frame_panel else 0, stage_inner.get_combined_minimum_size().x if stage_inner else 0, header_inner.get_combined_minimum_size().x if header_inner else 0],
		"can_back": game.can_back(),
		"view": view_id,
		"views": views_now.size(),
		"secrets": game.secrets_found(),
		"secrets_total": (game.meta.get("secrets", []) as Array).size(),
		"score": game.court_score(),
		"errands": (node.get("companions", []) as Array).size(),
		"aside": aside_root.visible if aside_root else true,
		"refs_open": refs_overlay.visible if refs_overlay else false,
		"refs_w": maxf(refs_card.size.x, refs_card.custom_minimum_size.x) if refs_card else 0,
	}


## The browser tests poll this; it is harmless in play.
func _push_state() -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("window.__bluevase = %s;" % JSON.stringify(_state_snapshot()), true)


func _web_dpr() -> float:
	if not OS.has_feature("web"):
		return 1.0
	var raw = JavaScriptBridge.eval("window.devicePixelRatio || 1", true)
	return maxf(float(raw) if raw != null else 1.0, 0.5)


func _web_query(key: String) -> String:
	var probe := "new URLSearchParams(window.location.search).get(%s) || ''" % JSON.stringify(key)
	var value = JavaScriptBridge.eval(probe, true)
	return "" if value == null else str(value)


func _toggle_sound() -> void:
	sound.enabled = not sound.enabled
	voice.enabled = sound.enabled and voice_allowed
	if not sound.enabled:
		voice.stop()
	_refresh_counters()


func _go_back() -> void:
	game.back()


func _toggle_lang() -> void:
	game.lang = "en" if game.lang == "zh" else "zh"
	_build_refs_regex()
	_refresh_counters()
	_show_scene(game.current_id)
