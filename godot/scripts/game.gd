extends RefCounted
## Authoritative native domain. Input and presentation may only send commands.
signal customer_request(request: Dictionary)
signal record_emitted(record: Dictionary)
const Geometry = preload("res://scripts/geometry.gd")
const Conversation = preload("res://scripts/conversation.gd")
const Comparison = preload("res://scripts/comparison.gd")
const Provider = preload("res://scripts/customer_provider.gd")
const BuildIdentity = preload("res://scripts/build_identity.gd")
const BUILD = "godot-0.5.0"
## Pilot shaker (T18): presses needed to finish shaking, and the shaker's starting slot.
const SHAKES_REQUIRED = 8
const SHAKER_HOME = "slot-5"
var build_identity=BuildIdentity.get_identity()
var PRICES={"gin":2,"whiskey":2,"tonic":1,"soda":1,"garnish":1}
var ingredient_names: Dictionary={}
var garnish_ingredients: Array=[]
var MENU={"gin":{"name":"Gin & Tonic","price":15,"recipe":{"gin":1,"tonic":1,"garnish":1}},"whiskey":{"name":"Whiskey Highball","price":15,"recipe":{"whiskey":1,"soda":1,"garnish":1}},"water":{"name":"Sparkling Water","price":5,"recipe":{"soda":1}}}
var map = Geometry.new()
var profiles: Dictionary = {}
var relationships: Dictionary = {}
var players: Array = []
var phase="planning"
var tutorial_page=0
var day=1
var total_days=7
var pilot=true
var customer_mode="authored"
var provider_available=false
var provider_configuration: Dictionary={}
var seconds=0.0
var elapsed=0.0
var frame=0
var cash=100
var stock: Dictionary = {}
var draft: Dictionary = {}
var menu: Array = ["gin","whiskey","water"]
var ready: Array = []
var revision=0
var human_edited=false
var serial=0
var next_arrival=0
var orders: Array=[]
var queue: Array=[]
var items: Array=[]
var seats: Array=[]
var ledger: Array=[]
var payments: Array=[]
var receipts: Array=[]
var discards: Array=[]
var handoffs=0
var records: Array=[]
var pos_owner=0
var ended_early=false
var result=""
var dual_seconds=0.0
var dual_interactions=0
var dual_moving=false
var seed_value=1
var random_state=1
var session_id=""
var started_at=""
var comparison: Dictionary={}
var comparison_turns: Dictionary={}
var pending: Dictionary={}
var closed_requests: Dictionary={}
var call_counts: Dictionary={}
var attempts=0
var request_sequence=0
var now_ms: Callable = func(): return Time.get_ticks_msec()
## T19 guess-the-drink ordering. "guess" is the Pilot default; "recommend" keeps the
## earlier recommendation flow for reproducing P08/HPAIR evidence (tracker fallback F11).
var ordering="guess"
var rules: Dictionary={"maxAsks":3,"askPatienceCost":10,"basePatience":110,"tipMaxRate":0.2,"garnishErrorTipPenalty":0.25}
var clue_state=1

func _init(days: int=7,dialogue_pilot: bool=true,seed_number: int=1):
	total_days=clampi(days,1,7); pilot=dialogue_pilot; seed_value=seed_number; random_state=seed_number
	session_id="godot-%d-%d" % [Time.get_unix_time_from_system(),Time.get_ticks_usec()]
	started_at=Time.get_datetime_string_from_system(true)
	if pilot:
		var catalog=JSON.parse_string(FileAccess.get_file_as_string("res://data/drinks/menu.json"))
		MENU=catalog.drinks
		PRICES=catalog.ingredientPrices
		ingredient_names=catalog.ingredientNames
		garnish_ingredients=catalog.garnishIngredients
		for drink in MENU:
			for key in MENU[drink].recipe: MENU[drink].recipe[key]=int(MENU[drink].recipe[key])
		menu=unlocked_drinks()
		phase="tutorial"
	else: menu=["gin","water"]
	for key in PRICES: stock[key]=0; draft[key]=0
	for i in range(2): players.append({"id":i+1,"position":map.SPAWNS[i],"held":false,"passHeld":false,"pickupHeld":false,"choiceHeld":false,"count":0})
	for t in map.seats: seats.append({"id":t.id,"kind":t.kind,"state":"Empty","customerId":"","orderId":"","cupId":"","dirtyCupIds":[]})
	if pilot:
		items.append(new_shaker())
		map.use_shelves()
		if FileAccess.file_exists("res://data/rules/ordering.json"):
			var loaded=JSON.parse_string(FileAccess.get_file_as_string("res://data/rules/ordering.json"))
			if loaded is Dictionary:
				for key in rules: rules[key]=loaded.get(key,rules[key])
		clue_state=(seed_number*2654435761+12345)&0xffffffff
	var dir=DirAccess.open("res://data/customers")
	if dir:
		for name in dir.get_files():
			if name.ends_with(".json") and name!="profile.schema.json":
				var p=JSON.parse_string(FileAccess.get_file_as_string("res://data/customers/"+name))
				profiles[p.id]=p
				if p.kind=="regular": relationships[p.id]={"trust":1,"familiarity":0,"firstNumber":0,"discovered":false,"encounters":[],"summary":{"visits":0,"served":0,"lost":0,"unserved":0}}

static func neutral() -> Dictionary:
	return {"move":Vector2.ZERO,"interact":false,"pass":false,"pickup":false,"choice":0,"recipe":"gin"}

func random_value() -> float:
	random_state=(random_state*1664525+1013904223)&0xffffffff
	return float(random_state)/4294967296.0

func emit_event(type: String,detail: Dictionary={}):
	records.append(detail.duplicate(true).merged({"type":type,"frame":frame,"activeMs":roundi(elapsed*1000)}))
	record_emitted.emit(records.back())

func active() -> bool: return phase in ["service","overtime"]
func cost() -> int:
	var n=0
	for k in draft: n+=draft[k]*PRICES[k]
	return n

func post(type: String,amount: int,reference: String) -> bool:
	for row in ledger:
		if row.reference==reference: return false
	cash+=amount
	ledger.append({"id":ledger.size()+1,"day":day,"type":type,"amount":amount,"reference":reference,"balance":cash})
	return true

func totals(for_day: int=0) -> Dictionary:
	var t={"sales":0,"tips":0,"purchases":0,"rent":0,"profit":0}
	for row in ledger:
		if for_day and row.day!=for_day: continue
		if row.type=="sale": t.sales+=row.amount
		elif row.type=="purchase": t.purchases-=row.amount
		elif row.type=="rent": t.rent-=row.amount
		elif row.type=="tip": t.tips+=row.amount
	t.profit=t.sales+t.tips-t.purchases-t.rent
	return t

func edit_plan():
	revision+=1; ready.clear()

func command(action: Dictionary,player_id: int=1,source: String="human") -> Dictionary:
	var type=action.get("type","")
	var why=""
	if type=="draft":
		var key=action.get("ingredient","")
		var q=action.get("quantity",-1)
		if phase!="planning": why="planning_only"
		elif not PRICES.has(key) or not (q is int or q is float) or q!=floor(q) or q<0 or q>999: why="invalid_quantity"
		elif cost()+(q-draft[key])*PRICES[key]>cash: why="unaffordable"
		elif draft[key]!=int(q): draft[key]=int(q); edit_plan(); human_edited=human_edited or source=="human"
	elif type in ["menu","pos-menu"]:
		var m=action.get("menu",[])
		if type=="menu" and phase!="planning": why="planning_only"
		elif type=="pos-menu" and (pos_owner!=player_id or not map.nearby_pos(players[player_id-1].position) or phase!="service"): why="terminal_required"
		elif not m is Array or not "water" in m or m.size()<2 or m.size()>MENU.size(): why="invalid_menu"
		else:
			var seen={}
			for key in m:
				if not MENU.has(key) or seen.has(key): why="invalid_menu"; break
				if pilot and int(MENU[key].unlockDay)>day: why="locked_drink"; break
				seen[key]=true
			if why=="" and m!=menu:
				menu=m.duplicate()
				if type=="menu": edit_plan(); human_edited=human_edited or source=="human"
				else: emit_event("menu_changed",{"playerId":player_id,"menu":menu.duplicate(),"appliesTo":"new_arrivals"})
	elif type in ["tutorial-next","tutorial-back"]:
		if phase!="tutorial" or not player_id in [1,2]: why="tutorial_only"
		elif type=="tutorial-back":
			if tutorial_page==0: why="first_tutorial_card"
			else: tutorial_page-=1
		else:
			var drinks=new_drinks()
			emit_event("recipe_tutorial_seen",{"day":day,"drink":drinks[tutorial_page],"playerId":player_id,"source":source})
			if tutorial_page+1==drinks.size(): phase="planning"
			else: tutorial_page+=1
	elif type=="ready":
		if phase!="planning" or not player_id in [1,2]: why="invalid_ready"
		elif action.get("revision",revision)!=revision: why="stale_plan"
		else:
			if not player_id in ready: ready.append(player_id)
			if ready.size()==2:
				post("purchase",-cost(),"purchase-%d" % day)
				for k in stock: stock[k]+=draft[k]
				phase="service"; emit_event("bar_opened",{"day":day})
	elif type=="next":
		if phase!="settlement": why="settlement_only"
		else:
			day+=1; phase="planning"; seconds=0; next_arrival=0; pos_owner=0; ended_early=false; human_edited=false; edit_plan()
			for k in draft: draft[k]=0
			if pilot:
				menu=unlocked_drinks()
				tutorial_page=0
				phase="tutorial"
				reset_shaker()
	elif type=="pos-close":
		if pos_owner!=player_id: why="terminal_required"
		else: pos_owner=0; emit_event("pos_closed",{"playerId":player_id})
	elif type=="end-shift":
		if pos_owner!=player_id or not active() or not map.nearby_pos(players[player_id-1].position): why="terminal_required"
		else:
			for o in queue.duplicate(): depart(o,"early_close",seconds)
			advance_seats(true); ended_early=true; flush_replies(); settle()
	elif type=="recommend":
		var o=find_order(action.get("orderId",""))
		var d=action.get("drink","")
		if pilot: why="use_dialogue_choices"
		elif o.is_empty() or not o in queue or o.prepStep!=0 or o.get("dialogue",{}).get("stage","")!="request": why="cannot_recommend"
		elif o.get("customerReplyPending",false): why="customer_reply_pending"
		elif not d in menu: why="unavailable_drink"
		elif o.offers.size()>=profiles[o.customerId].ordering.recommendationLimit: why="recommendation_limit"
		else:
			var decision=legal(o.customerId,d)
			var line=profiles[o.customerId].interaction.responseTemplates[decision].replace("{drink}",MENU[d].name)
			request_reply(o,"recommendation",{"text":line,"responseId":decision,"eventIds":[]},{"drink":d})
	elif type=="decline":
		var o=find_order(action.get("orderId",""))
		if phase!="service" or o.is_empty() or not o in queue or o.status!="open" or o.prepStep!=0: why="cannot_decline"
		else:
			if o.seatId!="": dirty_seat(seat_state(o.seatId),o,false)
			o.status="declined"; o.resolvedAt=seconds; queue.erase(o); discard_reply(o.id,"stale-state"); record_encounter(o)
	else: why="invalid_action"
	if why!="": emit_event("command_rejected",{"playerId":player_id,"action":type,"reason":why}); return {"ok":false,"reason":why}
	emit_event("week_action",{"playerId":player_id,"source":source,"action":action.duplicate(true)})
	return {"ok":true}

