extends RefCounted

static func memory(game, o: Dictionary) -> Dictionary:
	var history = game.relationships[o.customerId].encounters
	if history.is_empty(): return {}
	var prior = history.back()
	for i in range(history.size()-1,-1,-1):
		if history[i].outcome=="served": prior=history[i]; break
	var line = "On day %d, " % prior.day
	if prior.outcome=="served":
		line+="you served me %s." % game.MENU[prior.drink].name
		if prior.get("feedback","")=="liked": line+=" I liked it."
		elif prior.get("feedback","")=="disliked": line+=" It was not to my taste."
	elif prior.outcome=="lost": line+="my confirmed order did not arrive."
	else: line+="I left without a drink."
	return {"id":prior.id,"drink":prior.drink,"outcome":prior.outcome,"feedback":prior.get("feedback",""),"text":line}

static func start(game,o: Dictionary,player: int):
	o.conversation={"owner":player,"revision":0,"turns":0,"phase":"opening","originalDrink":o.drink,"proposedDrink":"","asked":false,"decision":"","memory":memory(game,o),"transcript":[]}
	o.dialogue={"stage":"choice","speaker":"customer","playerId":player,"text":game.profiles[o.customerId].interaction.publicClue+" A %s, perhaps?" % game.MENU[o.drink].name,"eventIds":[],"responseId":"opening"}
	game.observe(o)
	game.emit_event("conversation_started",{"orderId":o.id,"customerId":o.customerId,"playerId":player})

static func suggestion(game,o: Dictionary) -> String:
	var candidate = ""

	for d in game.menu:
		if d==o.conversation.originalDrink or not game.allowed(o.customerId,d): continue
		if candidate=="" or (game.affinity(o.customerId,d)=="preferred" and game.affinity(o.customerId,candidate)!="preferred"): candidate=d
	return candidate

static func choices(game,o: Dictionary) -> Array:
	if o.is_empty() or o.get("conversation",{}).is_empty() or o.prepStep!=0 or o.status!="open": return []
	var c=o.conversation
	var keep={"id":"keep","text":"Let's keep your %s." % game.MENU[c.originalDrink].name}
	var candidate=suggestion(game,o)
	if c.phase=="opening": return [{"id":"ask","text":"What matters most to you in a drink tonight?"},{"id":"suggest","drink":candidate,"text":"Would you try %s for a change?" % game.MENU[candidate].name} if candidate!="" else keep]
	if c.phase=="discuss":
		return [{"id":"explain","drink":candidate,"text":"Try %s: %s." % [game.MENU[candidate].name,flavor(game,candidate)]} if candidate!="" else keep,keep if candidate!="" else {"id":"finish","text":"That settles it. Let me take your order."}]
	if c.phase=="hesitant":
		var recall=c.memory.get("outcome","")=="served" and c.memory.get("feedback","")=="liked" and c.memory.drink==c.proposedDrink
		return [{"id":"recall" if recall else "clarify","drink":c.proposedDrink,"text":"You liked this drink on your previous visit. Would you try it again?" if recall else "About %s: %s. Does that help?" % [game.MENU[c.proposedDrink].name,flavor(game,c.proposedDrink)]},keep]
	return []

static func flavor(game,drink: String) -> String:
	return game.MENU[drink].get("flavor",{"gin":"botanical, bitter and crisp","whiskey":"oak and light","water":"crisp and alcohol-free"}.get(drink,""))

