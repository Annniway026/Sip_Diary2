extends SceneTree
const Main=preload("res://scenes/main.tscn")
const Game=preload("res://scripts/game.gd")
const HeldCupUI=preload("res://tests/held_cup_ui.gd")
const RoomArt=preload("res://scripts/room_art.gd")
var app
var failures=0
var checks=0

func check(ok: bool,label: String):
	checks+=1
	if not ok: failures+=1; printerr("FAIL: UI ",label)

func _initialize(): run.call_deferred()

func key(code: int,down: bool,location: int=0):
	var event=InputEventKey.new()
	event.physical_keycode=code; event.pressed=down; event.location=location
	Input.parse_input_event(event)
	await process_frame

func tick(): app._physics_process(0.05)

func finish_tutorial():
	for drink in app.game.new_drinks():
		app.do_command({"type":"tutorial-next"})

func redraw():
	app.queue_redraw()
	await process_frame
	await process_frame

func tap(code: int):
	await key(code,true)
	await key(code,false)

func labelled_buttons(fragment: String) -> Array:
	return app.buttons.filter(func(b):return fragment.to_lower() in b.get("label","").to_lower())

func check_visible_patience(label: String):
	var feedback=app.guest_feedback()
	var complete=feedback.size()==app.game.queue.size() and feedback.size()==3
	var visible=true
	for order in app.game.queue:
		var matches=feedback.filter(func(f):return f.orderId==order.id)
		if matches.size()!=1:
			complete=false
			continue
		var item=matches[0]
		var expected=app.game.patience(order)
		complete=complete and is_equal_approx(item.fraction,expected.fraction) and is_equal_approx(item.remaining,expected.seconds) and item.label!="" and not item.label.contains("#")
		visible=visible and Rect2(0,44,960,450).encloses(item.rect)
		# A talking guest's marker sits in its own card's header (drawn after the card); never under another card.
		for card in app.floating_dialogues():
			if card.order.id==order.id: visible=visible and item.inCard and card.rect.encloses(item.rect)
			else: visible=visible and not item.rect.intersects(card.rect)
		if not item.inCard:
			var head=app.world(app.guest_point(order))+Vector2(158,0)
			if item.aboveCard>0:
				# Covered by another player's card: rests just above that card's top edge.
				var cover=app.floating_dialogues().filter(func(c): return c.player==item.aboveCard)
				visible=visible and cover.size()==1 and is_equal_approx(item.rect.end.y,cover[0].rect.position.y-2)
			else: visible=visible and item.rect.end.y<=head.y-35 and absf(item.rect.get_center().x-head.x)<1
		for b in app.buttons: visible=visible and not item.rect.intersects(b.rect)
		for other in feedback:
			if other.orderId!=item.orderId: visible=visible and not item.rect.intersects(other.rect)
	check(complete,"%s: each waiting guest exposes authoritative patience, with no guest number" % label)
	check(visible,"%s: each patience bar sits above its own guest's head (or in that guest's card header) and stays clear of other cards and controls" % label)

func check_typography():
	var body_font=app.font.base_font if app.font is FontVariation else app.font
	check(body_font.resource_path.ends_with("sipdiary/fonts/noto-sans-sc.ttf") and app.font.has_char(97),"SipDiary1 sans-serif font includes real lowercase glyphs")
	var thin=FontVariation.new()
	thin.base_font=body_font
	thin.variation_opentype={0x77676874:100.0}
	check(app.font.get_string_size("Hello World",HORIZONTAL_ALIGNMENT_LEFT,-1,20).x>thin.get_string_size("Hello World",HORIZONTAL_ALIGNMENT_LEFT,-1,20).x,"body text applies regular weight instead of the font's thin default")
	var exact="I prefer Gin & Tonic. Do you have something milder?"
	check(app.display_text(exact)==exact,"dialogue retains natural authored case and punctuation")
	check(app.font.get_string_size("iii",HORIZONTAL_ALIGNMENT_LEFT,-1,12).x<app.font.get_string_size("WWW",HORIZONTAL_ALIGNMENT_LEFT,-1,12).x,"interface uses proportional lowercase typography")
	var original="A crisp taste. "+"Wide words WWW and narrow words iii. ".repeat(10)+"Unbroken".repeat(30)
	var pages=app.dialogue_text_pages(original)
	var fits=pages.size()>1
	var reconstructed=""
	for page in pages:
		var lines=page.split("\n",false)
		fits=fits and lines.size()<=3
		for line in lines:
			fits=fits and app.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x<=280.1
			reconstructed+=line.replace(" ","")
	check(fits and reconstructed==original.replace(" ",""),"small dialogue pages preserve every character and fit measured text width, including long tokens")
	var exact_lines=app.wrap_lines("First line\nSecond line",280,12)
	check(exact_lines==["First line","Second line"],"explicit dialogue line breaks remain readable")
	await redraw()
	var natural_labels=app.buttons.filter(func(b):return b.label.to_lower()=="open the doors" and b.label!=b.label.to_upper())
	check(natural_labels.size()==1,"primary setup action uses natural sentence case")
func check_compact_setup():
	await redraw()
	check(app.buttons.size()==5 and labelled_buttons("OPEN THE DOORS").size()==1 and labelled_buttons("First shift tutorial").size()==1,"setup presents controllers, settings, tutorial and one start action")
	await tap(KEY_DOWN); await tap(KEY_DOWN); await tap(KEY_ENTER)
	await redraw()
	check(app.setup_settings and labelled_buttons("GUESTS").size()==1 and labelled_buttons("WEEK").size()==1,"keyboard settings reveal guest mode and week length")
	await tap(KEY_UP); await tap(KEY_UP)
	var original_days=app.days
	await tap(KEY_LEFT)
	check(app.days==posmod(original_days-2,7)+1,"expanded settings retain keyboard day selection")
	await tap(KEY_RIGHT)
	check(app.days==original_days,"week length edit is reversible")
	await tap(KEY_DOWN); await tap(KEY_DOWN); await tap(KEY_ENTER)
	await redraw()
	check(not app.setup_settings and app.buttons.size()==5,"closing settings restores the compact setup")
	await tap(KEY_DOWN); await tap(KEY_ENTER)
	check(app.started and app.game.phase=="tutorial","compact setup starts through its core keyboard action")
	app.reset_game()