func allowed(id: String,drink: String) -> bool:
	return not profiles[id].preferences.hardRestrictions.alcoholFree or MENU[drink].get("alcoholFree",drink=="water")

func preference_tags(drink: String) -> Array:
	var facts: Dictionary=MENU[drink].get("dialogueTags",{})
	if facts.is_empty(): return []
	# Keep the original preference match for guests who like light drinks.
	return facts.flavors+["light","alcohol-free"] if facts.strength=="alcohol-free" else facts.flavors+[facts.strength]

func affinity(id: String,drink: String) -> String:
	var p=profiles[id].preferences
	if p.drinkAffinity.has(drink): return p.drinkAffinity[drink]
	if not allowed(id,drink): return "restricted"
	var tags=preference_tags(drink)
	if p.flavorTags.disliked.any(func(t):return t in tags): return "disliked"
	if p.flavorTags.liked.any(func(t):return t in tags): return "preferred"
	return "compatible"

func new_drinks(for_day: int=0) -> Array:
	if not pilot: return []
	var unlock_day=day if for_day==0 else for_day
	return MENU.keys().filter(func(key):return int(MENU[key].unlockDay)==unlock_day)

func unlocked_drinks() -> Array:
	if not pilot: return MENU.keys()
	var drinks=[]
	for unlock_day in range(1,day+1):
		drinks.append_array(new_drinks(unlock_day))
	return drinks

func menu_options() -> Array:
	if not pilot: return [["gin","water"],["whiskey","water"],["gin","whiskey","water"]]
	var unlocked=unlocked_drinks()
	if unlocked.size()==2: return [unlocked]
	return [unlocked.slice(0,2),["water",unlocked.back()],unlocked]

func unlocked_ingredients() -> Array:
	var unlocked=unlocked_drinks()
	return PRICES.keys().filter(func(k):return unlocked.any(func(d):return MENU[d].recipe.has(k)))

func planning_ingredients() -> Array:
	return PRICES.keys().filter(func(k):return menu.any(func(d):return MENU[d].recipe.has(k)))

func ingredient_name(key: String) -> String:
	return ingredient_names.get(key,key.replace("_"," "))

func stage_ingredients(drink: String,index: int) -> Dictionary:
	var required={}
	var entry=MENU[drink]
	for k in entry.recipe:
		var finish=int(entry.get("garnishRecipe",{}).get(k,entry.recipe[k] if k in garnish_ingredients else 0))
		var amount=finish if index==6 else int(entry.recipe[k])-finish
		if amount>0: required[k]=amount
	return required

func remaining_ingredients(c: Dictionary,o: Dictionary,index: int) -> Dictionary:
	var required=stage_ingredients(o.drink,index)
	var base=stage_ingredients(o.drink,3) if index==6 else {}
	var remaining={}
	for k in required:
		var amount=int(required[k])+int(base.get(k,0))-int(c.consumed.get(k,0))
		if amount>0: remaining[k]=amount
	return remaining

func legal(id: String,drink: String) -> String:
	if not drink in menu: return "unavailable"
	if not allowed(id,drink): return "restricted"
	return "accept" if relationships[id].trust>={"preferred":0,"compatible":2,"disliked":3}[affinity(id,drink)] else "decline"

func find_order(id: String) -> Dictionary:
	for o in orders:
		if o.id==id: return o
	return {}
func find_item(id: String) -> Dictionary:
	for c in items:
		if c.id==id: return c
	return {}
func held_by(id: int) -> Dictionary:
	for c in items:
		if is_same(c.holder,id): return c
	return {}
func seat_state(id: String) -> Dictionary:
	for t in seats:
		if t.id==id: return t
	return {}

func dirty_cup_at_seat(seat: Dictionary) -> Dictionary:
	if seat.get("state")!="Dirty": return {}
	for id in seat.dirtyCupIds:
		var cup=find_item(id)
		if is_same(cup.get("holder"),seat.id): return cup
	return {}

func admit():
	var sampled=menu[mini(menu.size()-1,int(random_value()*menu.size()))]
	var id=""
	if pilot: id=["nico","theo","ava"][next_arrival%3]
	else:
		var pool=[]
		# Fixed order matches the Web profile import order, not filesystem enumeration.
		for key in ["nico","ava","theo","iris","leo","sora","milo","eden","kai","noor","remy","lena","oscar","yuna","felix","cleo","hugo","rowan","mina","jules"]:
			if profiles[key].ordering.arrivalSlot==next_arrival+1: pool.append(key)
		id=pool[int((day-1)/2)%pool.size()]
	var drink=sampled
	if profiles[id].ordering.requestPolicy!="random_menu_choice":
		var choices=menu.filter(func(d): return legal(id,d)=="accept")
		var preferred=choices.filter(func(d): return affinity(id,d)=="preferred")
		if not sampled in preferred:
			drink=preferred[0] if not preferred.is_empty() else sampled if sampled in choices else choices[0]
	if guessing(): drink=pick_target(id)
	serial+=1; next_arrival+=1
	var o={"id":"order-%d" % serial,"customerId":id,"regularId":id,"customerNumber":serial,"arrivalSlot":next_arrival,"day":day,"drink":drink,"status":"open","prepStep":0,"consumed":{},"discarded":{},"attempts":0,"stepChangedAt":seconds,"owner":0,"itemId":"","admittedAt":seconds,"patienceBudget":110,"waterPatienceBonus":0.0,"customerWaitBonus":0.0,"offers":[],"seatId":"","requestObserved":false}
	if guessing(): o.merge({"targetDrink":drink,"targetRevealed":false,"clues":[],"asks":0,"rejections":0,"patienceBudget":float(rules.basePatience)},true)
	update_recipe(o); orders.append(o); queue.append(o); assign_seat(o)
	emit_event("customer_arrived",{"day":day,"orderId":o.id,"customerId":id,"customerNumber":serial,"drink":drink})

func update_recipe(o: Dictionary):
	o.recipe=MENU[o.drink].name; o.ingredients=MENU[o.drink].recipe.duplicate(); o.price=MENU[o.drink].price

func assign_seat(o: Dictionary):
	for t in seats:
		if t.state in ["Empty","Clean"]:
			t.state="Occupied"; t.customerId=o.customerId; t.orderId=o.id; t.cupId=""; t.dirtyCupIds=[]
			o.seatId=t.id; o.seatedAt=seconds+3; o.walkStartedAt=seconds
			o.customerRoute=map.customer_route(map.by_id(t.id))
			emit_event("customer_seat_chosen",{"orderId":o.id,"customerId":o.customerId,"seatId":t.id,"seatedAt":o.seatedAt})
			return

func clean_seat(t: Dictionary):
	t.state="Clean"; t.customerId=""; t.orderId=""; t.cupId=""; t.dirtyCupIds=[]

func dirty_seat(t: Dictionary,o: Dictionary,with_drink: bool):
	t.dirtyCupIds=o.get("courtesyCupIds",[]).duplicate()
	if with_drink: t.dirtyCupIds.push_front(t.cupId)
	if t.dirtyCupIds.is_empty(): clean_seat(t); return
	t.state="Dirty"
	for id in t.dirtyCupIds:
		var c=find_item(id)
		c.holder=t.id; c.dirty=true
	emit_event("seat_dirty",{"seatId":t.id,"orderId":o.id,"itemIds":t.dirtyCupIds.duplicate()})

func advance_seats(force: bool=false):
	for o in queue:
		if o.seatId=="" and phase=="service": assign_seat(o)
	for t in seats:
		if t.state=="Eating":
			var o=find_order(t.orderId)
			if force or seconds>=o.finishedDrinkingAt: dirty_seat(t,o,true)

func patience(o: Dictionary) -> Dictionary:
	var waited=maxf(0,seconds-o.admittedAt-o.waterPatienceBonus-o.customerWaitBonus)
	return {"seconds":maxf(0,o.patienceBudget-waited),"fraction":maxf(0,1-pow(waited/o.patienceBudget,2))}

func advance(dt: float):
	if not active(): return
	var target=minf(150.0,snappedf(seconds+dt,0.000000001))
	# Visit in-frame display opportunities before later deadlines. The interval
	# still checks closing and expiry first when they coincide with a display.
	while true:
		var boundary=target
		for task in pending.values():
			if task.has("displayAt") and task.displayAt>seconds:
				boundary=minf(boundary,task.displayAt)
		advance_interval(boundary-seconds)
		if boundary==target: break

func advance_interval(dt: float):
	for id in pending:
		var task=pending[id]
		if not current_reply(find_order(id),task): continue
		var exempt=0.0
		if task.delayMs!=null:
			exempt=clampf(minf(task.displayAt,120.0)-seconds,0.0,dt)
		elif not task.has("result") and now_ms.call()-task.started<Comparison.MAX_DELAY_MS:
			exempt=clampf(120.0-seconds,0.0,dt)
		find_order(id).customerWaitBonus+=exempt
		task.exemptSeconds+=exempt
	seconds=minf(150,snappedf(seconds+dt,0.000000001))
	advance_seats(seconds>=150)
	if phase=="service" and seconds>=120:
		for o in queue.duplicate():
			var deadline=o.admittedAt+o.patienceBudget+o.waterPatienceBonus+o.customerWaitBonus
			if deadline<=120: depart(o,"patience",deadline)
			elif o.prepStep==0: depart(o,"closing",120)
		phase="overtime"; emit_event("shift_closed",{"day":day})
	for o in queue.duplicate():
		var personal=snappedf(o.admittedAt+o.patienceBudget+o.waterPatienceBonus+o.customerWaitBonus,0.000000001)
		var deadline=minf(personal,150)
		if seconds>=deadline: depart(o,"patience" if personal==deadline else "overtime",deadline)
	if phase=="service":
		while next_arrival<3 and queue.size()<3 and seconds>=[0,18,36][next_arrival]: admit()
	flush_replies()

