extends "res://scripts/game.gd"
## The two earlier modes, kept apart from the guess-the-drink game so they can be deleted together
## (see README.md in this folder). pilot=true is the recommendation flow; pilot=false is Standard,
## the Web reference rules. Both override the functions marked "mode hook" in game.gd.
const Conversation = preload("res://scripts/legacy/conversation.gd")
var pilot=true
var comparison_turns: Dictionary={}
var waiting_glass: Array=[]

func _init(days: int=7,dialogue_pilot: bool=true,seed_number: int=1):
	super(days,seed_number)
	pilot=dialogue_pilot
	if pilot: return
	var catalog=JSON.parse_string(FileAccess.get_file_as_string("res://data/drinks/menu.json"))
	MENU=catalog.standardDrinks
	for entry in MENU.values():
		entry.price=int(entry.price)
		for ingredient in entry.recipe: entry.recipe[ingredient]=int(entry.recipe[ingredient])
	PRICES={"gin":2,"whiskey":2,"tonic":1,"soda":1,"garnish":1}
	ingredient_names={}; garnish_ingredients=[]
	menu=["gin","water"]; phase="planning"; clue_state=1
	items.clear(); stock.clear(); draft.clear()
	for key in PRICES: stock[key]=0; draft[key]=0
	map=Geometry.new()

# --- Mode hooks: menu, days and orders ----------------------------------------------------

func start_day():
	if pilot: super()

func new_drinks(for_day: int=0) -> Array:
	return super(for_day) if pilot else []

func unlocked_drinks() -> Array:
	return super() if pilot else MENU.keys()

func menu_options() -> Array:
	return super() if pilot else [["gin","water"],["whiskey","water"],["gin","whiskey","water"]]

func unlocked_ingredients() -> Array:
	if pilot: return super()
	return PRICES.keys().filter(func(k):return MENU.values().any(func(d):return d.recipe.has(k)))

func free_ingredient(_key: String) -> bool:
	return false

func other_command(type: String,action: Dictionary) -> String:
	if type!="recommend": return super(type,action)
	var why=""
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
	return why

func next_guest() -> String:
	if pilot: return super()
	var pool=[]
	# Fixed order matches the Web profile import order, not filesystem enumeration.
	for key in ["nico","ava","theo","iris","leo","sora","milo","eden","kai","noor","remy","lena","oscar","yuna","felix","cleo","hugo","rowan","mina","jules"]:
		if profiles[key].ordering.arrivalSlot==next_arrival+1: pool.append(key)
	return pool[int((day-1)/2)%pool.size()]

func order_drink(id: String,sampled: String) -> String:
	var drink=sampled
	if profiles[id].ordering.requestPolicy!="random_menu_choice":
		var choices=menu.filter(func(d): return legal(id,d)=="accept")
		var preferred=choices.filter(func(d): return affinity(id,d)=="preferred")
		if not sampled in preferred:
			drink=preferred[0] if not preferred.is_empty() else sampled if sampled in choices else choices[0]
	return drink

func order_fields(_drink: String) -> Dictionary:
	return {}

# --- Mode hooks: closing and records --------------------------------------------------------

func leftovers() -> Array:
	return []

func guests_have_glasses() -> bool:
	return false

func complete_receipt(_receipt: Dictionary,_today: Array):
	pass

func encounter_fields(o: Dictionary) -> Dictionary:
	return {"feedback":o.get("feedback",""),"conversation":o.conversation.transcript.duplicate(true)} if o.has("conversation") else {}

func mode_configuration() -> Dictionary:
	return {"dialoguePilot":pilot,"ordering":"recommend" if pilot else "standard","orderingRules":{}}

func finished_step() -> int:
	# Both modes finish at prepStep 7 (Standard steps 4-6 are bench presses; recommend's set_step skips
	# an empty finishing stage to 7), so a Standard glass at step 6 is not named (QA T22 Finding 1).
	return 7

func method_matches(c: Dictionary,drink: String) -> bool:
	return not pilot or (MENU[drink].get("mixing","")=="shake")==bool(c.get("heldCupShakePoured",false))

# --- Mode hooks: player actions ------------------------------------------------------------

func add_comes_first(p: Dictionary,input: Dictionary) -> bool:
	# In Standard, E is the key that adds.
	return pilot and super(p,input)

