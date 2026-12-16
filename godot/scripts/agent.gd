extends RefCounted
## A deterministic local teammate. Uses the same movement and action frames as people.
const Game = preload("res://scripts/game.gd")
const Conversation = preload("res://scripts/conversation.gd")

func planning(game,modes: Array):
	var agents=[]
	for i in range(2):
		if modes[i]=="agent": agents.append(i+1)
	if agents.is_empty(): return
	if game.phase=="settlement" and agents.size()==2: game.command({"type":"next"},agents[0],"agent"); return
	if game.phase=="tutorial" and agents.size()==2: game.command({"type":"tutorial-next"},agents[0],"agent"); return
	if game.phase!="planning":
		if agents.size()==2 and game.phase=="service" and not game.guessing():
			for o in game.queue:
				if o.prepStep==0 and not o.ingredients.keys().all(func(k):return game.stock[k]>=o.ingredients[k]):
					game.command({"type":"decline","orderId":o.id},agents[0],"agent"); return
		return
	if not game.human_edited and not (agents.size()==1 and (3-agents[0]) in game.ready):
		var target_menu=game.unlocked_drinks() if game.pilot else ["gin","water"]
		if game.menu!=target_menu: game.command({"type":"menu","menu":target_menu},agents[0],"agent"); return
		for k in game.PRICES:
			var need=0
			for d in game.menu: need=maxi(need,game.MENU[d].recipe.get(k,0)*3)
			var target=maxi(0,need-game.stock[k])
			if game.draft[k]!=target and game.cost()+(target-game.draft[k])*game.PRICES[k]<=game.cash:
				game.command({"type":"draft","ingredient":k,"quantity":target},agents[0],"agent"); return
	for id in agents:
		if not id in game.ready: game.command({"type":"ready","revision":game.revision},id,"agent"); return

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
	if not game.active(): return Game.neutral()
	var p=game.players[id-1]
	var other=game.players[2-id]
	var own=game.held_by(id)
	if own.get("dirty",false): return act(game,p,game.map.by_id("sink"))
	if own.get("kind","")=="courtesy":
		if own.recipe=="": return act(game,p,game.map.by_id("tap"))
		for o in game.queue:
			if o.seatId!="" and game.seconds>=o.seatedAt and game.patience(o).fraction<=0.5 and not o.get("watersServed",0): return act(game,p,game.map.by_id(o.seatId))
		return act(game,p,game.map.by_id("sink"))
	if own.is_empty():
		for t in game.seats:
			if t.state!="Dirty": continue
			for cup_id in t.dirtyCupIds:
				if not is_same(game.find_item(cup_id).holder,t.id): continue
				var target=game.map.by_id(t.id)
				if p.position.distance_to(target.point)<=other.position.distance_to(target.point) or modes[2-id]!="agent": return act(game,p,target)
	if game.guessing(): return guess_input(game,id,p,other,own,modes)
	if game.pilot: return pilot_input(game,id,p,other,own,modes)
	var o={}
	if not own.is_empty(): o=game.find_order(own.orderId)
	else:
		for candidate in game.queue:
			var c=game.find_item(candidate.itemId)
			if candidate.prepStep>0 and (c.is_empty() or not c.holder is int or is_same(c.holder,id)): o=candidate; break
		if o.is_empty():
			for candidate in game.queue:
				if candidate.prepStep==0: o=candidate; break
	if o.is_empty() or o.seatId=="": return Game.neutral()
	var cup=game.find_item(o.itemId)
	var index=int(o.prepStep)
	if index<2: return opening(game,p,other,o,id,modes)
	if cup.is_empty(): return Game.neutral()
	if cup.holder is String and cup.holder.begins_with("slot-"):
		var target=game.map.by_id(cup.holder)
		if cup.preparedBy==id and game.seconds-o.stepChangedAt<3 and other.position.distance_to(target.point)<210: return Game.neutral()
		return act(game,p,target,"pickup" if index==7 else "interact")
	if not is_same(cup.holder,id): return Game.neutral()
	if index>=4 and index<=6:
		for slot in game.map.slots:
			if not game.items.any(func(c):return is_same(c.holder,slot.id)): return act(game,p,slot,"pickup")
		return Game.neutral()
	var target=game.map.by_id(o.seatId if index==7 else game.map.STEPS[index])
	var answer=act(game,p,target)
	answer.recipe=o.drink
	return answer