func depart(o: Dictionary,reason: String,at: float):
	o.status="lost" if o.prepStep>0 else "departed"; o.owner=0; o.resolvedAt=at; o.departureReason=reason
	if o.has("targetDrink"): o.targetRevealed=true
	var c=find_item(o.itemId)
	if not c.is_empty(): c.holder="discarded"
	if o.seatId!="": dirty_seat(seat_state(o.seatId),o,false)
	queue.erase(o); discard_reply(o.id,"stale-state"); record_encounter(o)
	emit_event("customer_departed",{"orderId":o.id,"customerId":o.customerId,"reason":reason})

func finish_tick():
	if phase=="overtime" and queue.is_empty():
		var busy=seats.any(func(t):return not t.state in ["Empty","Clean"])
		if not busy or seconds>=150: settle()

func settle():
	if phase in ["settlement","result"]: return
	pos_owner=0
	post("rent",-10,"rent-%d" % day)
	var today=orders.filter(func(o):return o.day==day)
	var waste={}
	for o in today:
		var consumed=o.consumed if o.status=="lost" else o.discarded
		for k in consumed: waste[k]=waste.get(k,0)+consumed[k]
	for d in discards:
		# Shaker contents poured away before reaching a glass belong to no order.
		if d.day==day and d.orderId=="":
			for k in d.waste: waste[k]=waste.get(k,0)+d.waste[k]
	var receipt={"day":day,"endShiftRequested":ended_early,"endedEarly":ended_early and seconds<120,"closedAtSeconds":seconds,"cash":cash,"stock":stock.duplicate(),"waste":waste,"lost":today.filter(func(o):return o.status=="lost").size(),"unserved":today.filter(func(o):return o.status=="departed").size(),"unadmitted":3-next_arrival,"dirtySeats":seats.filter(func(t):return t.state=="Dirty").size(),"overtimeSeconds":maxf(0,seconds-120)}
	receipt.merge(totals(day)); receipts.append(receipt)
	phase="result" if cash<0 or day==total_days else "settlement"
	if phase=="result": result="Bankrupt" if cash<0 else "Test completed (%d days)" % total_days if total_days<7 else "Successful week" if totals().profit>=30 else "Week completed below target"
	emit_event("shift_settled",receipt)

func observe(o: Dictionary):
	if o.requestObserved: return
	o.requestObserved=true
	var r=relationships[o.customerId]
	r.discovered=true
	if r.firstNumber==0: r.firstNumber=o.customerNumber
	emit_event("customer_clue",{"orderId":o.id,"customerId":o.customerId,"clue":profiles[o.customerId].interaction.publicClue})

func offer(o: Dictionary,drink: String,response: String):
	var event={"id":"%s-offer-%d" % [o.id,o.offers.size()+1],"drink":drink,"responseId":response,"at":seconds}
	o.offers.append(event)
	emit_event("customer_offer",event.merged({"orderId":o.id,"customerId":o.customerId}))

func label(o: Dictionary) -> String:
	return "CUSTOMER #%02d%s" % [o.customerNumber," / "+profiles[o.customerId].displayName.to_upper() if relationships[o.customerId].familiarity>=2 else ""]

func record_encounter(o: Dictionary):
	if o.get("relationshipRecorded",false): return
	var outcome="served" if o.status=="paid" else "lost" if o.status=="lost" and o.has("confirmedAt") else "unserved"
	if outcome=="served":
		var valid=false
		for payment in payments:
			var cup=find_item(payment.itemId)
			if payment.orderId==o.id and payment.customerId==o.customerId and cup.get("deliveredTo","")==o.customerId and cup.orderId==o.id and cup.recipe==o.drink: valid=true
		if not valid: return
	var r=relationships[o.customerId]
	var trust=r.trust
	var familiarity=r.familiarity
	if r.firstNumber==0: r.firstNumber=o.customerNumber
	if outcome=="served": r.familiarity+=1
	var delta={"preferred":1,"compatible":0,"disliked":-1}[affinity(o.customerId,o.drink)] if outcome=="served" else -1 if outcome=="lost" else 0
	r.trust=clampi(r.trust+delta,0,3)
	var event={"id":o.id+"-outcome","orderId":o.id,"customerId":o.customerId,"day":o.day,"drink":o.drink,"outcome":outcome,"confirmed":o.has("confirmedAt"),"waitSeconds":o.resolvedAt-o.admittedAt,"reason":o.get("departureReason","delivered"),"offers":o.offers.duplicate(true),"trustBefore":trust,"trustAfter":r.trust,"familiarityBefore":familiarity,"familiarityAfter":r.familiarity,"nameRevealed":familiarity<2 and r.familiarity>=2}
	if o.has("conversation"): event.feedback=o.get("feedback",""); event.conversation=o.conversation.transcript.duplicate(true)
	if o.has("targetDrink"):
		event.merge({"feedback":o.get("feedback",""),"targetDrink":o.targetDrink if o.targetRevealed else "","servedDrink":o.get("servedDrink",""),"matchQuality":o.get("matchQuality",""),"asks":o.asks,"rejections":o.rejections,"tip":o.get("tip",0),"clues":o.clues.map(func(k): return k.id)},true)
	r.encounters.append(event)
	while r.encounters.size()>profiles[o.customerId].interaction.memory.maxEncounters: r.encounters.pop_front()
	r.summary.visits+=1; r.summary[outcome]+=1; o.relationshipRecorded=true
	emit_event("relationship_outcome",event)

func public_diary() -> Array:
	var rows=[]
	for id in relationships:
		var r=relationships[id]
		if not r.discovered: continue
		var encounters=[]
		for e in r.encounters: encounters.append({"id":e.id,"day":e.day,"drink":e.drink,"outcome":e.outcome,"feedback":e.get("feedback","")})
		rows.append({"name":profiles[id].displayName if r.familiarity>=2 else "Customer #%02d" % r.firstNumber,"familiarity":r.familiarity,"clue":profiles[id].interaction.publicClue,"encounters":encounters})
	return rows

func miss(p: Dictionary,reason: String):
	emit_event("interaction_missed",{"playerId":p.id,"reason":reason})

func interaction(p: Dictionary,action: String,o: Dictionary={},c: Dictionary={}):
	p.count+=1
	emit_event("interaction",{"playerId":p.id,"action":action,"orderId":o.get("id",""),"customerId":o.get("customerId",""),"itemId":c.get("id",""),"holder":c.get("holder",""),"prepStep":o.get("prepStep",0),"stock":stock.duplicate(),"cash":cash})

func step(inputs: Array,dt: float):
	dt=clampf(dt,0,0.05); frame+=1; elapsed+=dt
	advance(dt); finish_tick()
	if not active(): return
	var intents=[]
	var moving=[]
	for i in range(2):
		var p=players[i]
		var input=inputs[i] if i<inputs.size() else neutral()
		var before=p.position
		if pos_owner!=p.id: p.position=map.move(p.position,input.get("move",Vector2.ZERO).limit_length()*160*dt)
		moving.append(before!=p.position)
		var choice=input.get("choice",0)
		var action=""
		if choice and not p.choiceHeld: action="choose"
		elif input.get("interact",false) and not p.held: action="interact"
		elif input.get("pass",false) and not p.passHeld: action="pass"
		elif input.get("pickup",false) and not p.pickupHeld: action="pickup"
		if action!="": intents.append(input.merged({"playerId":p.id,"action":action}))
		p.held=input.get("interact",false); p.passHeld=input.get("pass",false); p.pickupHeld=input.get("pickup",false); p.choiceHeld=choice!=0
	var start=records.size()
	resolve(intents)
	var count=0
	for i in range(start,records.size()):
		if records[i].type=="interaction": count+=1
	if count==2: dual_interactions+=1; emit_event("dual_interaction",{"playerIds":[1,2]})
	var dual=moving[0] and moving[1]
	if dual: dual_seconds+=dt
	if dual!=dual_moving: emit_event("dual_move_start" if dual else "dual_move_end")
	dual_moving=dual
	if frame%30==0: emit_event("move_sample",{"players":players.duplicate(true)})
	finish_tick()

func clear_input(reason: String):
	for p in players: p.held=true; p.passHeld=true; p.pickupHeld=true; p.choiceHeld=true
	if dual_moving: dual_moving=false; emit_event("dual_move_end",{"reason":reason})
	emit_event("input_cleared",{"reason":reason})

