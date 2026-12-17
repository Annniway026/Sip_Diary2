extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var app=preload("res://scenes/main.tscn").instantiate()
	app.bar_audio.music_enabled=false
	root.add_child(app)
	app.focused=true
	var passed=app.started and app.game.active() and app.game.queue.size()==3 and app.router.modes==["keyboard","keyboard"]
	if passed:
		await process_frame
		await process_frame
		passed=app.draw_order.has("players") and app.draw_order.has("guests")
		var start=app.game.seconds
		for i in 6: await physics_frame
		passed=passed and app.game.seconds>start
	app.bar_audio.music.stop()
	app.bar_audio.stop_effects()
	app.queue_free()
	await process_frame
	print("Interactive lounge preview and live clock: ",passed)
	quit(0 if passed else 1)
