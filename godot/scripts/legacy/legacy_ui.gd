extends RefCounted
## Interface of the two earlier modes, called by main.gd only while one of their games runs.
## `app` is the main scene. Deleting this folder leaves the guess-the-drink interface complete.
const LegacyGame=preload("res://scripts/legacy/legacy_game.gd")
const LegacyAgent=preload("res://scripts/legacy/legacy_agent.gd")
const Conversation=preload("res://scripts/legacy/conversation.gd")
const CONTROL_NAMES=["Bench","Pass"]
const SETTLEMENT_NOTE="Unwashed cups stay dirty overnight. Guests remember their previous visits."

func new_game(days: int,pilot: bool,seed_number: int): return LegacyGame.new(days,pilot,seed_number)
func new_agent(): return LegacyAgent.new()
func owns(game) -> bool: return game is LegacyGame

# --- Input ----------------------------------------------------------------------------------

func address_choice(app,i: int,input: Dictionary):
	# A numbered reply is tied to the conversation revision the player saw.
	if not input.choice: return
	for o in app.game.queue:
		if o.get("conversation",{}).get("owner",0)==i+1 and o.conversation.phase!="ready":
			input.choiceOrderId=o.id; input.choiceRevision=o.conversation.revision; break

func recommend_key(app,key: int):
	if not key in [KEY_1,KEY_2,KEY_3]: return
	for o in app.game.queue:
		if o.prepStep==0 and o.get("dialogue",{}).get("stage","")=="request": app.do_command({"type":"recommend","orderId":o.id,"drink":["gin","whiskey","water"][[KEY_1,KEY_2,KEY_3].find(key)]}); break

func click_choice(app,id: int,order_id: String,rev: int,choice: int):
	if app.paused or not app.focused or app.router.modes[id-1]=="agent": return
	# Queue an input edge for the next shared simulation tick; never mutate rules here.
	app.queued_choices[id]={"choiceOrderId":order_id,"choiceRevision":rev,"choice":choice}

# --- Dialogue cards ---------------------------------------------------------------------------

func talk(order: Dictionary) -> Dictionary: return order.get("conversation",{})

func choices(app,order: Dictionary) -> Array: return Conversation.choices(app.game,order)

func draw_choices(app,i: int,current: Dictionary,view: Dictionary,at: Vector2,color: Color):
	for n in range(view.choices.size()):
		var choice=n
		var oid=current.id
		var rev=current.conversation.revision
		var pid=i+1
		var key=("F" if n==0 else "G") if i==0 else ("K" if n==0 else "L") if app.router.modes[1]=="keyboard" else ("LB" if n==0 else "RB")
		app.button(Rect2(at+Vector2(10,81+n*26),Vector2(280,22)),"["+key+"] "+choice_label(app,view.choices[n]),func():click_choice(app,pid,oid,rev,choice+1),color)
	if view.choices.is_empty(): app.text(at+Vector2(10,107),"Waiting for reply…" if view.pending else "E / Enter / A to confirm",app.JADE)

func choice_label(app,choice: Dictionary) -> String:
	var drink=app.game.MENU.get(choice.get("drink",""),{}).get("name","")
	return {"ask":"Ask about tastes","suggest":"Suggest "+drink,"explain":"Explain "+drink,"keep":"Respect original choice","finish":"Take the order","clarify":"Clarify "+drink,"recall":"Recall verified liking"}.get(choice.id,choice.text)

# --- Hints and labels ---------------------------------------------------------------------------