func resolve(intents: Array):
	if not active(): return
	var snapshot=items.duplicate(true)
	var waiting_glass=queue.filter(func(o): return o.prepStep==1 and (find_item(o.itemId).is_empty() or find_item(o.itemId).holder in ["discarded","washed","customer"]))
	var acted={}
	var changed_orders={}
	var ordered=intents.duplicate()
	ordered.sort_custom(func(a,b):return a.playerId<b.playerId)
	for intent in ordered:
		if not intent.get("playerId",0) in [1,2] or not intent.get("action","") in ["interact","pass","pickup","choose","add","shake"]: continue
		var p=players[intent.playerId-1]
		var action=intent.action
		# Pilot keys (T18): E interact/take/place/pour/serve, R add (pickup input), Q shake (pass input).
		if pilot and action in ["pickup","pass"]:
			action="add" if action=="pickup" else "shake"; intent=intent.merged({"action":action},true)
		elif not pilot and action in ["add","shake"]: continue
		if acted.has(p.id): miss(p,"one_action_per_frame"); continue
		acted[p.id]=true
		if pos_owner==p.id: miss(p,"pos_panel_open"); continue
		if action=="interact" and map.nearby_pos(p.position):
			if pos_owner and pos_owner!=p.id: miss(p,"pos_busy")
			else: pos_owner=p.id; emit_event("pos_opened",{"playerId":p.id})
			continue
		var c={}
		for old in snapshot:
			if is_same(old.holder,p.id): c=find_item(old.id); break
		if c.is_empty() and not held_by(p.id).is_empty(): miss(p,"cup_transferred_this_frame"); continue
		var shelf={}
		if pilot:
			var here=map.nearby(p.position,map.stations).get("id","")
			if action=="add":
				# R adds the ingredient you stand next to; there is no selection key in Pilot.
				shelf=map.shelf_at(p.position)
				intent=intent.merged({"ingredient":shelf.get("ingredient","")},true)
				if not shelf.is_empty():
					if not shelf.ingredient in unlocked_ingredients(): miss(p,"ingredient_not_unlocked_yet"); continue
					here="materials"
			if c.get("kind","")=="shaker":
				if guessing(): resolve_free_shaker(p,c,intent,here,snapshot,changed_orders)
				else: resolve_shaker(p,c,intent,here,snapshot,changed_orders)
				continue
			if action=="shake": miss(p,"shaking_needs_the_shaker"); continue
			# A seat in reach keeps priority for E (greet, serve, collect); the bench is used from its own side.
			if action=="interact" and here=="work" and map.nearby_seat(p.position).is_empty():
				# Any held item can be put on and taken from the workbench with E.
				var bench=map.nearby(p.position,map.slots)
				if not c.is_empty() and (c.get("dirty",false) or c.get("kind","")=="courtesy"):
					if bench.is_empty(): miss(p,"out_of_range"); continue
					if items.any(func(item):return is_same(item.holder,bench.id)): miss(p,"slot_occupied"); continue
					c.holder=bench.id; interaction(p,"placed",{},c); continue
				if c.is_empty():
					var on_bench={}
					for old in snapshot:
						if is_same(old.holder,bench.get("id","")): on_bench=find_item(old.id); break
					var loose=on_bench.get("dirty",false) or on_bench.get("kind","") in ["shaker","courtesy"]
					if loose:
						if not is_same(on_bench.holder,bench.id): miss(p,"cup_transferred_this_frame"); continue
						on_bench.holder=p.id
						interaction(p,"shaker_picked_up" if on_bench.get("kind","")=="shaker" else "picked_up",find_order(on_bench.get("orderId","")),on_bench); continue
				# On the workbench E takes or places; R adds and Q shakes.
				action="pickup"; intent=intent.merged({"action":"pickup"},true)
		var area=map.nearby(p.position,map.stations)
		if not shelf.is_empty(): area={"id":"materials","shelf":shelf.id}
		var area_id=area.get("id","")
		var seat=map.nearby_seat(p.position)
		if c.get("dirty",false):
			if action!="interact" or area_id!="sink": miss(p,"wash_at_sink"); continue
			c.holder="washed"; c.dirty=false
			for t in seats:
				if c.id in t.dirtyCupIds:
					if t.dirtyCupIds.all(func(id): return is_same(find_item(id).holder,"washed")): clean_seat(t)
			interaction(p,"washed",{},c); continue
		if action=="interact" and area_id=="tap" and not c.is_empty():
			if c.recipe!="" or c.prepStep!=2: miss(p,"empty_glass_required"); continue
			var original=find_order(c.get("orderId",""))
			if not original.is_empty(): original.itemId=""; original.prepStep=1; original.owner=0; original.stepChangedAt=seconds
			c.kind="courtesy"; c.orderId=""; c.customerId=""; c.recipe="tap-water"
			interaction(p,"water_filled",{},c); continue
		if c.get("kind","")=="courtesy": resolve_water(p,c,action,area_id,seat); continue
		var waiting=waiting_glass
		if c.is_empty() and area_id=="glass" and (action in ["pickup","add"] or action=="interact" and waiting.is_empty()):
			var cup={"id":"water-glass-%d-%d" % [day,items.size()+1],"kind":"courtesy","holder":p.id,"recipe":"","prepStep":2,"consumed":{},"invalid":false,"orderId":""}
			items.append(cup); interaction(p,"water_glass_taken",{},cup); continue
		if c.is_empty() and not seat.is_empty() and (action in ["interact","choose"] or guessing() and action=="add"):
			var t=seat_state(seat.id)
			var o=find_order(t.orderId)
			if t.state=="Occupied" and not o.is_empty() and o.prepStep==0:
				if changed_orders.has(o.id): miss(p,"dialogue_already_advanced"); continue
				changed_orders[o.id]=true; resolve_order(p,o,{},intent,seat,snapshot); continue
			if action=="choose": miss(p,"no_dialogue_choices"); continue
			var dirty=dirty_cup_at_seat(t)
			if dirty.is_empty(): miss(p,"no_dirty_cup"); continue
			dirty.holder=p.id; interaction(p,"dirty_cup_collected",o,dirty); continue
		var o={}
		if not c.is_empty(): o=find_order(c.orderId)
		elif area_id=="work":
			var slot=map.nearby(p.position,map.slots)
			for old in snapshot:
				if is_same(old.holder,slot.get("id","")): c=find_item(old.id); o=find_order(c.orderId); break
		elif area_id=="glass" and not waiting.is_empty(): o=waiting[0]
		if o.is_empty(): miss(p,"no_order_here"); continue
		if changed_orders.has(o.id): miss(p,"step_already_completed"); continue
		changed_orders[o.id]=true
		if guessing(): resolve_guess(p,o,c,intent,area,seat,snapshot)
		else: resolve_order(p,o,c,intent,seat if not seat.is_empty() and o.prepStep==7 else area,snapshot)

func resolve_water(p: Dictionary,c: Dictionary,action: String,area: String,seat: Dictionary):
	if action=="pass": pass_cup(p,c,{}); return
	if action=="interact" and area=="sink": c.holder="discarded"; interaction(p,"water_discarded",{},c); return
	if action!="interact" or seat.is_empty() or c.recipe!="tap-water": miss(p,"fill_at_water_tap"); return
	var t=seat_state(seat.id)
	var o=find_order(t.orderId)
	if t.state!="Occupied" or o.is_empty() or seconds<o.seatedAt or not o in queue: miss(p,"customer_unavailable"); return
	if patience(o).seconds<=0: miss(p,"customer_expired"); return
	if o.get("watersServed",0)>=1: miss(p,"water_already_served"); return
	if patience(o).fraction>0.5: miss(p,"patience_not_low"); return
	o.waterPatienceBonus+=20; o.watersServed=1
	if not o.has("courtesyCupIds"): o.courtesyCupIds=[]
	o.courtesyCupIds.append(c.id)
	c.holder="guest-water"; c.seatId=seat.id; c.deliveredTo=o.customerId
	interaction(p,"water_served",o,c)

func pass_cup(p: Dictionary,c: Dictionary,o: Dictionary):
	var other=players[2-p.id]
	if not is_same(c.holder,p.id): miss(p,"not_holder"); return
	if p.position.distance_to(other.position)>96: miss(p,"partner_out_of_range"); return
	if not held_by(other.id).is_empty(): miss(p,"partner_hands_full"); return
	c.holder=other.id
	if not o.is_empty(): o.owner=other.id
	handoffs+=1; interaction(p,"passed",o,c)