static func turn(game,o: Dictionary,choice: Dictionary) -> Dictionary:
	var c=o.conversation
	var p=game.profiles[o.customerId]
	var drink=choice.get("drink",c.proposedDrink if c.proposedDrink!="" else c.originalDrink)
	var style=p.conversation.archetype
	var decisions=[]
	var fallback=""
	if choice.id=="ask": decisions=["explain_preference"]; fallback="explain_preference"
	elif choice.id in ["keep","finish"]: decisions=["keep"]; fallback="keep"
	elif not drink in game.menu or not game.allowed(o.customerId,drink): decisions=["decline"]; fallback="decline"
	elif choice.id=="suggest":
		var novelty=p.conversation.novelty>=2 and p.conversation.explanationNeed<2
		decisions=["accept","hesitate","decline"] if novelty else ["hesitate","decline"]
		fallback="accept" if novelty else "hesitate"
	else:
		var persuasive=game.affinity(o.customerId,drink)!="disliked" and (p.conversation.familiarityNeed<2 or c.asked or choice.id=="recall" or (c.memory.get("feedback","")=="liked" and c.memory.get("drink","")==drink))
		decisions=(["accept","hesitate","decline"] if choice.id=="explain" and c.turns<2 else ["accept","decline"]) if persuasive else ["decline"]
		fallback="accept" if persuasive else "decline"
	# Personality guides the model, rather than predetermining its answer.
	# Authored fallback keeps its original policy; only mechanical constraints
	# limit a live decision. The final turn must resolve the order.
	if choice.id in ["suggest","explain","clarify","recall"] and drink in game.menu and game.allowed(o.customerId,drink):
		decisions=["accept","hesitate","decline"] if c.turns<2 else ["accept","decline"]
	var expressions={
		"explain_preference":"I enjoy discovering a different flavor. What would you recommend?" if style=="curious" else "I need a clear flavor description. I would rather avoid bitterness." if style=="cautious" else "I prefer a familiar choice. Please give me a reason that fits my tastes.",
		"accept":"That sounds interesting. Let me try it!" if style=="curious" else "That explanation helps. I am willing to try it." if style=="cautious" else "That fits what I want. I can make a change tonight.",
		"hesitate":"I am unsure. Can you describe the flavor before I decide?" if style=="cautious" else "I prefer my usual choice. What makes this suitable for me?",
		"decline":"I would rather stay with my original choice. Please leave it there." if style=="habitual" else "That does not suit what I want. My original choice, please.",
		"keep":"Sure, that works for me!" if style=="curious" else "Thank you for respecting my choice."}
	return {"choice":choice.duplicate(true),"drink":drink,"decisions":decisions,"fallback":fallback,"expressions":expressions,"memory":c.memory if choice.id=="recall" else {}}

static func agent_context(game,o: Dictionary,t: Dictionary) -> Dictionary:
	var c=o.conversation
	var p=game.profiles[o.customerId]
	var transcript=[]
	for entry in c.transcript.slice(-2):
		transcript.append({"player":entry.playerText.left(100),"customer":entry.text.left(100),"decision":entry.decision})
	var history=[]
	for entry in game.relationships[o.customerId].encounters.slice(-2):
		history.append({"day":entry.day,"drink":game.MENU[entry.drink].name,"outcome":entry.outcome,"feedback":entry.get("feedback","")})
	return {"traits":p.conversation.duplicate(),"preferences":p.preferences.flavorTags.duplicate(true),"clue":p.interaction.publicClue,"playerText":t.choice.text,"action":t.choice.id,"originalDrink":game.MENU[c.originalDrink].name,"drink":game.MENU[t.drink].name,"flavor":flavor(game,t.drink),"affinity":game.affinity(o.customerId,t.drink),"asked":c.asked,"turnsRemaining":2-c.turns,"transcript":transcript,"verifiedHistory":history}

static func apply(game,o: Dictionary,t: Dictionary,reply: Dictionary):
	var c=o.conversation
	c.turns+=1; c.revision+=1; c.decision=reply.responseId
	c.asked=c.asked or t.choice.id=="ask"
	if t.choice.has("drink"): c.proposedDrink=t.drink
	c.phase="discuss" if reply.responseId=="explain_preference" else "hesitant" if reply.responseId=="hesitate" and c.turns<3 else "ready"
	if reply.responseId=="accept": o.drink=t.drink
	if reply.responseId=="keep": o.drink=c.originalDrink
	var event={"id":"%s-dialogue-%d" % [o.id,c.turns],"playerId":c.owner,"action":t.choice.id,"playerText":t.choice.text,"decision":reply.responseId,"drink":t.drink,"text":reply.text,"eventIds":reply.eventIds.duplicate(),"at":game.seconds}
	c.transcript.append(event)
	o.dialogue={"stage":"request" if c.phase=="ready" else "choice","speaker":"customer","playerId":c.owner,"text":reply.text,"eventIds":reply.eventIds.duplicate(),"responseId":reply.responseId}
	game.update_recipe(o); o.stepChangedAt=game.seconds
	if t.choice.has("drink"): game.offer(o,t.drink,reply.responseId)
	game.emit_event("conversation_turn",event.merged({"customerId":o.customerId,"orderId":o.id}))