func check_beginner_tutorial():
	await redraw()
	await tap(KEY_UP); await tap(KEY_ENTER)
	await redraw()
	check(app.game!=null and app.game.practice_shift and labelled_buttons("Skip tutorial").size()==1,"keyboard opens an optional practice shift from setup")
	var practice=app.game
	var order=practice.orders[0]
	var initial_clock=practice.seconds
	practice.advance(150.0)
	check(practice.seconds==initial_clock and practice.queue.size()==1 and order.targetDrink=="water" and practice.items.is_empty() and app.guest_feedback().is_empty(),"practice has one scripted guest, no clock deadline and no shaker")
	practice_action(practice,"glass","interact")
	check(practice.held_by(1).is_empty(),"practice refuses spare glasses before accepting the order")
	practice_action(practice,"pos","interact")
	check(practice.pos_owner==0 and practice.records.back().type=="interaction_missed" and practice.records.back().get("reason","")=="pos_unavailable_in_practice" and not "POS" in app.context_hint(0),"practice refuses the POS terminal and does not offer it")
	var seat=order.seatId
	practice_action(practice,seat,"interact")
	check(app.beginner_tutorial.lesson(practice)[0]=="Take the order","greeting advances the tutorial from actual game state")
	practice_action(practice,seat,"interact")
	# QA S1: the WATER tap turns the order glass into courtesy water, which cannot be served here.
	practice_action(practice,"glass","interact")
	practice_action(practice,"tap","interact")
	check(practice.held_by(1).get("kind","")=="courtesy" and app.beginner_tutorial.lesson(practice)[0]=="Empty the glass" and app.beginner_tutorial.lesson(practice)[2]=="sink","tap water in the order glass sends the bartender to the sink")
	practice.players[0].position=practice.map.by_id("tap").point
	check(app.context_hint(0)=="Pour this out at the Sink","the status bar agrees with the tutorial about tap water")
	practice_action(practice,"glass","interact")
	check(practice.records.back().get("reason","")=="fill_at_water_tap" and practice.held_by(1).get("kind","")=="courtesy","Glasses refuses a bartender who still holds tap water")
	practice_action(practice,seat,"interact")
	check(practice.records.back().type=="interaction_missed" and practice.payments.is_empty() and not app.beginner_tutorial.complete(practice),"tap water cannot be served to finish the tutorial")
	practice_action(practice,"sink","interact")
	check(practice.held_by(1).is_empty() and app.beginner_tutorial.lesson(practice)[0]=="Get a glass","pouring tap water out returns to the glass step")
	practice_action(practice,"glass","interact")
	practice_action(practice,seat,"interact")
	check(not app.beginner_tutorial.complete(practice) and app.beginner_tutorial.lesson(practice)[0]=="Add ice","an unfinished glass cannot complete the tutorial")
	practice_action(practice,"ice","add")
	practice_action(practice,"cabinet","interact")
	check(app.beginner_tutorial.lesson(practice)[0]=="Add Soda Water","opening the cabinet reveals ingredient guidance")
	for i in 5:
		practice.cabinet_cursor(practice.players[0],Vector2.RIGHT)
		practice.cabinet_cursor(practice.players[0],Vector2.ZERO)
	practice_action(practice,"cabinet","add")
	practice_action(practice,"cabinet","add")
	check(app.beginner_tutorial.lesson(practice)[0]=="Close the cabinet","overfilling inside the cabinet tells the bartender how to leave")
	practice_action(practice,"cabinet","interact")
	check(app.beginner_tutorial.lesson(practice)[0]=="Empty the glass","overfilled glass gives a recoverable next step")
	practice_action(practice,"sink","interact")
	practice_action(practice,"glass","interact")
	practice_action(practice,"ice","add")
	practice_action(practice,"cabinet","interact")
	practice_action(practice,"cabinet","add")
	practice_action(practice,"cabinet","interact")
	check(app.beginner_tutorial.lesson(practice)[0]=="Serve the drink","the actual recipe advances to serving")
	practice_action(practice,seat,"interact")
	await redraw()
	check(app.beginner_tutorial.complete(practice) and practice.payments.size()==1 and labelled_buttons("Open the doors").size()==1,"successful delivery unlocks the tutorial completion screen")
	await tap(KEY_ENTER)
	check(app.started and not app.game.practice_shift and app.game.phase=="tutorial" and app.game.payments.is_empty() and app.game.stock.soda==0,"completion opens a clean Pilot week")
	app.reset_game()

	app.pilot=false
	app.router.modes=["agent","agent"]
	await redraw()
	var click=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT; click.pressed=true
	click.position=labelled_buttons("First shift tutorial")[0].rect.get_center()
	app._input(click)
	await redraw()
	check(app.game.practice_shift and app.game.pilot and app.router.modes==["keyboard","agent"],"practice from all-Agent setup gives P1 a human control")
	labelled_buttons("Skip tutorial")[0].action.call()
	check(not app.game.practice_shift and app.game.phase=="planning" and app.router.modes==["agent","agent"],"skipping restores the selected Standard mode and controllers")
	app.reset_game()
	app.pilot=true
	app.router.modes=["keyboard","keyboard"]

func contrast(a: Color,b: Color) -> float:
	var l=[a.srgb_to_linear(),b.srgb_to_linear()].map(func(c): return 0.2126*c.r+0.7152*c.g+0.0722*c.b+0.05)
	return maxf(l[0],l[1])/minf(l[0],l[1])

func check_cup_header_contrast():
	# QA C1: worst WCAG ratio behind the player tag and the "back" flag (panel rows 5 to 13), from the real raster.
	for second in [false,true]:
		var image=Image.new()
		var loaded=image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="96" height="103">'+app.art.frame_inlay(second,false)+'</svg>',3.0)==OK
		var tag=99.0
		var flag=99.0
		if loaded:
			for y in range(18,40):
				tag=minf(tag,contrast(Color("fffdf1"),image.get_pixel(41,y)))
				flag=minf(flag,contrast(app.ROSE,image.get_pixel(120,y)))
		check(loaded and tag>=4.5 and flag>=4.5,"P%d cup tag and \"back\" flag keep 4.5:1 contrast (%.2f, %.2f)" % [2 if second else 1,tag,flag])

func practice_action(game,station: String,action: String):
	game.players[0].position=game.map.by_id(station).point
	game.resolve([{"playerId":1,"action":action}])

