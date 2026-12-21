extends Node
## Game — the rules of *The Blue Vase · 藍瓶貢使*, read straight out of
## index.html: the four counters, the road north, the free answer, the tent
## and the yamen, the picture hotspots, the six secrets, the errands, the
## gambles, the court's ledger and the four endings.  main.gd only draws.

const NODES_PATH := "res://data/nodes.json"
const META_PATH := "res://data/meta.json"
const MAP_PATH := "res://data/map.json"
const Lines := preload("res://scripts/lines.gd")
const BAND_NAMES := ["endA", "endB", "endC", "endD"]
const DEADLINE := 52

signal changed
signal diary(en: String, zh: String)
signal scene_changed(scene_id: String)
signal sound(name: String)
signal sim_started(turns: Array)
signal speech(line: String, role: String)
signal words_replied(you: String, npc: String)
## the page redraws the replies when an errand is sent or a side bet is laid
signal choices_changed
signal gambled(index: int, win: bool, en: String, zh: String)

var nodes: Dictionary = {}
var meta: Dictionary = {}
var map_data: Dictionary = {}
var state: Dictionary = {}

var lang := "en"
var current_id := ""
var ending_next := ""
var journey_left := 0
var history: Array = []
var dynamic_nodes: Dictionary = {}

var pending_reply: Dictionary = {}
var awaiting_continue := false
var asking := false

var _sim_done := Callable()
var _ask_counter := 0


func _ready() -> void:
	nodes = _read_json(NODES_PATH)
	meta = _read_json(META_PATH)
	map_data = _read_json(MAP_PATH)
	reset_game()


func _read_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("missing data file: " + path)
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


# ---------------------------------------------------------------- state ----
func reset_game() -> void:
	dynamic_nodes.clear()
	history.clear()
	ending_next = ""
	pending_reply = {}
	awaiting_continue = false
	asking = false
	journey_left = 0
	_sim_done = Callable()
	state = {
		"silver": 500, "face": 50, "favor": 10, "health": 100, "day": 1,
		"route": null, "centrepiece": null, "kowtow": null, "plea": null,
		"coached": false, "logged": [], "echo": null,
		"silverAboard": 1, "provisions": 0, "muskets": false, "spares": false,
		"used": [], "royalLetter": false, "secrets": {}, "seen": {},
	}
	state["gifts"] = []
	for g in meta.get("gifts", []):
		var item: Dictionary = (g as Dictionary).duplicate()
		item["spent"] = false
		state["gifts"].append(item)
	changed.emit()


func node_of(scene_id: String) -> Dictionary:
	if dynamic_nodes.has(scene_id):
		return dynamic_nodes[scene_id]
	if nodes.has(scene_id):
		return nodes[scene_id]
	return {}


func ship_of(node: Dictionary) -> String:
	var s := str(node.get("ship", ""))
	if s == "auto":
		s = str(state.get("route", ""))
	return s if s in ["sea", "canal", "mule"] else ""


func panel_of(node: Dictionary) -> String:
	if node.has("panel"):
		return str(node["panel"])
	var sh := ship_of(node)
	if sh == "sea":
		return "ship"
	if sh == "canal":
		return "roadCanal"
	if sh == "mule":
		return "roadMule"
	return ""


func go(scene_id: String, remember := true, run_enter := true) -> void:
	if scene_id == "restart":
		reset_game()
		go("intro")
		return
	var node := node_of(scene_id)
	if node.is_empty():
		push_warning("No such scene: " + scene_id)
		return
	if remember and current_id != "" and current_id != scene_id:
		history.append(current_id)
	current_id = scene_id
	pending_reply = {}
	awaiting_continue = false
	changed.emit()
	if run_enter and node.has("onEnter"):
		if scene_id == "ending":
			ending_next = ending_band()
		else:
			run_ops(node["onEnter"])
	changed.emit()
	scene_changed.emit(scene_id)
	sound.emit("gong" if node.get("gong", false) else "bell")
	sound.emit("waves_on" if ship_of(node) == "sea" else "waves_off")
	sound.emit("market_on" if node.get("market", false) else "market_off")


## One step back: the scene you just left, without re-running its onEnter.
func can_back() -> bool:
	return not history.is_empty()


func back() -> void:
	if history.is_empty():
		return
	var previous := str(history.pop_back())
	go(previous, false, false)


# ------------------------------------------------------------- counters ----
func add_f(diff: Dictionary) -> void:
	state["silver"] = clampi(int(state["silver"]) + int(diff.get("silver", 0)), 0, 20000)
	state["face"] = clampi(int(state["face"]) + int(diff.get("face", 0)), 0, 100)
	state["favor"] = clampi(int(state["favor"]) + int(diff.get("favor", 0)), 0, 100)
	state["health"] = clampi(int(state["health"]) + int(diff.get("health", 0)), 0, 100)
	state["day"] = int(state["day"]) + int(diff.get("day", 0))


func chance(p: float) -> bool:
	return randf() * 100.0 < p


## Wounds are softened by what you laid in at the wharf.
func dmg(n: int) -> int:
	var v := absi(n)
	if int(state["provisions"]) >= 2:
		v = ceili(float(v) / 2.0)
	elif int(state["provisions"]) == 1:
		v = ceili(float(v) * 0.75)
	return -v


