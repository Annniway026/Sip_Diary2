extends RefCounted
## A deterministic local teammate. Uses the same movement and action frames as people.
const Game = preload("res://scripts/game.gd")

func planning(game,modes: Array):
	var agents=[]
	for i in range(2):
		if modes[i]=="agent": agents.append(i+1)
	if agents.is_empty(): return
	if game.phase=="settlement" and agents.size()==2: game.command({"type":"next"},agents[0],"agent"); return
	if game.phase=="tutorial" and agents.size()==2: game.command({"type":"tutorial-next"},agents[0],"agent"); return
	if game.phase!="planning":
		service_command(game,agents); return
	if not game.human_edited and not (agents.size()==1 and (3-agents[0]) in game.ready):
		var target_menu=planned_menu(game)
		if game.menu!=target_menu: game.command({"type":"menu","menu":target_menu},agents[0],"agent"); return
		for k in game.PRICES:
			if game.free_ingredient(k): continue
			var need=0
			for d in game.menu: need=maxi(need,game.MENU[d].recipe.get(k,0)*3)
			var target=maxi(0,need-game.stock[k])
			if game.draft[k]!=target and game.cost()+(target-game.draft[k])*game.PRICES[k]<=game.cash:
				game.command({"type":"draft","ingredient":k,"quantity":target},agents[0],"agent"); return
	for id in agents:
		if not id in game.ready: game.command({"type":"ready","revision":game.revision},id,"agent"); return

func service_command(_game,_agents: Array):
	# Mode hook.
	pass

func planned_menu(game) -> Array:
	# Mode hook.
	return game.unlocked_drinks()

func towards(game,p: Dictionary,target: Dictionary) -> Dictionary:
	var input=Game.neutral()
	var point=target.get("point",p.position)
	if p.position.distance_to(point)<=3: return input
	var waypoint=game.map.waypoint(p.position,point)
	var delta=waypoint-p.position
	input.move=delta.normalized()*minf(1,delta.length()/8.0)
	return input

func act(game,p: Dictionary,target: Dictionary,kind: String="interact") -> Dictionary:
	var at=false
	if target.id.begins_with("seat-"): at=game.map.nearby_seat(p.position).get("id","")==target.id
	elif target.id.begins_with("ing-"): at=game.map.shelf_at(p.position).get("id","")==target.id
	elif target.id.begins_with("slot-"): at=game.map.nearby(p.position,game.map.slots).get("id","")==target.id and game.map.nearby(p.position,game.map.stations).get("id","")=="work"
	else: at=game.map.nearby(p.position,game.map.stations).get("id","")==target.id
	if not at: return towards(game,p,target)
	var input=Game.neutral()
	# kind is the input field: interact (E), pickup (R; Pilot add) or pass (Q; Pilot shake).
	input[kind]=not {"interact":p.held,"pickup":p.pickupHeld,"pass":p.passHeld}[kind]
	return input

func input(game,id: int,modes: Array) -> Dictionary:
	# T21 Agent rule: the cabinet is used only through input edges (walk, E, directions, R, E). Whenever the
	# teammate's next step is not a cabinet bottle while its cabinet is open, it presses E to close it.
	var answer=decide(game,id,modes)
	var p=game.players[id-1]
	if game.active() and p.get("cabinetOpen",false) and not answer.get("cabinet",false):
		answer=Game.neutral(); answer.interact=not p.held
	answer.erase("cabinet")
	return answer

func cabinet(game,p: Dictionary,ingredient: String) -> Dictionary:
	var cell=game.map.cabinet_cell_of(ingredient)
	var answer=Game.neutral()
	answer.cabinet=true
	if not p.cabinetOpen:
		if not game.map.cabinet_reach(p.position):
			answer=towards(game,p,game.map.by_id("cabinet")); answer.cabinet=true; return answer
		answer.interact=not p.held
		return answer
	if p.cabinetCell==cell:
		answer.pickup=not p.pickupHeld
		return answer
	# Release between presses: the engine moves the cursor once per new press.
	if p.cabinetDir!=Vector2.ZERO: return answer
	var row=int(cell[0])-int(p.cabinetCell[0])
	var col=int(cell[1])-int(p.cabinetCell[1])
	answer.move=Vector2(signf(col),0) if col!=0 else Vector2(0,signf(row))
	return answer

func decide(game,id: int,modes: Array) -> Dictionary:
	# Mode hook.
	if not game.active(): return Game.neutral()
	var p=game.players[id-1]
	var own=game.held_by(id)
	if own.get("dirty",false): return act(game,p,game.map.by_id("sink"))
	var seat=dirty_seat_target(game,id,own,modes)
	if not seat.is_empty(): return act(game,p,seat)
	return guess_input(game,id,p,own,modes)

