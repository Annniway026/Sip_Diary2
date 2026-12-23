extends "res://scripts/agent.gd"
## Teammate for the two earlier modes (legacy_game.gd): the recommendation flow and Standard.

func service_command(game,agents: Array):
	if agents.size()==2 and game.phase=="service":
		for o in game.queue:
			if o.prepStep==0 and not o.ingredients.keys().all(func(k):return game.stock[k]>=o.ingredients[k]):
				game.command({"type":"decline","orderId":o.id},agents[0],"agent"); return

func planned_menu(game) -> Array:
	return super(game) if game.pilot else ["gin","water"]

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
	var seat=dirty_seat_target(game,id,own,modes)
	if not seat.is_empty(): return act(game,p,seat)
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