func storm_loss(risk: float) -> void:
	if chance(risk):
		var lose := roundi(float(state["silver"]) * 0.1 * float(state["silverAboard"]))
		if lose > 0:
			add_f({"silver": -lose})
			log_line("A boarding sea swept the quarterdeck — %d taels overboard." % lose,
				"一個巨浪掃過艉樓——%d両銀入海。" % lose)


func gift(id: String) -> Dictionary:
	for g in state["gifts"]:
		if g.get("id") == id:
			return g
	return {}


func gift_spent(id: String) -> bool:
	var g := gift(id)
	return bool(g.get("spent", false))


# ------------------------------------------------------------- secrets -----
## Six things nobody asks you to do — the SECRETS table of index.html.
func secret_entry(id: String) -> Dictionary:
	for s in meta.get("secrets", []):
		if str(s.get("id", "")) == id:
			return s
	return {}


func secret_found(id: String) -> bool:
	return bool((state.get("secrets", {}) as Dictionary).get(id, false))


func secrets_found() -> int:
	var n := 0
	for s in meta.get("secrets", []):
		if secret_found(str(s.get("id", ""))):
			n += 1
	return n


## Mark a secret as found, once.  kindling favour by 2, as findSecret does.
func find_secret(id: String) -> bool:
	if id == "" or secret_found(id):
		return false
	var entry := secret_entry(id)
	if entry.is_empty():
		return false
	state["secrets"][id] = true
	add_f({"favor": 2})
	log_line("Secret found: " + str(entry.get("t", "")), "尋得秘辛：" + str(entry.get("zh", "")))
	sound.emit("coin")
	changed.emit()
	return true


# ----------------------------------------------------------- hotspots -----
## The plates are not wallpaper: HOTSPOTS of index.html, keyed by panel.
func hotspots_for(panel: String) -> Array:
	var out: Array = []
	var panels: Dictionary = meta.get("panels", {})
	for h in meta.get("hotspots", []):
		var key := str(h.get("panel", ""))
		if str(panels.get(key, key)) == panel:
			out.append(h)
	return out


func hotspot_key(h: Dictionary) -> String:
	return "%s|%s" % [str(h.get("panel", "")), str(h.get("name", ""))]


func hotspot_seen(h: Dictionary) -> bool:
	return bool((state.get("seen", {}) as Dictionary).has(hotspot_key(h)))


## Look closely at the picture.  The spot pays out once; the words always come.
func reveal_hotspot(h: Dictionary) -> Dictionary:
	var first := not hotspot_seen(h)
	if first:
		state["seen"][hotspot_key(h)] = true
		if h.get("effect") is Dictionary:
			add_f(h["effect"])
		if str(h.get("secret", "")) != "":
			find_secret(str(h["secret"]))
		log_line("%s — %s" % [str(h.get("name", "")), str(h.get("t", ""))],
			"%s — %s" % [str(h.get("name", "")), str(h.get("tZh", h.get("t", "")))])
		changed.emit()
	sound.emit("click")
	return {
		"first": first,
		"name": str(h.get("name", "")), "nameZh": str(h.get("name", "")),
		"en": str(h.get("t", "")), "zh": str(h.get("tZh", h.get("t", ""))),
	}


# ------------------------------------------------------------- errands -----
## "You can send someone": a companion does a job for a day, taels or face.
func errand_key(scene_id: String, index: int) -> String:
	return "errand|%s|%d" % [scene_id, index]


func errand_done(scene_id: String, index: int) -> bool:
	return bool((state.get("seen", {}) as Dictionary).has(errand_key(scene_id, index)))


func companion_at(scene_id: String, index: int) -> Dictionary:
	var list: Array = node_of(scene_id).get("companions", [])
	if index < 0 or index >= list.size():
		return {}
	return list[index]


func companion_available(scene_id: String, index: int) -> bool:
	var c := companion_at(scene_id, index)
	if c.is_empty() or errand_done(scene_id, index):
		return false
	if c.has("if") and not eval_cond(c["if"]):
		return false
	return int(state["silver"]) >= int(c.get("cost", 0))


func send_companion(scene_id: String, index: int) -> bool:
	if not companion_available(scene_id, index):
		return false
	var c := companion_at(scene_id, index)
	state["seen"][errand_key(scene_id, index)] = true
	var cost := int(c.get("cost", 0))
	if cost > 0:
		add_f({"silver": -cost})
		sound.emit("coin")
	if c.get("diff") is Dictionary:
		add_f(c["diff"])
	if str(c.get("secret", "")) != "":
		find_secret(str(c.get("secret")))
	if str(c.get("text", "")) != "":
		log_line(str(c.get("text", "")), str(c.get("textZh", c.get("text", ""))))
	if c.get("act") is Array:
		run_ops(c["act"])
	changed.emit()
	choices_changed.emit()
	return true


# ------------------------------------------------------------- gambles -----
## A gamble says its odds and its stakes before you commit (oddsText).
func odds_text(odds: int) -> String:
	if odds >= 95:
		return "certain" if lang != "zh" else "十成"
	if odds >= 80:
		return "four in five" if lang != "zh" else "八成"
	if odds >= 60:
		return "three in five" if lang != "zh" else "六成"
	if odds >= 50:
		return "even odds" if lang != "zh" else "五成"
	if odds >= 30:
		return "three in ten" if lang != "zh" else "三成"
	if odds >= 15:
		return "one in seven" if lang != "zh" else "一成半"
	return "one in ten" if lang != "zh" else "一成"


