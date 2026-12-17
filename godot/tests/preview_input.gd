extends SceneTree
var app
var errors=0
func _initialize(): run.call_deferred()
func press(code,down):
	var key=InputEventKey.new()
	key.physical_keycode=code
	key.pressed=down
	Input.parse_input_event(key)
	await process_frame
	app._physics_process(1.0/60)
func run():
	app=preload("res://scenes/main.tscn").instantiate()
	app.bar_audio.music_enabled=false
	app.bar_audio.effects_enabled=false
	root.add_child(app)
	app.set_physics_process(false)
	app.focused=true
	await process_frame
	var g=app.game
	app._physics_process(1.0/60)
	if not app.started or not g.active(): quit(1); return
	for i in 8:
		await press(KEY_Q,true)
		await press(KEY_Q,false)
		if g.shaker_item().progress!=i+1: errors+=1
	await press(KEY_E,true)
	await press(KEY_E,false)
	await press(KEY_ENTER,true)
	await press(KEY_ENTER,false)
	var p=app.gestures.players
	if p[0].action!="poured" or p[1].action!="water_discarded": errors+=1
	var before=g.players[0].position
	await press(KEY_D,true)
	await press(KEY_D,false)
	if before==g.players[0].position or p[0].phase==0: errors+=1
	print("Motion preview keyboard: ",p[0].action," / ",p[1].action," / errors ",errors)
	app.queue_free()
	await process_frame
	quit(1 if errors else 0)
