extends SceneTree
## End-to-end voice probe: asks the Python server for a line in each voice,
## and times start → end so the stage can be proved to follow the audio.
##
##     godot --headless --path . --script res://tests/voice.gd

func _init() -> void:
	var voice = load("res://scripts/voice.gd").new()
	root.add_child(voice)
	await process_frame
	var begins: Dictionary = {}
	var ends: Dictionary = {}
	voice.started.connect(func(role): begins[role] = Time.get_ticks_msec())
	voice.finished.connect(func(role): ends[role] = Time.get_ticks_msec())
	var t0 := Time.get_ticks_msec()
	for role in ["harlow", "emperor", "viceroy", "pun"]:
		voice.say("Testing the " + role + " voice, which must be heard before the words.", role)
	var waited := 0.0
	while ends.size() < 4 and waited < 25.0:
		await process_frame
		waited = (Time.get_ticks_msec() - t0) / 1000.0
	print("lines played : ", ends.size(), " / 4")
	for role in begins.keys():
		var end: int = ends.get(role, 0)
		print("   %-8s starts at %5d ms, lasts %5d ms" % [role, begins[role] - t0, end - begins[role]])
	if ends.size() < 4:
		print("no audio came back — is the voice server running on 8123?")
	quit(0 if ends.size() == 4 else 1)