func gamble_hint(g: Dictionary) -> String:
	var odds := int(g.get("odds", 50))
	var zh: bool = lang == "zh"
	if zh:
		return "勝算 %s；輸了 %s" % [odds_text(odds), str(g.get("stake", "見下"))]
	return "odds %s; lose %s" % [odds_text(odds), str(g.get("stake", "see below"))]


func gamble_key(scene_id: String, index: int) -> String:
	return "gamble|%s|%d" % [scene_id, index]


func bet_laid(scene_id: String, index: int) -> bool:
	return bool((state.get("seen", {}) as Dictionary).has(gamble_key(scene_id, index)))


## resolveGamble: one roll, then whatever the stake said would happen.
func resolve_gamble(g: Dictionary) -> Dictionary:
	var win := chance(float(g.get("odds", 50)))
	var res: Dictionary = g.get("win" if win else "lose", {})
	if res.is_empty():
		res = {}
	if res.get("diff") is Dictionary:
		add_f(res["diff"])
	if str(res.get("text", "")) != "":
		log_line(str(res.get("text", "")), str(res.get("textZh", res.get("text", ""))))
	if str(res.get("secret", "")) != "":
		find_secret(str(res["secret"]))
	return {"win": win, "en": str(res.get("text", "")), "zh": str(res.get("textZh", res.get("text", "")))}


# -------------------------------------------------------------- ledger -----
## The court's ledger: what each counter still has to reach (LEDGER_THRESHOLDS).
func ledger_rows() -> Array:
	var out: Array = []
	var rows := [
		["favor", "Favor", "聖眷"], ["face", "Face", "面子"],
		["health", "Health", "體力"], ["silver", "Silver", "銀兩"],
	]
	var thresholds: Dictionary = meta.get("ledgerThresholds", {})
	for row in rows:
		var key: String = row[0]
		var value := int(state.get(key, 0))
		var next: Dictionary = {}
		for t in thresholds.get(key, []):
			if value < int(t.get("v", 0)):
				next = t
				break
		out.append({
			"key": key, "label": row[1], "labelZh": row[2], "value": value,
			"next": next, "done": next.is_empty(),
		})
	return out


func next_band() -> Dictionary:
	var score := court_score()
	for b in meta.get("endingBands", []):
		if score < int(b.get("v", 0)):
			return b
	return {}



# ------------------------------------------------------------- the diary ---
func log_line(en: String, zh: String = "") -> void:
	var z := zh if zh != "" else en
	state["logged"].append([en, z])
	diary.emit(en, z)


# ---------------------------------------------------------- the endings ----
func court_score() -> int:
	var on_time: bool = int(state["day"]) <= DEADLINE
	var score := int(state["favor"]) * 2 + int(state["face"]) + (10 if on_time else -25)
	if state.get("centrepiece") == "vase":
		score += 8
	if state.get("kowtow") == "full":
		score += 6
	elif state.get("kowtow") == "compromise":
		score += 3
	if state.get("macartney", false):
		score += 6
	return score


## ENDING_BANDS of index.html, highest first: 185 / 140 / 95.
func ending_band() -> String:
	var score := court_score()
	var bands: Array = meta.get("endingBands", [])
	for i in bands.size():
		if score >= int((bands[i] as Dictionary).get("v", 0)):
			return BAND_NAMES[mini(i, BAND_NAMES.size() - 1)]
	return "endD"


# --------------------------------------------------------- op interpreter --
func run_ops(ops: Array) -> void:
	for op in ops:
		if not (op is Dictionary):
			continue
		match str(op.get("op", "")):
			"log":
				log_line(str(op.get("en", "")), str(op.get("zh", "")))
			"addF":
				add_f(op.get("d", {}))
			"set":
				state[str(op.get("field", ""))] = op.get("value")
			"add":
				var f := str(op.get("field", ""))
				var cur: Variant = state.get(f, 0)
				if cur is float or cur is int:
					state[f] = int(cur) + int(op.get("value", 0))
			"gift":
				var g := gift(str(op.get("id", "")))
				if not g.is_empty():
					g[str(op.get("field", "spent"))] = op.get("value")
			"giftIndex":
				var idx := int(op.get("index", -1))
				var gifts: Array = state["gifts"]
				if idx >= 0 and idx < gifts.size():
					(gifts[idx] as Dictionary)[str(op.get("field", "spent"))] = op.get("value")
			"secret":
				find_secret(str(op.get("id", "")))
			"echo":
				state["echo"] = op.get("value", {})
			"if":
				for branch in op.get("branches", []):
					var cond: Variant = branch.get("cond")
					if cond == null or eval_cond(cond):
						run_ops(branch.get("ops", []))
						break
			"coin":
				sound.emit("coin")
			"click":
				sound.emit("click")
			"gong":
				sound.emit("gong")
			"stormLoss":
				storm_loss(float(op.get("risk", 0)))
			"raw":
				pass
			_:
				pass


