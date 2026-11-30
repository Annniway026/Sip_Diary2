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
		if agents.size()==2 and game.phase=="service":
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

func act(game,p: Dictionary,target: Dictionary,pickup: bool=false) -> Dictionary:
	var at=false
	if target.id.begins_with("seat-"): at=game.map.nearby_seat(p.position).get("id","")==target.id
	elif target.id.begins_with("slot-"): at=game.map.nearby(p.position,game.map.slots).get("id","")==target.id and game.map.nearby(p.position,game.map.stations).get("id","")=="work"
	else: at=game.map.nearby(p.position,game.map.stations).get("id","")==target.id
	if not at: return towards(game,p,target)
	var input=Game.neutral()
	input["pickup" if pickup else "interact"]=not p.pickupHeld if pickup else not p.held
	return input

func input(game,id: int,modes: Array) -> Dictionary:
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
	if index<2:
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
	if cup.is_empty(): return Game.neutral()
	if cup.holder is String and cup.holder.begins_with("slot-"):
		var target=game.map.by_id(cup.holder)
		if cup.preparedBy==id and game.seconds-o.stepChangedAt<3 and other.position.distance_to(target.point)<210: return Game.neutral()
		var answer=act(game,p,target,index==7)
		if game.pilot and index==6:
			var remaining=game.remaining_ingredients(cup,o,index)
			if not remaining.is_empty(): answer.ingredient=remaining.keys()[0]
		return answer
	if not is_same(cup.holder,id): return Game.neutral()
	if index>=4 and index<=6:
		for slot in game.map.slots:
			if not game.items.any(func(c):return is_same(c.holder,slot.id)): return act(game,p,slot,true)
		return Game.neutral()
	var target=game.map.by_id(o.seatId if index==7 else game.map.STEPS[index])
	var answer=act(game,p,target)
	answer.recipe=o.drink
	if game.pilot and index==3:
		var remaining=game.remaining_ingredients(cup,o,index)
		if not remaining.is_empty(): answer.ingredient=remaining.keys()[0]
	return answer