func dirty_seat_target(game,id: int,own: Dictionary,modes: Array) -> Dictionary:
	# A dirty seat this teammate should clear now, with empty hands.
	var p=game.players[id-1]
	var other=game.players[2-id]
	if own.is_empty():
		for t in game.seats:
			if t.state!="Dirty": continue
			for cup_id in t.dirtyCupIds:
				if not is_same(game.find_item(cup_id).holder,t.id): continue
				var target=game.map.by_id(t.id)
				if p.position.distance_to(target.point)<=other.position.distance_to(target.point) or modes[2-id]!="agent": return target
	return {}

# --- Shared steps (T18 keys): E interact/take/place/pour/serve, R add, Q shake ---
func free_slot(game) -> Dictionary:
	for slot in game.map.slots:
		if not game.items.any(func(c):return is_same(c.holder,slot.id)): return slot
	return {}

func place(game,p: Dictionary) -> Dictionary:
	var slot=free_slot(game)
	return act(game,p,slot) if not slot.is_empty() else Game.neutral()

func fetch(game,p: Dictionary,remaining: Dictionary) -> Dictionary:
	# Bottles: open the liquor cabinet and choose the cell (T21). Prep items: walk to the spot and press R.
	if remaining.is_empty(): return Game.neutral()
	var key=String(remaining.keys()[0])
	if key in game.map.BACK_BAR: return cabinet(game,p,key)
	return act(game,p,game.map.by_id("ing-"+key),"pickup")

# --- Guess-the-drink teammate (T19) ---------------------------------------------
# Uses public information only: revealed clues, tonight's menu and recipes. It never
# reads order.targetDrink. Asks while several menu drinks fit, then takes the order
# and mixes the first fitting drink.
var shaker_for: Dictionary={}

func plan_for(game,o: Dictionary) -> String:
	var fits=game.clue_candidates(o.get("clues",[]))
	return fits[0] if not fits.is_empty() else game.menu[0]

func missing(have: Dictionary,want: Dictionary) -> Dictionary:
	var gap={}
	for k in want:
		var n=int(want[k])-int(have.get(k,0))
		if n>0: gap[k]=n
	return gap

func overfilled(have: Dictionary,want: Dictionary) -> bool:
	for k in have:
		if int(have[k])>int(want.get(k,0)): return true
	return false

func guess_talk(game,p: Dictionary,o: Dictionary,id: int) -> Dictionary:
	if o.has("talk") and o.talk.owner!=id: return Game.neutral()
	# T20 LD-12: while this guest's clue reply is pending, wait (no E interrupt, no refused R).
	# The engine resets stepChangedAt when the line lands, so the 1 s pause below follows it.
	if game.pending.has(o.id) and game.pending[o.id].kind=="clue": return Game.neutral()
	var seat=game.map.by_id(o.seatId)
	if game.map.nearby_seat(p.position).get("id","")!=seat.id: return towards(game,p,seat)
	if game.seconds<o.seatedAt or game.seconds-o.stepChangedAt<1.0: return Game.neutral()
	if not o.has("talk"): return act(game,p,seat)
	if game.clue_candidates(o.clues).size()>1 and o.asks<int(game.rules.maxAsks): return act(game,p,seat,"pickup")
	return act(game,p,seat)

# UG-18: glasses belong to no order in the engine, so the teammate remembers its own plan:
# glass id -> order id, for glasses taken by an Agent.
var glass_for: Dictionary={}
var remembered_session=""

func usable(game,cup: Dictionary) -> bool:
	return not cup.is_empty() and game.loose_glass(cup) and not cup.get("rejected",false)

func glass_of(game,o: Dictionary) -> Dictionary:
	for glass_id in glass_for:
		if glass_for[glass_id]!=o.id: continue
		var cup=game.find_item(glass_id)
		if usable(game,cup): return cup
	return {}

func can_become(game,cup: Dictionary,o: Dictionary) -> bool:
	var plan=plan_for(game,o)
	if overfilled(cup.consumed,game.MENU[plan].recipe): return false
	return cup.consumed.is_empty() or cup.get("shaken",false)==(game.MENU[plan].get("mixing","")=="shake")

func partner_serves(game,o: Dictionary,id: int,modes: Array) -> bool:
	# Leave an order that a human partner took to that partner while they have a glass or the shaker.
	if modes[2-id]=="agent" or o.get("talk",{}).get("owner",0)!=3-id: return false
	return is_same(game.shaker_item().get("holder"),3-id) or game.items.any(func(c): return usable(game,c) and c.preparedBy==3-id)

func order_for(game,cup: Dictionary,id: int,modes: Array) -> Dictionary:
	# The order this Agent glass is meant for. A glass whose guest left may still suit another one.
	var o=game.find_order(glass_for.get(cup.id,""))
	if not o.is_empty() and o in game.queue: return o
	glass_for.erase(cup.id)
	for candidate in game.queue:
		if int(candidate.prepStep)==1 and glass_of(game,candidate).is_empty() and not partner_serves(game,candidate,id,modes) and can_become(game,cup,candidate):
			glass_for[cup.id]=candidate.id; return candidate
	return {}

