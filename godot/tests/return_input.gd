extends SceneTree
func _initialize(): run.call_deferred()
var failures=0
func verify(ok,label):
	if not ok:
		failures+=1
		print("FAIL: ",label)
func run():
	var app=preload("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_physics_process(false)
	app.focused=true
	await process_frame
	var g=app.game
	var source=g.queue[0]
	var receiver=g.queue[1]
	var cup=g.held_by(1)
	verify(g.glassless(receiver) and cup.get("rejected",false) and g.payments.is_empty(),"demo ready")
	verify(app.held_cup_view(0).outline=="rejected","return marker")
	var old_shake=cup.get("shaken",false)
	cup.shaken=true
	cup.handedBackBy.append(receiver.id)
	app.queue_redraw()
	await process_frame
	await process_frame
	var v=app.held_cup_view(0)
	var flags=app.held_cup_primitives.filter(func(p): return p.kind=="text" and p.detail==v.flag)
	verify(not v.header.contains("shaken") and v.flag.ends_with("+1") and flags.size()==1,"repeat rejection shows full flag")
	cup.handedBackBy.pop_back()
	cup.shaken=old_shake
	var start=g.players[0].position
	app.capture_step(1,source.seatId,"interact")
	verify(g.payments.is_empty() and g.held_by(1)==cup,"same table does not get paid")
	g.players[0].position=start
	app._physics_process(1.0/60)
	for down in [true,false]:
		var event=InputEventKey.new()
		event.physical_keycode=KEY_E
		event.pressed=down
		Input.parse_input_event(event)
		await process_frame
		app._physics_process(1.0/60)
	verify(receiver.status=="paid" and g.payments.size()==1 and g.payments[0].orderId==receiver.id and g.payments[0].redirectedFrom==source.id,"one transfer by E")
	verify(g.glassless(source) and app.held_cup_view(0).is_empty(),"source restored and panel cleared")
	print("Return preview: 6 checks / %d failures"%failures)
	app.bar_audio.stop_effects()
	app.bar_audio.music.stop()
	await create_timer(0.15).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