func eval_cond(cond: Dictionary) -> bool:
	match str(cond.get("op", "")):
		"chance":
			return chance(float(cond.get("p", 0)))
		"giftUnused":
			return not gift_spent(str(cond.get("id", "")))
		"giftSpent":
			return gift_spent(str(cond.get("id", "")))
		"cmp":
			var field := str(cond.get("field", ""))
			var want: Variant = cond.get("value")
			if str(want) == "DEADLINE":
				want = DEADLINE
			var have: Variant = state.get(field)
			if have == null:
				have = false
			if want == null:
				want = false
			match str(cond.get("cmp", "==")):
				">=":
					return float(have) >= float(want)
				"<=":
					return float(have) <= float(want)
				">":
					return float(have) > float(want)
				"<":
					return float(have) < float(want)
				"!=", "!==":
					return str(have) != str(want)
				_:
					return str(have) == str(want)
	return false


# ---------------------------------------------------------- choosing ------
func choice_affordable(c: Dictionary) -> bool:
	return int(state["silver"]) >= int(c.get("cost", 0))


func take_choice(scene_id: String, index: int) -> void:
	if _sim_done.is_valid():
		return
	var node := node_of(scene_id)
	var choices: Array = node.get("choices", [])
	if index < 0 or index >= choices.size():
		return
	var c: Dictionary = choices[index]
	if not choice_affordable(c):
		return
	if c.has("gamble") and bet_laid(scene_id, index):
		return
	sound.emit("click")
	if c.has("cost"):
		add_f({"silver": -int(c["cost"])})
		log_line("Paid %d taels: %s" % [int(c["cost"]), str(c.get("label", ""))],
			"付銀 %d 両：%s" % [int(c["cost"]), str(c.get("labelZh", c.get("label", "")))])
		sound.emit("coin")
	if c.has("diff"):
		add_f(c["diff"])
	# a gamble is rolled once, in the open, before anything else is answered
	var side_bet := false
	if c.has("gamble"):
		var outcome := resolve_gamble(c["gamble"])
		state["seen"][gamble_key(scene_id, index)] = true
		gambled.emit(index, bool(outcome["win"]), str(outcome["en"]), str(outcome["zh"]))
		choices_changed.emit()
		side_bet = not (c.has("nextFn") or (c.get("next") != null and str(c.get("next")) != ""))
	if c.has("act"):
		run_ops(c["act"])
	changed.emit()
	if side_bet:
		# the scene waits for your real answer
		return
	var target := next_of(node, c)
	if int(state["health"]) <= 0:
		go("dead")
		return
	if target == "":
		return
	# the tent and the yamen want the choice spoken before the next scene
	if (node.get("tent", false) or node.get("yamen", false)) and c.has("harlow"):
		var turns: Array = [{"role": "harlow", "say": str(c.get("harlow", "")),
			"en": str(c.get("harlow", "")), "zh": str(c.get("harlow", ""))}]
		if node.get("yamen", false):
			turns.append({"role": "punYue", "say": c.get("punSay", c.get("punZh", "")),
				"en": c.get("punEn", ""), "zh": c.get("punZh", "")})
		else:
			turns.append({"role": "priest", "say": c.get("priestSay", c.get("priestEn", "")),
				"en": c.get("priestEn", ""), "zh": c.get("priestZh", "")})
		play_sim(turns, func(): _follow(target))
		return
	_follow(target)


func next_of(node: Dictionary, c: Dictionary) -> String:
	if c.has("nextFn"):
		return resolve_next(c["nextFn"])
	if c.has("next") and c["next"] != null:
		return str(c["next"])
	if node.has("askNext"):
		return str(node["askNext"])
	return ""


func resolve_next(spec: Dictionary) -> String:
	match str(spec.get("kind", "")):
		"node":
			return str(spec.get("id", ""))
		"route":
			match str(state.get("route", "mule")):
				"sea":
					return str(spec.get("sea", ""))
				"canal":
					return str(spec.get("canal", ""))
				_:
					return str(spec.get("mule", ""))
		"expr":
			var expr := str(spec.get("expr", ""))
			if expr.contains("ending._next"):
				return ending_next if ending_next != "" else ending_band()
			if expr.contains("state.route"):
				match str(state.get("route", "mule")):
					"sea":
						return "castoffSea"
					"canal":
						return "castoffCanal"
					_:
						return "castoffMule"
	return ""


static func ask_next_value(v: Variant) -> String:
	if v is String:
		return v
	if v is Dictionary:
		match str(v.get("kind", "")):
			"node":
				return str(v.get("id", ""))
			"route":
				return str(v.get("sea", ""))
	return ""


## Where a scene goes when it has no choice that says so.
func _follow(target: String) -> void:
	match target:
		"journeyAuto":
			journey(1 if state.get("route") == "sea" else 2)
		"journeyNext":
			journey(journey_left)
		"":
			return
		_:
			go(target)


# -------------------------------------------------------- the road north ---
func journey(steps: int) -> void:
	if steps <= 0:
		go("dagu")
		return
	journey_left = steps - 1
	var pool: Array = []
	for ev in _journey_events():
		if ev["cond"].call():
			pool.append(ev)
	if pool.is_empty():
		go("dagu")
		return
	var ev: Dictionary = pool[randi() % pool.size()]
	var node: Dictionary = ev["make"].call()
	var route := str(state.get("route", "mule"))
	node["ship"] = route
	node["map"] = [300, 370] if route == "sea" else ([420, 240] if route == "canal" else [330, 268])
	node["ask"] = true
	node["road"] = true
	node["askNext"] = "journeyNext"
	for c in node.get("choices", []):
		c["next"] = "journeyNext"
	var id := "ev%d" % randi()
	dynamic_nodes[id] = node
	go(id)


