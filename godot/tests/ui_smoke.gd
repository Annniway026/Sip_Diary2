extends SceneTree
const Main=preload("res://scenes/main.tscn")
const Game=preload("res://scripts/game.gd")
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
		complete=complete and is_equal_approx(item.fraction,expected.fraction) and is_equal_approx(item.remaining,expected.seconds) and item.label!=""
		visible=visible and Rect2(0,44,960,450).encloses(item.rect)
		for card in app.floating_dialogues(): visible=visible and not item.rect.intersects(card.rect)
		for b in app.buttons: visible=visible and not item.rect.intersects(b.rect)
		for other in feedback:
			if other.orderId!=item.orderId: visible=visible and not item.rect.intersects(other.rect)
	check(complete,"%s: each waiting guest exposes authoritative patience and an identifying label" % label)
	check(visible,"%s: all patience indicators stay visible outside floating cards and controls" % label)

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
	check(app.buttons.size()==4 and labelled_buttons("OPEN THE DOORS").size()==1,"setup presents controllers, settings and one start action")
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
	check(not app.setup_settings and app.buttons.size()==4,"closing settings restores the compact setup")
	await tap(KEY_DOWN); await tap(KEY_ENTER)
	check(app.started and app.game.phase=="tutorial","compact setup starts through its core keyboard action")
	app.reset_game()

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
	app.game.players[0].position=app.game.map.by_id("ing-gin").point
	tick(); await key(KEY_E,true); tick(); await key(KEY_E,false); tick()
	check(app.game.held_by(1).consumed.is_empty(),"real keyboard E does not add materials (T18)")
	tick(); await key(KEY_R,true); tick(); await key(KEY_R,false); tick()
	check(order.prepStep==3 and app.game.held_by(1).consumed.get("gin",0)==1,"real keyboard R adds the ingredient the player stands at")
	check(not audio.effects.measure.playing,"muted effects ignore a successful ingredient addition")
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
	check(app.game.phase=="tutorial" and app.game.day==2 and app.game.new_drinks()==["daiquiri"] and "rum" in app.game.unlocked_ingredients() and not "mint" in app.game.unlocked_ingredients(),"settlement routes into the next day's card and updates the shelf")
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
	await check_pos_keyboard_approach()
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







