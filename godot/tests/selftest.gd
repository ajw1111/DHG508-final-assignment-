extends SceneTree
## Self-test — walks the story graph of index.html to prove the Godot port
## agrees with it: every scene loads, every choice resolves, the ending
## arithmetic adds up, a typed sentence is read for its tone, the tent, the
## yamen and the road all lead where they should, and the new machinery of
## the 29-scene build (hotspots, secrets, errands, side bets) pays out.
##
##     godot --headless --path . --script res://tests/selftest.gd

var failures: Array = []
var game: Node


func _init() -> void:
	game = load("res://scripts/game.gd").new()
	game.name = "Game"
	root.add_child(game)
	await process_frame
	game.sim_started.connect(func(_turns):
		game.call_deferred("sim_finished"))

	_test_scenes()
	_test_graph()
	_test_bands()
	_test_tones()
	await _test_answer_flow()
	await _test_yamen_flow()
	_test_journey()
	_test_deadline()
	_test_gifts()
	_test_death()
	_test_restart()
	_test_hotspots()
	_test_errands()
	_test_gamble()
	_test_ledger()
	_test_sim_if()

	if failures.is_empty():
		print("SELFTEST PASSED — no failures")
		quit(0)
	else:
		print("SELFTEST FAILED — %d problem(s):" % failures.size())
		for f in failures:
			print("   ", f)
		quit(1)


func _test_scenes() -> void:
	var choices := 0
	for id in game.nodes.keys():
		var node: Dictionary = game.nodes[id]
		if not node.has("t"):
			failures.append("%s has no title" % id)
		if not node.has("text") and id != "ending" and id != "restart":
			failures.append("%s has no text" % id)
		for c in node.get("choices", []):
			choices += 1
			if not c.has("label"):
				failures.append("%s has a choice without a label" % id)
			if c.has("gamble") and not c["gamble"].has("odds"):
				failures.append("%s has a gamble without odds" % id)
			var target := _target_of(node, c)
			var side_bet: bool = c.has("gamble") and target == ""
			if target == "" and not side_bet:
				failures.append("%s has a choice that goes nowhere" % id)
			elif target not in ["journeyNext", "journeyAuto", "restart"] and not side_bet and not game.nodes.has(target):
				failures.append("%s points at a missing scene '%s'" % [id, target])
	print("scenes            : %d" % game.nodes.size())
	print("choices           : %d" % choices)
	if game.nodes.size() != 29:
		failures.append("expected 29 scenes, found %d" % game.nodes.size())
	if choices != 69:
		failures.append("expected 69 choices, found %d" % choices)


func _targets_of(node: Dictionary, c: Dictionary) -> Array:
	var out: Array = []
	if c.has("nextFn"):
		var spec: Dictionary = c["nextFn"]
		if str(spec.get("kind", "")) == "route":
			out.append(str(spec.get("sea", "")))
			out.append(str(spec.get("canal", "")))
			out.append(str(spec.get("mule", "")))
		else:
			out.append(game.resolve_next(spec))
	elif c.has("next") and c["next"] != null:
		out.append(str(c["next"]))
	else:
		out.append(str(node.get("askNext", "")))
	if out.has("journeyAuto"):
		out.append("dagu")
	if out.has("journeyNext"):
		out.append("dagu")
	return out


func _target_of(node: Dictionary, c: Dictionary) -> String:
	if c.has("nextFn"):
		return game.resolve_next(c["nextFn"])
	if c.has("next") and c["next"] != null:
		return str(c["next"])
	return str(node.get("askNext", ""))


func _test_graph() -> void:
	var seen: Dictionary = {}
	var queue: Array = ["intro"]
	while not queue.is_empty():
		var id: String = queue.pop_front()
		if seen.has(id):
			continue
		seen[id] = true
		if not game.nodes.has(id):
			continue
		var node: Dictionary = game.nodes[id]
		for c in node.get("choices", []):
			for t in _targets_of(node, c):
				if t != "" and t not in ["journeyNext", "journeyAuto", "restart"] and not seen.has(t):
					queue.append(t)
		if id == "castoffSea" or id == "castoffCanal" or id == "castoffMule":
			if not seen.has("dagu"):
				queue.append("dagu")
		if id == "ending":
			for end in ["endA", "endB", "endC", "endD"]:
				if not seen.has(end):
					queue.append(end)
		if id.begins_with("end") and not seen.has("restart"):
			queue.append("restart")
		if not seen.has("dead"):
			queue.append("dead")
	print("scenes reached    : %d" % seen.size())
	for required in ["intro", "royalCourt", "countinghouse", "eic", "passage", "canton", "viceroy", "route",
			"wharf1", "macartneyQuay", "wharf2", "wharf3", "castoffSea", "castoffCanal", "castoffMule",
			"dagu", "peking", "kowtow", "chengde", "aud1", "aud2", "aud3", "ending",
			"endA", "endB", "endC", "endD", "dead", "restart"]:
		if not seen.has(required):
			failures.append("scene %s is unreachable from the prologue" % required)