func _journey_events() -> Array:
	var route := func(): return str(state.get("route", "mule"))
	return [
		{
			"cond": func(): return route.call() == "sea",
			"make": func():
				var lash := dmg(-10 if bool(state["spares"]) else -18)
				var risk1 := 12.0 if bool(state["spares"]) else 30.0
				return {
					"t": "On the Passage · 海上", "zh": "海上 · 風浪",
					"text": "The Indiaman climbs the swell off the Shandong headlands. The Bo Hai lives up to its reputation: green water, grey sky, and a helmsman who sings to the Sea-Mother at the top of his voice.\n\nThe vase-case shifts in the hold. You must decide what a trader is for.",
					"textZh": "大船越山東海岬，登臨怒濤。渤海果名不虛傳：綠水、灰天，舵工扯着嗓子向海神娘娘唱願。\n\n瓶箱在艙底移動。你須掂一掂，商人是為何物所設。",
					"choices": [
						{"label": "Lash the cargo and take the deck till dawn", "labelZh": "親縛貨箱，守艙到天明",
							"diff": {"health": lash, "face": 8},
							"act": [{"op": "gong"}, {"op": "stormLoss", "risk": risk1}]},
						{"label": "Pay sailors hazard pay — 60 taels", "labelZh": "付水手險銀——六十両",
							"cost": 60, "diff": {"health": -4},
							"act": [{"op": "coin"}, {"op": "stormLoss", "risk": maxf(risk1 - 15.0, 5.0)}]},
					],
				},
		},
		{
			"cond": func(): return route.call() != "sea",
			"make": func():
				if bool(state["muskets"]):
					return {
						"t": "On the Road · 路上", "zh": "路上 · 盜",
						"text": "Locks and toll-bars thicken north of the Yangtze. At a canal-side tea-house, three quiet men join your table, and one compliments your trunk in a way that leaves little to the imagination.\n\nTheir elder's gaze finds the musket cases in your baggage, and stops there.",
						"textZh": "過長江而北，閘座稅卡漸密。運河茶棚之下，三個安靜的漢子在你桌旁坐下，其中一位贊你的箱籠，贊得極不客氣。\n\n為首者的目光，落在你行囊中火槍的箱子上——便停在了那裏。",
						"choices": [
							{"label": "Rest the muskets along the rail, muzzles down", "labelZh": "火槍沿欄架好，槍口向下",
								"diff": {"face": 8},
								"act": [{"op": "log", "en": "The toll men withdrew at the sight of the muskets.", "zh": "見火槍，收路銀者散去。"}]},
						],
					}
				return {
					"t": "On the Road · 路上", "zh": "路上 · 盜",
					"text": "Locks and toll-bars thicken north of the Yangtze. At a canal-side tea-house, three quiet men join your table, and one compliments your trunk in a way that leaves little to the imagination.\n\n'The road is long,' says their elder, 'and the magistrate far.'",
					"textZh": "過長江而北，閘座稅卡漸密。運河茶棚之下，三個安靜的漢子在你桌旁坐下，其中一位贊你的箱籠，贊得極不客氣。\n\n「路長，」為首者說，「官遠。」",
					"choices": [
						{"label": "Pay the 'road maintenance fee' — 80 taels", "labelZh": "奉上「修路銀」——八十両", "cost": 80},
						{"label": "Refuse and keep your hand near the sword-cane", "labelZh": "不付——手按杖劍靜坐",
							"diff": {"health": dmg(-22), "face": 10}},
					],
				},
		},
		{
			"cond": func(): return true,
			"make": func():
				return {
					"t": "On the Road · 宴", "zh": "路上 · 應酬",
					"text": "A deputy from the Board of Revenue invites you to dinner: forty dishes, two wines, and three hours of questions about the English Parliament answered in careful parables.\n\nHe leaves meaningfully early. The bill, of course, is yours.",
					"textZh": "戶部一位員外郎設宴相邀：四十道菜，兩種酒，三個時辰關於英倫議院的問題——你以謹慎的譬喻一一作答。\n\n他早早地、意味深長地離席。帳，自然歸你。",
					"choices": [
						{"label": "Pay gladly — the acquaintance is worth it", "labelZh": "欣然付帳——交情值得", "cost": 40, "diff": {"face": 12}},
						{"label": "Cough, plead poverty, eat the Peking duck anyway", "labelZh": "咳嗽，哭窮，烤鴨照吃", "diff": {"face": -8}},
					],
				},
		},
		{
			"cond": func(): return true,
			"make": func():
				return {
					"t": "On the Road · 病", "zh": "路上 · 瘴",
					"text": "The damp of the canal country finds the crack in your health that the salt wind left. One morning the cabin wall moves in a way walls should not.\n\nA physician offers willow bark and a bill.",
					"textZh": "水鄉的濕氣，鑽進海風給你留下的裂縫。某日清晨，艙壁晃動，晃得不合牆的本分。\n\n一位醫師送來柳皮藥——和一張帳單。",
					"choices": [
						{"label": "Engage the physician properly — 50 taels", "labelZh": "延醫按方服藥——五十両", "cost": 50, "diff": {"health": 22}},
						{"label": "Ride it out on tea and stubbornness", "labelZh": "以茶與倔強硬扛", "diff": {"health": dmg(-26)}},
					],
				},
		},
		{
			"cond": func(): return true,
			"make": func():
				return {
					"t": "On the Road · 查", "zh": "路上 · 驗訖",
					"text": "At a river station, customs soldiers open every case. A corporal discovers the silver snuffbox and holds it up to the light like a magistrate holding evidence.\n\n'Tribute is for the Emperor,' he says, weighing the box in his palm.",
					"textZh": "河站之上，關兵開箱逐一驗看。一名什長搜出銀鼻煙盒，高舉向光，如官老爺高舉證物。\n\n「貢物乃呈御之物，」他說，掌心掂量着那盒子。",
					"choices": [
						{"label": "Explain it is listed in the imperial rolls already", "labelZh": "出示貢冊：此物已經在冊",
							"diff": {"face": 6},
							"act": [{"op": "log", "en": "The corporal found your name in the rolls and apologized.", "zh": "什長查得你名在貢冊，賠笑謝過。"}]},
						{"label": "'Consult the Emperor's own generosity' — 60 taels", "labelZh": "「請他體仰聖上寬仁」——六十両", "cost": 60},
						{"label": "Let him keep it", "labelZh": "由他拿去",
							"act": [{"op": "gift", "id": "snuffbox", "field": "spent", "value": true},
								{"op": "log", "en": "The snuffbox entered a private collection in Chi'nan.", "zh": "銀鼻煙盒自此入了濟南某私邸的收藏。"}]},
					],
				},
		},
		{
			"cond": func(): return true,
			"make": func():
				return {
					"t": "On the Road · 長城", "zh": "路上 · 望長城",
					"text": "Past Tungchow the land folds up, and for one afternoon the Great Wall runs beside the road — grey, endless, and utterly indifferent to your business.\n\nEven your muleteers are silent. Some things the Celestial Empire does not explain to strangers.",
					"textZh": "過通州，地勢拔起，有一個下午，長城與官道並行——灰色、無盡，對你的買賣漠不關心。\n\n連你的騾夫也噤聲。有些事物，天朝不向外人解釋。",
					"choices": [
						{"label": "Stand and look until the light goes", "labelZh": "駐馬而觀，直至暮色四合", "diff": {"face": 6, "favor": 2}},
					],
				},
		},
	]