func opening(game,p: Dictionary,other: Dictionary,o: Dictionary,id: int,modes: Array) -> Dictionary:
	var index=int(o.prepStep)
	if true:
		var target=game.map.by_id(o.seatId if index==0 else "glass")
		if index==0 and o.get("conversation",{}).get("phase","ready")!="ready":
			if o.conversation.owner!=id: return Game.neutral()
			if game.seconds-o.stepChangedAt<1.5: return Game.neutral()
			if game.map.nearby_seat(p.position).get("id","")!=target.id: return towards(game,p,target)
			var answer=Game.neutral()
			answer.choice=(1 if o.conversation.phase=="opening" else 2) if not p.choiceHeld else 0
			answer.choiceRevision=o.conversation.revision; answer.choiceOrderId=o.id
			return answer
		if game.held_by(other.id).is_empty() and (other.position.distance_to(target.point)<p.position.distance_to(target.point) or other.position.distance_to(target.point)==p.position.distance_to(target.point) and other.id<id) and (modes[2-id]=="agent" or game.seconds-o.stepChangedAt<2):
			return towards(game,p,game.map.by_id("glass"))
		if index==0 and o.has("dialogue") and game.seconds-o.stepChangedAt<1.5: return Game.neutral()
		return act(game,p,target)
	return Game.neutral()

# --- Pilot teammate (T18 keys): E interact/take/place/pour/serve, R add, Q shake ---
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

func shaken_drink(game,o: Dictionary) -> bool:
	return game.MENU[o.drink].get("mixing","")=="shake"

func shaker_turn(game,p: Dictionary,s: Dictionary) -> Dictionary:
	if game.shaker_stale(s): return act(game,p,game.map.by_id("sink"))
	var o=game.find_order(s.orderId) if s.orderId!="" else game.shaker_candidate()
	if o.is_empty(): return place(game,p)
	var index=int(o.prepStep)
	if index==3: return fetch(game,p,game.shaker_remaining(o,s))
	if index==4:
		var shake=Game.neutral(); shake["pass"]=not p.passHeld
		return shake
	if index==5:
		var glass=game.find_item(o.itemId)
		if glass.holder is String and glass.holder.begins_with("slot-"): return act(game,p,game.map.by_id(glass.holder))
		return Game.neutral()
	return place(game,p)

func pilot_input(game,id: int,p: Dictionary,other: Dictionary,own: Dictionary,modes: Array) -> Dictionary:
	var s=game.shaker_item()
	if own.get("kind","")=="shaker": return shaker_turn(game,p,own)
	if own.is_empty():
		# Dirty cups left on the workbench keep their seat dirty: take them to the sink.
		for item in game.items:
			if item.get("dirty",false) and item.holder is String and item.holder.begins_with("slot-"): return act(game,p,game.map.by_id(item.holder))
	var o={}
	if not own.is_empty(): o=game.find_order(own.orderId)
	else:
		for candidate in game.queue:
			var c=game.find_item(candidate.itemId)
			if candidate.prepStep<=0 or not (c.is_empty() or not c.holder is int or is_same(c.holder,id)): continue
			# Leave shaker work to the partner who already holds the shaker.
			if int(candidate.prepStep) in [3,4,5] and shaken_drink(game,candidate) and s.holder is int and not is_same(s.holder,id) and not c.is_empty() and not c.holder is int: continue
			o=candidate; break
		if o.is_empty():
			for candidate in game.queue:
				if candidate.prepStep==0: o=candidate; break
	if o.is_empty() or o.seatId=="": return Game.neutral()
	var cup=game.find_item(o.itemId)
	var index=int(o.prepStep)
	if index<2: return opening(game,p,other,o,id,modes)
	if cup.is_empty(): return Game.neutral()
	var shake=shaken_drink(game,o)
	if cup.holder is String and cup.holder.begins_with("slot-"):
		var target=game.map.by_id(cup.holder)
		if shake and index in [3,4,5]:
			if s.holder is int: return Game.neutral()
			if s.orderId!="" and s.orderId!=o.id and not game.shaker_stale(s): return Game.neutral()
			return act(game,p,game.map.by_id(s.holder))
		return act(game,p,target)
	if not is_same(cup.holder,id): return Game.neutral()
	if index==2: return act(game,p,game.map.by_id("ice"),"pickup")
	if index==3:
		if shake: return place(game,p)
		return fetch(game,p,game.remaining_ingredients(cup,o,3))
	if index in [4,5]: return place(game,p)
	if index==6: return fetch(game,p,game.remaining_ingredients(cup,o,6))
	return act(game,p,game.map.by_id(o.seatId))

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

