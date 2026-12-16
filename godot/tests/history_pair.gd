extends SceneTree
const Game=preload("res://scripts/game.gd")
const Provider=preload("res://scripts/customer_provider.gd")
const Conversation=preload("res://scripts/conversation.gd")
var failures=[]
var checks=0
var samples=[]
var provider
var dry=false
var network_rerun=false
var max_calls=3

func report_override() -> String:
	# Optional --report=<path> (dry runs only) keeps existing .tools evidence untouched.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--report=") and "--dry-run" in OS.get_cmdline_user_args(): return arg.trim_prefix("--report=")
	return ""

func report_path() -> String:
	if report_override()!="": return report_override()
	return "res://../.tools/history-pair-dry.json" if dry else "res://../.tools/history-pair-network-rerun.json" if network_rerun else "res://../.tools/history-pair-live.json"

func save_report(report: Dictionary):
	var file=FileAccess.open(report_path(),FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"  ")); file.close()
	else: check(false,"report saved")

func stop_preflight(reason: String):
	printerr("FAIL: ",reason)
	save_report({"kind":"native-two-day-history-pair","status":"preflight-blocked","dryRun":dry,"timeUtc":Time.get_datetime_string_from_system(true),"failures":[reason],"attempts":0,"samples":[]})
	quit(2)

func _initialize(): run.call_deferred()
func check(ok: bool,label: String):
	checks+=1
	if not ok: failures.append(label); printerr("FAIL: ",label)

func use(g,target: String,action="interact",extra: Dictionary={}):
	if target.begins_with("ing-") and target.trim_prefix("ing-") in g.map.BACK_BAR:
		# T21 v5: bottles come from the liquor cabinet: E open, single direction presses, the action, E close.
		var p=g.players[0]
		var cell=g.map.cabinet_cell_of(target.trim_prefix("ing-"))
		p.position=g.map.by_id("cabinet").point
		if not p.cabinetOpen: g.resolve([{"playerId":1,"action":"interact"}])
		var guard=0
		while p.cabinetOpen and p.cabinetCell!=cell and guard<12:
			var row=int(cell[0])-int(p.cabinetCell[0])
			var col=int(cell[1])-int(p.cabinetCell[1])
			g.step([Game.neutral().merged({"move":Vector2(signf(col),0) if col!=0 else Vector2(0,signf(row))},true),Game.neutral()],0)
			g.step([Game.neutral(),Game.neutral()],0); guard+=1
		var add={"playerId":1,"action":action,"recipe":"gin"}
		add.merge(extra,true); g.resolve([add])
		if p.cabinetOpen: g.resolve([{"playerId":1,"action":"interact"}])
		return
	g.players[0].position=g.map.by_id(target).point
	var intent={"playerId":1,"action":action,"recipe":"gin"}
	intent.merge(extra,true); g.resolve([intent])

func choose(g,o,index: int):
	g.resolve([{"playerId":1,"action":"choose","choice":index,"choiceOrderId":o.id,"choiceRevision":o.conversation.revision}])

func plan(g,buy: bool):
	while g.phase=="tutorial": g.command({"type":"tutorial-next"})
	check(g.command({"type":"menu","menu":["water","gin"]}).ok,"starter menu accepted")
	if buy:
		for k in ["gin","tonic","lime_slice","soda"]: check(g.command({"type":"draft","ingredient":k,"quantity":4}).ok,"legal purchase "+k)
	check(g.command({"type":"ready"},1).ok and g.command({"type":"ready"},2).ok,"both planning confirmations")
	g.advance(0); g.advance(3)

func prepare(g,o):
	# T18 Pilot flow: E take/place/pour/serve, R add at each ingredient's shelf spot, Q shake.
	use(g,"glass"); use(g,"ice","add")
	var guard=0
	if g.MENU[o.drink].mixing=="shake":
		use(g,"slot-1"); use(g,g.shaker_item().holder)
		while o.prepStep==3 and guard<12:
			use(g,"ing-"+String(g.shaker_remaining(o,g.shaker_item()).keys()[0]),"add"); guard+=1
		for i in range(g.SHAKES_REQUIRED): use(g,"ice","shake")
		use(g,"slot-1"); use(g,g.SHAKER_HOME); use(g,"slot-1")
	while o.prepStep==3 and guard<12:
		use(g,"ing-"+String(g.remaining_ingredients(g.find_item(o.itemId),o,3).keys()[0]),"add"); guard+=1
	guard=0
	while o.prepStep==6 and guard<12:
		use(g,"ing-"+String(g.remaining_ingredients(g.find_item(o.itemId),o,6).keys()[0]),"add"); guard+=1
	use(g,o.seatId)

func wait_reply(g,o):
	var started=Time.get_ticks_msec()
	var previous=started
	while o.get("customerReplyPending",false) and Time.get_ticks_msec()-started<4500:
		await create_timer(0.02).timeout
		var now=Time.get_ticks_msec()
		g.advance((now-previous)/1000.0); previous=now
	check(not o.get("customerReplyPending",false),"scheduled reply resolved")