func begin_resolve():
	waiting_glass=queue.filter(func(o): return o.prepStep==1 and (find_item(o.itemId).is_empty() or find_item(o.itemId).holder in ["discarded","washed","customer"]))

func mode_intent(intent: Dictionary) -> Dictionary:
	if pilot: return super(intent)
	return {} if intent.action in ["add","shake"] else intent

func resolve_player(p: Dictionary,c: Dictionary,intent: Dictionary,snapshot: Array,changed_orders: Dictionary):
	var action=intent.action
	var shelf={}
	if pilot:
		var here=map.nearby(p.position,map.stations).get("id","")
		if action=="add":
			# R adds the ingredient you stand next to; there is no selection key in Pilot.
			shelf=map.cabinet_cell(p.cabinetCell) if p.cabinetOpen else map.shelf_at(p.position)
			intent=intent.merged({"ingredient":shelf.get("ingredient","")},true)
			if not shelf.is_empty():
				if not shelf.ingredient in unlocked_ingredients(): miss(p,"ingredient_not_unlocked_yet"); return
				here="materials"
		if c.get("kind","")=="shaker":
			resolve_shaker(p,c,intent,here,snapshot,changed_orders)
			return
		if action=="shake": miss(p,"shaking_needs_the_shaker"); return
		# A seat in reach keeps priority for E (greet, serve, collect); the bench is used from its own side.
		if action=="interact" and here=="work" and map.nearby_seat(p.position).is_empty():
			# Any held item can be put on and taken from the workbench with E.
			var bench=map.nearby(p.position,map.slots)
			if not c.is_empty() and (c.get("dirty",false) or c.get("kind","")=="courtesy"):
				if bench.is_empty(): miss(p,"out_of_range"); return
				if items.any(func(item):return is_same(item.holder,bench.id)): miss(p,"slot_occupied"); return
				c.holder=bench.id; interaction(p,"placed",{},c); return
			if c.is_empty():
				var on_bench={}
				for old in snapshot:
					if is_same(old.holder,bench.get("id","")): on_bench=find_item(old.id); break
				var loose=on_bench.get("dirty",false) or on_bench.get("kind","") in ["shaker","courtesy"]
				if loose:
					if not is_same(on_bench.holder,bench.id): miss(p,"cup_transferred_this_frame"); return
					on_bench.holder=p.id
					interaction(p,"shaker_picked_up" if on_bench.get("kind","")=="shaker" else "picked_up",find_order(on_bench.get("orderId","")),on_bench); return
			# On the workbench E takes or places; R adds and Q shakes.
			action="pickup"; intent=intent.merged({"action":"pickup"},true)
	var area=map.nearby(p.position,map.stations)
	if not shelf.is_empty(): area={"id":"materials","shelf":shelf.id}
	var area_id=area.get("id","")
	var seat=map.nearby_seat(p.position)
	if c.get("dirty",false):
		if action!="interact" or area_id!="sink": miss(p,"wash_at_sink"); return
		c.holder="washed"; c.dirty=false
		for t in seats:
			if c.id in t.dirtyCupIds:
				if t.dirtyCupIds.all(func(id): return is_same(find_item(id).holder,"washed")): clean_seat(t)
		interaction(p,"washed",{},c); return
	if action=="interact" and area_id=="tap" and not c.is_empty():
		if c.recipe!="" or c.prepStep!=2: miss(p,"empty_glass_required"); return
		var original=find_order(c.get("orderId",""))
		if not original.is_empty(): original.itemId=""; original.prepStep=1; original.owner=0; original.stepChangedAt=seconds
		c.kind="courtesy"; c.orderId=""; c.customerId=""; c.recipe="tap-water"
		interaction(p,"water_filled",{},c); return
	if c.get("kind","")=="courtesy": resolve_water(p,c,action,area_id,seat); return
	var waiting=waiting_glass
	if c.is_empty() and area_id=="glass" and (action in ["pickup","add"] or action=="interact" and waiting.is_empty()):
		var cup={"id":"water-glass-%d-%d" % [day,items.size()+1],"kind":"courtesy","holder":p.id,"recipe":"","prepStep":2,"consumed":{},"invalid":false,"orderId":""}
		items.append(cup); interaction(p,"water_glass_taken",{},cup); return
	if c.is_empty() and not seat.is_empty() and action in ["interact","choose"]:
		var t=seat_state(seat.id)
		var o=find_order(t.orderId)
		if t.state=="Occupied" and not o.is_empty() and o.prepStep==0:
			if changed_orders.has(o.id): miss(p,"dialogue_already_advanced"); return
			changed_orders[o.id]=true; resolve_order(p,o,{},intent,seat,snapshot); return
		if action=="choose": miss(p,"no_dialogue_choices"); return
		var dirty=dirty_cup_at_seat(t)
		if dirty.is_empty(): miss(p,"no_dirty_cup"); return
		dirty.holder=p.id; interaction(p,"dirty_cup_collected",o,dirty); return
	var o={}
	if not c.is_empty(): o=find_order(c.orderId)
	elif area_id=="work":
		var slot=map.nearby(p.position,map.slots)
		for old in snapshot:
			if is_same(old.holder,slot.get("id","")): c=find_item(old.id); o=find_order(c.orderId); break
	elif area_id=="glass" and not waiting.is_empty(): o=waiting[0]
	if o.is_empty(): miss(p,"no_order_here"); return
	if changed_orders.has(o.id): miss(p,"step_already_completed"); return
	changed_orders[o.id]=true
	resolve_order(p,o,c,intent,seat if not seat.is_empty() and o.prepStep==7 else area,snapshot)