# ------------------------------------------------ your own answer --------
## The tongue your sentence carries — classifyTone of index.html: count the
## TONE_WORDS each tone finds, and let the most-found tone win.
func _tone_words() -> Dictionary:
	var words: Variant = meta.get("toneWords", {})
	if words is Dictionary and not (words as Dictionary).is_empty():
		return words
	return Lines.KW


func analyze_answer(text: String) -> Dictionary:
	var low := text.to_lower()
	var key := "none"
	var best := 0
	var words := _tone_words()
	for tone in words:
		var score := 0
		for w in words[tone]:
			var w2 := str(w).to_lower()
			if w2 != "" and low.find(w2) >= 0:
				score += 1
		if score > best:
			best = score
			key = str(tone)
	var react: Dictionary = (meta.get("react", {}) as Dictionary).get(key, {})
	var out: Dictionary = (react as Dictionary).duplicate()
	out["key"] = key
	if not out.has("diff"):
		out["diff"] = {}
	return out


func submit_words(text: String) -> void:
	var words := text.strip_edges()
	if words == "" or awaiting_continue:
		return
	var node := node_of(current_id)
	var react := analyze_answer(words)
	add_f(react.get("diff", {}))
	log_line("You said: “%s”" % words.substr(0, 120), "你說：「%s」" % words.substr(0, 120))
	changed.emit()
	if node.get("tent", false) or node.get("yamen", false):
		var turns: Array = [{
			"role": "harlow",
			"say": "" if _is_cjk(words) else words,
			"en": words, "zh": words,
		}]
		if node.get("yamen", false):
			var g := pun_of(words, str(react["key"]))
			turns.append({"role": "punYue", "say": g["say"], "en": g["en"], "zh": g["zh"]})
		else:
			var g := priest_of(words, str(react["key"]))
			turns.append({"role": "priest", "say": g["say"], "en": g["en"], "zh": g["zh"]})
		var scene := _make_answer_scene(words, react, node)
		play_sim(turns, func(): _show_answer(scene))
		return
	var reply: Dictionary = react
	if node.get("road", false) and Lines.RROAD.has(str(react["key"])):
		reply = Lines.RROAD[str(react["key"])]
	pending_reply = {"you": words, "en": str(reply.get("en", "")), "zh": str(reply.get("zh", ""))}
	awaiting_continue = true
	words_replied.emit(words, str(reply.get("zh") if lang == "zh" else reply.get("en", "")))


func continue_after_words() -> void:
	if not awaiting_continue:
		return
	var words := str(pending_reply.get("you", ""))
	var react := analyze_answer(words)
	var node := node_of(current_id)
	awaiting_continue = false
	pending_reply = {}
	var scene := _make_answer_scene(words, react, node)
	_show_answer(scene)


func _show_answer(scene: Dictionary) -> void:
	_ask_counter += 1
	var id := "ask%d" % _ask_counter
	dynamic_nodes[id] = scene
	go(id)