func check_floating_conversations():
	app.start_game()
	finish_tutorial()
	var g=app.game
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0.0); g.advance(18.0); g.advance(3.0)
	g.advance(15.0); g.advance(3.0)
	var first=g.queue[0]
	var second=g.queue[1]
	for i in range(2):
		var order=g.queue[i]
		g.players[i].position=g.map.by_id(order.seatId).point
		g.resolve([{"playerId":i+1,"action":"interact"}])
	await redraw()
	var cards=app.floating_dialogues()
	check(cards.size()==2 and app.conversation_for_player(0).id==first.id and app.conversation_for_player(1).id==second.id,"both players retain distinct floating conversations")
	if cards.size()==2:
		check(not cards[0].rect.intersects(cards[1].rect) and Rect2(0,44,960,462).encloses(cards[0].rect) and Rect2(0,44,960,462).encloses(cards[1].rect),"simultaneous floating cards fit the service viewport without overlap")
	check(labelled_buttons("ASK ABOUT TASTES").size()==2,"floating cards expose each player's legal choices")
	var compact=cards.size()==2
	var contained=true
	for card in cards:
		compact=compact and card.rect.size.x<=320 and card.rect.size.y<=145 and card.rect.get_area()<340*206*0.65
		var has_choice=false
		for b in app.buttons:
			if (card.player==1 and ("[F]" in b.label or "[G]" in b.label)) or (card.player==2 and ("[K]" in b.label or "[L]" in b.label)):
				has_choice=true
				contained=contained and card.rect.encloses(b.rect)
		contained=contained and has_choice
	check(compact,"dialogue boxes materially shrink while retaining two simultaneous exchanges")
	check(contained,"each compact dialogue retains its own visible keyed choice controls")
	check_visible_patience("two conversations and a third ungreeted guest")
	var view=app.compact_dialogue(first)
	check(view.text==first.dialogue.text and view.choices.size()==2 and not view.pending,"compact dialogue uses current engine reply and legal choices without duplicate transcript content")
	var original_pages=app.dialogue_pages.duplicate()
	await tap(KEY_T)
	check(app.dialogue_pages[0]==original_pages[0]+1 and app.dialogue_pages[1]==original_pages[1],"P1 dialogue paging leaves the partner's page unchanged")
	var second_before=JSON.stringify(second.conversation)
	app.click_choice(1,first.id,first.conversation.revision+99,1); tick()
	check(first.conversation.turns==0 and not first.get("customerReplyPending",false) and JSON.stringify(second.conversation)==second_before,"stale floating choice is rejected without altering either conversation")
	tick() # Release the queued input edge before the next physical choice press.
	# Drive the pressed choice edge through one shared simulation frame.
	await key(KEY_F,true); tick(); await key(KEY_F,false)
	await redraw()
	check(first.get("customerReplyPending",false) and labelled_buttons("ASK ABOUT TASTES").size()==1,"pending reply hides only its owner's choices")
	check(app.compact_dialogue(first).pending and app.compact_dialogue(first).choices.is_empty(),"compact pending view never offers an unavailable reply")
	app.click_choice(1,first.id,first.conversation.revision,2); tick()
	check(first.conversation.turns==0 and JSON.stringify(second.conversation)==second_before,"extra choice while pending cannot replace the committed request or affect the partner")
	var queued_before=app.queued_choices.duplicate(true)
	app.diary=true
	await redraw()
	check(labelled_buttons("ASK ABOUT TASTES").is_empty() and app.queued_choices==queued_before,"shared diary suppresses underlying floating choice buttons")
	app.diary=false
	g.players[1].position=g.map.pos.point
	g.resolve([{"playerId":2,"action":"interact"}])
	await redraw()
	check(g.pos_owner==2 and labelled_buttons("ASK ABOUT TASTES").is_empty(),"POS suppresses underlying floating choice buttons")
	g.command({"type":"pos-close"},2)
	app.toggle_pause()
	await redraw()
	check(labelled_buttons("ASK ABOUT TASTES").is_empty(),"pause suppresses underlying floating choice buttons")
	app.toggle_pause()
	g.advance(2.0)
	await redraw()
	check(first.conversation.turns==1 and first.conversation.transcript[0].playerText!="" and first.dialogue.text!="","committed floating exchange retains engine-authored player and customer lines")
	g.advance(100.0-g.seconds)
	await redraw()
	check(g.patience(first).fraction<=0.2,"patience visibility fixture reaches an urgent first guest")
	check_visible_patience("urgent guest during floating dialogue")
	app.reset_game()

func check_departed_reply_notice(mock_agent: bool,tie: bool):
	app.reset_game()
	app.start_game()
	finish_tutorial()
	var g=app.game
	g.comparison.delaySamplesMs=[5]
	# Exercise the native scene without attaching a real provider.
	if mock_agent:
		for connection in g.customer_request.get_connections():
			g.customer_request.disconnect(connection.callable)
		g.customer_mode="agent"
		g.provider_available=true
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0.0); g.advance(18.0)
	g.advance((119.995 if tie else 119.99)-g.seconds)
	var order=g.queue[0]
	g.players[0].position=g.map.by_id(order.seatId).point
	g.resolve([{"playerId":1,"action":"interact"}])
	g.resolve([{"playerId":1,"action":"choose","choice":1,"choiceOrderId":order.id,"choiceRevision":0}])
	var task=g.pending.get(order.id,{})
	var expected=task.get("fallback",{}).get("text","")
	if mock_agent and task.has("request"):
		var request=task.request
		expected="I prefer a crisp, refreshing flavor."
		var reply={"request_id":request.request_id,"customer_id":request.customer_id,"encounter_id":request.encounter_id,"state_version":request.state_version,"response_id":"explain_preference","referenced_event_ids":[],"dialogue":expected}
		g.receive_reply(order.id,{"reply":reply},request.request_id)
	app._physics_process(1.0/60.0)
	await process_frame
	await process_frame
	var condition="mock agent" if mock_agent else "scripted"
	if tie:
		check(app.departed_reply_notices.is_empty() and order.conversation.turns==0 and order.departureReason=="closing","%s closing tie yields no reply in the scene" % condition)
	else:
		var notices=app.departed_reply_notices
		check(g.phase=="settlement" and not order in g.queue and order.prepStep==0 and order.conversation.turns==1 and expected!="" and notices.size()==1 and notices[0].orderId==order.id and notices[0].line==expected,"%s committed reply remains visible after same-frame closing" % condition)
		for i in range(61): tick()
		await process_frame
		await process_frame
		check(app.departed_reply_notices.is_empty(),"%s closing reply notice expires without changing gameplay" % condition)

func check_guess_ui():
	app.reset_game(); app.ordering="guess"; app.start_game(); tick()
	finish_tutorial()
	var g=app.game
	check(g.guessing(),"Pilot starts in guess-the-drink ordering")
	for k in g.stock: g.stock[k]=5
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0); g.advance(4)
	var o=g.queue[0]
	o.targetDrink="water"; o.drink="water"; g.update_recipe(o)
	g.players[0].position=g.map.by_id(o.seatId).point
	tick(); await key(KEY_E,true); tick(); await key(KEY_E,false); tick()
	check(o.has("talk") and o.clues.size()==1,"real keyboard E greets and the guest gives a clue")
	await redraw()
	check(labelled_buttons("GOT IT").size()==1 and labelled_buttons("TELL ME MORE").size()==1,"dialogue card offers Got it and Tell me more")
	check(o.directness==3 or not app.compact_dialogue(o).text.contains(g.MENU[o.targetDrink].name),"dialogue card never names the hidden drink")
	await key(KEY_R,true); tick(); await key(KEY_R,false); tick()
	check(o.asks==1 and o.clues.size()==2,"real keyboard R asks for one more clue")
	await key(KEY_R,true); tick(); await key(KEY_R,false); tick()
	await redraw()
	check(o.asks==2 and o.clues.back().type=="name" and labelled_buttons("GOT IT").size()==1 and labelled_buttons("TELL ME MORE").is_empty(),"the scene hides Ask as soon as the drink is named, even below the cap")
	var budget=o.patienceBudget
	await key(KEY_R,true); tick(); await key(KEY_R,false); tick()
	check(o.asks==2 and o.patienceBudget==budget,"real keyboard R cannot spend patience after a name clue")
	await key(KEY_E,true); tick(); await key(KEY_E,false); tick()
	check(o.prepStep==1,"real keyboard E takes the order")
	g.players[1].position=g.map.pos.point
	g.resolve([{"playerId":2,"action":"interact"}])
	await redraw()
	check(g.pos_owner==2 and labelled_buttons("Close POS").size()==1,"POS opens with its service controls")
	check(app.draw_order.has("patience") and app.draw_order.find("patience")<app.draw_order.find("pos"),"the open POS is drawn over the guests' wait markers, so they cannot hide stock counts")
	g.command({"type":"pos-close"},2)
	await redraw()
	var book_buttons=labelled_buttons("Recipe book")
	check(book_buttons.size()==1 and book_buttons[0].rect.position.x>900,"recipe book has its own top-right button with the POS closed")
	if book_buttons.is_empty(): return
	book_buttons[0].action.call()
	await redraw()
	check(app.recipe_book_page==0 and labelled_buttons("Previous").is_empty() and labelled_buttons("Next").size()==1,"book opens on the first unlocked recipe")
	await tap(KEY_PAGEUP)
	check(app.recipe_book_page==0,"turning before the first recipe is refused")
	await tap(KEY_PAGEDOWN)
	await redraw()
	check(app.recipe_book_page==1 and labelled_buttons("Next").is_empty(),"Day 1 stops after its second unlocked recipe")
	await tap(KEY_PAGEDOWN)
	check(app.recipe_book_page==1,"turning to a locked recipe is refused")
	await tap(KEY_ESCAPE)
	check(app.recipe_book_page==-1 and not app.paused,"Esc closes the recipe book before pausing")
	check(app.recipe_book_steps("daiquiri").any(func(step):return "Shake %d times" % g.SHAKES_REQUIRED in step) and app.recipe_book_steps("gin").any(func(step):return "directly to the iced glass" in step),"recipes distinguish shaking and pouring from building in the glass")