func resolve_water(p: Dictionary,c: Dictionary,action: String,area: String,seat: Dictionary):
	if action=="pass": pass_cup(p,c,{}); return
	if action=="interact" and area=="sink": c.holder="discarded"; interaction(p,"water_discarded",{},c); return
	if action!="interact" or seat.is_empty() or c.recipe!="tap-water": miss(p,"fill_at_water_tap"); return
	var t=seat_state(seat.id)
	var o=find_order(t.orderId)
	if t.state!="Occupied" or o.is_empty() or seconds<o.seatedAt or not o in queue: miss(p,"customer_unavailable"); return
	give_water(p,c,o,seat)

func pass_cup(p: Dictionary,c: Dictionary,o: Dictionary):
	var other=players[2-p.id]
	if not is_same(c.holder,p.id): miss(p,"not_holder"); return
	if p.position.distance_to(other.position)>96: miss(p,"partner_out_of_range"); return
	if not held_by(other.id).is_empty(): miss(p,"partner_hands_full"); return
	c.holder=other.id
	if not o.is_empty(): o.owner=other.id
	handoffs+=1; interaction(p,"passed",o,c)

func resolve_order(p: Dictionary,o: Dictionary,c: Dictionary,intent: Dictionary,area: Dictionary,snapshot: Array):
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

func offer(o: Dictionary,drink: String,response: String):
	var event={"id":"%s-offer-%d" % [o.id,o.offers.size()+1],"drink":drink,"responseId":response,"at":seconds}
	o.offers.append(event)
	emit_event("customer_offer",event.merged({"orderId":o.id,"customerId":o.customerId}))

func label(o: Dictionary) -> String:
	return "CUSTOMER #%02d%s" % [o.customerNumber," / "+profiles[o.customerId].displayName.to_upper() if relationships[o.customerId].familiarity>=2 else ""]

# --- Replies: arrival, recommendation and conversation ---------------------------------------

func fingerprint(o: Dictionary) -> String:
	return super(o)+JSON.stringify(o.get("conversation",{}))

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
	return not guard_rejects(reply.dialogue)

func flush_reply(id: String,task: Dictionary,o: Dictionary):
	# Presentation uses active shift time; the provider cap uses wall time.
	var matched=task.delayMs!=null
	var has_result=task.has("result")
	var wall_timeout=task.get("completed",now_ms.call())-task.started>=Comparison.MAX_DELAY_MS
	if matched and seconds<task.displayAt: return
	if not matched and not has_result and not wall_timeout: return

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

# --- The order's shaker (T18) ----------------------------------------------------------------
# Glass + ice first, then R adds each required ingredient, Q shakes, and E pours onto the order's glass.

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
	# CP-11 v2.3 display evidence. Recommendation delivery keeps using its existing prep state.
	glass.heldCupShakePoured=true
	reset_shaker()
	set_step(o,glass,6); o.stepChangedAt=seconds
	interaction(p,"poured",o,glass)