func resolve_order(p: Dictionary,o: Dictionary,c: Dictionary,intent: Dictionary,area: Dictionary,snapshot: Array):
	if guessing() and int(o.prepStep)==0: guess_talk(p,o,intent,area); return
	if not o.status in ["open","preparing","prepared"]: miss(p,"order_unavailable"); return
	var action=intent.action
	var index=int(o.prepStep)
	var holding=not c.is_empty() and is_same(c.holder,p.id)
	if action=="pass":
		if not holding: miss(p,"not_holder")
		else: pass_cup(p,c,o)
		return
	var area_id=area.get("id","")
	if action=="pickup":
		if area_id!="work": miss(p,"workbench_only"); return
		var slot=map.nearby(p.position,map.slots)
		if slot.is_empty(): miss(p,"out_of_range"); return
		if holding:
			if items.any(func(item):return is_same(item.holder,slot.id)): miss(p,"slot_occupied"); return
			c.holder=slot.id; o.owner=0; interaction(p,"placed",o,c)
		elif not c.is_empty() and is_same(c.holder,slot.id):
			var old=snapshot.filter(func(item):return item.id==c.id)
			if old.is_empty() or not is_same(old[0].holder,slot.id): miss(p,"cup_transferred_this_frame"); return
			c.holder=p.id; o.owner=p.id
			if c.preparedBy!=p.id: handoffs+=1
			interaction(p,"picked_up",o,c)
		else: miss(p,"slot_empty")
		return
	if area_id=="sink" and holding and (not pilot or action=="interact"):
		for k in c.consumed: o.discarded[k]=o.discarded.get(k,0)+c.consumed[k]
		discards.append({"day":day,"orderId":o.id,"itemId":c.id,"waste":c.consumed.duplicate()})
		c.holder="discarded"; o.owner=0; o.prepStep=1; o.status="preparing"; o.stepChangedAt=seconds
		interaction(p,"discarded",o,c); return
	if pilot:
		if index in [4,5]: miss(p,"shake_the_shaker_with_Q" if index==4 else "pour_from_the_shaker_with_E"); return
		if index in [2,3,6] and action!="add": miss(p,"press_R_to_add"); return
		if index in [1,7] and action!="interact": miss(p,"press_E_here"); return
		if index==0 and action=="add": miss(p,"press_E_to_talk"); return
		if index==3 and MENU[o.drink].get("mixing","")=="shake": miss(p,"shaken_drink_goes_in_the_shaker"); return
		if index==6 and not holding: miss(p,"carry_the_glass_to_the_garnish"); return
	if index==0:
		if area_id!=o.seatId: miss(p,"wrong_station"); return
		if seconds<o.seatedAt: miss(p,"customer_walking"); return
		if o.get("customerReplyPending",false): miss(p,"customer_reply_pending"); return
		if pilot and profiles[o.customerId].has("conversation"):
			if not o.has("conversation"):
				if action=="choose": miss(p,"greet_first"); return
				for other in queue:
					if other.get("conversation",{}).get("owner",0)==p.id and other.conversation.phase!="ready": miss(p,"finish_current_conversation"); return
				Conversation.start(self,o,p.id); o.stepChangedAt=seconds; p.count+=1; return
			if o.conversation.owner!=p.id: miss(p,"conversation_owned_by_partner"); return
			if o.conversation.phase!="ready":
				if action!="choose": miss(p,"choose_dialogue_option"); return
				if intent.get("choiceOrderId","")!=o.id or intent.get("choiceRevision",-1)!=o.conversation.revision: miss(p,"stale_dialogue_choice"); return
				var options=Conversation.choices(self,o)
				var choice=int(intent.get("choice",0))-1
				if choice<0 or choice>=options.size(): miss(p,"invalid_dialogue_choice"); return
				var turn=Conversation.turn(self,o,options[choice])
				request_reply(o,"conversation",{"text":turn.expressions[turn.fallback],"responseId":turn.fallback,"eventIds":[turn.memory.id] if not turn.memory.is_empty() else []},turn)
				p.count+=1; return
		elif not o.has("dialogue") or o.dialogue.stage=="greeting":
			if not o.has("dialogue"):
				o.dialogue={"stage":"greeting","text":"Good evening, what can I get for you tonight?","speaker":"bartender"}
			else:
				var pfile=profiles[o.customerId]
				var mem=Conversation.memory(self,o)
				var line=pfile.interaction.requestTemplate.replace("{memory}",mem.get("text","")+" " if not mem.is_empty() else "").replace("{clue}",pfile.interaction.publicClue).replace("{drink}",o.recipe)
				request_reply(o,"arrival",{"text":line,"responseId":"first_request" if mem.is_empty() else "return_request","eventIds":[] if mem.is_empty() else [mem.id]},{})
			p.count+=1; o.stepChangedAt=seconds; return
		if action=="choose": miss(p,"dialogue_complete"); return
		o.dialogue.stage="confirmed"; o.confirmedAt=seconds; o.prepStep=1; o.stepChangedAt=seconds
		interaction(p,"received",o); return
	if action=="choose": miss(p,"no_dialogue_choices"); return
	var target=o.seatId if index==7 else "materials" if pilot and index==6 else map.STEPS[index]
	if area_id!=target: miss(p,"wrong_station"); return
	if index>=4 and index<=6 and not (pilot and index==6 and holding):
		var slot=map.nearby(p.position,map.slots)
		if c.is_empty() or not is_same(c.holder,slot.get("id","")): miss(p,"place_on_workbench"); return
	elif index>=2 and not holding: miss(p,"not_holder"); return
	if index==7:
		var t=seat_state(o.seatId)
		if c.orderId!=o.id or c.id!=o.itemId or c.customerId!=o.customerId or t.orderId!=o.id or t.customerId!=o.customerId or t.state!="Occupied": miss(p,"wrong_customer"); return
		if seconds<o.seatedAt: miss(p,"customer_walking"); return
		if c.get("invalid",false) or c.recipe!=o.drink: miss(p,"wrong_drink"); return
	if pilot and index in [3,6]:
		var remaining=remaining_ingredients(c,o,index)
		if not remaining.is_empty():
			var ingredient=intent.get("ingredient","")
			if not PRICES.has(ingredient): miss(p,"select_ingredient"); return
			if not remaining.has(ingredient): miss(p,"wrong_or_already_added_ingredient"); return
			if stock[ingredient]<1: miss(p,"out_of_stock_"+ingredient); return
			stock[ingredient]-=1
			c.consumed[ingredient]=c.consumed.get(ingredient,0)+1
			o.consumed[ingredient]=o.consumed.get(ingredient,0)+1
			emit_event("ingredient_added",{"playerId":p.id,"orderId":o.id,"itemId":c.id,"ingredient":ingredient,"stage":index})
			if not remaining_ingredients(c,o,index).is_empty():
				interaction(p,"added_"+ingredient,o,c); return
		c.recipe=o.drink; o.stepChangedAt=seconds
		# Built (and, for now, stirred) drinks skip the shaker steps; empty finishing stages are skipped.
		set_step(o,c,6 if index==3 else 7)
		interaction(p,"built" if index==3 else "garnished",o,c); return
	var recipe=intent.get("recipe",o.drink) if index==3 else c.get("recipe",o.drink)
	if index==3 and not MENU.has(recipe): miss(p,"invalid_recipe"); return
	var required={}
	if index==3:
		for k in MENU[recipe].recipe:
			if k!="garnish": required[k]=MENU[recipe].recipe[k]
	if index==6 and MENU[c.recipe].recipe.get("garnish",0)>0: required.garnish=MENU[c.recipe].recipe.garnish
	for k in required:
		if stock[k]<required[k]: miss(p,"insufficient_stock"); return
	if index==1:
		if not held_by(p.id).is_empty(): miss(p,"hands_full"); return
		o.attempts+=1
		c={"id":"drink-%s%s" % [o.id.trim_prefix("order-"),"-r%d" % o.attempts if o.attempts>1 else ""],"orderId":o.id,"customerId":o.customerId,"holder":p.id,"preparedBy":p.id,"recipe":"","prepStep":2,"consumed":{},"invalid":false}
		items.append(c); o.itemId=c.id; o.owner=p.id; o.status="preparing"
	for k in required:
		stock[k]-=required[k]; c.consumed[k]=c.consumed.get(k,0)+required[k]; o.consumed[k]=o.consumed.get(k,0)+required[k]
	if index==3: c.recipe=recipe
	o.prepStep=index+1; c.prepStep=index+1; o.stepChangedAt=seconds
	if pilot and index==2: sync_shaker(o)
	if index==6: o.status="prepared"
	if index==7:
		o.status="paid"; o.owner=0; o.resolvedAt=seconds; c.holder="customer"; c.deliveredTo=o.customerId; c.deliveredBy=p.id
		queue.erase(o); seat_state(o.seatId).state="Eating"; seat_state(o.seatId).cupId=c.id; o.finishedDrinkingAt=seconds+10
		post("sale",o.price,o.id)
		payments.append({"orderId":o.id,"customerId":o.customerId,"seatId":o.seatId,"itemId":c.id,"recipe":c.recipe,"amount":o.price,"playerId":p.id})
		if o.has("conversation"):
			var affinity=affinity(o.customerId,o.drink)
			o.feedback="liked" if affinity=="preferred" else "disliked" if affinity=="disliked" else "neutral"
			emit_event("customer_feedback",{"orderId":o.id,"customerId":o.customerId,"feedback":o.feedback})
		record_encounter(o)
	var completed=["received","glass","iced","measured","shaken","poured","garnished","delivered"][index]
	if pilot and index==4:
		completed={"build":"built","shake":"shaken","stir":"stirred"}[MENU[o.drink].mixing]
	interaction(p,completed,o,c)

func fingerprint(o: Dictionary) -> String:
	return JSON.stringify([day,phase,menu,o.status,o.prepStep,o.drink,o.get("dialogue",{}),o.offers,o.get("conversation",{})])

func request_reply(o: Dictionary,kind: String,fallback: Dictionary,context: Dictionary):
	if pending.has(o.id): return
	var reason=""
	if customer_mode=="agent":
		if not provider_available: reason="provider-not-configured"
		elif attempts>=84 or call_counts.get(o.id,0)>=(3 if kind=="conversation" else 2): reason="call-cap"
	var sends_request=customer_mode=="agent" and reason==""
	var matched=not comparison.is_empty()
	if not matched and not sends_request:
		if reason!="": emit_event("customer_agent_fallback",{"orderId":o.id,"reason":reason,"day":day,"phase":phase,"replyKind":kind,"requestId":null,"latencyMs":null,"validation":"not-requested","replySource":"authored-fallback","matchedDelayMiss":false})
		commit_reply(o,kind,context,fallback)
		return

	var task={"orderId":o.id,"day":day,"phase":phase,"customerId":o.customerId,"fingerprint":fingerprint(o),"fallback":fallback.duplicate(true),"kind":kind,"context":context.duplicate(true),"started":now_ms.call(),"startedAt":seconds,"exemptSeconds":0.0,"delayMs":null,"skipReason":reason}
	if matched:
		# Use the encounter slot and its turn, independent of request order and provider behavior.
		var slot_key="%s/%s" % [o.id,kind]
		var turn=comparison_turns.get(slot_key,0)+1
		comparison_turns[slot_key]=turn
		task.delayMs=Comparison.delay_ms(comparison,day,o.arrivalSlot,kind,turn)
		task.displayAt=snappedf(seconds+task.delayMs/1000.0,0.000000001)
		task.scheduleKey=[day,o.arrivalSlot,kind,turn]
	if sends_request:
		attempts+=1; request_sequence+=1; call_counts[o.id]=call_counts.get(o.id,0)+1
		var request={"request_id":"%s-%d" % [session_id,request_sequence],"customer_id":o.customerId,"encounter_id":o.id,"state_version":request_sequence,"eventIds":fallback.eventIds.duplicate(),"decisions":context.get("decisions",[fallback.responseId]),"expressions":context.get("expressions",{fallback.responseId:fallback.text}),"context":{"tone":profiles[o.customerId].interaction.tone,"restrictions":profiles[o.customerId].preferences.hardRestrictions.duplicate(),"kind":kind}}
		if kind=="conversation": request.context.conversation=Conversation.agent_context(self,o,context)
		task.request=request
		task.promptHash=JSON.stringify(Provider.messages(request)).sha256_text()
	pending[o.id]=task
	o.customerReplyPending=true
	if matched: emit_event("customer_reply_scheduled",reply_details(task))
	if sends_request:
		emit_event("customer_agent_request",reply_details(task))
		customer_request.emit(task.request.duplicate(true))

func receive_reply(order_id: String,response: Dictionary,request_id: String=""):
	var task=pending.get(order_id,{})
	if task.has("request") and (request_id=="" or task.request.request_id==request_id):
		if task.has("result"): return
		task.result=response.duplicate(true)
		task.completed=now_ms.call()
		return
	if not closed_requests.has(request_id) or closed_requests[request_id].orderId!=order_id: return
	task=closed_requests[request_id]
	closed_requests.erase(request_id)
	task.result=response.duplicate(true)
	task.completed=now_ms.call()
	var detail=reply_details(task)
	detail.reason=task.closedReason
	detail.validation="discarded"
	detail.matchedDelayMiss=task.closedReason=="matched-delay-miss"
	emit_event("customer_agent_late_result",detail)