func check_guess_pending_ui():
	# T20 LD-06/LD-07 in the real scene. The scene's provider is disconnected first, so a fake
	# sink receives the request and nothing is ever sent over the network.
	app.reset_game(); app.ordering="guess"; app.start_game(); tick()
	finish_tutorial()
	var g=app.game
	for connection in g.customer_request.get_connections(): g.customer_request.disconnect(connection.callable)
	var sent=[]
	g.customer_request.connect(func(r): sent.append(r))
	g.customer_mode="agent"; g.provider_available=true
	for k in g.stock: g.stock[k]=5
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0); g.advance(4)
	var o=g.queue[0]
	o.targetDrink="gin"; o.drink="gin"; g.update_recipe(o)
	g.profiles[o.customerId].conversation.directness=2
	g.players[0].position=g.map.by_id(o.seatId).point
	tick(); await key(KEY_E,true); tick(); await key(KEY_E,false)
	await redraw()
	check(sent.size()==1 and o.customerReplyPending and app.compact_dialogue(o).pending and app.compact_dialogue(o).text=="…","T20 LD-06 the scene shows the pending bubble while the model reply is outstanding")
	check(labelled_buttons("Got it (interrupt").size()==1 and labelled_buttons("TELL ME MORE").is_empty() and labelled_buttons("Guest is speaking").is_empty(),"T20 LD-06 pending card offers E as an interruption; the ask is a disabled 'Guest is speaking' label")
	if sent.is_empty(): return
	var request=sent[0]
	var clue_id=request.body.options[0].clueId
	var line="Something %s, if you please." % request.body.options[0].keyword
	g.receive_reply(o.id,{"reply":{"request_id":request.request_id,"clueId":clue_id,"line":line}},request.request_id)
	tick()
	await redraw()
	check(not o.customerReplyPending and app.compact_dialogue(o).text==line and app.clue_chips(o)=="["+g.clue_keyword(o.clues[0])+"]" and o.clues[0].source=="model","T20 LD-07 the model line is shown with the engine chip")
	check(labelled_buttons("TELL ME MORE").size()==1 and labelled_buttons("interrupt").is_empty(),"T20 LD-06 the normal choices return once the line lands")
	g.guess_trace(o,{"turnKind":"reaction","outcome":"exact","source":"model","reason":null,"line":"Lovely, just right."})
	tick()
	check(app.departed_reply_notices.any(func(n): return n.orderId==o.id and n.line=="Lovely, just right."),"T20 LD-06 a resolved reaction line appears as a notice")
	g.guess_trace(o,{"turnKind":"reaction","outcome":"exact","source":"template","reason":"stale","line":"Old line."})
	tick()
	check(not app.departed_reply_notices.any(func(n): return n.line=="Old line."),"T20 LD-06 a stale reaction is never shown")
	for connection in g.customer_request.get_connections(): g.customer_request.disconnect(connection.callable)

func end_shift_scene():
	var g=app.game
	g.players[1].position=g.map.pos.point
	g.resolve([{"playerId":2,"action":"interact"}]); g.command({"type":"end-shift"},2)
	app.phase_changed()

func check_guess_settlement_ui():
	# T20 LD-13 / LD-14 in the real scene.
	app.reset_game(); app.ordering="guess"; app.start_game(); tick()
	finish_tutorial()
	var g=app.game
	for k in g.stock: g.stock[k]=5
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0); g.advance(40)
	var o=g.queue[0]
	# LD-13: a model close line is shown as-is, with no target chip, during service.
	app.show_guess_reaction({"orderId":o.id,"turnKind":"reaction","outcome":"close","source":"model","line":"Nice, though not quite it."})
	check(app.departed_reply_notices.back().line=="Nice, though not quite it.","T20 LD-13 a model close reaction gets no target chip")
	var wanted=g.queue.map(func(q): return String(g.MENU[q.targetDrink].name))
	await redraw()
	var during=JSON.stringify(app.buttons.map(func(b): return b.label))+JSON.stringify(app.departed_reply_notices)+JSON.stringify(g.public_diary())+app.agent_connection_status()
	for q in g.queue: during+=app.compact_dialogue(q).text+app.clue_chips(q)
	check(wanted.all(func(name): return not during.contains(name)) and g.queue.all(func(q): return not q.targetRevealed),"T20 LD-13 no target name in cards, chips, notices, buttons or Diary during service")
	end_shift_scene()
	await redraw()
	var lay=app.summary_layout()
	var card=Rect2(100,72,760,414)
	var win: Rect2=lay.window
	check(g.phase=="settlement" and lay.rows==3 and lay.visible>=3 and lay.maxFirst==0,"T20 LD-14 Day 1 with 3 guests: all rows visible without scrolling")
	check(card.encloses(win) and card.encloses(lay.totals) and card.encloses(lay.button) and Rect2(0,0,960,540).encloses(card),"T20 LD-14 window, totals and button sit inside the receipt card at 960x540")
	check(not win.intersects(lay.totals) and not win.intersects(lay.button) and not lay.totals.intersects(lay.button),"T20 LD-14 window, totals and button do not overlap")
	var next=labelled_buttons("E / Enter / next day")
	check(next.size()==1 and next[0].rect==lay.button,"T20 LD-14 the next-day button keeps its place and action")
	check(g.receipts.back().guests.all(func(r): return r.wanted in wanted),"T20 LD-14 the list shows what each guest wanted only after settlement")
	# The week list: 7 days of rows (engine rows reused as a display fixture), grouped by day.
	var day_rows=g.receipts.back().guests
	var base=g.receipts.back()
	g.receipts.clear()
	for d in range(1,8):
		var copy=base.duplicate(true); copy.day=d
		g.receipts.append(copy)
	g.phase="result"; g.result="Successful week"; app.phase_changed()
	await redraw()
	lay=app.summary_layout()
	check(lay.rows==7*(day_rows.size()+1) and app.summary_rows()[0].get("header","")=="Day 1" and lay.maxFirst==lay.rows-lay.visible,"T20 LD-14 the week result lists every guest under Day N headers")
	var state=JSON.stringify([g.phase,g.day,g.cash,g.ledger,g.receipts,g.orders.size(),g.payments.size()])
	var records=g.records.size()
	for i in range(lay.rows+3):
		var wheel=InputEventMouseButton.new(); wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN; wheel.pressed=true
		app._input(wheel)
	await redraw()
	check(app.summary_scroll==lay.maxFirst and app.summary_layout().button==lay.button and app.summary_layout().totals==lay.totals,"T20 LD-14 the mouse wheel scrolls to the last row; totals and button stay fixed")
	check(state==JSON.stringify([g.phase,g.day,g.cash,g.ledger,g.receipts,g.orders.size(),g.payments.size()]) and g.records.size()==records,"T20 LD-14 scrolling changes no game state")
	# The screen change requires released controls first (clear_controls), so send one neutral frame.
	tick(); tick()
	await key(KEY_W,true); tick(); await key(KEY_W,false); tick()
	check(app.summary_scroll==lay.maxFirst-1,"T20 LD-14 P1 W scrolls up one row")
	await key(KEY_S,true); tick(); await key(KEY_S,false); tick()
	check(app.summary_scroll==lay.maxFirst,"T20 LD-14 P1 S scrolls down one row and stops at the end")
	await key(KEY_UP,true); tick(); await key(KEY_UP,false); tick()
	check(app.summary_scroll==lay.maxFirst-1,"T20 LD-14 P2 Up scrolls")
	check(labelled_buttons("Back to setup").size()==1 and labelled_buttons("Back to setup")[0].rect==lay.button,"T20 LD-14 the week result keeps its button")
	# Refused: no list in Standard or recommendation ordering.
	for mode in ["standard","recommend"]:
		app.reset_game(); app.pilot=mode!="standard"; app.ordering="recommend"; app.start_game(); tick()
		finish_tutorial()
		app.game.command({"type":"ready"},1); app.game.command({"type":"ready"},2); app.game.advance(0)
		end_shift_scene()
		await redraw()
		check(app.summary_rows().is_empty() and labelled_buttons("E / Enter / next day").size()==1,"T20 LD-14 %s keeps today's receipt without the list" % mode)
	app.pilot=true; app.ordering="guess"

