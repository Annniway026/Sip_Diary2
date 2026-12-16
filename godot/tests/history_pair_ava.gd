extends "res://tests/history_pair.gd"
## HPAIR-02: domain pair, unchanged runtime, no human evidence.
var gate_samples=[]

func report_path() -> String:
	if report_override()!="": return report_override()
	return "res://../.tools/ava-history-pair-dry.json" if dry else "res://../.tools/ava-history-pair-live.json"

func save_report(report: Dictionary):
	report.scenario="HPAIR-02-Ava-liked-water"
	report.memoryGateAblation=gate_samples
	super.save_report(report)

func plan(g,buy: bool):
	while g.phase=="tutorial": g.command({"type":"tutorial-next"})
	check(g.command({"type":"menu","menu":["water","gin"]}).ok,"starter menu accepted")
	if buy:
		for k in ["gin","tonic","lime_slice","soda"]: check(g.command({"type":"draft","ingredient":k,"quantity":4}).ok,"legal purchase "+k)
	check(g.command({"type":"ready"},1).ok and g.command({"type":"ready"},2).ok,"both planning confirmations")
	g.advance(0); g.advance(36); g.advance(3)

func ava(g) -> Dictionary:
	for o in g.queue:
		if o.customerId=="ava": return o
	return {}

func condition(mode: String):
	var g=Game.new(2,true,8)
	g.ordering="recommend" # HPAIR measures the recommendation flow
	plan(g,true)
	var first=ava(g)
	check(not first.is_empty() and first.drink=="water","Day1 Ava naturally orders water with frozen seed")
	if first.is_empty(): return
	use(g,first.seatId); choose(g,first,1); choose(g,first,2)
	check(first.conversation.phase=="ready" and first.drink=="water","common warm-up asks then respects water")
	use(g,first.seatId); prepare(g,first)
	check(first.status=="paid" and g.payments.size()==1,"Day1 actual water delivered and paid")
	var history=g.relationships.ava.encounters.duplicate(true)
	check(not history.is_empty() and history.back().feedback=="liked" and history.back().drink=="water","verified served water liked")
	var payments=g.payments.size()
	use(g,first.seatId)
	check(g.payments.size()==payments and g.relationships.ava.encounters==history,"repeated delivery cannot duplicate payment/history")
	g.advance(10); use(g,first.seatId); use(g,"sink")
	use(g,"pos"); check(g.command({"type":"end-shift"},1).ok,"Day1 POS settlement")
	check(g.command({"type":"next"}).ok and g.day==2,"advance to Day2")
	g.customer_mode=mode; g.provider_available=not dry and provider.configured()
	g.provider_configuration={} if dry else provider.generation_settings()
	g.comparison={"scenarioSeed":8,"delayScheduleSeed":1357,"delaySamplesMs":[3000],"pairId":"HPAIR-02","conditionOrder":1 if mode=="authored" else 2}
	var requests=[]
	g.customer_request.connect(func(request):
		requests.append(request.duplicate(true))
		if provider.attempts>=max_calls: g.receive_reply(request.encounter_id,{"reason":"pair-call-cap"},request.request_id)
		else: provider.dispatch(request,g.provider_configuration))
	var deliver=func(request_id,order_id,result):g.receive_reply(order_id,result,request_id)
	provider.completed.connect(deliver)
	plan(g,false)
	var o=ava(g)
	check(not o.is_empty() and o.drink=="gin","Day2 Ava naturally orders gin")
	if o.is_empty(): provider.completed.disconnect(deliver); return
	use(g,o.seatId)
	check(o.conversation.memory.drink=="water" and o.conversation.memory.feedback=="liked","actual liked-water history bound to return")
	var opening=o.dialogue.duplicate(true)
	var options=Conversation.choices(g,o)
	check(options[1].drink=="water","Day2 offered same water as previous liked service")
	# Detached rule probe: no world/history mutation and no provider calls.
	var probe=o.duplicate(true)
	probe.conversation.phase="hesitant"; probe.conversation.turns=1; probe.conversation.asked=false; probe.conversation.proposedDrink="water"
	var clarify={"id":"clarify","drink":"water","text":"About Sparkling Water: crisp and alcohol-free. Does that help?"}
	var with_memory=Conversation.turn(g,probe,clarify)
	probe.conversation.memory={}
	var without_memory=Conversation.turn(g,probe,clarify)
	check(with_memory.fallback=="accept" and without_memory.fallback=="decline","same clarify: liked history changes authored decision accept vs decline")
	check(with_memory.decisions==without_memory.decisions and "accept" in with_memory.decisions and "decline" in with_memory.decisions,"model legal choices stay open under history ablation")
	gate_samples.append({"condition":mode,"action":clarify,"changedOnly":"detached conversation.memory","asked":false,"withLikedHistory":{"fallback":with_memory.fallback,"decisions":with_memory.decisions},"withoutHistory":{"fallback":without_memory.fallback,"decisions":without_memory.decisions}})
	var t=Conversation.turn(g,o,options[1])
	var context=Conversation.agent_context(g,o,t)
	choose(g,o,2); await wait_reply(g,o)
	while o.conversation.phase=="hesitant" and o.conversation.turns<3:
		choose(g,o,1); await wait_reply(g,o)
	check(o.conversation.phase=="ready","Day2 reaches final decision")
	var ticket=o.drink
	use(g,o.seatId)
	check(o.prepStep==1 and o.drink==ticket,"automation confirms resulting chosen ticket")
	var started=Time.get_ticks_msec()
	while not provider.active_requests.is_empty() and Time.get_ticks_msec()-started<4000: await create_timer(0.02).timeout
	var export=g.export_session(["keyboard","keyboard"])
	samples.append({"condition":mode,"commonDay1Mode":"authored","day1History":history,"returnMemory":o.conversation.memory,"opening":opening,"firstChoices":options,"context":context,"requests":requests,"day2Transcript":o.conversation.transcript,"confirmedDrink":ticket,"session":export})
	provider.completed.disconnect(deliver)