func reply_details(task: Dictionary) -> Dictionary:
	var reported=task.get("result",{})
	return {"orderId":task.orderId,"customerId":task.customerId,"day":task.day,"phase":task.phase,"replyKind":task.kind,"requestId":task.get("request",{}).get("request_id"),"promptHash":task.get("promptHash"),"scheduledDelayMs":task.delayMs,"scheduleKey":task.get("scheduleKey"),"scheduledAtShiftMs":roundi(task.displayAt*1000) if task.has("displayAt") else null,"pendingMs":roundi((task.get("closedAt",seconds)-task.startedAt)*1000),"patienceExemptMs":roundi(task.exemptSeconds*1000),"latencyMs":reported.get("latencyMs",task.completed-task.started if task.has("completed") else null),"providerResponseId":reported.get("providerResponseId"),"requestedModel":reported.get("requestedModel",provider_configuration.get("model") if task.has("request") else null),"resolvedModel":reported.get("resolvedModel"),"providerOutcome":reported.get("reason","reply" if reported.has("reply") else null),"usage":reported.get("usage",{}).duplicate()}

func close_reply(id: String,task: Dictionary,reason: String):
	pending.erase(id)
	find_order(id).customerReplyPending=false
	task.closedAt=seconds
	if task.has("request") and not task.has("result"):
		task.closedReason=reason
		closed_requests[task.request.request_id]=task

func discard_reply(id: String,reason: String):
	if not pending.has(id): return
	var task=pending[id]
	close_reply(id,task,reason)
	var detail=reply_details(task)
	detail.reason=reason
	detail.validation="discarded"
	detail.matchedDelayMiss=false
	emit_event("customer_agent_discarded",detail)

func validate_reply(reply: Dictionary,request: Dictionary) -> bool:
	var fields=["request_id","customer_id","encounter_id","state_version","response_id","referenced_event_ids","dialogue"]
	if reply.size()!=fields.size(): return false
	for field in fields:
		if not reply.has(field): return false
	for field in fields.slice(0,4):
		if reply[field]!=request[field]: return false
	if not reply.response_id in request.decisions or reply.referenced_event_ids!=request.eventIds or not reply.dialogue is String: return false
	if request.context.kind!="conversation":
		if reply.dialogue.length()>220: return false
		var line=request.expressions[reply.response_id]
		return reply.dialogue==line or (line.length()<=212 and reply.dialogue==line+" Thanks.")
	if reply.dialogue.strip_edges()=="" or reply.dialogue.length()>180: return false
	var guard=RegEx.new()
	guard.compile("(?i)[0-9${}<>\\[\\]\\n\\r]|\\b(last|previous|yesterday|remember|remembered|ago|served|paid|promis\\w*|always|never|discount|free|price|dollars?|refund)\\b|上次|昨天|记得|记忆|以前|曾经|免费|折扣|承诺")
	return guard.search(reply.dialogue)==null

func current_reply(o: Dictionary,task: Dictionary) -> bool:
	return o in queue and o.status=="open" and o.prepStep==0 and fingerprint(o)==task.fingerprint

func flush_replies():
	for id in pending.keys():
		var task=pending[id]
		var o=find_order(id)
		if not current_reply(o,task):
			discard_reply(id,"stale-state")
			continue
		# Presentation uses active shift time; the provider cap uses wall time.
		var matched=task.delayMs!=null
		var has_result=task.has("result")
		var wall_timeout=task.get("completed",now_ms.call())-task.started>=Comparison.MAX_DELAY_MS
		if matched and seconds<task.displayAt: continue
		if not matched and not has_result and not wall_timeout: continue

		var requested=task.has("request")
		var reply=task.fallback
		var reason=task.skipReason
		var validation="not-requested"
		var matched_miss=false
		if requested:
			var provider_reason=task.get("result",{}).get("reason","")
			matched_miss=matched and (not has_result or wall_timeout or provider_reason=="deadline")
			reason="matched-delay-miss" if matched_miss else "deadline" if wall_timeout else provider_reason
			validation="rejected" if reason in ["invalid-usage-or-output",""] else "unavailable"
			if reason=="":
				var candidate=task.result.get("reply",{})
				if validate_reply(candidate,task.request):
					validation="accepted"
					reply={"text":candidate.dialogue,"responseId":candidate.response_id,"eventIds":candidate.referenced_event_ids}
				else: reason="unsupported-dialogue"
		close_reply(id,task,reason)
		var detail=reply_details(task)
		detail.merge({"reason":reason,"validation":validation,"matchedDelayMiss":matched_miss,"responseId":reply.responseId,"decision":reply.responseId,"authoredDecision":task.fallback.responseId,"decisionChanged":reply.responseId!=task.fallback.responseId,"replySource":"agent" if validation=="accepted" else "authored-fallback" if reason!="" else "scripted","displayedAtShiftMs":roundi(seconds*1000)})
		var event="customer_scripted_reply" if detail.replySource=="scripted" else "customer_agent_fallback" if reason!="" else "customer_agent_reply"
		emit_event(event,detail)
		commit_reply(o,task.kind,task.context,reply)

func commit_reply(o: Dictionary,kind: String,context: Dictionary,reply: Dictionary):
	if kind=="conversation": Conversation.apply(self,o,context,reply)
	elif kind=="arrival":
		o.dialogue=reply.merged({"stage":"request","speaker":"customer"}); observe(o); offer(o,o.drink,"accept")
	elif kind=="recommendation":
		o.dialogue=reply.merged({"stage":"request","speaker":"customer"}); offer(o,context.drink,reply.responseId)
		if reply.responseId=="accept": o.drink=context.drink; update_recipe(o)
	o.stepChangedAt=seconds

func export_session(controllers: Array) -> Dictionary:
	var configuration={"engine":"Godot","native":true,"days":total_days,"dialoguePilot":pilot,"customerMode":customer_mode,"map":"compact-colliders-v1","dailyCustomers":3,"ordering":ordering if pilot else "standard","orderingRules":rules if guessing() else {}}
	var comparison_metadata={"condition":"agent" if customer_mode=="agent" else "scripted","scenarioSeed":seed_value,"pairId":comparison.get("pairId"),"conditionOrder":comparison.get("conditionOrder"),"responseDelayMode":"natural" if comparison.is_empty() else "matched","delayScheduleSeed":comparison.get("delayScheduleSeed"),"delaySamplesMs":comparison.get("delaySamplesMs",[]),"delayScheduleAlgorithm":null if comparison.is_empty() else "sha256-slot-v1"}
	if not provider_configuration.is_empty(): configuration.customerProvider=provider_configuration
	var configuration_hash=JSON.stringify([BUILD,configuration,controllers,comparison_metadata,profiles,MENU,PRICES]).sha256_text()
	var outstanding=pending.values().map(func(task): return reply_details(task))
	return serializable({"schemaVersion":22,"build":BUILD,"buildHash":build_identity.hash,"buildHashBasis":build_identity.basis,"configurationHash":configuration_hash,"promptHash":Provider.prompt_template_hash(),"comparison":comparison_metadata,"pendingReplies":outstanding,"evidenceKind":"godot-session","sessionId":session_id,"startedAt":started_at,"arrivalSeed":seed_value,"controllers":controllers.duplicate(),"runConfiguration":configuration,"summary":{"dualMoveSeconds":dual_seconds,"dualInteractions":dual_interactions,"service":{"day":day,"phase":phase,"cash":cash,"stock":stock,"orders":orders,"items":items,"seats":seats,"ledger":ledger,"payments":payments,"receipts":receipts,"relationships":relationships,"result":result}},"records":records})

func serializable(value):
	if value is Vector2: return {"x":value.x,"y":value.y}
	if value is Array:
		var a=[]
		for v in value: a.append(serializable(v))
		return a
	if value is Dictionary:
		var d={}
		for k in value: d[k]=serializable(value[k])
		return d
	return value

# --- Pilot cocktail shaker (T18) ---------------------------------------------
# One shared shaker. Shaken drinks: glass + ice first, then R adds each selected
# ingredient into the shaker at Ingredients, Q shakes (SHAKES_REQUIRED presses
# while holding), and E pours onto the order's glass on the workbench.
func new_shaker() -> Dictionary:
	return {"id":"shaker","kind":"shaker","holder":SHAKER_HOME,"orderId":"","consumed":{},"progress":0,"shaken":false,"recipe":"","prepStep":0,"invalid":false}

func shaker_item() -> Dictionary:
	return find_item("shaker")

func reset_shaker():
	var s=shaker_item()
	if s.is_empty(): return
	s.orderId=""; s.consumed={}; s.progress=0; s.shaken=false

func shaker_remaining(o: Dictionary,s: Dictionary) -> Dictionary:
	var remaining={}
	var required=stage_ingredients(o.drink,3)
	for k in required:
		var amount=int(required[k])-int(s.consumed.get(k,0))
		if amount>0: remaining[k]=amount
	return remaining

func shaker_candidate() -> Dictionary:
	for o in queue:
		if o.status!="preparing" or int(o.prepStep)!=3 or MENU[o.drink].get("mixing","")!="shake": continue
		var glass=find_item(o.itemId)
		if not glass.is_empty() and int(glass.prepStep)==3 and glass.get("recipe","")=="" and not glass.holder in ["discarded","washed","customer"]: return o
	return {}

func shaker_stale(s: Dictionary) -> bool:
	if s.orderId=="": return false
	var o=find_order(s.orderId)
	return o.is_empty() or not o in queue

func sync_shaker(o: Dictionary):
	# A replacement glass resumes from the shaker's state instead of refilling it.
	var s=shaker_item()
	if s.is_empty() or s.orderId!=o.id: return
	if s.shaken: o.prepStep=5
	elif not s.consumed.is_empty() and shaker_remaining(o,s).is_empty(): o.prepStep=4

func set_step(o: Dictionary,c: Dictionary,step: int):
	if step==6 and stage_ingredients(o.drink,6).is_empty(): step=7
	c.prepStep=step; o.prepStep=step
	if step==7: o.status="prepared"

