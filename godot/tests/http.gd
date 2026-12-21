extends SceneTree
## A quick look at what the voice server offers (voices, LAN address).
##
##     godot --headless --path . --script res://tests/http.gd

func _init():
	var http := HTTPRequest.new()
	root.add_child(http)
	var err := http.request("http://127.0.0.1:8123/api/voices")
	print("request err = ", err)
	var done := false
	http.request_completed.connect(func(result, code, headers, body):
		print("result=", result, " code=", code, " bytes=", body.size())
		print("body head: ", body.get_string_from_utf8().substr(0, 120))
		done = true)
	for i in 120:
		await process_frame
		if done:
			break
	quit()