func check_pos_keyboard_approach():
	app.reset_game()
	app.start_game()
	finish_tutorial()
	app.do_command({"type":"ready"},1)
	app.do_command({"type":"ready"},2)
	var g=app.game
	var terminal: Rect2=g.map.pos.rect
	g.players[0].position=g.map.by_id("seat-9").point+Vector2(13,19)
	tick()
	await key(KEY_E,true); tick(); await key(KEY_E,false); tick()
	check(g.pos_owner==0 and not g.map.nearby_seat(g.players[0].position).is_empty(),"the adjacent bar seat keeps E when its range overlaps the POS")
	g.players[0].position=terminal.position+Vector2(-100,6)
	tick()
	await key(KEY_E,true); tick(); await key(KEY_E,false); tick()
	check(g.pos_owner==0,"P1 cannot open the POS from across the aisle")
	await key(KEY_D,true)
	for i in range(12): tick()
	await key(KEY_D,false); tick()
	check(g.players[0].position.x>=terminal.position.x-22 and g.players[0].position.y==terminal.position.y+6,"P1 can walk up to the upper left edge of the POS")
	await key(KEY_E,true); tick(); await key(KEY_E,false); tick()
	await redraw()
	check(g.pos_owner==1 and labelled_buttons("Close POS").size()==1,"P1 opens the POS with E from beside the visible terminal")
	await tap(KEY_ESCAPE)
	g.players[1].position=Vector2(terminal.end.x+22,terminal.get_center().y)
	tick()
	await key(KEY_ENTER,true); tick(); await key(KEY_ENTER,false); tick()
	check(g.pos_owner==2,"P2 can open the POS with Enter from the other side of the terminal")

func check_table_layout():
	# T21 (design/INGREDIENT-LAYOUT-SPEC.md v3): drawn positions follow the rule-space layout.
	app.reset_game()
	app.pilot=true
	app.prepare_capture("tables")
	var g=app.game
	var map=g.map
	var tables=g.seats.filter(func(t):return t.kind=="table")
	check(tables.all(func(t):return t.state=="Occupied") and g.queue.size()==3 and g.queue.all(func(o):return g.seconds>=o.seatedAt),"L-11 capture staging seats a guest at each of the three tables")
	var markers=app.guest_feedback()
	var clear=markers.size()==3
	for t in tables:
		var at=app.world(map.by_id(t.id).customer)+Vector2(158,0)
		var own=markers.filter(func(m): return m.orderId==t.orderId)
		# The patience pill replaces the old "#NN" tag above the head, below the status header and agent line.
		clear=clear and own.size()==1 and own[0].rect.position.y>=80 and own[0].rect.end.y<=at.y-35
	check(clear,"L-11 rev. every table guest's patience bar sits above its head, below the header (screen y>=80)")
	var prep_top=app.screen_rect(map.PREP_TOP)
	var inside=true
	var tags_clear=true
	for cell in map.shelves:
		var icon=app.shelf_icon_rect(cell)
		inside=inside and prep_top.encloses(icon)
		for label in ["Coffee beans",g.ingredient_name(cell.ingredient)]:
			tags_clear=tags_clear and not app.shelf_label_rect(cell,label).intersects(icon)
	check(inside,"L-09 every drawn prep icon lies inside the drawn prep table top")
	check(tags_clear,"L-09 a prep spot's name tag never covers that spot's icon")
	for i in range(3):
		var guest=app.world(map.by_id(tables[i].id).customer)
		var chair=map.by_id("chair-%d-left" % (3+i)).rect
		check(Rect2(app.world(chair.position),chair.size*0.5).has_point(guest),"L-12 the drawn guest stands on the drawn left chair / table %d" % (i+1))
	await redraw()
	check(app.game==g and tables.all(func(t):return t.state=="Occupied"),"occupied-tables screen draws without changing seats")

func check_reach_tags():
	# Student decision, December 16, 2026: fixture names (Bar 1, Glasses, Ice, slot numbers...) show only in reach.
	app.reset_game(); app.pilot=true; app.start_game(); tick()
	finish_tutorial()
	var g=app.game
	var map=g.map
	for p in g.players: p.position=Vector2(560,420)
	check(app.reach_tags(0).is_empty() and app.reach_tags(1).is_empty(),"reach tags refused: no fixture name shows while both players stand out of reach")
	g.players[0].position=map.by_id("glass").point
	var tags=app.reach_tags(0).map(func(t): return t.label)
	check(tags==["Glasses"],"reach tags: P1 at the glasses sees only 'Glasses' (got %s)" % [tags])
	var bar=map.by_id("seat-1")
	g.players[1].position=bar.point
	var p2=app.reach_tags(1).map(func(t): return t.id)
	check(p2.has("seat-1") and app.reach_tags(1).all(func(t): return not t.label.contains("#")),"reach tags: P2 at Bar 1 sees the seat's name")
	var room_tags=0
	for fixture in map.colliders:
		if fixture.id in ["glass","ice","sink","tap","pos"] or fixture.id.begins_with("seat-") or fixture.id.begins_with("slot-"): room_tags+=1
	check(room_tags>0 and not app.reach_tags(0).any(func(t): return t.id=="ice" or t.id.begins_with("seat-")),"reach tags: a fixture out of P1's reach shows no name")