func resolve_shaker(p: Dictionary,s: Dictionary,intent: Dictionary,here: String,snapshot: Array,changed_orders: Dictionary):
	var action=intent.action
	var stale=shaker_stale(s)
	var o=find_order(s.orderId) if s.orderId!="" else {}
	if action=="choose": miss(p,"hands_full"); return
	if action=="shake":
		if stale: miss(p,"empty_the_old_shaker_at_the_sink"); return
		if o.is_empty() or int(o.prepStep)<4: miss(p,"fill_the_shaker_first"); return
		if s.shaken: miss(p,"already_shaken_pour_with_E"); return
		if changed_orders.has(o.id): miss(p,"step_already_completed"); return
		changed_orders[o.id]=true
		s.progress+=1; o.stepChangedAt=seconds
		if s.progress>=SHAKES_REQUIRED:
			s.shaken=true; o.prepStep=5; interaction(p,"shaken",o,s)
		else: interaction(p,"shaking",o,s)
		return
	if action=="add":
		if here!="materials": miss(p,"stand_next_to_an_ingredient"); return
		if stale: miss(p,"empty_the_old_shaker_at_the_sink"); return
		if o.is_empty():
			o=shaker_candidate()
			if o.is_empty(): miss(p,"no_shaken_drink_with_an_iced_glass"); return
		if int(o.prepStep)!=3: miss(p,"shaker_already_full"); return
		if changed_orders.has(o.id): miss(p,"step_already_completed"); return
		var remaining=shaker_remaining(o,s)
		var ingredient=intent.get("ingredient","")
		if not PRICES.has(ingredient): miss(p,"select_ingredient"); return
		if not remaining.has(ingredient): miss(p,"wrong_or_already_added_ingredient"); return
		if stock[ingredient]<1: miss(p,"out_of_stock_"+ingredient); return
		changed_orders[o.id]=true
		s.orderId=o.id
		stock[ingredient]-=1
		s.consumed[ingredient]=s.consumed.get(ingredient,0)+1
		o.consumed[ingredient]=o.consumed.get(ingredient,0)+1
		o.stepChangedAt=seconds
		emit_event("ingredient_added",{"playerId":p.id,"orderId":o.id,"itemId":s.id,"ingredient":ingredient,"stage":3})
		if not shaker_remaining(o,s).is_empty(): interaction(p,"added_"+ingredient,o,s); return
		o.prepStep=4; interaction(p,"measured",o,s); return
	# interact (E)
	if here=="sink":
		if s.consumed.is_empty() and s.orderId=="": miss(p,"shaker_already_empty"); return
		if not o.is_empty():
			if not stale:
				for k in s.consumed: o.discarded[k]=o.discarded.get(k,0)+s.consumed[k]
				if int(o.prepStep) in [4,5]: o.prepStep=3
				o.stepChangedAt=seconds
			discards.append({"day":day,"orderId":o.id,"itemId":s.id,"waste":s.consumed.duplicate()})
		reset_shaker(); interaction(p,"shaker_emptied",o,s); return
	if here!="work": miss(p,"put_the_shaker_on_the_workbench"); return
	var bench=map.nearby(p.position,map.slots)
	if bench.is_empty(): miss(p,"out_of_range"); return
	var glass={}
	for old in snapshot:
		if is_same(old.holder,bench.id): glass=find_item(old.id); break
	if glass.is_empty():
		if items.any(func(item):return is_same(item.holder,bench.id)): miss(p,"slot_occupied"); return
		s.holder=bench.id; interaction(p,"shaker_placed",o,s); return
	if o.is_empty() or stale or glass.get("orderId","")!=o.id or not is_same(glass.holder,bench.id): miss(p,"wrong_glass_for_this_shaker"); return
	if not s.shaken: miss(p,"shake_first_with_Q"); return
	if changed_orders.has(o.id): miss(p,"step_already_completed"); return
	changed_orders[o.id]=true
	for k in s.consumed: glass.consumed[k]=glass.consumed.get(k,0)+s.consumed[k]
	glass.recipe=o.drink
	reset_shaker()
	set_step(o,glass,6); o.stepChangedAt=seconds
	interaction(p,"poured",o,glass)

# --- Guess-the-drink ordering (T19) -------------------------------------------
# The guest has a hidden target from tonight's menu and gives true keyword clues
# in the order defined by design/DRINK-DISCOVERY-SPEC.md. E takes the order,
# R asks for another clue (max rules.maxAsks, each
# costs rules.askPatienceCost seconds). Mixing is free-form; delivery is judged
# against what the guest said. Facts are engine-rendered; Beta adds LLM phrasing.
const CLUE_LINES={
	"flavor":{"citrus":"Something citrusy, please.","sour":"I'm in the mood for something sour.","bitter":"I like it a little bitter.","mint":"Something minty would be nice.","coffee":"Anything with coffee in it?","botanical":"I like herbal, botanical flavours.","oak":"Something with a bit of oak.","sweet":"Something on the sweet side.","agave":"I fancy something with agave.","refreshing":"Something refreshing.","sparkling":"Something with bubbles.","aromatic":"Something aromatic.","rich":"Something rich and smooth."},
	"strength":{"light":"Nothing too strong.","medium":"Something with a little kick, please.","strong":"Make it a strong one."},
}

func guessing() -> bool:
	return pilot and ordering=="guess"

func clue_random() -> float:
	# Separate seeded stream so clue choice never shifts arrivals.
	clue_state=(clue_state*1664525+1013904223)&0xffffffff
	return float(clue_state)/4294967296.0

func pick_target(id: String) -> String:
	var weights=[]
	var total=0
	for d in menu:
		var w={"preferred":3,"compatible":1}.get(affinity(id,d),0)
		weights.append(w); total+=w
	if total==0:
		for d in menu:
			if allowed(id,d): return d
		return menu[0]
	var roll=random_value()*total
	for i in range(menu.size()):
		roll-=weights[i]
		if roll<0: return menu[i]
	return menu.back()

func clue_pool(drink: String) -> Array:
	var entry=MENU[drink]
	var facts: Dictionary=entry.dialogueTags
	var pool=[]
	if entry.alcoholFree: pool.append({"type":"restriction","value":"alcohol-free"})
	for tag in facts.flavors: pool.append({"type":"flavor","value":tag})
	if not entry.alcoholFree:
		pool.append({"type":"strength","value":facts.strength})
		pool.append({"type":"base","value":facts.baseSpirit})
	for clue in pool: clue.id=clue.type+":"+clue.value
	return pool

func clue_fits(drink: String,clue: Dictionary) -> bool:
	var entry=MENU[drink]
	var facts: Dictionary=entry.dialogueTags
	match clue.type:
		"base": return facts.baseSpirit==clue.value
		"flavor": return clue.value in facts.flavors
		"strength": return facts.strength==clue.value
		"restriction": return clue.value=="alcohol-free" and entry.alcoholFree
		"name": return drink==clue.value
	return false

func clue_candidates(clues: Array) -> Array:
	return menu.filter(func(d): return clues.all(func(k): return clue_fits(d,k)))

func clue_text(clue: Dictionary) -> String:
	match clue.type:
		"base": return "%s, if you have it." % ingredient_name(clue.value).capitalize()
		"restriction": return "No alcohol for me tonight."
		"name": return "Actually, I'll just have a %s." % MENU[clue.value].name
	return CLUE_LINES.get(clue.type,{}).get(clue.value,"Something %s." % clue.value.replace("_"," "))

func clue_keyword(clue: Dictionary) -> String:
	match clue.type:
		"base": return ingredient_name(clue.value)
		"restriction": return "no alcohol"
		"name": return MENU[clue.value].name
	return clue.value

func name_clue(o: Dictionary) -> Dictionary:
	return {"type":"name","value":o.targetDrink,"id":"name:"+o.targetDrink}

func has_named_drink(o: Dictionary) -> bool:
	return o.clues.any(func(k): return k.type=="name")

func next_clue(o: Dictionary,most_specific: bool,last_ask: bool=false) -> Dictionary:
	var shown=o.clues.map(func(k): return k.type)
	var options=clue_pool(o.targetDrink).filter(func(k): return not k.type in shown)
	if options.is_empty(): return name_clue(o)
	var next_type=options[0].type
	options=options.filter(func(k): return k.type==next_type)
	var best=[]
	var best_score=-1
	for clue in options:
		var score=clue_candidates(o.clues+[clue]).size()
		var better=best_score<0 or (score<best_score if most_specific else score>best_score)
		if better: best=[clue]; best_score=score
		elif score==best_score: best.append(clue)
	if last_ask and best_score>1: return name_clue(o)
	return best[mini(best.size()-1,int(clue_random()*best.size()))]

func reveal_clue(o: Dictionary,clue: Dictionary) -> String:
	var shown=clue.duplicate(); shown.text=clue_text(clue); shown.keyword=clue_keyword(clue)
	o.clues.append(shown)
	return shown.text

func guess_turn_event(o: Dictionary,p: Dictionary,action: String):
	var last=o.clues.back() if not o.clues.is_empty() else {}
	emit_event("guess_turn",{"orderId":o.id,"customerId":o.customerId,"playerId":p.id,"action":action,"clueId":last.get("id",""),"clueType":last.get("type",""),"asks":o.asks,"candidatesRemaining":clue_candidates(o.clues).size(),"patienceAfter":patience(o).seconds})

func guess_talk(p: Dictionary,o: Dictionary,intent: Dictionary,area: Dictionary):
	var action=intent.action
	if area.get("id","")!=o.seatId: miss(p,"wrong_station"); return
	if seconds<o.seatedAt: miss(p,"customer_walking"); return
	if not action in ["interact","add"]: miss(p,"press_E_or_R_to_talk"); return
	if not o.has("talk"):
		if action!="interact": miss(p,"press_E_to_greet"); return
		for other in queue:
			if other!=o and other.get("talk",{}).get("owner",0)==p.id and int(other.prepStep)==0: miss(p,"finish_current_conversation"); return
		var r=relationships[o.customerId]
		var directness=clampi(int(profiles[o.customerId].get("conversation",{}).get("directness",1))+(1 if r.familiarity>=2 else 0),0,3)
		o.talk={"owner":p.id}; o.directness=directness
		var names_drink=directness==3 and not MENU[o.targetDrink].alcoholFree
		var line=reveal_clue(o,name_clue(o) if names_drink else next_clue(o,directness>=2))
		if directness==0: line="Long day... "+line
		o.dialogue={"stage":"choice","speaker":"customer","playerId":p.id,"text":line,"eventIds":[],"responseId":"clue"}
		observe(o); o.stepChangedAt=seconds; p.count+=1
		guess_turn_event(o,p,"greet"); interaction(p,"greeted",o); return
	if o.talk.owner!=p.id: miss(p,"conversation_owned_by_partner"); return
	if action=="add":
		if has_named_drink(o): miss(p,"drink_already_named_press_E"); return
		if o.asks>=int(rules.maxAsks): miss(p,"no_more_questions_press_E"); return
		o.asks+=1; o.patienceBudget-=float(rules.askPatienceCost)
		var clue=next_clue(o,true,o.asks==int(rules.maxAsks))
		o.dialogue.text=reveal_clue(o,clue)
		o.stepChangedAt=seconds; p.count+=1
		guess_turn_event(o,p,"ask"); interaction(p,"asked",o); return
	o.dialogue.stage="confirmed"; o.confirmedAt=seconds; o.prepStep=1; o.stepChangedAt=seconds
	guess_turn_event(o,p,"accept"); interaction(p,"received",o)