func condition(mode: String):
	var g=Game.new(2,true,2468)
	g.ordering="recommend" # HPAIR measures the recommendation flow
	# Common authored warm-up: each condition earns its own history through delivery.
	plan(g,true)
	var first=g.queue[0]
	check(first.customerId=="nico","Day 1 Nico admitted naturally")
	use(g,first.seatId); choose(g,first,2)
	check(first.conversation.phase=="ready","scripted warm-up decision resolves")
	use(g,first.seatId); prepare(g,first)
	check(first.status=="paid" and g.payments.size()==1,"Day 1 actual delivery pays")
	var history=g.relationships.nico.encounters.duplicate(true)
	var before_payments=g.payments.size()
	use(g,first.seatId)
	check(g.payments.size()==before_payments and g.relationships.nico.encounters==history,"repeated delivery cannot duplicate payment/history")
	g.advance(10)
	use(g,first.seatId); use(g,"sink")
	use(g,"pos"); check(g.command({"type":"end-shift"},1).ok,"Day 1 settled through POS")
	check(g.command({"type":"next"}).ok and g.day==2,"advance to Day 2")
	g.customer_mode=mode
	g.provider_available=not dry and provider.configured()
	g.provider_configuration={} if dry else provider.generation_settings()
	g.comparison={"scenarioSeed":2468,"delayScheduleSeed":1357,"delaySamplesMs":[3000],"pairId":"HPAIR-01","conditionOrder":1 if mode=="authored" else 2}
	var requests=[]
	g.customer_request.connect(func(request):
		requests.append(request.duplicate(true))
		if provider.attempts>=max_calls:
			g.receive_reply(request.encounter_id,{"reason":"pair-call-cap"},request.request_id)
		else: provider.dispatch(request,g.provider_configuration))
	var deliver=func(request_id,order_id,result): g.receive_reply(order_id,result,request_id)
	provider.completed.connect(deliver)
	plan(g,false)
	var o=g.queue[0]
	check(o.customerId=="nico","Day 2 same customer returns naturally")
	use(g,o.seatId)
	check(not o.conversation.memory.is_empty() and o.conversation.memory.outcome=="served","return memory comes from actual delivery")
	var opening=o.dialogue.duplicate(true)
	var options=Conversation.choices(g,o)
	var t=Conversation.turn(g,o,options[1])
	var context=Conversation.agent_context(g,o,t)
	choose(g,o,2); await wait_reply(g,o)
	while o.conversation.phase=="hesitant" and o.conversation.turns<3:
		choose(g,o,1); await wait_reply(g,o)
	check(o.conversation.phase=="ready","Day 2 reaches order decision")
	var ticket=o.drink
	use(g,o.seatId)
	check(o.prepStep==1 and o.drink==ticket,"same automation policy confirms resulting ticket")
	# Collect any post-fallback usage once; never retry a failed live call.
	var collect_started=Time.get_ticks_msec()
	while not provider.active_requests.is_empty() and Time.get_ticks_msec()-collect_started<4000:
		await create_timer(0.02).timeout
	var export=g.export_session(["keyboard","keyboard"])
	samples.append({"condition":mode,"commonDay1Mode":"authored","day1History":history,"returnMemory":o.conversation.memory,"opening":opening,"firstChoices":options,"context":context,"requests":requests,"day2Transcript":o.conversation.transcript,"confirmedDrink":ticket,"session":export})
	provider.completed.disconnect(deliver)

func run():
	dry="--dry-run" in OS.get_cmdline_user_args()
	network_rerun="--network-rerun" in OS.get_cmdline_user_args()
	max_calls=2 if network_rerun else 3
	provider=Provider.new(); root.add_child(provider)
	if not dry:
		# Preserve existing live artifacts; an explicit network correction gets its own path.
		if FileAccess.file_exists(report_path()):
			printerr("FAIL: report already exists; do not overwrite or automatically rerun live"); quit(2); return
		if not provider.configured(): stop_preflight(provider.configuration_issue()); return
		var settings=provider.generation_settings()
		if settings.model!="gpt-5.6-luna" or settings.reasoningEffort!="none" or settings.inputUsdPerMillion>0.20 or settings.outputUsdPerMillion>1.20:
			stop_preflight("frozen nonsecret settings mismatch; no call sent"); return
	await condition("authored")
	if failures.is_empty(): await condition("agent")
	if samples.size()==2:
		check(samples[0].day1History==samples[1].day1History,"paired Day 1 histories identical")
		check(samples[0].context==samples[1].context,"paired Day 2 permitted context identical")
		if not dry:
			var outcomes=samples[1].session.records.filter(func(e):return e.type in ["customer_agent_reply","customer_agent_fallback"])
			check(not outcomes.is_empty(),"live attempt has accepted reply or explicit failure record")
	check(provider.attempts<=max_calls and provider.reserved<=max_calls*0.000672+0.000000001,"pair within frozen request/reservation cap")
	var report={"kind":"native-two-day-history-pair","dryRun":dry,"timeUtc":Time.get_datetime_string_from_system(true),"checks":checks,"failures":failures,"attempts":provider.attempts,"reservedUsd":provider.reserved,"settings":{} if dry else provider.generation_settings(),"samples":samples,"limitations":["common scripted Day 1 warm-up","domain harness positions player at stations","automation chooses; no observed human next action","one pair only; not eight-trial evaluation"]}
	report.networkCorrection=network_rerun
	report.priorFailedAttempts=1 if network_rerun else 0
	report.acceptedLiveReplies=0 if dry or samples.size()<2 else samples[1].session.records.filter(func(e):return e.type=="customer_agent_reply").size()
	report.unresolvedRequestsAtCapture=provider.active_requests.size()
	save_report(report)
	print("HISTORY PAIR: %d checks / %d failures / %d live calls" % [checks,failures.size(),provider.attempts])
	provider.cancel_all(); provider.queue_free(); quit(0 if failures.is_empty() else 1)