func _test_bands() -> void:
	var cases := [
		{"favor": 90, "face": 60, "day": 20, "vase": true, "kowtow": "full", "want": "endA"},
		{"favor": 45, "face": 40, "day": 30, "vase": true, "kowtow": "knee", "want": "endB"},
		{"favor": 35, "face": 20, "day": 10, "vase": false, "kowtow": "compromise", "want": "endC"},
		{"favor": 5, "face": 10, "day": 60, "vase": false, "kowtow": null, "want": "endD"},
	]
	for case in cases:
		game.state["favor"] = case["favor"]
		game.state["face"] = case["face"]
		game.state["day"] = case["day"]
		game.state["centrepiece"] = "vase" if case["vase"] else null
		game.state["kowtow"] = case["kowtow"]
		var want: String = case["want"]
		var got: String = game.ending_band()
		if got != want:
			failures.append("band for %s is %s, expected %s" % [str(case), got, want])
	# the arithmetic itself: favour counts twice, the vase 8, the kowtow 6
	game.state["favor"] = 60
	game.state["face"] = 40
	game.state["day"] = 10
	game.state["centrepiece"] = "vase"
	game.state["kowtow"] = "compromise"
	game.state["macartney"] = false
	if game.court_score() != 60 * 2 + 40 + 10 + 8 + 3:
		failures.append("court score is %d" % game.court_score())
	# the ambassador's signature is worth 6 more
	game.state["macartney"] = true
	if game.court_score() != 60 * 2 + 40 + 10 + 8 + 3 + 6:
		failures.append("the Macartney signature is not counted (%d)" % game.court_score())
	game.state["macartney"] = false
	print("court score       : %d" % game.court_score())


func _test_tones() -> void:
	var cases := [
		["I kneel and beg your gracious pardon", "humble"],
		["Your Majesty, magnificent and glorious", "flatter"],
		["England's rights are equal, we insist", "proud"],
		["Let us trade goods in the market", "trade"],
		["We have guns and cannon and soldiers", "threat"],
		["Trade and war, both at once", "trade"],
		["The weather is fine today", "none"],
		["我願叩拜，呈上貢禮", "humble"],
		["茶的價錢，貨物買賣", "trade"],
	]
	for case in cases:
		var got: String = str(game.analyze_answer(case[0]).get("key", ""))
		if got != case[1]:
			failures.append("'%s' reads as %s, expected %s" % [case[0], got, case[1]])
	print("tones read        : %d" % cases.size())


func _test_answer_flow() -> void:
	await process_frame
	game.reset_game()
	game.go("royalCourt")
	var before := int(game.state["favor"])
	game.submit_words("Let us trade goods in the market")
	if int(game.state["favor"]) != before - 2:
		failures.append("a trade answer should cost 2 favour (now %d)" % int(game.state["favor"]))
	if not game.awaiting_continue:
		failures.append("a reply outside the tent should wait for Continue")
	game.continue_after_words()
	var node: Dictionary = game.node_of(game.current_id)
	if game.current_id == "royalCourt":
		failures.append("the answer scene did not open")
	if (node.get("choices", []) as Array).size() != 3:
		failures.append("the answer scene has %d choices, expected 3" % (node.get("choices", []) as Array).size())
	if not str(node.get("text", "")).contains("throne full of goods"):
		failures.append("the King's own line did not answer the trade")
	# the first arm lets the words stand and returns to the scene's askNext
	game.take_choice(game.current_id, 0)
	if game.current_id != "countinghouse":
		failures.append("the answer scene rejoined at '%s', expected countinghouse" % game.current_id)
	if game.state.get("echo", null) == null:
		failures.append("the echo of your sentence was not kept for the next scene")


func _test_yamen_flow() -> void:
	game.reset_game()
	game.go("viceroy")
	game.submit_words("I am humble before the Viceroy")
	await process_frame
	await process_frame
	var node: Dictionary = game.node_of(game.current_id)
	var sim: Array = node.get("sim", [])
	if sim.size() != 2:
		failures.append("the yamen answer should hold two turns, found %d" % sim.size())
	elif str(sim[0].get("role", "")) != "yamen" or str(sim[1].get("role", "")) != "pun":
		failures.append("the yamen answer speaks in the wrong voices")
	game.take_choice(game.current_id, 0)
	await process_frame
	if game.current_id != "route":
		failures.append("the viceroy's answer rejoined at '%s', expected route" % game.current_id)


