extends "res://tests/ui_smoke.gd"
## Interface checks for the two earlier modes (scripts/legacy/). The shared flow from ui_smoke.gd runs
## once more in the recommendation mode, then the screens only these modes have.
const LegacyHeldCupUI=preload("res://tests/legacy/legacy_held_cup_ui.gd")

func select_mode(): app.ordering="recommend"

func run():
	await start_app()
	await check_shared_flow()
	await check_practice_returns_to_standard()
	await check_floating_conversations()
	check_comparison_start()
	check_matched_pause()
	for mock_agent in [false,true]:
		for tie in [false,true]:
			await check_departed_reply_notice(mock_agent,tie)
	await check_receipt_without_list()
	await check_pos_keyboard_approach()
	await check_table_layout()
	await check_cabinet_draw()
	await check_standard_display_bottles()
	await check_reach_tags()
	await LegacyHeldCupUI.new().run(self)
	await finish("GODOT LEGACY UI")

func check_matched_pause():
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

func check_practice_returns_to_standard():
	app.pilot=false
	app.router.modes=["agent","agent"]
	app.start_game(true)
	check(app.game.practice_shift and not app.old_mode(),"practice always runs the guess game")
	await redraw()
	labelled_buttons("Skip tutorial")[0].action.call()
	check(not app.game.practice_shift and app.game.phase=="planning" and app.standard() and app.router.modes==["agent","agent"],"skipping restores the selected Standard mode and controllers")
	app.reset_game()
	app.pilot=true
	app.router.modes=["keyboard","keyboard"]

func check_receipt_without_list():
	# Refused: no list in Standard or recommendation ordering.
	for mode in ["standard","recommend"]:
		app.reset_game(); app.pilot=mode!="standard"; app.ordering="recommend"; app.start_game(); tick()
		finish_tutorial()
		app.game.command({"type":"ready"},1); app.game.command({"type":"ready"},2); app.game.advance(0)
		end_shift_scene()
		await redraw()
		check(app.summary_rows().is_empty() and labelled_buttons("E / Enter / next day").size()==1,"T20 LD-14 %s keeps today's receipt without the list" % mode)
	app.pilot=true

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
	app.legacy.click_choice(app,1,first.id,first.conversation.revision+99,1); tick()
	check(first.conversation.turns==0 and not first.get("customerReplyPending",false) and JSON.stringify(second.conversation)==second_before,"stale floating choice is rejected without altering either conversation")
	tick() # Release the queued input edge before the next physical choice press.
	# Drive the pressed choice edge through one shared simulation frame.
	await key(KEY_F,true); tick(); await key(KEY_F,false)
	await redraw()
	check(first.get("customerReplyPending",false) and labelled_buttons("ASK ABOUT TASTES").size()==1,"pending reply hides only its owner's choices")
	check(app.compact_dialogue(first).pending and app.compact_dialogue(first).choices.is_empty(),"compact pending view never offers an unavailable reply")
	app.legacy.click_choice(app,1,first.id,first.conversation.revision,2); tick()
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

func check_standard_display_bottles():
	# Standard keeps no cabinet (L-10) but its furniture shows the twelve back-bar bottles as decoration.
	app.reset_game(); app.pilot=false; app.start_game(); tick()
	var map=app.game.map
	var shown=app.legacy.display_bottles(map)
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