func clip_words(s: String) -> String:
	var t := s.replace("\n", " ").replace("\t", " ").strip_edges()
	while t.find("  ") >= 0:
		t = t.replace("  ", " ")
	if t.length() > 64:
		t = t.substr(0, 64) + "…"
	return t


func make_answer_scene(words: String, react: Dictionary, from_node: Dictionary) -> Dictionary:
	return _make_answer_scene(words, react, from_node)


func _make_answer_scene(words: String, react: Dictionary, from_node: Dictionary) -> Dictionary:
	var q := clip_words(words)
	var id := current_id
	var hear: Dictionary = Lines.HEAR.get(id, {"who": "The company", "whoZh": "在場的人"})
	var who := str(hear.get("who", "The company"))
	var who_zh := str(hear.get("whoZh", "在場的人"))
	var key := str(react.get("key", "none"))
	var tone: Dictionary = Lines.TONE.get(key, Lines.TONE["none"])

	var text := ""
	var text_zh := ""
	var echo_en := ""
	var echo_zh := ""
	if id == "viceroy":
		var v: String = str(Lines.VICEROY.get(key, Lines.VICEROY["none"]))
		text = Lines.fill(str(Lines.BRIDGE["viceroy"]["en"]), q, who, who_zh, Lines.fill(str(v), q, who, who_zh))
		text_zh = Lines.fill(str(v), q, who, who_zh)
	elif Lines.BRIDGE.has(id):
		var bridge: Dictionary = Lines.BRIDGE[id]
		var entry: Variant = bridge
		if not bridge.has("en"):
			entry = bridge.get(key, bridge.get("none", {}))
		if entry is Dictionary:
			text = Lines.fill(str(entry.get("en", "")), q, who, who_zh)
			text_zh = Lines.fill(str(entry.get("zh", "")), q, who, who_zh)
		else:
			text = Lines.fill(str(entry), q, who, who_zh)
			text_zh = text
		echo_en = Lines.fill(str(tone.get("echoEn", "")), q, who, who_zh)
		echo_zh = Lines.fill(str(tone.get("echoZh", "")), q, who, who_zh)
	else:
		text = Lines.fill(str(tone.get("en", "")), q, who, who_zh)
		text_zh = Lines.fill(str(tone.get("zh", "")), q, who, who_zh)
		echo_en = Lines.fill(str(tone.get("echoEn", "")), q, who, who_zh)
		echo_zh = Lines.fill(str(tone.get("echoZh", "")), q, who, who_zh)

	# the room's own answer, when index.html keeps one for this scene and tone
	var used_local := false
	var scene_key: String = "aud1" if (id == "aud2" or id == "aud3") else id
	var local: Dictionary = (meta.get("localLines", {}) as Dictionary).get(scene_key, {})
	if local is Dictionary and local.get(key) is Dictionary:
		var said: Dictionary = local[key]
		if str(said.get("say", "")) != "":
			var en_line := str(said.get("en", said.get("say", "")))
			var say_line := str(said.get("say", en_line))
			text = en_line
			text_zh = say_line if _is_cjk(say_line) else en_line
			if str(said.get("followupEn", "")) != "" or str(said.get("followup", "")) != "":
				echo_en = str(said.get("followupEn", said.get("followup", "")))
				echo_zh = str(said.get("followup", said.get("followupEn", "")))
			used_local = true

	if not used_local:
		match id:
			"royalCourt":
				echo_en = "The King repeated you to Dundas: \"%s\". East India House opens on that sentence." % q
				echo_zh = "英王把你的話轉給鄧達斯：「%s」。東印度會館就為這一句打開。" % q
			"aud1":
				echo_en = "The Emperor is still holding your first reply: \"%s\". His question about England is asked because of it." % q
				echo_zh = "皇帝還握着你的第一句答覆：「%s」。他問英吉利在何處，正是因為這一句。" % q
			"aud2":
				echo_en = "Before the vase is lifted, the tent still hears: \"%s\"." % q
				echo_zh = "藍瓶尚未捧起，御帳裏還聽得見：「%s」。" % q
			"aud3":
				echo_en = "The verdict is pronounced upon the vase and upon this: \"%s\"." % q
				echo_zh = "聖裁同時落在藍瓶上，也落在這一句上：「%s」。" % q

	var voice := "" if from_node.get("tent", false) else str(hear.get("voice", ""))
	var say: Array = []
	match voice:
		"king", "eic", "peking":
			say = ["I heard you, sir." if _has_non_ascii(q) else "I heard you. " + q]
		"qianlong":
			say = ["朕聽見了。" + (q if _is_cjk(q) else "")]
		"viceroy":
			say = ["我聽到喇。" + (q if _is_cjk(q) else "你講咩呀？")]

	var node := {
		"t": "Your words · " + q, "zh": "你的話 · " + q,
		"text": text, "textZh": text_zh,
		"map": from_node.get("map", null),
		"panel": panel_of(from_node),
		"road": from_node.get("road", false),
		"market": from_node.get("market", false),
		"voice": voice if voice != "" else null,
		"say": say,
		"choices": [],
	}

	if from_node.get("tent", false):
		var hr: Dictionary = Lines.HEARD.get(key, Lines.HEARD["none"])
		node["sim"] = [
			{"role": "emperor", "say": hr["say"], "zh": hr["zh"], "en": hr["en"]},
			{"role": "gloss", "say": hr["gloss"], "zh": hr["gloss"], "en": hr["gloss"]},
		]
	if from_node.get("yamen", false):
		var y: Dictionary = Lines.YAMEN.get(key, Lines.YAMEN["none"])
		node["voice"] = null
		node["say"] = []
		node["sim"] = [
			{"role": "yamen", "say": y["say"], "zh": y["zh"], "en": y["zh"]},
			{"role": "pun", "say": y["pidgin"], "en": y["pidgin"], "zh": y["pidgin"]},
		]

	var rejoin: Variant = from_node.get("askNext", "")
	_sim_done = Callable()
	node["choices"] = [
		{"label": "Let those words stand, and go on", "labelZh": "讓這句話立住，繼續前行", "diff": {},
			"act": [{"op": "echo", "value": {"en": echo_en, "zh": echo_zh}}]},
		{"label": "Add one softer sentence before you leave", "labelZh": "離開前再補一句較軟的話",
			"diff": {"favor": 2, "face": -1},
			"act": [{"op": "echo", "value": {"en": echo_en, "zh": echo_zh}}]},
		{"label": "Stand by them, and say no more", "labelZh": "守住這句，不再多言", "diff": {"face": 2},
			"act": [{"op": "echo", "value": {"en": echo_en, "zh": echo_zh}}]},
	]
	for c in node["choices"]:
		if rejoin is Dictionary:
			c["nextFn"] = rejoin
		else:
			c["next"] = str(rejoin)
	return node