func shaker_turn_free(game,id: int,p: Dictionary,s: Dictionary) -> Dictionary:
	var o=game.find_order(shaker_for.get(id,""))
	var glass=glass_of(game,o) if not o.is_empty() and o in game.queue else {}
	if glass.is_empty() or glass.get("shaken",false):
		# The guest left, the glass is gone, or the pour is done: the shaker's job is over.
		shaker_for.erase(id)
		return act(game,p,game.map.by_id("sink")) if not s.consumed.is_empty() else place(game,p)
	var plan=plan_for(game,o)
	var base=game.stage_ingredients(plan,3)
	if not s.shaken:
		if overfilled(s.consumed,base): return act(game,p,game.map.by_id("sink"))
		var gap=missing(s.consumed,base)
		if not gap.is_empty(): return fetch(game,p,gap)
		var press=Game.neutral(); press["pass"]=not p.passHeld
		return press
	if glass.holder is String: return act(game,p,game.map.by_id(glass.holder))
	return Game.neutral()

func bench_item(game,wanted: Callable) -> Dictionary:
	for item in game.items:
		if item.holder is String and item.holder.begins_with("slot-") and wanted.call(item): return item
	return {}

func guess_input(game,id: int,p: Dictionary,own: Dictionary,modes: Array) -> Dictionary:
	# One Agent outlives a game, and glass and order ids start again in the next one.
	if remembered_session!=game.session_id:
		remembered_session=game.session_id; glass_for.clear(); shaker_for.clear()
	var s=game.shaker_item()
	if own.get("kind","")=="shaker": return shaker_turn_free(game,id,p,own)
	if not own.is_empty(): return guess_glass(game,p,own,order_for(game,own,id,modes))
	var loose=bench_item(game,func(item): return item.get("dirty",false))
	# UG-14: once the last guest has gone, help to empty whatever still keeps the bar open.
	if loose.is_empty() and game.queue.is_empty() and game.phase=="overtime":
		loose=bench_item(game,func(item): return item in game.leftovers() and (game.closing_blocked() or glass_for.has(item.id)))
	if not loose.is_empty(): return act(game,p,game.map.by_id(loose.holder))
	for o in game.queue:
		if int(o.prepStep)!=1 or partner_serves(game,o,id,modes): continue
		var cup=glass_of(game,o)
		if cup.is_empty():
			var other=game.players[2-id]
			var glasses=game.map.by_id("glass")
			if modes[2-id]=="agent" and game.held_by(other.id).is_empty() and other.position.distance_to(glasses.point)<p.position.distance_to(glasses.point): return Game.neutral()
			return act(game,p,glasses)
		if cup.holder is int: continue
		if shaken_drink_plan(game,o) and int(cup.prepStep)>=3 and not cup.shaken:
			if s.is_empty() or s.holder is int: continue
			shaker_for[id]=o.id
			return act(game,p,game.map.by_id(s.holder))
		return act(game,p,game.map.by_id(cup.holder))
	# A glass left without an order is taken back for reuse, or to be poured out.
	loose=bench_item(game,func(item): return glass_for.has(item.id) and not game.find_order(glass_for[item.id]) in game.queue and game.loose_glass(item))
	if not loose.is_empty(): return act(game,p,game.map.by_id(loose.holder))
	for o in game.queue:
		if int(o.prepStep)==0 and o.seatId!="" and (not o.has("talk") or o.talk.owner==id):
			if o.has("talk") or not game.queue.any(func(q): return q!=o and q.get("talk",{}).get("owner",0)==id and int(q.prepStep)==0):
				return guess_talk(game,p,o,id)
	return Game.neutral()

func guess_glass(game,p: Dictionary,cup: Dictionary,o: Dictionary) -> Dictionary:
	if cup.get("rejected",false) or o.is_empty() or not can_become(game,cup,o): return act(game,p,game.map.by_id("sink"))
	if int(cup.prepStep)<3: return act(game,p,game.map.by_id("ice"),"pickup")
	if shaken_drink_plan(game,o) and not cup.shaken: return place(game,p)
	var gap=missing(cup.consumed,game.MENU[plan_for(game,o)].recipe)
	if not gap.is_empty(): return fetch(game,p,gap)
	if game.needs_lift(cup):
		# LM-09: one lift once every portion is in.
		var press=Game.neutral(); press["pass"]=not p.passHeld
		return press
	return act(game,p,game.map.by_id(o.seatId))

func shaken_drink_plan(game,o: Dictionary) -> bool:
	return game.MENU[plan_for(game,o)].get("mixing","")=="shake"
