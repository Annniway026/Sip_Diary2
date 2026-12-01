extends SceneTree
const Main=preload("res://scenes/main.tscn")
const Game=preload("res://scripts/game.gd")
var app
var failures=0
var checks=0

func check(ok: bool,label: String):
	checks+=1
	if not ok: failures+=1; printerr("FAIL: UI ",label)

func _initialize(): run.call_deferred()

func key(code: int,down: bool,location: int=0):
	var event=InputEventKey.new()
	event.physical_keycode=code; event.pressed=down; event.location=location
	Input.parse_input_event(event)
	await process_frame

func tick(): app._physics_process(0.05)

func finish_tutorial():
	for drink in app.game.new_drinks():
		app.do_command({"type":"tutorial-next"})

func check_departed_reply_notice(mock_agent: bool,tie: bool):
	app.reset_game()
	app.start_game()
	finish_tutorial()
	var g=app.game
	g.comparison.delaySamplesMs=[5]
	# Exercise the native scene without attaching a real provider.
	if mock_agent:
		for connection in g.customer_request.get_connections():
			g.customer_request.disconnect(connection.callable)
		g.customer_mode="agent"
		g.provider_available=true
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0.0); g.advance(18.0)
	g.advance((119.995 if tie else 119.99)-g.seconds)
	var order=g.queue[0]
	g.players[0].position=g.map.by_id(order.seatId).point
	g.resolve([{"playerId":1,"action":"interact"}])
	g.resolve([{"playerId":1,"action":"choose","choice":1,"choiceOrderId":order.id,"choiceRevision":0}])
	var task=g.pending.get(order.id,{})
	var expected=task.get("fallback",{}).get("text","")
	if mock_agent and task.has("request"):
		var request=task.request
		expected="I prefer a crisp, refreshing flavor."
		var reply={"request_id":request.request_id,"customer_id":request.customer_id,"encounter_id":request.encounter_id,"state_version":request.state_version,"response_id":"explain_preference","referenced_event_ids":[],"dialogue":expected}
		g.receive_reply(order.id,{"reply":reply},request.request_id)
	app._physics_process(1.0/60.0)
	await process_frame
	await process_frame
	var condition="mock agent" if mock_agent else "scripted"
	if tie:
		check(app.departed_reply_notices.is_empty() and order.conversation.turns==0 and order.departureReason=="closing","%s closing tie yields no reply in the scene" % condition)
	else:
		var notices=app.departed_reply_notices
		check(g.phase=="settlement" and not order in g.queue and order.prepStep==0 and order.conversation.turns==1 and expected!="" and notices.size()==1 and notices[0].orderId==order.id and notices[0].line==expected,"%s committed reply remains visible after same-frame closing" % condition)
		for i in range(61): tick()
		await process_frame
		await process_frame
		check(app.departed_reply_notices.is_empty(),"%s closing reply notice expires without changing gameplay" % condition)

