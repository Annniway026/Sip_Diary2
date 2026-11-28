extends SceneTree
const Game=preload("res://scripts/game.gd")
const Agent=preload("res://scripts/agent.gd")
const Conversation=preload("res://scripts/conversation.gd")
const Router=preload("res://scripts/input_router.gd")
const Parity=preload("res://tests/parity.gd")
const Provider=preload("res://scripts/customer_provider.gd")
var failures: Array=[]
var checks=0

func check(condition: bool,label: String):
	checks+=1
	if not condition: failures.append(label); printerr("FAIL: ",label)

func _initialize():
	Parity.new().run(check)
	test_cocktail_menu()
	test_plan()
	test_input()
	test_service()
	test_conflicts()
	test_water_and_dirty()
	test_conversation()
	test_provider()
	test_map()
	test_week(false)
	test_week(true)
	print("GODOT NATIVE: %d checks / %d failures" % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func stocked(pilot: bool=false):
	var g=Game.new(7,pilot,1)
	for k in g.stock: g.stock[k]=20
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0); g.advance(3)
	return g

func use(g,id: int,target: String,action: String="interact",recipe: String="gin",extra: Dictionary={}):
	g.players[id-1].position=g.map.by_id(target).point
	var intent={"playerId":id,"action":action,"recipe":recipe}
	intent.merge(extra,true)
	g.resolve([intent])

func confirm(g,id: int=1):
	var o=g.queue[0]
	for i in range(3): use(g,id,o.seatId)
	return o

func prepare(g,o,id: int=1,recipe: String="gin"):
	use(g,id,"glass"); use(g,id,"ice"); use(g,id,"materials","interact",recipe)
	use(g,id,"slot-1","pickup")
	for i in range(3): use(g,id,"slot-1")
	use(g,id,"slot-1","pickup")