func check_standard_display_bottles():
	# Standard keeps no cabinet (L-10) but its furniture shows the twelve back-bar bottles as decoration.
	app.reset_game(); app.pilot=false; app.start_game(); tick()
	var map=app.game.map
	var shown=RoomArt.display_bottles(map)
	var cabinet=app.screen_rect(map.CABINET_RECT)
	var inside=true
	for cell in shown: inside=inside and cabinet.encloses(app.screen_rect(cell.rect)) and app.screen_rect(cell.rect).encloses(app.screen_rect(cell.icon))
	check(shown.size()==12 and shown.map(func(c): return c.ingredient)==Array(map.BACK_BAR) and inside,"Standard display bottles: the twelve back-bar bottles, each inside its compartment of the cabinet furniture")
	# Refused: decoration never becomes an interaction.
	check(map.cabinet_cells().is_empty() and map.by_id("cabinet").is_empty() and not map.cabinet_reach(Vector2(228,596)) and not map.by_id("materials").is_empty(),"Standard display bottles: no cabinet cells, cabinet station or reach; the Ingredients station stays")
	# The decoration uses the Pilot cabinet's own cell positions.
	app.reset_game(); app.pilot=true; app.start_game(); tick()
	var pilot_cells=app.game.map.cabinet_cells()
	var same=pilot_cells.size()==shown.size()
	for i in range(mini(pilot_cells.size(),shown.size())):
		same=same and pilot_cells[i].ingredient==shown[i].ingredient and pilot_cells[i].rect==shown[i].rect and pilot_cells[i].icon==shown[i].icon
	check(same,"Standard display bottles sit where the Pilot cabinet draws the same bottles")

func check_cabinet_draw():
	# T21 v5 L-17/L-20: per-cell selection box, name tags above the cabinet, no pop-out, real icons.
	app.reset_game()
	app.pilot=true
	app.prepare_capture("cabinets")
	var g=app.game
	var map=g.map
	var p1=g.players[0]
	var p2=g.players[1]
	check(p1.cabinetOpen and p2.cabinetOpen and p1.cabinetCell==[0,1] and p2.cabinetCell==[1,3],"cabinets capture: both open, cursors on gin and coffee liqueur")
	var cabinet=app.screen_rect(map.CABINET_RECT)
	var icons_ok=true
	for cell in map.cabinet_cells():
		var drawn=app.screen_rect(cell.rect)
		icons_ok=icons_ok and cabinet.encloses(drawn) and drawn.encloses(app.shelf_icon_rect(cell))
	check(icons_ok,"L-20 every bottle icon is drawn inside its own cell inside the cabinet")
	var marks=[app.cabinet_marks(0),app.cabinet_marks(1)]
	check(marks[0].size()==1 and marks[1].size()==1 and marks[0][0].rect==app.screen_rect(map.cabinet_cell([0,1]).rect).grow(-1) and marks[1][0].rect==app.screen_rect(map.cabinet_cell([1,3]).rect).grow(-1),"L-17 each open cabinet outlines only its selected cell")
	check(not marks[0][0].rect.encloses(cabinet) and not marks[1][0].rect.encloses(cabinet),"L-17 refused: the whole cabinet is never outlined")
	var top=app.world(map.CABINET_RECT.position).y
	var tags_ok=true
	for i in range(2):
		var tag=app.cabinet_tag_rect(i,marks[i][0])
		tags_ok=tags_ok and tag.end.y<=top and tag.position.y>=top-24
		for cell in map.cabinet_cells(): tags_ok=tags_ok and not tag.intersects(app.shelf_icon_rect(cell))
	check(tags_ok and marks[0][0].label==g.ingredient_name("gin") and marks[1][0].label==g.ingredient_name("coffee_liqueur"),"L-17 name tags sit above the cabinet's top edge, name the bottle and cover no icon")
	var p2_hint="Stick / D-pad choose · X add · A close" if app.router.modes[1]=="gamepad" else "Arrows choose · Right Shift add · Enter close"
	check(app.cabinet_controls(1)==p2_hint and app.pilot_here_text(1).begins_with(" / "+g.ingredient_name("coffee_liqueur")+" / stock "),"L-17 P2 hint line shows the bottle, its stock and the P2 controls")
	# Same cell: P2's box sits 2 px inside P1's.
	for step in [Vector2.UP,Vector2.LEFT,Vector2.LEFT]:
		g.step([Game.neutral(),Game.neutral().merged({"move":step},true)],0); g.step([Game.neutral(),Game.neutral()],0)
	check(p2.cabinetCell==[0,1] and app.cabinet_marks(1)[0].rect==app.cabinet_marks(0)[0].rect.grow(-2),"L-17 both cursors on one cell: P2's outline is 2 px inside P1's")
	g.resolve([{"playerId":1,"action":"interact"}])
	var faint=app.cabinet_marks(0)
	check(not p1.cabinetOpen and faint.size()==1 and faint[0].alpha<1.0 and faint[0].label.ends_with("open") and faint[0].rect==app.screen_rect(map.cabinet_cell([0,1]).rect).grow(-1),"L-17 in reach but closed: only the start cell is outlined faintly with an open tag")
	# L-22: in reach with the cabinet closed, no R/add wording on either hint line.
	check(app.context_hint(0)=="E open cabinet" and app.pilot_here_text(0)==" / Liquor cabinet (%s open)" % ("A" if app.router.modes[0]=="gamepad" else "E"),"L-22 P1 closed at (228,596): 'Liquor cabinet (E open)' / 'E open cabinet'")
	var no_add=true
	for line in [app.context_hint(0),app.pilot_here_text(0)]:
		# R as a whole token (not the r in "Liquor"), plus Right Shift, pad X and any "add".
		var tokens=line.replace("("," ").replace(")"," ").replace("/"," ").replace(","," ").split(" ",false)
		no_add=no_add and not "R" in tokens and not line.contains("Right Shift") and not line.contains("Pad X") and not line.to_lower().contains("add")
	check(no_add,"L-22 refused: no R / Right Shift / pad X / add wording while the cabinet is in reach but closed")
	g.resolve([{"playerId":2,"action":"interact"}])
	check(not p2.cabinetOpen and app.context_hint(1)=="Enter open cabinet (Pad A)","L-22 P2 closed in reach: 'Enter open cabinet (Pad A)'")
	g.players[0].position=g.map.by_id("ing-lime").point
	check(app.context_hint(0)=="Stand at an ingredient / R add" and app.pilot_here_text(0).begins_with(" / "+g.ingredient_name("lime")+" / stock "),"L-22 the prep-spot hint is unchanged and still offers R add")
	g.players[0].position=g.map.by_id("ice").point
	check(app.cabinet_marks(0).is_empty(),"L-17 out of reach: no cabinet outline")
	# L-21: selection tags are drawn after everything in the room and never overlap each other.
	g.players[0].position=Vector2(138,596)
	g.resolve([{"playerId":1,"action":"interact"}])
	g.step([Game.neutral().merged({"move":Vector2.DOWN},true),Game.neutral()],0); g.step([Game.neutral(),Game.neutral()],0)
	check(p1.cabinetOpen and p1.cabinetCell==[1,1] and app.cabinet_marks(0)[0].label==g.ingredient_name("triple_sec"),"L-21 P1 under its own column 1 with the cursor on (1,1) Triple sec")
	await redraw()
	var order=app.draw_order
	var last=order.find("cabinet_tags")
	check(last>=0 and last==order.size()-1 and ["guests","players","shelf_labels","flash"].all(func(k):return order.find(k)>=0 and order.find(k)<last),"L-21 selection tags are drawn after guests, players, held items, prep tags and floating text")
	var t1=app.cabinet_tag_rect(0,app.cabinet_marks(0)[0])
	var marker=Rect2(app.world(p1.position)+Vector2(-11,-37),Vector2(24,12))
	check(t1.get_center().x==app.screen_rect(g.map.cabinet_cell([1,1]).rect).get_center().x and not t1.intersects(marker),"L-21 P1's tag is centred on column 1 and clear of P1's own marker")
	g.resolve([{"playerId":2,"action":"interact"}])
	for step in [Vector2.UP,Vector2.UP]:
		g.step([Game.neutral(),Game.neutral().merged({"move":step},true)],0); g.step([Game.neutral(),Game.neutral()],0)
	var t2=app.cabinet_tag_rect(1,app.cabinet_marks(1)[0])
	check(p2.cabinetOpen and p2.cabinetCell[1]==1 and not t1.intersects(t2) and t2.position.y==t1.position.y-t2.size.y,"L-21 both cursors on column 1: P2's tag moves up by its own height; the tags do not overlap")
	g.step([Game.neutral(),Game.neutral().merged({"move":Vector2.DOWN},true)],0); g.step([Game.neutral(),Game.neutral()],0)
	var t2b=app.cabinet_tag_rect(1,app.cabinet_marks(1)[0])
	check(p2.cabinetCell==[1,1] and not t1.intersects(t2b),"L-21 both cursors on the same cell: the tags still do not overlap")
	await redraw()
	check(app.game==g,"cabinet screen draws")