func hint(app,i: int,cup: Dictionary,fallback: String) -> String:
	var hint=fallback if app.game.pilot else "V/C select / E add" if i==0 else "I/O select / Enter add (Pad y/a)"
	if cup.get("kind","")=="shaker": hint=shaker_hint(app,cup)
	elif cup.get("dirty",false): hint="Dirty cup / wash at sink"
	elif not cup.is_empty():
		var order=app.game.find_order(cup.get("orderId",""))
		if not order.is_empty():
			var step=clampi(int(order.prepStep),0,8)
			hint=["Greet guest","Take glass","Add ice","Add ingredients","Place + mix","Pour","Finish","Deliver to guest", "Wash at sink"][step]
			if app.game.pilot:
				hint=["Greet guest (E)","Take glass (E)","Add ice (R)","Add ingredients (R)","Shake the shaker (Q)","Pour from the shaker (E)","Finish (R)","Deliver to guest (E)","Wash at sink (E)"][step]
			if app.game.pilot and step==3 and app.game.MENU[order.drink].get("mixing","")=="shake":
				hint="Shaker drink: put the glass on the bench (E), then fill the shaker at each ingredient (R)"
			elif app.game.pilot and step in [3,6]:
				var remaining=app.game.remaining_ingredients(cup,order,step)
				var parts=[]
				for k in remaining:
					if remaining[k]>0: parts.append("%s %d" % [app.game.ingredient_name(k),remaining[k]])
				hint=("Add: " if step==3 else "Finish: ")+", ".join(parts) if not parts.is_empty() else "Use to continue"
		elif cup.get("kind","")=="courtesy": hint="Water for a waiting guest"
	return hint

func shaker_hint(app,s: Dictionary) -> String:
	if app.game.shaker_stale(s): return "Old shaker contents / E at the sink to empty"
	var o=app.game.find_order(s.orderId) if s.orderId!="" else app.game.shaker_candidate()
	if o.is_empty(): return "Shaker / for shaken drinks only: take a glass and ice first"
	var label="Shaker for %s" % app.game.MENU[o.drink].name
	match int(o.prepStep):
		3:
			var parts=[]
			var remaining=app.game.shaker_remaining(o,s)
			for k in remaining: parts.append("%s %d" % [app.game.ingredient_name(k),remaining[k]])
			return label+" / R add: "+", ".join(parts)
		4: return label+" / press Q to shake  %d/%d" % [s.progress,app.game.SHAKES_REQUIRED]
		5: return label+" / shaken: E on the glass to pour"
	return label

func shaker_filled(game,item: Dictionary) -> bool:
	return item.progress>0 or (not item.orderId.is_empty() and game.find_order(item.orderId).get("prepStep",0)>=4)

func standard_title(app,i: int,title: String,item: Dictionary,tap: bool) -> String:
	var recipe=app.router.recipes[i]
	var selection="Selected: "+app.game.MENU.get(recipe,{}).get("name",recipe)
	return selection if item.is_empty() and not tap else selection+"  /  "+title

func menu_preset_label(index: int) -> String:
	return ["Gin + water","Whiskey + water","All three drinks"][index]

# --- Drawing ------------------------------------------------------------------------------------

func draw_settlement_art(app):
	for i in 2: app.kit.fit(app,app.lounge.CAST,app.lounge.DOLLS[i],Vector2(370+220*i,173),110,119)
	app.toy(6,Vector2(480,180),100)

func paint_display_bottles(host,canvas):
	# Standard has no cabinet (INGREDIENT-LAYOUT-SPEC L-10); the same furniture shows display bottles only.
	for cell in display_bottles(host.game.map): host.lounge.bottle(canvas,cell.ingredient,host.screen_rect(cell.icon))

# Decoration for Standard: the twelve back-bar bottles at the Pilot cabinet's cell positions (L-14 order).
# Pure; it reads only map constants and never creates cabinet cells, reach or any interaction.
static func display_bottles(map) -> Array:
	var cells=[]
	for r in range(map.CABINET_ROWS):
		for c in range(map.CABINET_COLS):
			cells.append({"ingredient":map.BACK_BAR[r*map.CABINET_COLS+c],"rect":Rect2(48+60*c,476+48*r,60,46),"icon":Rect2(63+60*c,482+48*r,30,34)})
	return cells

func public_cup_segments(app,item: Dictionary) -> int:
	# Standard and Pilot recommend only: the order's drink is public there (CP-08, CP-12).
	var order=app.game.find_order(String(item.get("orderId","")))
	if order.is_empty() or not app.game.MENU.has(String(order.get("drink",""))): return 0
	return app.cup_body_count(String(order.drink))

