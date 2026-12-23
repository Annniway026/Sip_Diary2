extends SceneTree
## Opt-in paid acceptance probe. Uses the real scene, provider and game commands.
const Main=preload("res://scenes/main.tscn")
var app
var checks=0
var failures=0
var samples=[]

func check(ok: bool,label: String):
	checks+=1
	if not ok: failures+=1; printerr("FAIL: ",label)

func _initialize(): run.call_deferred()

func choose(o: Dictionary,index: int):
	app.game.resolve([{"playerId":1,"action":"choose","choice":index,"choiceOrderId":o.id,"choiceRevision":o.conversation.revision}])

func wait_for_reply(o: Dictionary):
	var started=Time.get_ticks_msec()
	while o.get("customerReplyPending",false) and Time.get_ticks_msec()-started<4500:
		await create_timer(0.02).timeout
		app.game.advance(0)
	var replies=app.game.records.filter(func(e):return e.type in ["customer_agent_reply","customer_agent_fallback"])
	var event=replies.back() if not replies.is_empty() else {}
	check(not o.get("customerReplyPending",false),"request resolves within deadline")
	check(event.get("type","")=="customer_agent_reply","live reply accepted: "+event.get("reason","no-result"))
	samples.append({"customer":o.customerId,"decision":o.conversation.decision,"dialogue":o.dialogue.text,"phase":o.conversation.phase,"drink":o.drink,"event":event})
	return event.get("type","")=="customer_agent_reply"

func run():
	var direct="--direct" in OS.get_cmdline_user_args()
	app=Main.instantiate(); root.add_child(app); app.set_physics_process(false)
	await process_frame
	if not app.provider.configured():
		printerr("FAIL: Live test requires configuration: ",app.provider.configuration_issue())
		quit(2); return
	# One provider survives scene game resets, preserving the spend reservation.
	for customer in ["nico","theo","ava"]:
		app.customer_mode="agent"; app.pilot=true; app.ordering="recommend"; app.days=1; app.start_game()
		var g=app.game
		while g.phase=="tutorial": app.do_command({"type":"tutorial-next"})
		for ingredient in g.stock: g.stock[ingredient]=20
		g.command({"type":"ready"},1); g.command({"type":"ready"},2)
		g.advance(0); g.advance(3)
		var o=g.queue[0]
		o.customerId=customer
		g.players[0].position=g.map.by_id(o.seatId).point
		g.resolve([{"playerId":1,"action":"interact"}])
		if not direct:
			choose(o,1)
			if not await wait_for_reply(o): break
			check(o.conversation.phase=="discuss","question opens discussion")
		choose(o,2 if direct else 1)
		if not await wait_for_reply(o): break
		if o.conversation.phase=="hesitant":
			choose(o,1)
			if not await wait_for_reply(o): break
		check(o.conversation.phase=="ready","recommendation reaches a final decision")
		var drink=o.drink
		g.resolve([{"playerId":1,"action":"interact"}])
		check(o.prepStep==1 and o.drink==drink,"model choice preserved in confirmed ticket")
	var report={"kind":"godot-live-agent-acceptance","scenario":"direct-suggestion" if direct else "ask-then-explain","model":OS.get_environment("SIPDIARY_MODEL"),"time":Time.get_datetime_string_from_system(true),"checks":checks,"failures":failures,"attempts":app.provider.attempts,"reservedUsd":app.provider.reserved,"samples":samples}
	var path=ProjectSettings.globalize_path("res://../.tools/agent-live-direct-report.json" if direct else "res://../.tools/agent-live-report.json")
	var file=FileAccess.open(path,FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"  ")); file.close()
	else: check(false,"acceptance report saved")
	print("LIVE GUEST AI: %d checks / %d failures / %d requests" % [checks,failures,app.provider.attempts])
	print("Report: ",path)
	app.provider.cancel_all(); app.queue_free()
	quit(0 if failures==0 else 1)