func run():
	app=Main.instantiate(); root.add_child(app)
	app.set_physics_process(false)
	await process_frame
	app.focused=true
	check(not app.started and app.font!=null,"native setup and bitmap font load")
	var audio=app.bar_audio
	check(audio.music.stream.loop and audio.music.stream.get_length()>0 and audio.effects.size()==15,"original recordings and ported cues load in native setup")
	await key(KEY_F6,true); await key(KEY_F6,false)
	check(not audio.music_enabled and audio.music.stream_paused and audio.effects_enabled,"F6 mutes only music")
	await key(KEY_F6,true); await key(KEY_F6,false)
	check(audio.music_enabled and not audio.music.stream_paused,"F6 restores looping music")
	app.start_game(); tick()
	check(app.game.phase=="tutorial" and app.game.new_drinks()==["water","gin"] and not app.router.blocked[0] and not app.router.blocked[1],"opening recipe card captures both input streams")
	await key(KEY_E,true); await key(KEY_ENTER,true); tick(); tick()
	check(app.game.phase=="tutorial" and app.game.tutorial_page==1,"simultaneous or held confirms advance only one recipe card")
	await key(KEY_E,false); await key(KEY_ENTER,false); tick()
	await key(KEY_ENTER,true); tick(); tick()
	check(app.game.phase=="planning" and app.game.ready.is_empty(),"second card opens planning without confirming purchases")
	await key(KEY_ENTER,false); tick()
	await key(KEY_S,true); await key(KEY_DOWN,true); tick()
	check(app.rows==[1,1],"two keyboard planning cursors move independently")
	await key(KEY_S,false); await key(KEY_DOWN,false); tick()
	await key(KEY_D,true); await key(KEY_RIGHT,true); tick()
	check(app.game.draft.soda==2,"both players can edit shared purchases")
	await key(KEY_D,false); await key(KEY_RIGHT,false); tick()
	app.quantity_edit={"ingredient":"tonic","text":"0","replace":true}
	await key(KEY_4,true); await key(KEY_4,false); await key(KEY_ENTER,true); await key(KEY_ENTER,false); tick()
	check(app.quantity_edit.is_empty() and app.game.draft.tonic==4,"typed quantity submits through authoritative budget checks")
	app.game.command({"type":"draft","ingredient":"gin","quantity":2})
	app.rows=[app.game.planning_ingredients().size()+1,app.game.planning_ingredients().size()+1]
	await key(KEY_E,true); tick()
	check(app.game.phase=="planning" and app.game.ready==[1],"P1 confirmation alone waits")
	await key(KEY_ENTER,true); tick()
	check(app.game.phase=="service","independent P2 confirmation opens bar")
	await key(KEY_E,false); await key(KEY_ENTER,false); tick()
	await key(KEY_D,true); await key(KEY_LEFT,true)
	var before=app.game.players[0].position
	tick()
	check(app.game.players[0].position.x>before.x and app.game.dual_seconds>0,"shared scene consumes simultaneous movement")
	var frame=app.game.frame
	app.toggle_pause(); tick()
	check(app.game.frame==frame,"pause freezes domain")
	app.toggle_pause(); tick()
	check(app.game.players[0].position.x==before.x+8,"held direction suppressed until release after resume")
	await key(KEY_D,false); await key(KEY_LEFT,false); tick()
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	frame=app.game.frame; tick()
	check(app.game.frame==frame,"focus loss freezes domain")
	check(audio.music.stream_paused,"focus loss suspends music")
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN); tick()
	check(not audio.music.stream_paused,"focus resumes enabled music")
	await key(KEY_K,true)
	check(app.router.sample(1).choice==1 and app.router.sample(0).choice==0,"laptop P2 dialogue alias is isolated")
	await key(KEY_K,false)
	await key(KEY_SHIFT,true,KEY_LOCATION_LEFT)
	check(not app.router.sample(1).pickup,"left Shift never drives P2 pickup")
	await key(KEY_SHIFT,false,KEY_LOCATION_LEFT)
	await key(KEY_SHIFT,true,KEY_LOCATION_RIGHT)
	check(app.router.sample(1).pickup,"right Shift drives P2 pickup")
	await key(KEY_SHIFT,false,KEY_LOCATION_RIGHT)
	var ingredient=app.router.ingredients[1]
	await key(KEY_O,true); await key(KEY_O,false)
	check(app.router.ingredients[1]!=ingredient and app.router.ingredients[0]==ingredient,"P2 selects material independently")
	await key(KEY_I,true); await key(KEY_I,false)
	check(app.router.ingredients[1]==ingredient,"P2 previous material reverses selection")
	await key(KEY_C,true); await key(KEY_C,false)
	check(app.router.sample(0).ingredient!=ingredient,"P1 keyboard selection reaches action frame")
	await key(KEY_V,true); await key(KEY_V,false)
	check(app.router.ingredients[0]==ingredient,"P1 previous material reverses selection")
	var order=app.game.queue[0]
	order.drink="gin"; app.game.update_recipe(order); order.prepStep=1
	await key(KEY_C,true); await key(KEY_C,false)
	app.game.players[0].position=app.game.map.by_id("glass").point
	app.game.resolve([{"playerId":1,"action":"interact"}])
	app.game.resolve([{"playerId":1,"action":"interact"}])
	tick()
	check(order.prepStep==2 and audio.effects.glass.playing and not audio.effects.ice.playing,"taking a glass plays its cue while a rejected ice action stays silent")
	app.game.players[0].position=app.game.map.by_id("ice").point
	app.game.resolve([{"playerId":1,"action":"interact"}])
	tick()
	check(order.prepStep==3 and audio.effects.ice.playing,"accepted ice action plays the original recording")
	await key(KEY_F7,true); await key(KEY_F7,false)
	check(not audio.effects_enabled and not audio.effects.ice.playing and audio.music_enabled and not audio.music.stream_paused,"F7 stops effects independently of music")
	app.game.players[0].position=app.game.map.by_id("materials").point
	tick(); await key(KEY_E,true); tick(); await key(KEY_E,false); tick()
	check(order.prepStep==3 and app.game.held_by(1).consumed.get("gin",0)==1,"real keyboard adds exactly the selected material")
	check(not audio.effects.measure.playing,"muted effects ignore a successful ingredient addition")
	app.game.players[0].position=app.game.map.pos.point
	app.game.resolve([{"playerId":1,"action":"interact"}])
	await key(KEY_ESCAPE,true); await key(KEY_ESCAPE,false)
	check(app.game.pos_owner==0 and not app.paused,"Esc closes POS before global pause")
	await key(KEY_F7,true); await key(KEY_F7,false)
	tick()
	check(audio.effects_enabled and not audio.effects.measure.playing and not audio.effects.paper.playing,"unmuting before the next physics tick does not replay muted actions")
	await key(KEY_J,true); await key(KEY_J,false)
	check(app.diary,"shared diary can open without pausing")
	var active_frame=app.game.frame; tick()
	check(app.game.frame>active_frame,"diary leaves simulation active")
	check(app.dialogue_text_pages("A ".repeat(160)).size()>1,"long dialogue can be read in pages")
	app.game.resolve([{"playerId":1,"action":"interact"}])
	app.game.command({"type":"end-shift"},1)
	await key(KEY_ENTER,true); tick(); await key(KEY_ENTER,false); tick()
	check(app.game.phase=="tutorial" and app.game.day==2 and app.game.new_drinks()==["daiquiri"] and "rum" in app.router.ingredient_choices and not "mint" in app.router.ingredient_choices,"settlement routes into the next day's card and updates the shelf")
	finish_tutorial()
	app.game.total_days=2
	app.game.command({"type":"ready"},1); app.game.command({"type":"ready"},2)
	app.game.resolve([{"playerId":1,"action":"interact"}])
	app.game.command({"type":"end-shift"},1)
	tick()
	check(audio.effects.receipt.playing and not audio.effects.thriving.playing,"short test completion uses the receipt cue")
	await key(KEY_ENTER,true); tick(); await key(KEY_ENTER,false)
	check(not app.started and app.game==null,"weekly result confirmation returns to native setup")
	if not OS.get_cmdline_user_args().is_empty():
		check(app.comparison.get("scenarioSeed")==2468,"native scene loaded the comparison file from command-line arguments")
	else:
		app.load_comparison("res://tests/fixtures/p08-comparison.json")
	app.start_game()
	check(app.started and app.game.seed_value==2468 and app.game.comparison.delayScheduleSeed==1357,"comparison startup loads game and delay seeds")
	check(app.game.export_session(app.router.modes).comparison.delaySamplesMs==[1250,1900],"scene export inherits the comparison delay inputs")
	finish_tutorial()
	app.game.command({"type":"ready"},1); app.game.command({"type":"ready"},2)
	app.game.advance(0); app.game.advance(3.0)
	var pending_order=app.game.queue[0]
	app.game.players[0].position=app.game.map.by_id(pending_order.seatId).point
	app.game.resolve([{"playerId":1,"action":"interact"}])
	app.game.resolve([{"playerId":1,"action":"choose","choice":1,"choiceOrderId":pending_order.id,"choiceRevision":0}])
	var delay=app.game.pending.get(pending_order.id,{}).get("delayMs",0)/1000.0
	app.toggle_pause()
	for i in range(50): tick()
	check(delay>0 and pending_order.get("customerReplyPending",false) and pending_order.get("conversation",{}).get("turns",-1)==0 and is_equal_approx(app.game.seconds,3.0),"matched delay and service clock remain frozen during pause")
	app.toggle_pause()
	app.game.advance(delay)
	check(not pending_order.get("customerReplyPending",false) and pending_order.get("conversation",{}).get("turns",-1)==1,"matched feedback releases at the active-time deadline after resume")
	for mock_agent in [false,true]:
		for tie in [false,true]:
			await check_departed_reply_notice(mock_agent,tie)
	app.reset_game()
	app.load_comparison("user://missing-comparison-smoke.json")
	app.start_game()
	check(app.comparison_error and not app.started,"invalid comparison startup cannot silently launch a natural session")
	audio.music.stop()
	audio.stop_effects()
	# Let the audio server release stopped playbacks before tearing down the tree.
	await create_timer(0.1).timeout
	app.queue_free(); await process_frame
	print("GODOT UI: %d checks / %d failures (synthetic input; physical devices pending)" % [checks,failures])
	quit(0 if failures==0 else 1)