func identify(c: Dictionary) -> Dictionary:
	# A glass is drink X when its base portions and method match X exactly; extra or
	# missing garnish only counts as garnish errors (they reduce the tip).
	var best={"drink":"","garnishErrors":0}
	if int(c.get("prepStep",0))<3: return best
	for x in unlocked_drinks():
		if (MENU[x].get("mixing","")=="shake")!=c.get("shaken",false): continue
		var base=stage_ingredients(x,3)
		var garnish=stage_ingredients(x,6)
		var keys={}
		for k in c.consumed: keys[k]=true
		for k in base: keys[k]=true
		for k in garnish: keys[k]=true
		var ok=true
		var errors=0
		for k in keys:
			var extra=int(c.consumed.get(k,0))-int(base.get(k,0))
			if extra<0 or (extra>0 and not garnish.has(k) and not k in garnish_ingredients): ok=false; break
			errors+=absi(extra-int(garnish.get(k,0)))
		if ok and (best.drink=="" or errors<best.garnishErrors): best={"drink":x,"garnishErrors":errors}
	return best

func tip_for(o: Dictionary,price: int,garnish_errors: int) -> int:
	if o.get("matchQuality","")!="exact" or o.rejections>0: return 0
	var fraction=clampf(patience(o).seconds/float(rules.basePatience),0.0,1.0)
	var garnish=maxf(0.0,1.0-float(rules.garnishErrorTipPenalty)*garnish_errors)
	return roundi(price*float(rules.tipMaxRate)*fraction*garnish)

func resolve_guess(p: Dictionary,o: Dictionary,c: Dictionary,intent: Dictionary,area: Dictionary,seat: Dictionary,snapshot: Array):
	var action=intent.action
	if not o.status in ["open","preparing","prepared"]: miss(p,"order_unavailable"); return
	var holding=not c.is_empty() and is_same(c.holder,p.id)
	var area_id=area.get("id","")
	if action=="pickup" or (area_id=="sink" and holding and action=="interact"):
		resolve_order(p,o,c,intent,area,snapshot); return
	if int(o.prepStep)==1 and not holding:
		if action!="interact" or area_id!="glass": miss(p,"take_a_glass_at_glasses"); return
		if not held_by(p.id).is_empty(): miss(p,"hands_full"); return
		o.attempts+=1
		c={"id":"drink-%s%s" % [o.id.trim_prefix("order-"),"-r%d" % o.attempts if o.attempts>1 else ""],"orderId":o.id,"customerId":o.customerId,"holder":p.id,"preparedBy":p.id,"recipe":"","prepStep":2,"consumed":{},"invalid":false,"shaken":false,"rejected":false}
		items.append(c); o.itemId=c.id; o.owner=p.id; o.status="preparing"; o.prepStep=2; o.stepChangedAt=seconds
		interaction(p,"glass",o,c); return
	if not holding: miss(p,"hold_the_glass_first"); return
	if c.get("rejected",false): miss(p,"pour_it_out_at_the_sink"); return
	if action=="add":
		if area_id=="ice":
			if int(c.prepStep)>=3: miss(p,"already_iced"); return
			c.prepStep=3; o.prepStep=3; o.stepChangedAt=seconds
			interaction(p,"iced",o,c); return
		if area_id!="materials": miss(p,"stand_next_to_an_ingredient"); return
		if int(c.prepStep)<3: miss(p,"add_ice_first"); return
		var ingredient=intent.get("ingredient","")
		if not PRICES.has(ingredient): miss(p,"stand_next_to_an_ingredient"); return
		if stock[ingredient]<1: miss(p,"out_of_stock_"+ingredient); return
		stock[ingredient]-=1
		c.consumed[ingredient]=c.consumed.get(ingredient,0)+1
		o.consumed[ingredient]=o.consumed.get(ingredient,0)+1
		o.stepChangedAt=seconds
		emit_event("ingredient_added",{"playerId":p.id,"orderId":o.id,"itemId":c.id,"ingredient":ingredient,"stage":3})
		c.recipe=identify(c).drink
		interaction(p,"added_"+ingredient,o,c); return
	if action!="interact": miss(p,"nothing_to_do_here"); return
	if seat.is_empty(): miss(p,"serve_at_the_guests_seat"); return
	if seat.id!=o.seatId: miss(p,"wrong_customer"); return
	deliver_guess(p,o,c)

func deliver_guess(p: Dictionary,o: Dictionary,c: Dictionary):
	var t=seat_state(o.seatId)
	if t.state!="Occupied" or t.orderId!=o.id or not o in queue: miss(p,"wrong_customer"); return
	if seconds<o.seatedAt: miss(p,"customer_walking"); return
	if int(c.prepStep)<3: miss(p,"add_ice_first"); return
	var detail=identify(c)
	var served=detail.drink
	var quality="wrong"
	if served==o.targetDrink: quality="exact"
	elif served!="" and o.clues.all(func(k): return clue_fits(served,k)): quality="close"
	if quality=="wrong":
		# Handed back: this glass can only be poured out at the sink before a redo.
		c.rejected=true; o.rejections+=1; o.stepChangedAt=seconds
		var reminder=o.clues.back().text if not o.clues.is_empty() else ""
		o.dialogue={"stage":"confirmed","speaker":"customer","playerId":p.id,"text":"That's not what I asked for. "+reminder,"eventIds":[],"responseId":"rejected"}
		emit_event("guess_delivery",{"orderId":o.id,"customerId":o.customerId,"playerId":p.id,"result":"wrong","served":served,"rejections":o.rejections})
		interaction(p,"rejected",o,c); return
	var price=int(MENU[served].price)
	o.matchQuality=quality; o.servedDrink=served; o.garnishErrors=detail.garnishErrors
	o.drink=served; o.recipe=MENU[served].name; o.price=price; c.recipe=served
	o.tip=tip_for(o,price,detail.garnishErrors)
	o.status="paid"; o.owner=0; o.resolvedAt=seconds; c.holder="customer"; c.deliveredTo=o.customerId; c.deliveredBy=p.id; c.prepStep=8
	queue.erase(o); t.state="Eating"; t.cupId=c.id; o.finishedDrinkingAt=seconds+10
	post("sale",price,o.id)
	if o.tip>0: post("tip",o.tip,"tip-"+o.id)
	payments.append({"orderId":o.id,"customerId":o.customerId,"seatId":o.seatId,"itemId":c.id,"recipe":served,"amount":price,"tip":o.tip,"playerId":p.id})
	o.targetRevealed=true
	var taste=affinity(o.customerId,served)
	o.feedback="liked" if taste=="preferred" else "disliked" if taste=="disliked" else "neutral"
	o.dialogue={"stage":"confirmed","speaker":"customer","playerId":p.id,"text":"That's exactly it!" if quality=="exact" else "Not bad, though I was really after a %s." % MENU[o.targetDrink].name,"eventIds":[],"responseId":quality}
	emit_event("guess_delivery",{"orderId":o.id,"customerId":o.customerId,"playerId":p.id,"result":quality,"served":served,"target":o.targetDrink,"tip":o.tip,"garnishErrors":detail.garnishErrors,"asks":o.asks,"rejections":o.rejections})
	emit_event("customer_feedback",{"orderId":o.id,"customerId":o.customerId,"feedback":o.feedback})
	record_encounter(o)
	interaction(p,"delivered",o,c)

func resolve_free_shaker(p: Dictionary,s: Dictionary,intent: Dictionary,here: String,snapshot: Array,changed_orders: Dictionary):
	# Free-form shaker: not tied to an order until it is poured into a glass.
	var action=intent.action
	if action=="choose": miss(p,"hands_full"); return
	if action=="shake":
		if s.consumed.is_empty(): miss(p,"fill_the_shaker_first"); return
		if s.shaken: miss(p,"already_shaken_pour_with_E"); return
		s.progress+=1
		if s.progress>=SHAKES_REQUIRED: s.shaken=true; interaction(p,"shaken",{},s)
		else: interaction(p,"shaking",{},s)
		return
	if action=="add":
		if here!="materials": miss(p,"stand_next_to_an_ingredient"); return
		if s.shaken: miss(p,"pour_before_adding_more"); return
		var ingredient=intent.get("ingredient","")
		if not PRICES.has(ingredient): miss(p,"stand_next_to_an_ingredient"); return
		if stock[ingredient]<1: miss(p,"out_of_stock_"+ingredient); return
		stock[ingredient]-=1
		s.consumed[ingredient]=s.consumed.get(ingredient,0)+1
		emit_event("ingredient_added",{"playerId":p.id,"orderId":"","itemId":s.id,"ingredient":ingredient,"stage":3})
		interaction(p,"added_"+ingredient,{},s); return
	if here=="sink":
		if s.consumed.is_empty(): miss(p,"shaker_already_empty"); return
		discards.append({"day":day,"orderId":"","itemId":s.id,"waste":s.consumed.duplicate()})
		reset_shaker(); interaction(p,"shaker_emptied",{},s); return
	if here!="work": miss(p,"put_the_shaker_on_the_workbench"); return
	var bench=map.nearby(p.position,map.slots)
	if bench.is_empty(): miss(p,"out_of_range"); return
	var glass={}
	for old in snapshot:
		if is_same(old.holder,bench.id): glass=find_item(old.id); break
	if glass.is_empty():
		if items.any(func(item):return is_same(item.holder,bench.id)): miss(p,"slot_occupied"); return
		s.holder=bench.id; interaction(p,"shaker_placed",{},s); return
	var o=find_order(glass.get("orderId",""))
	if s.consumed.is_empty() or o.is_empty() or not o in queue or glass.get("rejected",false) or int(glass.get("prepStep",0))<3 or not is_same(glass.holder,bench.id): miss(p,"slot_occupied"); return
	if not s.shaken: miss(p,"shake_first_with_Q"); return
	if changed_orders.has(o.id): miss(p,"step_already_completed"); return
	changed_orders[o.id]=true
	for k in s.consumed:
		glass.consumed[k]=glass.consumed.get(k,0)+s.consumed[k]
		o.consumed[k]=o.consumed.get(k,0)+s.consumed[k]
	glass.shaken=true
	glass.recipe=identify(glass).drink
	reset_shaker(); o.stepChangedAt=seconds
	interaction(p,"poured",o,glass)