func courtesy_view(app,view: Dictionary,item: Dictionary) -> Dictionary:
	# The separate courtesy glass, spare or filled with water.
	var filled=String(item.get("recipe",""))=="tap-water"
	view.kind="water" if filled else "spare"; view.header="Water" if filled else "Spare glass"
	view.mode="water" if filled else "none"
	view.profile=app.CUP_NEUTRAL_PROFILE
	return view

# --- Capture staging (engine inputs only) ---------------------------------------------------------

func select_mode(app,screen: String):
	if screen in ["standard-dialogue","cup-standard","cup-standard-finished"]: app.pilot=false
	if screen in ["dialogue","dual-dialogue","long-dialogue","shaker","cup-recommend-half","cup-book"]: app.ordering="recommend"

func stage_capture(app,screen: String,o: Dictionary) -> bool:
	if screen in ["dialogue","dual-dialogue","long-dialogue","standard-dialogue"]:
		if screen=="dual-dialogue":
			app.game.advance(15)
			app.game.advance(3)
			if app.game.queue.size()>1:
				var second=app.game.queue[1]
				app.game.players[1].position=app.game.map.by_id(second.seatId).point
				app.game.resolve([{ "playerId":2,"action":"interact"}])
		# A legal authored turn supplies the committed player speech and guest reply.
		if o.has("conversation"):
			app.game.resolve([{ "playerId":1,"action":"choose","choice":1,"choiceOrderId":o.id,"choiceRevision":o.conversation.revision}])
		else:
			# Standard advances its greet/listen flow with Use, without app.pilot choices.
			app.game.resolve([{ "playerId":1,"action":"interact"}])
		if app.game.pending.has(o.id): app.game.advance(maxf(0.0,app.game.pending[o.id].displayAt-app.game.seconds))
		if screen=="long-dialogue": o.dialogue.text="I’d like something bright, but not too sweet. Keep the citrus gentle, please.\nThis extra authored capture line checks paging and ReallyLongUnbrokenWordsThatNeedMeasuredWrappingWithoutClipping."
		return true
	if screen=="shaker":
		# Capture: Daiquiri glass on the bench, P1 holding a filled shaker part-way through shaking.
		o.drink="daiquiri"; app.game.update_recipe(o); o.prepStep=1
		for step in [["glass","interact"],["ice","pickup"],["slot-1","interact"],[app.game.SHAKER_HOME,"interact"]]:
			app.game.players[0].position=app.game.map.by_id(step[0]).point
			app.game.resolve([{"playerId":1,"action":step[1]}])
		for _step in 12:
			var missing=app.game.shaker_remaining(o,app.game.shaker_item())
			if o.prepStep!=3 or missing.is_empty(): break
			app.capture_add(1,missing.keys()[0])
		for i in range(5): app.game.resolve([{"playerId":1,"action":"pass"}])
		app.game.players[0].position=app.game.map.by_id("slot-2").point
		return true
	return false

func stage_cup_capture(app,screen: String,o: Dictionary) -> bool:
	if screen in ["cup-recommend-half","cup-book"]:
		# Pilot recommend, Gin & Tonic order, iced glass with gin only (the spec mock).
		o.drink="gin"; app.game.update_recipe(o); o.prepStep=1
		app.capture_step(1,"glass","interact"); app.capture_step(1,"ice","pickup")
		app.capture_add(1,"gin")
		if screen=="cup-book":
			app.turn_recipe_page(app.game.unlocked_drinks().find("gin"))
			if app.recipe_book_tween: app.recipe_book_tween.kill()
			app.recipe_book_turn=1.0
		return true
	if screen in ["cup-standard","cup-standard-finished"]:
		# Standard: one press at Ingredients measures the whole Gin & Tonic.
		o.drink="gin"; app.game.update_recipe(o); o.prepStep=1
		for target in ["glass","ice","materials"]: app.capture_step(1,target,"interact",{"recipe":"gin"})
		if screen=="cup-standard-finished":
			app.capture_step(1,"slot-1","pickup")
			for bench_step in range(3): app.capture_step(1,"slot-1","interact")
			app.capture_step(1,"slot-1","pickup")
		return true
	return false