func _test_journey() -> void:
	game.reset_game()
	game.state["route"] = "sea"
	game.go("castoffSea")
	game.take_choice("castoffSea", 0)
	if not game.current_id.begins_with("ev"):
		failures.append("the sea road gave no event (at '%s')" % game.current_id)
	var node: Dictionary = game.node_of(game.current_id)
	if (node.get("choices", []) as Array).is_empty():
		failures.append("a road event arrived with no choices")
	if node.get("ship", "") != "sea":
		failures.append("a sea event is drawn on the wrong road")
	game.take_choice(game.current_id, 0)
	if game.current_id != "dagu":
		failures.append("one sea event should land at Dagu, not '%s'" % game.current_id)
	# the overland road takes two events
	game.reset_game()
	game.state["route"] = "mule"
	game.go("castoffMule")
	game.take_choice("castoffMule", 0)
	game.take_choice(game.current_id, 0)
	if not game.current_id.begins_with("ev"):
		failures.append("the second mule event did not arrive (at '%s')" % game.current_id)
	else:
		game.take_choice(game.current_id, 0)
		if game.current_id != "dagu":
			failures.append("two mule events should land at Dagu, not '%s'" % game.current_id)
	print("road events       : walked the sea and the mule road")


func _test_deadline() -> void:
	game.reset_game()
	game.state["day"] = 40
	game.go("chengde")
	if int(game.state["favor"]) != 10 + 10:
		failures.append("arriving in time should add 10 favour (now %d)" % int(game.state["favor"]))
	game.reset_game()
	game.state["day"] = 60
	game.go("chengde")
	if int(game.state["favor"]) != 0:
		failures.append("arriving late should cost 15 favour, floored at 0 (now %d)" % int(game.state["favor"]))


func _test_gifts() -> void:
	game.reset_game()
	game.go("viceroy")
	game.take_choice("viceroy", 1)
	if not game.gift_spent("clock"):
		failures.append("the London clock was offered but not spent")
	if game.state.get("route", null) != null:
		failures.append("the clock answer set a route nobody chose")


func _test_restart() -> void:
	game.reset_game()
	game.state["silver"] = 1234
	game.go("endA")
	game.take_choice("endA", 0)
	if game.current_id != "intro":
		failures.append("Return to the beginning went to '%s', not the prologue" % game.current_id)
	if int(game.state["silver"]) != 500:
		failures.append("a new game should start with 500 taels, not %d" % int(game.state["silver"]))


func _test_death() -> void:
	game.reset_game()
	game.state["health"] = 1
	game.go("route")
	game.take_choice("route", 2)   # twenty days on the mule road cost ten health
	if game.current_id != "dead":
		failures.append("a man with one health on the mule road should be dead (at '%s')" % game.current_id)
	game.reset_game()
	game.state["health"] = 40
	game.go("route")
	game.take_choice("route", 2)
	if game.current_id != "wharf1":
		failures.append("the mule road should lead to the wharf, not '%s'" % game.current_id)
	game.state["health"] = 0
	game.go("peking")
	game.take_choice("peking", 1)
	if game.current_id != "dead":
		failures.append("a man with no health should end under the willows (at '%s')" % game.current_id)


# ---------------------------------------------------------- index build ---
func _test_hotspots() -> void:
	game.reset_game()
	game.go("intro")
	var london: Array = game.hotspots_for("london")
	if london.is_empty():
		failures.append("the London plate has no hotspots")
		return
	var dog: Dictionary = {}
	var pedlar: Dictionary = {}
	for h in london:
		if str(h.get("secret", "")) == "theDogsBone":
			dog = h
		if str(h.get("name", "")).begins_with("The pedlar"):
			pedlar = h
	if dog.is_empty():
		failures.append("the dog in the London plate does not give theDogsBone")
		return
	var favor := int(game.state["favor"])
	var first: Dictionary = game.reveal_hotspot(dog)
	if not bool(first.get("first", false)):
		failures.append("the first look at the dog was not counted as the first")
	if not game.secret_found("theDogsBone"):
		failures.append("looking at the dog did not find theDogsBone")
	if int(game.state["favor"]) != favor + 2:
		failures.append("a secret should be worth 2 favour (now %d)" % int(game.state["favor"]))
	var again: Dictionary = game.reveal_hotspot(dog)
	if bool(again.get("first", true)):
		failures.append("the same hotspot paid out twice")
	if int(game.state["favor"]) != favor + 2:
		failures.append("a second look at the dog changed the counters")
	if not pedlar.is_empty():
		var face := int(game.state["face"])
		game.reveal_hotspot(pedlar)
		if int(game.state["face"]) != face + 3:
			failures.append("the pedlar's +3 face was not paid")
	print("hotspots          : %d on the London plate, %d in all" % [
		london.size(), (game.meta.get("hotspots", []) as Array).size()])