func run():
	app=Main.instantiate(); root.add_child(app)
	# Existing checks cover the recommendation flow behind P08/HPAIR; check_guess_ui covers T19.
	app.ordering="recommend"
	app.set_physics_process(false)
	await process_frame
	app.focused=true
	check(not app.started and app.font!=null,"native setup and interface font load")
	await check_typography()
	await check_compact_setup()
	await check_beginner_tutorial()
	check_cup_header_contrast()
	var audio=app.bar_audio
	check(audio.music.stream.loop and audio.music.stream.get_length()>0 and audio.effects.size()==15,"original recordings and ported cues load in native setup")
	await key(KEY_F6,true); await key(KEY_F6,false)
	check(not audio.music_enabled and audio.music.stream_paused and audio.effects_enabled,"F6 mutes only music")
	await key(KEY_F6,true); await key(KEY_F6,false)
	check(audio.music_enabled and not audio.music.stream_paused,"F6 restores looping music")
	app.start_game(); tick()
	check(app.game.phase=="tutorial" and app.game.new_drinks()==["water","gin"] and not app.router.blocked[0] and not app.router.blocked[1],"opening recipe card captures both input streams")
	await key(KEY_E,true); await key(KEY_ENTER,true); tick(); tick()
	check(app.game.phase=="tutorial" and app.game.tutorial_page==1,"simultaneous or held confirms advance only one recipe card")
	await key(KEY_E,false); await key(KEY_ENTER,false); tick()
	await key(KEY_ENTER,true); tick(); tick()
	check(app.game.phase=="planning" and app.game.ready.is_empty(),"second card opens planning without confirming purchases")
	await key(KEY_ENTER,false); tick()
	await key(KEY_S,true); await key(KEY_DOWN,true); tick()
	check(app.rows==[1,1],"two keyboard planning cursors move independently")
	await key(KEY_S,false); await key(KEY_DOWN,false); tick()
	await key(KEY_D,true); await key(KEY_RIGHT,true); tick()
	check(app.game.draft.soda==2,"both players can edit shared purchases")
	await key(KEY_D,false); await key(KEY_RIGHT,false); tick()
	app.quantity_edit={"ingredient":"tonic","text":"0","replace":true}
	await key(KEY_4,true); await key(KEY_4,false); await key(KEY_ENTER,true); await key(KEY_ENTER,false); tick()
	check(app.quantity_edit.is_empty() and app.game.draft.tonic==4,"typed quantity submits through authoritative budget checks")
	app.game.command({"type":"draft","ingredient":"gin","quantity":2})
	app.rows=[app.game.planning_ingredients().size()+1,app.game.planning_ingredients().size()+1]
	await key(KEY_E,true); tick()
	check(app.game.phase=="planning" and app.game.ready==[1],"P1 confirmation alone waits")
	await key(KEY_ENTER,true); tick()
	check(app.game.phase=="service","independent P2 confirmation opens bar")
	await key(KEY_E,false); await key(KEY_ENTER,false); tick()
	await key(KEY_D,true); await key(KEY_LEFT,true)
	var before=app.game.players[0].position
	tick()
	check(app.game.players[0].position.x>before.x and app.game.dual_seconds>0,"shared scene consumes simultaneous movement")
	var frame=app.game.frame
	app.toggle_pause(); tick()
	check(app.game.frame==frame,"pause freezes domain")
	app.toggle_pause(); tick()
	check(app.game.players[0].position.x==before.x+8,"held direction suppressed until release after resume")
	await key(KEY_D,false); await key(KEY_LEFT,false); tick()
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	frame=app.game.frame; tick()
	check(app.game.frame==frame,"focus loss freezes domain")
	check(audio.music.stream_paused,"focus loss suspends music")
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN); tick()
	check(not audio.music.stream_paused,"focus resumes enabled music")
	await key(KEY_K,true)
	check(app.router.sample(1).choice==1 and app.router.sample(0).choice==0,"laptop P2 dialogue alias is isolated")
	await key(KEY_K,false)
	await key(KEY_SHIFT,true,KEY_LOCATION_LEFT)
	check(not app.router.sample(1).pickup,"left Shift never drives P2 pickup")
	await key(KEY_SHIFT,false,KEY_LOCATION_LEFT)
	await key(KEY_SHIFT,true,KEY_LOCATION_RIGHT)
	check(app.router.sample(1).pickup,"right Shift drives P2 pickup")
	await key(KEY_SHIFT,false,KEY_LOCATION_RIGHT)
	var selection=app.router.ingredients.duplicate()
	for k in [KEY_O,KEY_I,KEY_C,KEY_V]: await key(k,true); await key(k,false)
	check(app.router.ingredients==selection and app.router.ingredient_choices.is_empty(),"Pilot has no ingredient selection keys (V/C, I/O)")
	var order=app.game.queue[0]
	order.drink="gin"; app.game.update_recipe(order); order.prepStep=1
	await key(KEY_C,true); await key(KEY_C,false)
	app.game.players[0].position=app.game.map.by_id("glass").point
	app.game.resolve([{"playerId":1,"action":"interact"}])
	app.game.resolve([{"playerId":1,"action":"interact"}])
	tick()
	check(order.prepStep==2 and audio.effects.glass.playing and not audio.effects.ice.playing,"taking a glass plays its cue while a rejected ice action stays silent")
	app.game.players[0].position=app.game.map.by_id("ice").point
	app.game.resolve([{"playerId":1,"action":"pickup"}])
	tick()
	check(order.prepStep==3 and audio.effects.ice.playing,"accepted ice action plays the original recording")
	await key(KEY_F7,true); await key(KEY_F7,false)
	check(not audio.effects_enabled and not audio.effects.ice.playing and audio.music_enabled and not audio.music.stream_paused,"F7 stops effects independently of music")
	# T21 v5: bottles come from the liquor cabinet (E open, directions choose, R add, E close).
	var cabinet_p=app.game.players[0]
	cabinet_p.position=app.game.map.by_id("cabinet").point
	tick(); await key(KEY_E,true); tick(); await key(KEY_E,false); tick()
	check(cabinet_p.cabinetOpen and app.game.held_by(1).consumed.is_empty(),"real keyboard E opens the liquor cabinet and adds nothing (T21 L-13)")
	var cabinet_spot=cabinet_p.position
	await key(KEY_D,true)
	for i in range(10): tick()
	await key(KEY_D,false); tick()
	check(cabinet_p.cabinetCell==[0,1] and cabinet_p.position==cabinet_spot,"holding real D moves the cursor one cell, to gin, and the player does not walk (L-15)")
	check(app.pilot_here_text(0)==" / %s / stock %d" % [app.game.ingredient_name("gin"),app.game.stock.gin] and app.cabinet_controls(0)=="WASD choose · R add · E close","P1 hint line shows the selected bottle, its stock and the cabinet controls (L-17)")
	tick(); await key(KEY_R,true); tick(); await key(KEY_R,false); tick()
	check(order.prepStep==3 and app.game.held_by(1).consumed.get("gin",0)==1 and cabinet_p.cabinetOpen,"real keyboard R adds the selected bottle; the cabinet stays open (L-16)")
	check(not audio.effects.measure.playing,"muted effects ignore a successful ingredient addition")
	app.toggle_pause(); tick(); tick()
	var paused_open=app.paused and cabinet_p.cabinetOpen
	app.toggle_pause()
	check(paused_open and not app.paused and cabinet_p.cabinetOpen and cabinet_p.cabinetCell==[0,1],"pause and resume through toggle_pause() keep the cabinet open (L-18)")
	tick(); await key(KEY_Q,true); tick(); await key(KEY_Q,false); tick()
	var misses=app.game.records.filter(func(e):return e.type=="interaction_missed" and e.playerId==1)
	check(not misses.is_empty() and misses.back().reason=="cabinet_open" and cabinet_p.cabinetOpen,"real keyboard Q while the cabinet is open is refused with cabinet_open (L-15)")
	tick(); await key(KEY_E,true); tick(); await key(KEY_E,false); tick()
	check(not cabinet_p.cabinetOpen,"real keyboard E closes the cabinet (L-15)")
	app.game.players[0].position=app.game.map.pos.point
	app.game.resolve([{"playerId":1,"action":"interact"}])
	await key(KEY_ESCAPE,true); await key(KEY_ESCAPE,false)
	check(app.game.pos_owner==0 and not app.paused,"Esc closes POS before global pause")
	await key(KEY_F7,true); await key(KEY_F7,false)
	tick()
	check(audio.effects_enabled and not audio.effects.measure.playing and not audio.effects.paper.playing,"unmuting before the next physics tick does not replay muted actions")
	await key(KEY_J,true); await key(KEY_J,false)
	check(app.diary,"shared diary can open without pausing")
	var active_frame=app.game.frame; tick()
	check(app.game.frame>active_frame,"diary leaves simulation active")
	check(app.dialogue_text_pages("A ".repeat(160)).size()>1,"long dialogue can be read in pages")
	app.diary=false
	app.game.resolve([{"playerId":1,"action":"interact"}])
	app.game.command({"type":"end-shift"},1)
	await redraw()
	check(app.buttons.size()==1 and labelled_buttons("NEXT DAY").size()==1,"daily settlement exposes only the core next-day action")
	await key(KEY_ENTER,true); tick(); await key(KEY_ENTER,false); tick()
	check(app.game.phase=="tutorial" and app.game.day==2 and app.game.new_drinks()==["daiquiri"] and "rum" in app.game.unlocked_ingredients() and "mint" in app.game.unlocked_ingredients() and app.game.unlocked_drinks()==["water","gin","daiquiri"],"settlement routes into the next day's card; drinks unlock by day while every ingredient stays unlocked (T21 L-19)")
	finish_tutorial()
	app.game.total_days=2
	app.game.command({"type":"ready"},1); app.game.command({"type":"ready"},2)
	app.game.resolve([{"playerId":1,"action":"interact"}])
	app.game.command({"type":"end-shift"},1)
	tick()
	check(audio.effects.receipt.playing and not audio.effects.thriving.playing,"short test completion uses the receipt cue")
	await redraw()
	check(app.buttons.size()==1 and labelled_buttons("BACK TO SETUP").size()==1,"weekly settlement exposes only the core return action")
	await key(KEY_ENTER,true); tick(); await key(KEY_ENTER,false)
	check(not app.started and app.game==null,"weekly result confirmation returns to native setup")
	await check_floating_conversations()
	if not OS.get_cmdline_user_args().is_empty():
		check(app.comparison.get("scenarioSeed")==2468,"native scene loaded the comparison file from command-line arguments")
	else:
		app.load_comparison("res://tests/fixtures/p08-comparison.json")
	app.start_game()
	check(app.started and app.game.seed_value==2468 and app.game.comparison.delayScheduleSeed==1357,"comparison startup loads game and delay seeds")
	check(app.game.export_session(app.router.modes).comparison.delaySamplesMs==[1250,1900],"scene export inherits the comparison delay inputs")
	finish_tutorial()
	app.game.command({"type":"ready"},1); app.game.command({"type":"ready"},2)
	app.game.advance(0); app.game.advance(3.0)
	var pending_order=app.game.queue[0]
	app.game.players[0].position=app.game.map.by_id(pending_order.seatId).point
	app.game.resolve([{"playerId":1,"action":"interact"}])
	app.game.resolve([{"playerId":1,"action":"choose","choice":1,"choiceOrderId":pending_order.id,"choiceRevision":0}])
	var delay=app.game.pending.get(pending_order.id,{}).get("delayMs",0)/1000.0
	app.toggle_pause()
	for i in range(50): tick()
	check(delay>0 and pending_order.get("customerReplyPending",false) and pending_order.get("conversation",{}).get("turns",-1)==0 and is_equal_approx(app.game.seconds,3.0),"matched delay and service clock remain frozen during pause")
	app.toggle_pause()
	app.game.advance(delay)
	check(not pending_order.get("customerReplyPending",false) and pending_order.get("conversation",{}).get("turns",-1)==1,"matched feedback releases at the active-time deadline after resume")
	for mock_agent in [false,true]:
		for tie in [false,true]:
			await check_departed_reply_notice(mock_agent,tie)
	await check_guess_ui()
	await check_guess_pending_ui()
	await check_guess_settlement_ui()
	await check_pos_keyboard_approach()
	await check_table_layout()
	await check_cabinet_draw()
	await check_standard_display_bottles()
	await check_reach_tags()
	# T22 held-cup panels (design/HELD-CUP-PANEL-SPEC.md v2).
	await HeldCupUI.new().run(self)
	app.reset_game()
	app.load_comparison("user://missing-comparison-smoke.json")
	app.start_game()
	check(app.comparison_error and not app.started,"invalid comparison startup cannot silently launch a natural session")
	audio.music.stop()
	audio.stop_effects()
	# Let the audio server release stopped playbacks before tearing down the tree.
	await create_timer(0.1).timeout
	app.queue_free(); await process_frame
	print("GODOT UI: %d checks / %d failures (synthetic input; physical devices pending)" % [checks,failures])
	quit(0 if failures==0 else 1)