func priest_of(words: String, key: String) -> Dictionary:
	var q := clip_words(words)
	var spoken := "" if _is_cjk(q) else q
	return {
		"zh": "皇上。這夷人說：「%s」。" % q + str(Lines.PRIEST_ZH.get(key, Lines.PRIEST_ZH["none"])),
		"en": "Your Majesty. The foreigner says: \"%s\". " % q + str(Lines.PRIEST_EN.get(key, Lines.PRIEST_EN["none"])),
		"say": "Huang shang. Zhe yi ren shuo. " + spoken + ". " + str(Lines.PRIEST_PY.get(key, Lines.PRIEST_PY["none"])),
	}


func pun_of(words: String, key: String) -> Dictionary:
	var q := clip_words(words)
	var yue := str(Lines.PUN_YUE.get(key, Lines.PUN_YUE["none"]))
	var pidgin := str(Lines.PUN_PIDGIN.get(key, Lines.PUN_PIDGIN["none"]))
	return {
		"zh": yue + " 佢話：「" + q + "」。",
		"en": "Your Excellency. " + pidgin + " He say: \"" + q + "\".",
		"say": yue,
	}


# --------------------------------------------------------------- the sim ---
## The scene's scripted voices, plus any line its simIf conditions unlock.
func sim_turns(node: Dictionary) -> Array:
	var turns: Array = []
	for t in node.get("sim", []):
		if t is Dictionary:
			turns.append((t as Dictionary).duplicate())
	for entry in node.get("simIf", []):
		if not (entry is Dictionary):
			continue
		var cond: Variant = (entry as Dictionary).get("cond")
		if cond == null or eval_cond(cond):
			var turn: Variant = (entry as Dictionary).get("turn", {})
			if turn is Dictionary:
				turns.append((turn as Dictionary).duplicate())
	return turns


## A spoken line can be the finding of a secret (the Cantonese greeting).
func note_turn(t: Dictionary) -> void:
	if str(t.get("secret", "")) != "":
		find_secret(str(t["secret"]))


func play_sim(turns: Array, done: Callable) -> void:
	_sim_done = done
	if turns.is_empty():
		sim_finished()
		return
	sim_started.emit(turns)


func sim_finished() -> void:
	var done := _sim_done
	_sim_done = Callable()
	if done.is_valid():
		done.call()


func sim_busy() -> bool:
	return _sim_done.is_valid()


## Speak the opening line of a scene (never while a sim is running).
func speak_cue(node: Dictionary) -> void:
	if node.has("sim") and not (node["sim"] as Array).is_empty():
		return
	var voice := str(node.get("voice", ""))
	if voice == "":
		return
	var lines: Array = node.get("say", [])
	if lines.is_empty():
		var cue: Dictionary = (meta.get("cues", {}) as Dictionary).get(voice, {})
		lines = cue.get("lines", [])
	if lines.is_empty():
		return
	var role := voice
	if voice == "english":
		role = "harlow"
	for line in lines:
		speech.emit(str(line), role)


# --------------------------------------------------------------- helpers ---
func label_of(node: Dictionary, key: String) -> String:
	if lang == "zh":
		return str(node.get(key + "Zh", node.get(key, "")))
	return str(node.get(key, ""))


func stat_text(key: String) -> String:
	match key:
		"silver":
			return ("紋銀%d両" % int(state["silver"])) if lang == "zh" else ("%d taels" % int(state["silver"]))
		"day":
			return ("第 %d 日" % int(state["day"])) if lang == "zh" else ("Day %d" % int(state["day"]))
	return str(state.get(key, 0))


func _is_cjk(text: String) -> bool:
	for i in text.length():
		var code := text.unicode_at(i)
		if code >= 0x4E00 and code <= 0x9FFF:
			return true
	return false


func _has_non_ascii(text: String) -> bool:
	for i in text.length():
		if text.unicode_at(i) > 0x7F:
			return true
	return false