func shaker_turn_free(game,id: int,p: Dictionary,s: Dictionary) -> Dictionary:
	var o=game.find_order(shaker_for.get(id,""))
	if o.is_empty() or not o in game.queue or int(o.prepStep)<1:
		shaker_for.erase(id)
		return act(game,p,game.map.by_id("sink")) if not s.consumed.is_empty() else place(game,p)
	var glass=game.find_item(o.itemId)
	if glass.get("shaken",false):
		# Already poured for this order: the shaker's job is done.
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
	if glass.holder is String and glass.holder.begins_with("slot-") and int(glass.prepStep)>=3 and not glass.get("rejected",false):
		return act(game,p,game.map.by_id(glass.holder))
	return Game.neutral()

func guess_input(game,id: int,p: Dictionary,other: Dictionary,own: Dictionary,modes: Array) -> Dictionary:
	var s=game.shaker_item()
	if own.get("kind","")=="shaker": return shaker_turn_free(game,id,p,own)
	if own.is_empty():
		for item in game.items:
			if item.get("dirty",false) and item.holder is String and item.holder.begins_with("slot-"): return act(game,p,game.map.by_id(item.holder))
	var o={}
	if not own.is_empty(): o=game.find_order(own.orderId)
	else:
		for candidate in game.queue:
			var c=game.find_item(candidate.itemId)
			if int(candidate.prepStep)<=0 or not (c.is_empty() or not c.holder is int or is_same(c.holder,id)): continue
			var needs_shaker=int(candidate.prepStep)>=3 and shaken_drink_plan(game,candidate) and not c.is_empty() and not c.get("shaken",false) and not c.holder is int
			if needs_shaker and s.holder is int and not is_same(s.holder,id): continue
			o=candidate; break
		if o.is_empty():
			for candidate in game.queue:
				if int(candidate.prepStep)==0 and (not candidate.has("talk") or candidate.talk.owner==id) and candidate.seatId!="":
					if candidate.has("talk") or not game.queue.any(func(q): return q!=candidate and q.get("talk",{}).get("owner",0)==id and int(q.prepStep)==0):
						o=candidate; break
	if o.is_empty() or o.seatId=="": return Game.neutral()
	if int(o.prepStep)==0: return guess_talk(game,p,o,id)
	var cup=game.find_item(o.itemId)
	if int(o.prepStep)==1 and (cup.is_empty() or not is_same(cup.holder,id)):
		var glasses=game.map.by_id("glass")
		if game.held_by(other.id).is_empty() and other.position.distance_to(glasses.point)<p.position.distance_to(glasses.point) and modes[2-id]=="agent": return Game.neutral()
		return act(game,p,glasses)
	if cup.is_empty(): return Game.neutral()
	var plan=plan_for(game,o)
	var shake=game.MENU[plan].get("mixing","")=="shake"
	if cup.holder is String and cup.holder.begins_with("slot-"):
		if shake and int(cup.prepStep)>=3 and not cup.get("shaken",false) and not cup.get("rejected",false):
			if s.holder is int: return Game.neutral()
			shaker_for[id]=o.id
			return act(game,p,game.map.by_id(s.holder))
		return act(game,p,game.map.by_id(cup.holder))
	if not is_same(cup.holder,id): return Game.neutral()
	if cup.get("rejected",false): return act(game,p,game.map.by_id("sink"))
	if int(cup.prepStep)<3: return act(game,p,game.map.by_id("ice"),"pickup")
	var recipe=game.MENU[plan].recipe
	if overfilled(cup.consumed,recipe): return act(game,p,game.map.by_id("sink"))
	if shake and not cup.get("shaken",false):
		if not cup.consumed.is_empty(): return act(game,p,game.map.by_id("sink"))
		return place(game,p)
	var gap=missing(cup.consumed,recipe)
	if not gap.is_empty(): return fetch(game,p,gap)
	return act(game,p,game.map.by_id(o.seatId))

func shaken_drink_plan(game,o: Dictionary) -> bool:
	return game.MENU[plan_for(game,o)].get("mixing","")=="shake"