func test_cocktail_menu():
	var catalog=Game.new()
	check(catalog.MENU.size()==7 and catalog.menu.size()==7,"six IBA cocktails plus non-alcoholic water available")
	check(not catalog.command({"type":"menu","menu":["gin","water"]}).ok,"legacy recipe cannot enter IBA menu")
	for id in catalog.MENU:
		if id=="water": continue
		var entry=catalog.MENU[id]
		check(entry.source.slug==id and entry.source.ingredients.size()>=3 and entry.source.method!="","IBA recipe and provenance retained / "+id)
		check(not catalog.allowed("theo",id) if catalog.profiles.theo.preferences.hardRestrictions.alcoholFree else true,"restriction guard / "+id)
		for customer in catalog.profiles:
			if catalog.profiles[customer].preferences.hardRestrictions.alcoholFree:
				check(not catalog.allowed(customer,id) and catalog.allowed(customer,"water"),"alcohol-free restriction / "+customer+" / "+id)
		var g=Game.new()
		g.command({"type":"menu","menu":[id,"water"]})
		for k in g.stock: g.stock[k]=20
		g.command({"type":"ready"},1); g.command({"type":"ready"},2)
		g.advance(0); g.advance(3)
		var o=g.queue[0]
		# Fixture assigns an explicit request so every recipe is exercised independently of preference sampling.
		o.drink=id; g.update_recipe(o)
		use(g,1,o.seatId)
		use(g,1,o.seatId,"choose",id,{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
		use(g,1,o.seatId,"choose",id,{"choice":2,"choiceOrderId":o.id,"choiceRevision":1})
		use(g,1,o.seatId)
		prepare(g,o,1,id); use(g,1,o.seatId)
		check(g.payments.size()==1 and o.status=="paid" and g.payments[0].amount==entry.price,"full preparation and sale / "+id)
		check(o.consumed==entry.recipe,"stock consumption matches game recipe / "+id)
		check(Conversation.memory(g,o).text.contains(entry.name),"verified memory supports imported drink / "+id)
		for k in entry.recipe: check(g.stock[k]==20-entry.recipe[k],"ingredient deducted once / "+id+" / "+k)

func test_plan():
	var g=Game.new()
	check(g.profiles.size()==21,"all customer profiles bundled natively")
	g.command({"type":"ready"},1)
	var rev=g.revision
	g.command({"type":"draft","ingredient":"soda","quantity":4},2)
	check(g.ready.is_empty(),"plan edits revoke both confirmations")
	check(not g.command({"type":"ready","revision":rev},1).ok,"stale plan cannot open")
	check(not g.command({"type":"draft","ingredient":"gin","quantity":999},1).ok,"over-budget purchase rejected")
	check(g.draft.gin==0 and g.cash==100,"invalid purchase is atomic")
	g.advance(9999)
	check(g.seconds==0 and g.phase=="planning","planning has no clock")
	g.command({"type":"ready"},1); check(g.phase=="planning","one approval does not open")
	g.command({"type":"ready"},2)
	check(g.cash==96 and g.stock.soda==4 and g.phase=="service","two approvals buy once")
	g.command({"type":"ready"},2)
	check(g.cash==96 and g.ledger.size()==1,"repeated approval never repurchases")
	var policy=Agent.new()
	for modes in [["agent","keyboard"],["keyboard","agent"]]:
		var mixed=Game.new()
		mixed.command({"type":"draft","ingredient":"soda","quantity":2},1)
		for i in range(20): policy.planning(mixed,modes)
		check(mixed.phase=="planning" and mixed.ready==[modes.find("agent")+1] and mixed.draft.soda==2,"mixed agent respects human edits and only confirms itself")

func test_input():
	var g=stocked()
	var a=Game.neutral(); a.move=Vector2(1,0)
	var b=Game.neutral(); b.move=Vector2(-1,0)
	var p=g.players[0].position
	g.step([a,b],0.05)
	check(g.dual_seconds==0.05 and g.players[0].position.x>p.x,"simultaneous independent movement")
	var before=g.players[0].position
	a.move=Vector2(1,1); g.step([a,Game.neutral()],0.05)
	check(g.players[0].position.distance_to(before)<=8.00001,"diagonal speed normalized")
	g.clear_input("pause")
	check(g.players.all(func(player):return player.held and player.pickupHeld and player.choiceHeld),"pause suppresses held action edges")
	var r=Router.new()
	check(r.axis(0.2)==0 and r.axis(-0.1)==0 and is_equal_approx(r.axis(1),1),"gamepad deadzone")
	r.modes=["keyboard","gamepad"]; r.pad_id=-1
	check(r.sample(1).move==Vector2.ZERO and not r.sample(1).interact,"disconnected pad is neutral")
	var pad=r.pad_frame(Vector2(0.05,-0.1),Vector2.RIGHT,[JOY_BUTTON_A,JOY_BUTTON_RIGHT_SHOULDER])
	check(pad.move==Vector2.RIGHT and pad.interact and pad.choice==2 and not pad.pickup,"simulated standard pad keeps D-pad, action and shoulder choice separate")
	var keyboard=Game.neutral(); keyboard.move=Vector2.LEFT
	var simultaneous=stocked()
	simultaneous.step([keyboard,pad],0.05)
	check(simultaneous.dual_seconds>0,"keyboard and simulated gamepad run in same native tick")
	var edge=stocked()
	var o=edge.queue[0]
	edge.players[0].position=edge.map.by_id(o.seatId).point
	a=Game.neutral(); a.interact=true
	edge.step([a,Game.neutral()],0)
	var count=edge.players[0].count
	for i in range(5): edge.step([a,Game.neutral()],0)
	check(edge.players[0].count==count,"held interaction does not repeat")
	edge.step([Game.neutral(),Game.neutral()],0)
	edge.step([a,Game.neutral()],0)
	check(edge.players[0].count==count+1,"release allows next independent interaction")

func test_service():
	var g=stocked()
	var o=confirm(g)
	check(o.prepStep==1 and o.has("confirmedAt"),"greet listen confirm sequence")
	prepare(g,o,1,o.drink)
	var c=g.find_item(o.itemId)
	check(o.prepStep==7 and c.holder==1,"eight-step preparation uses five-slot workbench")
	check(g.payments.is_empty(),"preparation alone does not pay")
	use(g,1,"seat-2")
	check(g.payments.is_empty() and c.holder==1,"wrong seat cannot deliver")
	g.players[1].position=g.players[0].position
	g.resolve([{"playerId":1,"action":"pass"}])
	check(c.holder==2 and o.owner==2,"passing updates unique ownership")
	use(g,2,o.seatId); use(g,2,o.seatId)
	check(g.payments.size()==1 and c.holder=="customer" and o.status=="paid","correct recipient pays exactly once")
	check(g.payments[0].customerId==o.customerId and g.payments[0].itemId==o.itemId,"payment retains cup/customer/order identity")
	check(g.relationships[o.customerId].familiarity==1,"verified delivery increases familiarity")
	g.advance(10)
	check(g.seat_state(o.seatId).state=="Dirty","guest departure dirties seat")
	use(g,2,o.seatId)
	check(g.seat_state(o.seatId).state=="Dirty","collection alone does not clean seat")
	use(g,2,"sink")
	check(c.holder=="washed" and g.seat_state(o.seatId).state=="Clean","washing reopens seat")
	var bad=stocked(); var bo=confirm(bad)
	prepare(bad,bo,1,"whiskey" if bo.drink!="whiskey" else "water")
	use(bad,1,bo.seatId)
	check(bad.payments.is_empty(),"wrong recipe never completes an order")
	use(bad,1,"sink")
	check(bo.prepStep==1 and not bo.discarded.is_empty(),"discard keeps consumed waste and resets glass step")

func test_conflicts():
	var g=stocked()
	var o=confirm(g)
	for p in g.players: p.position=g.map.by_id("glass").point
	g.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(g.items.size()==1 and g.items[0].holder==1,"same-frame glass contention creates one cup")
	var c=g.items[0]
	for p in g.players: p.position=g.map.by_id("slot-1").point
	g.resolve([{"playerId":1,"action":"pickup"},{"playerId":2,"action":"pickup"}])
	check(c.holder=="slot-1","same-frame place/pickup cannot chain")
	g.resolve([{"playerId":1,"action":"pickup"},{"playerId":2,"action":"pickup"}])
	check(c.holder==1,"same-frame pickup has one winner")
	g.players[1].position=g.players[0].position
	g.resolve([{"playerId":1,"action":"pass"},{"playerId":2,"action":"pass"}])
	check(c.holder==2 and g.handoffs==1,"same-frame pass cannot ping-pong")
	var expires=stocked(); var eo=confirm(expires)
	prepare(expires,eo,1,eo.drink)
	expires.players[0].position=expires.map.by_id(eo.seatId).point
	expires.seconds=eo.admittedAt+eo.patienceBudget-0.05
	var input=Game.neutral(); input.interact=true
	expires.step([input,Game.neutral()],0.05)
	check(eo.status=="lost" and expires.payments.is_empty(),"deadline wins over same-frame delivery")
	var pos=stocked()
	use(pos,1,"pos")
	var old_drink=pos.orders[0].drink
	pos.command({"type":"pos-menu","menu":["whiskey","water"]},1)
	check(pos.orders[0].drink==old_drink,"POS menu change preserves existing requests")
	check(not pos.command({"type":"end-shift"},2).ok,"teammate cannot hijack POS")
	pos.command({"type":"end-shift"},1); pos.command({"type":"end-shift"},1)
	check(pos.receipts.size()==1 and pos.totals().rent==10,"early close settles and charges rent once")

func test_water_and_dirty():
	var g=stocked()
	var o=confirm(g)
	use(g,2,"glass","pickup"); use(g,2,"tap")
	var water=g.held_by(2)
	use(g,2,o.seatId)
	check(water.holder==2 and not o.has("watersServed"),"early courtesy water rejected")
	g.advance(76)
	var before=g.stock.duplicate()
	use(g,2,o.seatId)
	check(o.waterPatienceBonus==20 and water.holder=="guest-water","low-patience water restores twenty seconds")
	check(before==g.stock and g.payments.is_empty() and g.relationships[o.customerId].familiarity==0,"water changes no stock, money, familiarity")
	prepare(g,o,1,o.drink); use(g,1,o.seatId); g.advance(10)
	var t=g.seat_state(o.seatId)
	check(t.state=="Dirty" and t.dirtyCupIds.size()==2,"both guest cups need cleaning")
	use(g,1,o.seatId); use(g,1,"sink")
	check(t.state=="Dirty","first of two washes does not reopen seat")
	use(g,1,o.seatId); use(g,1,"sink")
	check(t.state=="Clean","all guest cups washed reopens seat")
	var dirty=stocked(); var d=confirm(dirty); prepare(dirty,d,1,d.drink); use(dirty,1,d.seatId)
	use(dirty,2,"pos"); dirty.command({"type":"end-shift"},2); dirty.command({"type":"next"},1)
	check(dirty.seat_state(d.seatId).state=="Dirty","dirty seats persist into following day")

func test_conversation():
	var g=stocked(true)
	var o=g.queue[0]
	use(g,1,o.seatId)
	check(o.conversation.owner==1 and Conversation.choices(g,o).size()==2,"pilot starts with owner and two choices")
	use(g,2,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
	check(o.conversation.turns==0,"partner cannot take over conversation")
	use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":9})
	check(o.conversation.turns==0,"stale dialogue revision rejected")
	use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
	check(o.conversation.phase=="discuss" and o.conversation.asked,"asking reveals preference")
	use(g,1,o.seatId,"choose","gin",{"choice":2,"choiceOrderId":o.id,"choiceRevision":1})
	check(o.conversation.phase=="ready" and o.prepStep==0,"respect choice still needs explicit confirmation")
	use(g,1,o.seatId); prepare(g,o,1,o.drink); use(g,1,o.seatId)
	check(g.payments.size()==1 and o.has("feedback"),"pilot feedback comes from actual delivery")
	var r=g.relationships[o.customerId]
	var count=r.encounters.size(); g.record_encounter(o)
	check(r.encounters.size()==count,"encounter recording is idempotent")
	var mem=Conversation.memory(g,o)
	check(mem.id==o.id+"-outcome" and mem.text.contains("On day 1"),"memory cites a verified same-customer outcome")
	var diary=JSON.stringify(g.public_diary())
	check(not diary.contains("trust") and not diary.contains("drinkAffinity"),"public diary excludes hidden preference and trust")

func test_provider():
	var g=stocked(true)
	g.customer_mode="agent"
	var o=g.queue[0]
	use(g,1,o.seatId)
	use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
	check(g.records.any(func(e):return e.type=="customer_agent_fallback" and e.reason=="provider-not-configured"),"native agent mode works without credentials")
	var p=stocked(true)
	p.customer_mode="agent"; p.provider_available=true
	var clock=[0]
	p.now_ms=func():return clock[0]
	var po=p.queue[0]
	use(p,1,po.seatId); use(p,1,po.seatId,"choose","gin",{"choice":1,"choiceOrderId":po.id,"choiceRevision":0})
	check(po.customerReplyPending and p.pending.size()==1,"one outstanding reply per encounter")
	var request=p.pending[po.id].request
	var reply={"request_id":request.request_id,"customer_id":request.customer_id,"encounter_id":request.encounter_id,"state_version":request.state_version,"response_id":"explain_preference","referenced_event_ids":[],"dialogue":"I enjoy a crisp flavor tonight."}
	check(p.validate_reply(reply,request),"bounded native provider accepts current legal reaction")
	var invalid=reply.duplicate(true); invalid.dialogue="Yesterday you served me a free drink."
	check(not p.validate_reply(invalid,request),"unsupported history and promises rejected")
	var before=p.patience(po).seconds
	p.advance(1)
	check(is_equal_approx(p.patience(po).seconds,before),"pending reply freezes only that customer's patience")
	p.receive_reply(po.id,{"reply":reply})
	check(po.conversation.turns==0,"network completion alone does not commit while paused")
	p.advance(0)
	check(po.conversation.turns==1 and not po.customerReplyPending,"resume commits once")
	use(p,1,po.seatId,"choose","gin",{"choice":2,"choiceOrderId":po.id,"choiceRevision":1})
	clock[0]=3001; p.advance(0)
	check(po.conversation.phase=="ready" and p.records.any(func(e):return e.type=="customer_agent_fallback" and e.reason=="deadline"),"three-second deadline uses authored continuation")
	var turns=po.conversation.turns
	p.receive_reply(po.id,{"reply":reply}); p.advance(0)
	check(po.conversation.turns==turns,"late success never replaces fallback")
	var exported=JSON.stringify(p.export_session(["keyboard","keyboard"]))
	check(not exported.contains("SIPDIARY_API_KEY") and not exported.contains("Bearer"),"session does not expose credentials")
	var extra=reply.duplicate(true); extra.extra="unsupported"
	check(not p.validate_reply(extra,request),"provider extra fields rejected")
	extra=reply.duplicate(true); extra.referenced_event_ids=["other-customer-outcome"]
	check(not p.validate_reply(extra,request),"foreign customer memory rejected")
	var provider=Provider.new()
	check(provider.valid_count(10,160) and not provider.valid_count(1.5,160) and not provider.valid_count(-1,160) and not provider.valid_count(161,160),"native usage limits reject fractional, negative and over-cap accounting")
	provider.free()
	p.request_reply(po,"arrival",{"text":"A water, please.","responseId":"first_request","eventIds":[]},{})
	check(p.records.any(func(e):return e.type=="customer_agent_fallback" and e.reason=="call-cap"),"visit cap survives mode changes within encounter")

func test_map():
	var g=Game.new()
	check(g.map.seats.size()==9 and g.map.slots.size()==5,"three tables plus six bar seats, five work slots")
	for fixture in g.map.colliders:
		check(not g.map.can_stand(fixture.rect.get_center()),"solid fixture "+fixture.id)
	check(g.map.clear(Vector2(520,620),Vector2(520,400)),"two-cell service passage remains open")
	for target in g.map.stations+g.map.slots+g.map.seats+[g.map.pos]:
		check(g.map.can_stand(target.point) and g.map.nearest(target.point)>=0,"reachable service approach "+target.id)
	var before=Vector2(300,620)
	check(g.map.move(before,Vector2(-200,0)).x>218,"long movement cannot tunnel through glass cabinet")

func test_week(pilot: bool):
	var g=Game.new(7,pilot,1)
	var policy=Agent.new()
	var modes=["agent","agent"]
	var ticks=0
	while g.phase!="result" and ticks<30000:
		if ticks%3==0: policy.planning(g,modes)
		g.step([policy.input(g,1,modes),policy.input(g,2,modes)],0.05)
		ticks+=1
	check(g.phase=="result" and g.day==7,"native seven-day completion / pilot="+str(pilot))
	check(g.orders.size()==21 and g.receipts.size()==7,"21 visits and seven receipts / pilot="+str(pilot))
	check(g.payments.size()==21,"all visits served via real agent movement/actions / pilot="+str(pilot))
	check(g.seats.all(func(t):return t.state in ["Empty","Clean"]),"seven-day cleanup complete / pilot="+str(pilot))
	check(g.cash==100+g.totals().profit and g.totals().rent==70,"seven-day ledger reconciles / pilot="+str(pilot))
	check(g.ledger.filter(func(r):return r.type=="sale").size()==g.payments.size(),"no duplicate sale entries / pilot="+str(pilot))
	print("WEEK pilot=",pilot," ticks=",ticks," payments=",g.payments.size()," cash=",g.cash," result=",g.result)
	DirAccess.make_dir_recursive_absolute("res://test-output")
	var f=FileAccess.open("res://test-output/week-%s.json" % ("pilot" if pilot else "standard"),FileAccess.WRITE)
	f.store_string(JSON.stringify(g.export_session(modes),"  "))