func _test_errands() -> void:
	game.reset_game()
	game.go("countinghouse")
	var comps: Array = game.node_of("countinghouse").get("companions", [])
	if comps.is_empty():
		failures.append("the counting house offers no one to send")
		return
	if not game.companion_available("countinghouse", 0):
		failures.append("Father Poirot cannot be sent when he should be")
	var day := int(game.state["day"])
	var favor := int(game.state["favor"])
	if not game.send_companion("countinghouse", 0):
		failures.append("sending Father Poirot failed")
	if int(game.state["day"]) != day + 1:
		failures.append("an errand should cost the day it names (day %d)" % int(game.state["day"]))
	if int(game.state["favor"]) != favor + 2:
		failures.append("the errand's +2 favour was not paid")
	if game.companion_available("countinghouse", 0):
		failures.append("an errand can be sent twice")
	# Father Poirot belongs at the court, not in London or Canton
	for c in game.node_of("countinghouse").get("companions", []):
		if str(c.get("who", "")).contains("Poirot"):
			failures.append("Father Poirot is offered in London")
	for c in game.node_of("viceroy").get("companions", []):
		if str(c.get("who", "")).contains("Poirot"):
			failures.append("Father Poirot is offered in Canton")
	var at_court: Array = game.node_of("chengde").get("companions", [])
	if at_court.is_empty() or not str((at_court[0] as Dictionary).get("who", "")).contains("Poirot"):
		failures.append("Father Poirot is not offered at Ch'eng-te")
	print("errands           : %d at the counting house, %d at the yamen, %d at Ch'eng-te" % [
		comps.size(), (game.node_of("viceroy").get("companions", []) as Array).size(), at_court.size()])


func _test_gamble() -> void:
	game.reset_game()
	game.go("canton")
	var silver := int(game.state["silver"])
	var favor := int(game.state["favor"])
	game.take_choice("canton", 2)   # the tea boy's tip: even odds, a side bet
	if game.current_id != "canton":
		failures.append("a side bet left the scene for '%s'" % game.current_id)
	if not game.bet_laid("canton", 2):
		failures.append("the tea boy's tip was not marked as laid")
	var spent := int(game.state["silver"]) - silver
	var gained := int(game.state["favor"]) - favor
	var won: bool = spent == 0 and gained == 8
	var lost: bool = spent == -20 and gained == 0
	if not (won or lost):
		failures.append("the tea boy's bet paid %d taels and %d favour — neither stake" % [spent, gained])
	game.take_choice("canton", 2)
	if int(game.state["silver"]) != silver + spent:
		failures.append("a laid bet was rolled a second time")
	print("gamble            : %s" % ("won" if won else "lost"))


func _test_ledger() -> void:
	game.reset_game()
	var rows: Array = game.ledger_rows()
	if rows.size() != 4:
		failures.append("the ledger has %d rows, expected 4" % rows.size())
	for row in rows:
		if not row.has("next") or not row.has("done"):
			failures.append("a ledger row is missing its next threshold")
	if not rows.is_empty():
		var next: Dictionary = rows[0]["next"]
		if int(next.get("v", 0)) != 20:
			failures.append("favour at 10 should look to 20, not %s" % str(next.get("v", "")))
	var band: Dictionary = game.next_band()
	if int(band.get("v", 0)) != 185:
		failures.append("a fresh ledger should reach for 185, not %s" % str(band.get("v", "")))
	game.state["favor"] = 70
	game.state["face"] = 70
	if game.ledger_rows()[1]["done"] != true:
		failures.append("face at 70 should have reached its highest threshold")
	print("ledger            : %d rows, score %d" % [rows.size(), game.court_score()])


func _test_sim_if() -> void:
	game.reset_game()
	var plain: int = game.sim_turns(game.nodes["royalCourt"]).size()
	game.state["favor"] = 30
	var rich: int = game.sim_turns(game.nodes["royalCourt"]).size()
	if rich != plain + 1:
		failures.append("favour at 30 should add one line at the Court (%d → %d)" % [plain, rich])
	game.reset_game()
	var viceroy_plain: int = game.sim_turns(game.nodes["viceroy"]).size()
	game.state["favor"] = 45
	game.state["face"] = 20
	var viceroy_rich: int = game.sim_turns(game.nodes["viceroy"]).size()
	if viceroy_rich <= viceroy_plain:
		failures.append("the yamen's conditional lines never unlock")
	print("simIf             : royalCourt %d → %d turns" % [plain, rich])
