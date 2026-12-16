extends Node2D
const Game = preload("res://scripts/game.gd")
const Agent = preload("res://scripts/agent.gd")
const Router = preload("res://scripts/input_router.gd")
const Provider = preload("res://scripts/customer_provider.gd")
const Conversation = preload("res://scripts/conversation.gd")
const Comparison = preload("res://scripts/comparison.gd")
const BarAudio = preload("res://scripts/bar_audio.gd")
const BarArt = preload("res://scripts/bar_art.gd")
const IngredientArt = preload("res://scripts/ingredient_art.gd")
var art=BarArt.new()
const INK=Color("452b3c")
const PANEL=Color("583747")
const RAISED=Color("805264")
const WOOD=Color("b77a75")
const CREAM=Color("f4e5c6")
const MUTED=Color("ddc3c1")
const AMBER=Color("e9ae54")
const MINT=Color("74c6ae")
const ROSE=Color("dc7887")
const RED=Color("df6066")
const DEPARTED_REPLY_NOTICE_SECONDS=3.0
const BOOK_PAPER=Color("f6e4bf")
const BOOK_INK=Color("503140")
var font: Font
var game
var router=Router.new()
var agent=Agent.new()
var provider
var bar_audio = BarAudio.new()
var started=false
var paused=false
var focused=true
var diary=false
var diary_page=0
var recipe_book_page=-1
var recipe_book_previous=-1
var recipe_book_turn=1.0
var recipe_book_tween: Tween
var reduced_motion=false
var buttons: Array=[]
var rows: Array=[0,0]
var pos_row=0
var setup_row=0
var setup_settings=false
var days=7
var pilot=true
var customer_mode="authored"
## T19: "guess" (default) or "recommend" (earlier flow, for evidence reproduction). Override with --ordering=recommend.
var ordering="guess"
var comparison: Dictionary={}
var comparison_error=false
var feedback=""
var feedback_until=0.0
var anim=0.0
var agent_time=0.0
var previous_inputs: Array=[Game.neutral(),Game.neutral()]
var pad_aux: Dictionary={}
var last_records=0
var flash: Array=[]
var undrawn_matched_replies: Dictionary={}
var departed_reply_notices: Array=[]
var reply_notice_time=0.0
var smoke_capture=""
var capture_screen="setup"
var dialogue_pages: Array=[0,0]
var quantity_edit: Dictionary={}
## Room draw passes of the last service frame, in order (lets the UI smoke check L-21 layering).
var draw_order: Array=[]
## T20 LD-14: first visible row of the settlement summary list (presentation only).
var summary_scroll=0
const SUMMARY_WINDOW=Rect2(124,130,712,100)
const SUMMARY_ROW=20
const SUMMARY_BUTTON=Rect2(290,386,380,36)
const SUMMARY_TOTALS=Rect2(124,240,712,104)

func _ready():
	var sans=load("res://assets/sipdiary/fonts/noto-sans-sc.ttf")
	if sans is FontFile: sans.antialiasing=TextServer.FONT_ANTIALIASING_GRAY
	var regular=FontVariation.new()
	regular.base_font=sans
	# The bundled variable font defaults to Thin (wght=100); use its regular face.
	regular.variation_opentype={0x77676874:400.0}
	font=regular
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var args=OS.get_cmdline_user_args()
	bar_audio.set_suspended(not focused or "--verify-pack" in args)
	add_child(bar_audio)
	provider=Provider.new(); add_child(provider)
	provider.completed.connect(func(request_id,id,result):
		if game!=null: game.receive_reply(id,result,request_id))
	Input.joy_connection_changed.connect(_device_changed)
	router.choose_pad()
	for arg in args:
		if arg.begins_with("--comparison="):
			load_comparison(arg.trim_prefix("--comparison="))
	for arg in args:
		if arg.begins_with("--capture="): smoke_capture=arg.trim_prefix("--capture=")
		if arg.begins_with("--screen="): capture_screen=arg.trim_prefix("--screen=")
		if arg.begins_with("--ordering="): ordering=arg.trim_prefix("--ordering=")
		if arg=="--demo": router.modes=["agent","agent"]; start_game()
		if arg=="--verify-pack":
			var probe=Game.new()
			print("PACK BOOT: ",probe.profiles.size()," profiles, cocktails=",probe.MENU.size()-1,", native font=",font!=null)
			get_tree().quit(0 if probe.profiles.size()==21 and probe.MENU.size()==8 and font!=null else 1)
	if smoke_capture!="" and not comparison_error:
		focused=true
		prepare_capture(capture_screen)
		capture_smoke.call_deferred()
	queue_redraw()

func load_comparison(path: String):
	var config_file=FileAccess.open(path,FileAccess.READ)
	var raw=JSON.parse_string(config_file.get_as_text()) if config_file!=null else null
	comparison=Comparison.parse(raw)
	comparison_error=comparison.is_empty()

func capture_smoke():
	DirAccess.make_dir_recursive_absolute(smoke_capture.get_base_dir())
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var error=get_viewport().get_texture().get_image().save_png(smoke_capture)
	print("CAPTURE ",smoke_capture," ",error)
	print("WINDOW ",get_window().size," / VIEWPORT ",get_viewport_rect().size," / INTEGER ",ProjectSettings.get_setting("display/window/stretch/scale_mode"))
	get_tree().quit(0 if error==OK else 1)

func capture_add(id: int,key: String):
	# Capture staging only: add an ingredient through the same engine inputs a player sends.
	if key in game.map.BACK_BAR: capture_cabinet(id,key); return
	game.players[id-1].position=game.map.by_id("ing-"+key).point
	game.resolve([{"playerId":id,"action":"pickup"}])

func capture_cabinet(id: int,key: String,add: bool=true,close: bool=true):
	# E opens, single direction presses (each released) move the cursor, R adds, E closes.
	var p=game.players[id-1]
	p.position=game.map.by_id("cabinet").point if id==1 else Vector2(340,596)
	if not p.cabinetOpen: game.resolve([{"playerId":id,"action":"interact"}])
	var cell=game.map.cabinet_cell_of(key)
	var guard=0
	while p.cabinetOpen and p.cabinetCell!=cell and guard<12:
		var inputs=[Game.neutral(),Game.neutral()]
		var row=int(cell[0])-int(p.cabinetCell[0])
		var col=int(cell[1])-int(p.cabinetCell[1])
		inputs[id-1].move=Vector2(signf(col),0) if col!=0 else Vector2(0,signf(row))
		game.step(inputs,0); game.step([Game.neutral(),Game.neutral()],0); guard+=1
	if add: game.resolve([{"playerId":id,"action":"pickup"}])
	if close and p.cabinetOpen: game.resolve([{"playerId":id,"action":"interact"}])

func prepare_capture(screen: String):
	if screen=="setup": return
	if screen=="settings": setup_settings=true; return
	if screen in ["standard-dialogue","cup-standard"]: pilot=false
	if screen in ["dialogue","dual-dialogue","long-dialogue","cup-recommend-half","cup-book"]: ordering="recommend"
	start_game()
	if screen in ["summary-day","summary-week","summary-week-end"]:
		# T20 LD-14 capture: Agent teammates play real days; the list shows the engine's receipts.
		var modes=["agent","agent"]
		var ticks=0
		while ticks<40000:
			if game.phase=="result" or (screen=="summary-day" and game.phase=="settlement" and game.day==3): break
			if ticks%3==0: agent.planning(game,modes)
			game.step([agent.input(game,1,modes),agent.input(game,2,modes)],0.05); ticks+=1
		if screen=="summary-week-end": summary_scroll=summary_layout().maxFirst
		queue_redraw(); return
	if screen in ["shaker","tutorial-shaker","tutorial-shaker-3","cup-shaker"]:
		game.day=3 if screen=="tutorial-shaker-3" else 2; game.total_days=7; game.cash=1000
		game.menu=game.unlocked_drinks()
		refresh_ingredient_choices()
	if screen in ["tutorial-shaker","tutorial-shaker-3"]: return
	if screen in ["day7-ingredients","recipe-book","cabinets"]:
		game.day=7; game.total_days=7; game.cash=1000
		game.menu=game.unlocked_drinks()
		refresh_ingredient_choices()
	if screen=="tutorial": return
	while game.phase=="tutorial": do_command({"type":"tutorial-next"})
	if screen=="planning": return
	if screen=="quantity": quantity_edit={"ingredient":"gin","text":"3","replace":true}; return
	for k in game.PRICES: game.command({"type":"draft","ingredient":k,"quantity":3})
	game.command({"type":"ready"},1); game.command({"type":"ready"},2)
	if screen in ["tables","cup-table1-card","cup-table1-empty"]:
		# T21 capture: all three room tables occupied. The engine admits and seats the day's three guests
		# itself; the bar seats are only held while they choose, then restored, so no outcome is invented.
		var held=[]
		for t in game.seats:
			if t.kind=="bar" and t.state in ["Empty","Clean"]: held.append([t,t.state]); t.state="Held"
		game.advance(0); game.advance(40)
		for pair in held: pair[0].state=pair[1]
		game.advance(4)
		if screen in ["cup-table1-card","cup-table1-empty"]:
			# T22 capture: P1 holds a spare glass and stands at Table 1, so its card and the panel show together.
			# "cup-table1-empty" is the same frame with P1 empty-handed (CP-18 pixel check).
			if screen=="cup-table1-card": capture_step(1,"glass","interact")
			game.players[0].position=game.map.by_id(tables_first_seat()).point
		queue_redraw(); return
	game.advance(0); game.advance(3)
	var o=game.queue[0]
	game.players[0].position=game.map.by_id(o.seatId).point
	game.resolve([{"playerId":1,"action":"interact"}])
	if screen in ["dialogue","dual-dialogue","long-dialogue","standard-dialogue"]:
		if screen=="dual-dialogue":
			game.advance(15)
			game.advance(3)
			if game.queue.size()>1:
				var second=game.queue[1]
				game.players[1].position=game.map.by_id(second.seatId).point
				game.resolve([{ "playerId":2,"action":"interact"}])
		# A legal authored turn supplies the committed player speech and guest reply.
		if o.has("conversation"):
			game.resolve([{ "playerId":1,"action":"choose","choice":1,"choiceOrderId":o.id,"choiceRevision":o.conversation.revision}])
		else:
			# Standard advances its greet/listen flow with Use, without pilot choices.
			game.resolve([{ "playerId":1,"action":"interact"}])
		if game.pending.has(o.id): game.advance(maxf(0.0,game.pending[o.id].displayAt-game.seconds))
		if screen=="long-dialogue": o.dialogue.text="I’d like something bright, but not too sweet. Keep the citrus gentle, please.\nThis extra authored capture line checks paging and ReallyLongUnbrokenWordsThatNeedMeasuredWrappingWithoutClipping."
	elif screen in ["ingredients","day7-ingredients"]:
		o.drink="mojito" if screen=="day7-ingredients" else "gin"; game.update_recipe(o); o.prepStep=1
		for target in ["glass","ice"]:
			game.players[0].position=game.map.by_id(target).point
			game.resolve([{"playerId":1,"action":"interact" if target=="glass" else "pickup"}])
		# Day 1: gin added through the cabinet, then closed. Day 7: cabinet open with the cursor on rum.
		if screen=="day7-ingredients": capture_cabinet(1,"rum",false,false)
		else: capture_add(1,"gin")
	elif screen=="cabinets":
		# Both players' cabinets open, cursors on different cells (L-15, L-17).
		o.drink="gin"; game.update_recipe(o); o.prepStep=1
		capture_cabinet(1,"gin",false,false)
		capture_cabinet(2,"coffee_liqueur",false,false)
	elif screen=="shaker":
		# Capture: Daiquiri glass on the bench, P1 holding a filled shaker part-way through shaking.
		o.drink="daiquiri"; game.update_recipe(o); o.prepStep=1
		for step in [["glass","interact"],["ice","pickup"],["slot-1","interact"],[game.SHAKER_HOME,"interact"]]:
			game.players[0].position=game.map.by_id(step[0]).point
			game.resolve([{"playerId":1,"action":step[1]}])
		while o.prepStep==3:
			capture_add(1,game.shaker_remaining(o,game.shaker_item()).keys()[0])
		for i in range(5): game.resolve([{"playerId":1,"action":"pass"}])
		game.players[0].position=game.map.by_id("slot-2").point
	elif screen in ["guess-dialogue","guess-glass"]:
		# Capture: one clue asked for; or the order taken and a part-made glass in hand.
		game.resolve([{"playerId":1,"action":"pickup"}])
		if screen=="guess-glass":
			game.resolve([{"playerId":1,"action":"interact"}])
			for step in [["glass","interact"],["ice","pickup"]]:
				game.players[0].position=game.map.by_id(step[0]).point
				game.resolve([{"playerId":1,"action":step[1]}])
			capture_add(1,"gin")
			game.players[1].position=game.map.pos.point
			game.resolve([{"playerId":2,"action":"interact"}])
	elif screen.begins_with("cup-"):
		stage_cup_capture(screen,o)
	elif screen=="pos":
		game.players[1].position=game.map.pos.point
		game.resolve([{"playerId":2,"action":"interact"}])
	elif screen=="recipe-book":
		turn_recipe_page(game.unlocked_drinks().find("espresso-martini"))
		if recipe_book_tween: recipe_book_tween.kill()
		recipe_book_turn=1.0
	elif screen=="diary": diary=true
	elif screen in ["settlement","result"]:
		if screen=="result": game.total_days=1
		game.players[1].position=game.map.pos.point
		game.resolve([{"playerId":2,"action":"interact"}]); game.command({"type":"end-shift"},2)
	elif screen=="pause": paused=true
	queue_redraw()

func _notification(what):
	if smoke_capture!="": return
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused=false; clear_controls("blur")
		if bar_audio.is_inside_tree(): bar_audio.set_suspended(true)
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN:
		focused=true; clear_controls("focus")
		if bar_audio.is_inside_tree(): bar_audio.set_suspended(paused)

func _device_changed(device: int,connected: bool):
	if not connected and device==router.pad_id: router.pad_id=-1; router.blocked[1]=true
	elif connected and router.pad_id<0: router.choose_pad()
	if game!=null: game.emit_event("device_change",{"device":device,"connected":connected,"assignedP2":router.pad_id})
	message("P2 controller connected" if connected else "Controller disconnected - P2 input stopped")

func clear_controls(reason: String):
	router.clear(); previous_inputs=[Game.neutral(),Game.neutral()]; pad_aux.clear()
	queued_choices.clear()
	if game!=null: game.clear_input(reason)

func start_game():
	if comparison_error: return
	provider.cancel_all()
	if game!=null: game.record_emitted.disconnect(play_audio_record)
	var scenario_seed=int(comparison.scenarioSeed) if not comparison.is_empty() else randi()&0xffffffff
	game=Game.new(days,pilot,scenario_seed)
	game.ordering=ordering
	game.record_emitted.connect(play_audio_record)
	game.comparison=comparison.duplicate(true)
	router.recipe_choices=game.MENU.keys()
	router.recipes=[game.menu[0],game.menu[0]]
	router.ingredients=["",""]
	refresh_ingredient_choices()
	game.customer_mode=customer_mode; game.provider_available=customer_mode=="agent" and provider.configured()
	if game.provider_available: game.provider_configuration=provider.generation_settings()
	game.customer_request.connect(provider.dispatch.bind(game.provider_configuration))
	game.emit_event("session_start",{"engine":Engine.get_version_info().string,"controllers":router.modes.duplicate(),"arrivalSeed":game.seed_value,"customerMode":customer_mode})
	started=true; paused=false; diary=false; rows=[0,0]; pos_row=0; anim=0; last_records=0; flash.clear(); feedback=""
	close_recipe_book()
	undrawn_matched_replies.clear(); departed_reply_notices.clear(); reply_notice_time=0.0
	clear_controls("session_start")
	queue_redraw()

func reset_game():
	provider.cancel_all(); started=false; paused=false; diary=false
	close_recipe_book()
	if game!=null: game.record_emitted.disconnect(play_audio_record)
	game=null; clear_controls("setup"); feedback=""; quantity_edit.clear()
	bar_audio.stop_effects()
	bar_audio.set_suspended(not focused)

func play_audio_record(record: Dictionary):
	bar_audio.play_event(record,game.result,game.pilot)

func message(text: String):
	feedback=text; feedback_until=Time.get_ticks_msec()/1000.0+4.0

func refresh_ingredient_choices():
	# Pilot has no ingredient selection: players stand at an ingredient and press R.
	router.ingredient_choices=[]
	if router.ingredient_choices.is_empty(): return
	for i in range(2):
		if not router.ingredients[i] in router.ingredient_choices:
			router.ingredients[i]=router.ingredient_choices[0]

func phase_changed():
	clear_controls("screen_change")
	summary_scroll=0
	if not recipe_book_available(): close_recipe_book()
	if game.phase=="tutorial":
		rows=[0,0]; pos_row=0; diary=false
		refresh_ingredient_choices()

func do_command(action: Dictionary,id: int=1):
	if paused or not focused: return
	var before=game.phase
	var result=game.command(action,id)
	if not result.ok: message(result.reason.replace("_"," "))
	if result.ok and action.type=="next": bar_audio.stop_effects()
	if before!=game.phase: phase_changed()
	elif result.ok and action.type in ["tutorial-next","tutorial-back"]: clear_controls("tutorial_card_change")
	queue_redraw()

func _physics_process(dt):
	if smoke_capture!="": return
	if not focused or paused: queue_redraw(); return
	if not quantity_edit.is_empty(): queue_redraw(); return
	if not reduced_motion: anim+=dt
	if not started: queue_redraw(); return
	reply_notice_time+=dt
	agent_time+=dt
	if agent_time>=0.15:
		agent_time=0
		var before=game.phase
		agent.planning(game,router.modes)
		if game.phase!=before: phase_changed()
	if game.phase=="tutorial":
		for i in range(2):
			if router.modes[i]=="agent": continue
			var input=router.sample(i)
			if input.interact or (input["pass"] and game.tutorial_page>0):
				do_command({"type":"tutorial-next" if input.interact else "tutorial-back"},i+1)
				break
		queue_redraw()
		return
	var inputs=[]
	for i in range(2):
		var input=agent.input(game,i+1,router.modes) if router.modes[i]=="agent" else router.sample(i)
		if game.phase=="planning": handle_panel_input(i,input,"planning")
		elif game.pos_owner==i+1: handle_panel_input(i,input,"pos")
		elif game.phase=="settlement":
			summary_scroll_input(i,input)
			if input.interact and not previous_inputs[i].interact: do_command({"type":"next"},i+1)
		elif game.phase=="result":
			summary_scroll_input(i,input)
			if input.interact and not previous_inputs[i].interact:
				reset_game(); queue_redraw(); return
		if router.modes[i]!="agent" and input.choice:
			for o in game.queue:
				if o.get("conversation",{}).get("owner",0)==i+1 and o.conversation.phase!="ready":
					input.choiceOrderId=o.id; input.choiceRevision=o.conversation.revision; break
		if queued_choices.has(i+1):
			input.merge(queued_choices[i+1],true)
			queued_choices.erase(i+1)
		inputs.append(input)
	previous_inputs=inputs.duplicate(true)
	var before=game.phase
	game.step(inputs,dt)
	if game.phase!=before: phase_changed()
	for n in range(last_records,game.records.size()):
		var event=game.records[n]
		if event.type=="interaction":
			flash.append({"player":event.playerId,"text":event.action.replace("_"," ").capitalize(),"until":anim+0.7})
		elif event.type=="interaction_missed": message("P%d: %s" % [event.playerId,event.reason.replace("_"," ")])
		elif event.get("scheduledDelayMs")!=null and event.has("displayedAtShiftMs"):
			var order=game.find_order(event.orderId)
			var line=order.get("dialogue",{}).get("text","")
			if line!="": undrawn_matched_replies[order.id]={"label":game.label(order),"line":line}
		elif event.type=="guess_dialogue" and event.get("turnKind","")=="reaction" and event.get("reason")!="stale":
			show_guess_reaction(event)
	last_records=game.records.size()
	flash=flash.filter(func(f):return f.until>anim)
	queue_redraw()

func poll_pad_aux(i: int):
	if router.pad_id<0: return
	for pair in [[JOY_BUTTON_Y,"recipe"],[JOY_BUTTON_START,"pause"],[JOY_BUTTON_BACK,"diary"]]:
		var down=Input.is_joy_button_pressed(router.pad_id,pair[0])
		if down and not pad_aux.get(pair[1],false):
			if pair[1]=="recipe": router.cycle_recipe(i)
			elif pair[1]=="pause": toggle_pause()
			elif pair[1]=="diary": diary=not diary
		pad_aux[pair[1]]=down

func handle_panel_input(i: int,input: Dictionary,panel: String):
	if router.modes[i]=="agent" or recipe_book_page>=0: return
	var prev=previous_inputs[i]
	var y=signf(input.move.y)
	var x=signf(input.move.x)
	if y!=0 and y!=signf(prev.move.y):
		if panel=="planning": rows[i]=posmod(rows[i]+int(y),game.planning_ingredients().size()+2)
		else: pos_row=posmod(pos_row+int(y),game.menu_options().size()+2)
	if panel=="planning" and x!=0 and x!=signf(prev.move.x): plan_edit(rows[i],int(x),i+1)
	if input.interact and not prev.interact:
		if panel=="planning" and rows[i]==game.planning_ingredients().size()+1: do_command({"type":"ready","revision":game.revision},i+1)
		elif panel=="pos": pos_confirm()
	if panel=="pos" and input["pass"] and not prev["pass"]: do_command({"type":"pos-close"},i+1); clear_controls("pos_close")

func plan_edit(row: int,delta: int,id: int):
	if row==0:
		var options=game.menu_options()
		do_command({"type":"menu","menu":options[posmod(options.find(game.menu)+delta,options.size())]},id)
		for i in range(2): rows[i]=mini(rows[i],game.planning_ingredients().size()+1)
	elif row<=game.planning_ingredients().size():
		var key=game.planning_ingredients()[row-1]
		do_command({"type":"draft","ingredient":key,"quantity":maxi(0,game.draft[key]+delta)},id)

func pos_confirm():
	var options=game.menu_options()
	if pos_row<options.size(): do_command({"type":"pos-menu","menu":options[pos_row]},game.pos_owner)
	else: do_command({"type":"end-shift" if pos_row==options.size() else "pos-close"},game.pos_owner)
	if game.pos_owner==0: clear_controls("pos_close")

func toggle_pause():
	if not started: return
	paused=not paused; clear_controls("pause" if paused else "resume")
	bar_audio.set_suspended(paused or not focused)
	game.emit_event("pause" if paused else "resume")
	queue_redraw()

func _input(event):
	if event is InputEventJoypadButton and event.pressed and event.device==router.pad_id and router.modes[1]=="gamepad":
		if event.button_index==JOY_BUTTON_START: toggle_pause(); return
		if not paused and started and game.phase!="tutorial":
			if event.button_index==JOY_BUTTON_Y: router.cycle_recipe(1)
			if event.button_index==JOY_BUTTON_BACK and recipe_book_page<0: diary=not diary
			if event.button_index==JOY_BUTTON_RIGHT_STICK: dialogue_pages[1]+=1
	if event is InputEventKey and event.physical_keycode==KEY_SHIFT and event.location==KEY_LOCATION_RIGHT: router.right_shift=event.pressed
	if event is InputEventMouseButton and event.pressed and started and not paused and game.phase in ["settlement","result"] and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		scroll_summary(-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1); return
	if event is InputEventKey and event.pressed and not event.echo:
		var key=event.physical_keycode
		if focused and key in [KEY_F6,KEY_F7]:
			if key==KEY_F6: bar_audio.toggle_music()
			else: bar_audio.toggle_effects()
			queue_redraw(); return
		if not quantity_edit.is_empty():
			if key==KEY_ESCAPE: quantity_edit.clear(); clear_controls("quantity_cancel")
			elif key in [KEY_ENTER,KEY_KP_ENTER]: submit_quantity()
			elif key==KEY_BACKSPACE: quantity_edit.text=quantity_edit.text.left(-1); quantity_edit.replace=false
			else:
				var digit=char(event.unicode) if event.unicode>0 else str(key-KEY_0) if key>=KEY_0 and key<=KEY_9 else ""
				if digit.length()==1 and digit.is_valid_int():
					if quantity_edit.replace: quantity_edit.text=""; quantity_edit.replace=false
					if quantity_edit.text.length()<3: quantity_edit.text+=digit
			queue_redraw(); return
		if key==KEY_ESCAPE:
			if recipe_book_page>=0 and not paused: close_recipe_book()
			elif started and game.pos_owner and not paused: do_command({"type":"pos-close"},game.pos_owner); clear_controls("pos_close")
			else: toggle_pause()
			return
		if paused: return
		if recipe_book_page>=0 and key in [KEY_PAGEUP,KEY_PAGEDOWN,KEY_J]:
			if key!=KEY_J: turn_recipe_page(recipe_book_page+(-1 if key==KEY_PAGEUP else 1))
			return
		if not started:
			if key in [KEY_UP,KEY_W]: setup_move(-1)
			elif key in [KEY_DOWN,KEY_S,KEY_TAB]: setup_move(1)
			elif key in [KEY_LEFT,KEY_A]: setup_change(setup_row,-1)
			elif key in [KEY_RIGHT,KEY_D]: setup_change(setup_row,1)
			elif key in [KEY_ENTER,KEY_E,KEY_SPACE]:
				if setup_row==6: start_game()
				else: setup_change(setup_row,1)
			queue_redraw(); return
		if key==KEY_J and game.phase!="tutorial": diary=not diary; diary_page=0
		if key==KEY_T: dialogue_pages[0]+=1
		if key==KEY_P: dialogue_pages[1]+=1
		if key==KEY_F5: export_log()
		if game.active():
			if key==KEY_C and router.modes[0]=="keyboard": router.cycle_recipe(0)
			if key in [KEY_KP_0,KEY_O] and router.modes[1]=="keyboard": router.cycle_recipe(1)
			if key==KEY_V and router.modes[0]=="keyboard": router.cycle_ingredient(0,-1)
			if key==KEY_I and router.modes[1]=="keyboard": router.cycle_ingredient(1,-1)
			if not game.pilot and key in [KEY_1,KEY_2,KEY_3]:
				for o in game.queue:
					if o.prepStep==0 and o.get("dialogue",{}).get("stage","")=="request": do_command({"type":"recommend","orderId":o.id,"drink":["gin","whiskey","water"][[KEY_1,KEY_2,KEY_3].find(key)]}); break
			if key==KEY_BACKSPACE:
				for o in game.queue:
					if o.prepStep==0: do_command({"type":"decline","orderId":o.id}); break
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and focused:
		var mouse=get_global_mouse_position()
		for b in buttons:
			if b.rect.has_point(mouse):
				b.action.call(); queue_redraw(); get_viewport().set_input_as_handled(); break

func setup_rows() -> Array:
	return [0,1,2,3,4,5,7,6] if setup_settings else [0,1,7,6]

func setup_move(delta: int):
	var visible=setup_rows()
	setup_row=visible[posmod(visible.find(setup_row)+delta,visible.size())]

func setup_change(row: int,delta: int):
	if row<2:
		var modes=["keyboard","agent"] if row==0 else ["keyboard","gamepad","agent"]
		router.modes[row]=modes[posmod(modes.find(router.modes[row])+delta,modes.size())]
		if router.modes[row]=="gamepad": router.choose_pad()
	elif row==2: customer_mode="agent" if customer_mode=="authored" else "authored"
	elif row==3: pilot=not pilot
	elif row==4: days=posmod(days-1+delta,7)+1
	elif row==5: reduced_motion=not reduced_motion
	elif row==7: setup_settings=not setup_settings; setup_row=7

func export_log():
	if game==null: return
	game.emit_event("export")
	var path="user://%s.json" % game.session_id
	var file=FileAccess.open(path,FileAccess.WRITE)
	if file==null: message("Export failed"); return
	var data=game.export_session(router.modes)
	data.engineVersion=Engine.get_version_info().string
	data.device={"p2Gamepad":Input.get_joy_name(router.pad_id) if router.pad_id>=0 else "none"}
	file.store_string(JSON.stringify(data,"  ")); file.close()
	message("Exported to user data folder")
	print("SESSION EXPORT: ",ProjectSettings.globalize_path(path))
	OS.shell_open(ProjectSettings.globalize_path("user://"))

func display_text(line: String) -> String:
	return line

func text(at: Vector2,line: String,color: Color=CREAM,size: int=12):
	draw_string(font,at.round(),display_text(line),HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func wrap_lines(line: String,width: float,size: int=12) -> Array:
	var lines=[]
	for paragraph in line.split("\n",true):
		var current=""
		for word in paragraph.split(" ",false):
			var candidate=current+(" " if current!="" else "")+word
			if font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=width:
				current=candidate
				continue
			if current!="": lines.append(current); current=""
			# Break long unspaced tokens by measured glyph width as well.
			for character in word:
				if current!="" and font.get_string_size(current+character,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
					lines.append(current); current=""
				current+=character
		lines.append(current)
	return lines

func draw_wrapped(at: Vector2,line: String,width: int,color: Color=CREAM,size: int=12,max_lines: int=8) -> float:
	var lines=wrap_lines(line,width,size)
	for i in range(mini(lines.size(),max_lines)):
		var shown=lines[i]
		if i==max_lines-1 and lines.size()>max_lines:
			while shown!="" and font.get_string_size(shown+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width: shown=shown.left(-1)
			shown+="…"
		text(at+Vector2(0,i*(size+5)),shown,color,size)
	return mini(lines.size(),max_lines)*(size+5)

func panel(rect: Rect2,edge: Color=RAISED):
	art.rounded(self,rect,PANEL,edge)

func button(rect: Rect2,label: String,action: Callable,color: Color=CREAM,selected: bool=false,disabled: bool=false):
	var hover=rect.has_point(get_global_mouse_position()) and not disabled
	var primary=label in ["Open the doors","E / Enter / next day","Back to setup"]
	art.button_base(self,rect,primary)
	if selected or hover:
		art.rounded(self,rect,Color(1,1,1,0.06),color,5)
	text(rect.position+Vector2(8,rect.size.y/2+3),label,BarArt.PLUM if primary else MUTED if disabled else color)
	if not disabled: buttons.append({"rect":rect,"label":label,"action":action})

func _draw():
	if font==null: return
	buttons.clear(); held_cup_drawn.clear(); held_cup_primitives.clear(); draw_rect(Rect2(0,0,960,540),INK)
	if not started: draw_setup(); return
	draw_header()
	if game.phase=="tutorial": draw_recipe_tutorial()
	elif game.phase=="planning": draw_planning()
	elif game.phase in ["settlement","result"]: draw_settlement()
	else: draw_service()
	if diary:
		buttons.clear()
		draw_diary()
	if focused and not paused and quantity_edit.is_empty(): draw_departed_reply_notices()
	if recipe_book_available():
		if recipe_book_page>=0:
			buttons.clear()
			draw_recipe_book()
		else: draw_recipe_book_button()
	# T22 CP-14: held-cup panels during service, above the recipe book's dim layer (H5-A), hidden
	# under the Diary, and covered by the pause overlay drawn below.
	if game.active() and not diary: draw_held_cups()
	if not quantity_edit.is_empty():
		buttons.clear()
		draw_rect(Rect2(0,0,960,540),Color(0.03,0.03,0.06,0.8))
		panel(Rect2(282,170,396,194),AMBER)
		text(Vector2(306,202),"Buy "+game.ingredient_name(quantity_edit.ingredient),AMBER,20)
		draw_rect(Rect2(306,218,348,42),INK)
		text(Vector2(322,248),quantity_edit.text+"_",CREAM,20)
		text(Vector2(306,281),"Type 0-999 / Enter save / Esc cancel",MUTED)
		button(Rect2(306,308,166,30),"Save",submit_quantity,MINT)
		button(Rect2(488,308,166,30),"Cancel",func():quantity_edit.clear(); clear_controls("quantity_cancel"),MUTED)
	if paused or not focused:
		buttons.clear()
		draw_rect(Rect2(0,0,960,540),Color(0.035,0.03,0.06,0.9))
		panel(Rect2(270,170,420,218),AMBER)
		text(Vector2(302,210),"Paused" if focused else "Window inactive",AMBER,20)
		draw_wrapped(Vector2(302,242),"The shift and both players are frozen. Release controls before returning.",350,MUTED)
		draw_audio_controls(Vector2(302,274),350)
		button(Rect2(302,310,350,28),"Esc / resume",toggle_pause)
		button(Rect2(302,348,350,24),"Back to setup",reset_game,MUTED)
	if feedback!="" and Time.get_ticks_msec()/1000.0<feedback_until:
		draw_rect(Rect2(12,514,936,22),INK)
		text(Vector2(20,529),feedback,AMBER)

func show_guess_reaction(event: Dictionary):
	# T20 LD-06/LD-07: the delivery reaction appears when it is resolved (model line or template).
	# LD-13: no target name is added; targets are shown only on the settlement list.
	var order=game.find_order(event.orderId)
	if order.is_empty(): return
	var line=String(event.get("line",""))
	departed_reply_notices=departed_reply_notices.filter(func(notice): return notice.orderId!=order.id)
	departed_reply_notices.append({"orderId":order.id,"label":game.label(order),"line":line,"until":reply_notice_time+DEPARTED_REPLY_NOTICE_SECONDS})

func draw_departed_reply_notices():
	# If the normal guest panel disappeared before redraw, give the committed line
	# a short read-only presentation. Discarded replies never enter this queue.
	for id in undrawn_matched_replies:
		if game.find_order(id) in game.queue: continue
		var notice=undrawn_matched_replies[id].merged({"orderId":id,"until":reply_notice_time+DEPARTED_REPLY_NOTICE_SECONDS})
		departed_reply_notices.append(notice)
	undrawn_matched_replies.clear()
	departed_reply_notices=departed_reply_notices.filter(func(notice): return notice.until>reply_notice_time)
	if departed_reply_notices.is_empty(): return
	var width=mini(468,936/departed_reply_notices.size())
	var y=48 if diary or game.phase=="planning" else 426
	for i in range(departed_reply_notices.size()):
		var notice=departed_reply_notices[i]
		var at=Vector2(12+i*width,y)
		panel(Rect2(at,Vector2(width-6,98)),AMBER)
		text(at+Vector2(12,17),notice.label,AMBER)
		draw_wrapped(at+Vector2(12,34),notice.line,width-30,CREAM,10,5)

func draw_header():
	text(Vector2(16,29),"Sip Diary",CREAM,20)
	text(Vector2(150,27),"A week, together",MUTED)
	text(Vector2(395,27),"Day %02d / %02d" % [game.day,game.total_days],AMBER)
	var minutes=(1200+mini(240,int(game.seconds*2)))%1440
	text(Vector2(515,27),"%02d:%02d" % [minutes/60,minutes%60],CREAM,20)
	text(Vector2(626,27),"Cash $%d" % game.cash,CREAM)
	if not game.phase in ["settlement","result"]: button(Rect2(738,13,78,22),"F5 save",export_log,MUTED)
	if not game.phase in ["settlement","result"]: button(Rect2(824,13,78 if recipe_book_available() else 124,22),"Esc pause",toggle_pause,MUTED)
	draw_line(Vector2(12,43),Vector2(948,43),WOOD,2)

func draw_setup():
	art.background(self)
	art.setup_decor(self)
	text(Vector2(70,110),"Sip Diary",CREAM,40)
	text(Vector2(72,142),"Two hands. One bar.",AMBER)
	draw_wrapped(Vector2(72,188),"Listen to your guests. Share the counter. Make a week of evenings your own.",300,MUTED,10,5)
	text(Vector2(72,482),"W/S select   A/D change",MUTED)
	text(Vector2(72,502),"E / Enter confirm",AMBER)
	panel(Rect2(430,66,464,438),WOOD)
	text(Vector2(454,99),"Your evening",CREAM,20)
	var labels=["P1  "+router.modes[0],"P2  "+router.modes[1],"Guests  "+("Scripted" if customer_mode=="authored" else "Agent + fallback"),"Dialogue  "+("Personality pilot" if pilot else "Standard"),"Week  %d days" % days,"Reduced motion  "+("On" if reduced_motion else "Off")]
	var visible=setup_rows()
	for n in range(visible.size()-1):
		var row=visible[n]
		var label=("< Less settings" if setup_settings else "Settings >") if row==7 else "<  "+labels[row]+"  >"
		var y=115+n*34 if setup_settings else 142+n*48
		button(Rect2(454,y,416,28 if setup_settings else 36),label,func():setup_row=row; setup_change(row,1),MINT if row==0 else ROSE if row==1 else MUTED,setup_row==row)
	if setup_settings:
		draw_audio_controls(Vector2(454,357),416)
		if customer_mode=="agent": draw_wrapped(Vector2(454,399),"Model ready to connect (unverified)." if provider.configured() else "Script fallback: "+provider.configuration_issue(),416,AMBER,10,2)
		else: text(Vector2(454,404),"Scripted / no account required",MUTED)
	else:
		text(Vector2(454,326),"%d evenings / %s guests" % [days,"Scripted" if customer_mode=="authored" else "Agent"],MUTED)
		var pad_name=Input.get_joy_name(router.pad_id) if router.pad_id>=0 else "No gamepad connected"
		draw_wrapped(Vector2(454,353),"P2 device: "+pad_name,416,MUTED,10,2)
	button(Rect2(454,432,416,36),"Open the doors",start_game,AMBER,setup_row==6)
	if comparison_error: text(Vector2(454,490),"Invalid comparison file",RED)
	elif not comparison.is_empty(): text(Vector2(454,490),"Matched response delays",AMBER)

func draw_audio_controls(at: Vector2,width: float):
	var half := (width-8)/2
	button(Rect2(at,Vector2(half,24)),"F6 music "+("On" if bar_audio.music_enabled else "Off"),bar_audio.toggle_music,MUTED)
	button(Rect2(at+Vector2(half+8,0),Vector2(half,24)),"F7 SFX "+("On" if bar_audio.effects_enabled else "Off"),bar_audio.toggle_effects,MUTED)

func draw_recipe_tutorial():
	var drinks=game.new_drinks()
	var drink=drinks[game.tutorial_page]
	var entry=game.MENU[drink]
	var accent=MINT if entry.alcoholFree else AMBER
	panel(Rect2(32,62,896,430),WOOD)
	text(Vector2(56,94),"New recipe  %d / %d" % [game.tutorial_page+1,drinks.size()],accent)
	text(Vector2(56,132),entry.name,CREAM,28)
	text(Vector2(56,158),entry.flavor.capitalize(),MUTED,12)
	# T18: only shaken drinks use the shaker; stirred drinks are built in the glass for now.
	var shaken=entry.mixing=="shake"
	var garnish=game.stage_ingredients(drink,6)
	var steps=[
		["Glass + ice",["Take a glass (E) at Glasses","Add ice (R) at Ice"]+(["Glass on the workbench (E)","Pick up the shaker (E)"] if shaken else [])],
		["Fill the shaker" if shaken else "Ingredients",recipe_portions(game.stage_ingredients(drink,3))],
		["Shake + pour" if shaken else "Build",["Press Q %d times to shake" % game.SHAKES_REQUIRED,"E on the glass to pour","Put the shaker back (E)"] if shaken else ["No shaker: everything goes","straight into the glass"]],
		["Finish + serve",(recipe_portions(garnish) if not garnish.is_empty() else ["No garnish"]) + ["Pick up (E) and serve (E)"]]
	]
	for i in range(steps.size()):
		var at=Vector2(56+i*218,181)
		draw_rect(Rect2(at,Vector2(194,218)),RAISED)
		draw_rect(Rect2(at,Vector2(194,4)),accent)
		draw_recipe_icon(at+Vector2(97,65),i,accent,"shake" if shaken else "build")
		text(at+Vector2(14,119),steps[i][0],CREAM,14)
		var y=142
		for line in steps[i][1]:
			y+=draw_wrapped(at+Vector2(14,y),line,166,MUTED,10,2)+2
		if i<steps.size()-1:
			draw_polyline(PackedVector2Array([at+Vector2(201,58),at+Vector2(210,65),at+Vector2(201,72)]),accent,2)
	var badge="SHAKER DRINK" if shaken else "BUILT IN THE GLASS"
	var badge_width=font.get_string_size(badge,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+16
	draw_rect(Rect2(Vector2(904-badge_width,76),Vector2(badge_width,22)),accent if shaken else RAISED)
	text(Vector2(912-badge_width,92),badge,INK if shaken else CREAM,12)
	var shaker_drinks=[]
	for id in game.MENU:
		if game.MENU[id].get("mixing","")=="shake": shaker_drinks.append(game.MENU[id].name)
	text(Vector2(56,405),"Shaker drinks: "+", ".join(shaker_drinks)+".  Everything else is built in the glass.",MUTED,10)
	text(Vector2(56,423),"Bottles: E at the liquor cabinet, choose with the directions, R adds, E closes.  Fruit and pantry: walk up to the prep table and press R.",MUTED,10)
	text(Vector2(56,444),"E  take / place / pour / serve     R  add     Q  shake      (P2: Enter / Right Shift / Slash, Pad A / X / B)",CREAM,10)
	var last=game.tutorial_page+1==drinks.size()
	if game.tutorial_page>0:
		button(Rect2(628,449,94,28),"Back",func():do_command({"type":"tutorial-back"}),MUTED)
	button(Rect2(732,449,170,28),"Plan Shift" if last else "Next recipe",func():do_command({"type":"tutorial-next"}),accent)

func recipe_portions(parts: Dictionary) -> Array:
	var lines=[]
	for key in parts: lines.append("%d x %s" % [parts[key],game.ingredient_name(key)])
	return lines

func draw_recipe_icon(at: Vector2,step: int,accent: Color,method: String):
	# Pixel diagrams for the station actions use the same palette as the bar.
	draw_rect(Rect2(at-Vector2(35,33),Vector2(70,66)),INK)
	var cup=PackedVector2Array([at+Vector2(-20,-17),at+Vector2(-14,20),at+Vector2(14,20),at+Vector2(20,-17)])
	match step:
		0:
			draw_polyline(cup,CREAM,2)
			draw_rect(Rect2(at+Vector2(-10,2),Vector2(10,10)),accent)
			draw_rect(Rect2(at+Vector2(2,-8),Vector2(10,10)),accent.lightened(0.25))
		1:
			draw_colored_polygon(PackedVector2Array([at+Vector2(-16,-20),at+Vector2(16,-20),at]),accent)
			draw_colored_polygon(PackedVector2Array([at,at+Vector2(13,20),at+Vector2(-13,20)]),accent)
			draw_line(at+Vector2(-9,13),at+Vector2(9,13),CREAM,2)
		2:
			if method=="shake":
				draw_polyline(PackedVector2Array([at+Vector2(-22,-6),at+Vector2(2,-22),at+Vector2(17,0),at+Vector2(-6,17),at+Vector2(-22,-6)]),CREAM,2)
				draw_line(at+Vector2(0,-15),at+Vector2(12,3),accent,3)
				draw_line(at+Vector2(18,-16),at+Vector2(26,-5),accent,2)
			else:
				draw_polyline(cup,CREAM,2)
				if method=="stir":
					draw_line(at+Vector2(13,-25),at+Vector2(-5,12),accent,3)
					draw_arc(at+Vector2(0,2),12,0,PI,12,accent,2)
				else:
					draw_line(at+Vector2(2,-24),at+Vector2(2,3),accent,3)
					draw_polyline(PackedVector2Array([at+Vector2(-4,-2),at+Vector2(2,4),at+Vector2(8,-2)]),accent,2)
		3:
			draw_polyline(cup,CREAM,2)
			draw_line(at+Vector2(-29,24),at+Vector2(29,24),accent,3)
			draw_arc(at+Vector2(18,-19),10,PI,TAU,12,accent,3)

func draw_planning():
	panel(Rect2(32,62,596,430),WOOD)
	text(Vector2(52,91),"Before the evening",AMBER,20)
	text(Vector2(52,113),"No timer. Edit together, then both confirm.",MUTED)
	var keys=game.planning_ingredients()
	var confirm_row=keys.size()+1
	var options=game.menu_options()
	var menu_label=("All unlocked" if game.menu==options.back() else menu_preset_label(options.find(game.menu))) if game.pilot else " / ".join(game.menu)
	text(Vector2(64,148),"Menu: "+menu_label,CREAM)
	for i in range(2):
		if rows[i]==0: text(Vector2(36+i*12,148),str(i+1),MINT if i==0 else ROSE)
	if options.size()>1:
		button(Rect2(544,128,24,26),"-",func():plan_edit(0,-1,1),MINT)
		button(Rect2(576,128,24,26),"+",func():plan_edit(0,1,1),MINT)
	text(Vector2(64,173),"Ingredient / $ / stock / buy     click buy to type",MUTED)
	var per_column=ceili(keys.size()/2.0)
	var row_height=mini(28, int(250.0/per_column))
	for n in range(keys.size()):
		var r=n+1
		var k=keys[n]
		var x=52+int(n/per_column)*280
		var y=186+(n%per_column)*row_height
		draw_rect(Rect2(x,y,272,row_height-2),RAISED)
		for i in range(2):
			if rows[i]==r: text(Vector2(x-14+i*9,y+17),str(i+1),MINT if i==0 else ROSE)
		text(Vector2(x+5,y+14),game.ingredient_name(k),CREAM,10)
		text(Vector2(x+112,y+14),"$%d %02d" % [game.PRICES[k],game.stock[k]],MUTED,10)
		text(Vector2(x+168,y+14),">%02d" % game.draft[k],AMBER,10)
		buttons.append({"rect":Rect2(x+158,y,56,row_height-2),"action":func():quantity_edit={"ingredient":k,"text":str(game.draft[k]),"replace":true}})
		button(Rect2(x+218,y,22,row_height-2),"-",func():plan_edit(r,-1,1),MINT)
		button(Rect2(x+244,y,22,row_height-2),"+",func():plan_edit(r,1,1),MINT)
	for i in range(2):
		var pid=i+1
		button(Rect2(52+i*278,444,272,30),"P%d %s" % [pid,"Confirmed" if pid in game.ready else "Confirm"],func():do_command({"type":"ready","revision":game.revision},pid),MINT if i==0 else ROSE,rows[i]==confirm_row)
	panel(Rect2(648,62,280,430))
	text(Vector2(668,92),"Shared budget",CREAM,20)
	text(Vector2(668,120),"Cash $%d / buy $%d" % [game.cash,game.cost()],AMBER)
	text(Vector2(668,143),"Remaining $%d" % (game.cash-game.cost()),MINT)
	text(Vector2(668,173),"Tonight’s flavors",AMBER)
	var n=0
	for d in game.menu:
		text(Vector2(668,196+n*32),game.MENU[d].name,CREAM)
		var facts: Dictionary=game.MENU[d].get("dialogueTags",{})
		var tags: Array=["classic"] if facts.is_empty() else facts.flavors+[facts.strength]
		text(Vector2(668,211+n*32),", ".join(tags),MUTED,10)
		n+=1
	button(Rect2(668,441,240,32),"Back to setup",reset_game,MUTED)
	text(Vector2(32,517),"W/S or arrows: select  A/D or left/right: edit  E/ENTER: confirm",MUTED)

func submit_quantity():
	var result=game.command({"type":"draft","ingredient":quantity_edit.ingredient,"quantity":int(quantity_edit.text)},1)
	if result.ok: quantity_edit.clear(); clear_controls("quantity_saved")
	else: message(result.reason.replace("_"," "))

func world(p: Vector2) -> Vector2: return (Vector2(12,56)+p*0.5).round()

func draw_person(p: Vector2,color: Color,number: int=0,moving: bool=false):
	var at=world(p)
	art.person(self,at,number)
	if number:
		var marker=Rect2(at+Vector2(-11,-37),Vector2(24,12))
		art.rounded(self,marker,color,BarArt.PLUM,3)
		text(marker.position+Vector2(3,10),"P%d" % number,BarArt.PLUM,9)

func draw_cup(at: Vector2,color: Color=AMBER,dirty: bool=false):
	at=at.round()
	draw_rect(Rect2(at,Vector2(8,10)),MUTED if dirty else CREAM)
	draw_rect(Rect2(at+Vector2(2,2),Vector2(4,5)),WOOD if dirty else color)
	draw_rect(Rect2(at+Vector2(2,10),Vector2(4,2)),CREAM)

func draw_shaker(at: Vector2,s: Dictionary):
	# Pixel shaker: cap, tapered body and a shake bar while it is being shaken.
	at=at.round()
	draw_rect(Rect2(at+Vector2(2,-2),Vector2(5,3)),MUTED)
	draw_colored_polygon(PackedVector2Array([at+Vector2(0,1),at+Vector2(9,1),at+Vector2(7,13),at+Vector2(2,13)]),CREAM)
	draw_rect(Rect2(at+Vector2(1,5),Vector2(7,2)),AMBER if not s.consumed.is_empty() else MUTED)
	if s.progress>0 and not s.shaken:
		draw_rect(Rect2(at+Vector2(-4,-8),Vector2(18,3)),INK)
		draw_rect(Rect2(at+Vector2(-4,-8),Vector2(roundi(18.0*s.progress/game.SHAKES_REQUIRED),3)),AMBER)
	elif s.shaken: draw_rect(Rect2(at+Vector2(-4,-8),Vector2(18,3)),MINT)

func draw_shelves():
	# T21 v5: bottles sit in the 6x2 liquor cabinet (L-14, L-20); fruit and pantry on the Prep table top.
	# Everything is unlocked in Pilot (L-19), so every place shows its icon.
	for cell in game.map.cabinet_cells(): IngredientArt.draw(self,cell.ingredient,shelf_icon_rect(cell))
	for cell in game.map.shelves: IngredientArt.draw(self,cell.ingredient,shelf_icon_rect(cell))
	for i in range(2):
		var color=MINT if i==0 else ROSE
		for mark in cabinet_marks(i): draw_rect(mark.rect,Color(color,mark.alpha),false,1.0)
		var near=game.map.shelf_at(game.players[i].position)
		if not near.is_empty() and not game.players[i].cabinetOpen:
			draw_rect(Rect2(world(near.rect.position),near.rect.size*0.5).grow(1),color,false,1.0)

func screen_rect(r: Rect2) -> Rect2: return Rect2(world(r.position),r.size*0.5)

func shelf_icon_rect(cell: Dictionary) -> Rect2:
	# Screen rect of a cabinet cell's or prep spot's icon.
	return screen_rect(cell.icon)

func cabinet_marks(i: int) -> Array:
	# L-17: one outline on the selected cell while open (P2 2 px inside when both share a cell), or a faint
	# outline on the start cell with an "E open" tag when in reach. The whole cabinet is never outlined.
	var p=game.players[i]
	if not game.pilot or game.map.cabinet_cells().is_empty(): return []
	if not p.cabinetOpen and not game.map.cabinet_reach(p.position): return []
	var cell=game.map.cabinet_cell(p.cabinetCell)
	var other=game.players[1-i]
	var inset=2 if i==1 and p.cabinetOpen and other.cabinetOpen and other.cabinetCell==p.cabinetCell else 0
	var label=game.ingredient_name(cell.ingredient) if p.cabinetOpen else ("A open" if router.modes[i]=="gamepad" else "E open" if i==0 else "Enter open")
	return [{"cell":cell,"rect":screen_rect(cell.rect).grow(-1-inset),"alpha":1.0 if p.cabinetOpen else 0.45,"label":label}]

func cabinet_tag_rect(i: int,mark: Dictionary) -> Rect2:
	# Tag just above the cabinet's top edge (world y ~452-468), centred on the column; P2 stacks above P1
	# when both tags would overlap.
	var w=font.get_string_size(mark.label,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x+6
	var top=world(Vector2(0,game.map.CABINET_RECT.position.y)).y
	var tag=Rect2(Vector2(screen_rect(mark.cell.rect).get_center().x-w/2.0,top-12),Vector2(w,11))
	if i==1:
		# L-21: P2's tag moves up by its own height when it would overlap P1's.
		for own in cabinet_marks(0):
			if cabinet_tag_rect(0,own).intersects(tag): tag.position.y-=tag.size.y
	return tag

func shelf_label_rect(cell: Dictionary,label: String) -> Rect2:
	# A prep spot's name tag sits just above the spot's hit rect, so it never covers that spot's icon.
	var r=screen_rect(cell.rect)
	var w=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x+6
	return Rect2(Vector2(r.get_center().x-w/2.0,r.position.y-12),Vector2(w,11))

func draw_cabinet_tags():
	# T21 L-21: the selection tags (selected bottle, or "E open") are drawn last in the room, after players,
	# markers, guests, guest tags, held items, prep tags and floating feedback. They stay opaque so nothing
	# shows through; the "E open" tag uses a paler fill.
	for i in range(2):
		var color=MINT if i==0 else ROSE
		for mark in cabinet_marks(i):
			var tag=cabinet_tag_rect(i,mark)
			art.rounded(self,tag,color if mark.alpha>=1.0 else color.lerp(CREAM,0.55),BarArt.PLUM,2)
			text(tag.position+Vector2(3,9),mark.label,BarArt.PLUM,9)

func draw_shelf_labels():
	# Prep-spot name tags, drawn after the players so the P1/P2 markers never hide them.
	for i in range(2):
		var color=MINT if i==0 else ROSE
		if game.players[i].cabinetOpen: continue
		var cell=game.map.shelf_at(game.players[i].position)
		if cell.is_empty(): continue
		var name=game.ingredient_name(cell.ingredient)
		var tag=shelf_label_rect(cell,name)
		art.rounded(self,tag,color,BarArt.PLUM,2)
		text(tag.position+Vector2(3,9),name,BarArt.PLUM,9)

func draw_service():
	draw_set_transform(Vector2(158,0))
	# Furniture textures are fitted to the same rectangles used by collisions.
	art.room(self)
	text(Vector2(36,88),"The evening room",CREAM)
	text(Vector2(505,88),"Open 20-00",AMBER)
	for fixture in game.map.colliders:
		var r=Rect2(world(fixture.rect.position),fixture.rect.size*0.5)
		# L-20: in Pilot the bottle counter is drawn as the liquor cabinet with its 6x2 compartments.
		if game.pilot and fixture.id=="return": art.cabinet(self,r,game.map.cabinet_cells().map(func(cell):return screen_rect(cell.rect)))
		else: art.fixture(self,fixture,r)
		if fixture.id.begins_with("seat-"):
			var state=game.seat_state(fixture.id)
			if not game.dirty_cup_at_seat(state).is_empty(): draw_cup(r.get_center()+Vector2(-4,-8),WOOD,true)
		if fixture.label!="":
			var label=fixture.label.capitalize() if fixture.label!="POS" else "POS"
			var label_width=minf(r.size.x-4,font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x+6)
			var plate=Rect2(r.position+Vector2(2,r.size.y-12),Vector2(label_width,11))
			art.rounded(self,plate,Color("583747"),BarArt.PLUM,2)
			text(plate.position+Vector2(3,9),label,CREAM,9)
	text(Vector2(42,368),"Work",MUTED)
	text(Vector2(227,285),"Passage",AMBER)
	if game.pilot: draw_shelves()
	draw_order.clear(); draw_order.append("shelves")
	for t in game.seats:
		if t.state not in ["Occupied","Eating"]: continue
		var o=game.find_order(t.orderId)
		var target=game.map.by_id(t.id)
		var p=game.map.route_position(o.customerRoute,(game.seconds-o.walkStartedAt)/3.0) if game.seconds<o.seatedAt else target.customer
		draw_person(p,[Color("b9956d"),Color("9681b2"),Color("799cb3")][int(o.customerNumber-1)%3])
		var at=world(p)
		text(at+Vector2(-9,-22),"#%02d" % o.customerNumber,CREAM)
		if o in game.queue:
			var patience=game.patience(o)
			draw_rect(Rect2(at+Vector2(-12,-19),Vector2(24,3)),INK)
			draw_rect(Rect2(at+Vector2(-12,-19),Vector2(roundi(24*patience.fraction),3)),RED if patience.fraction<=0.2 else AMBER if patience.fraction<=0.5 else MINT)
	draw_order.append("guests")
	for i in range(2):
		var p=game.players[i]
		draw_person(p.position,MINT if i==0 else ROSE,p.id,previous_inputs[i].get("move",Vector2.ZERO)!=Vector2.ZERO)
		var c=game.held_by(p.id)
		if c.get("kind","")=="shaker": draw_shaker(world(p.position)+Vector2(7,-3),c)
		elif not c.is_empty(): draw_cup(world(p.position)+Vector2(7,-1),MINT if c.recipe=="tap-water" else AMBER,c.get("dirty",false))
		var nearby=game.map.nearby(p.position,game.map.stations)
		var seat=game.map.nearby_seat(p.position)
		if not seat.is_empty(): nearby=seat
		if game.map.nearby_pos(p.position): nearby=game.map.pos
		if not nearby.is_empty(): text(world(p.position)+Vector2(-18,25),(nearby.label.capitalize() if nearby.label!="POS" else "POS"),MINT if i==0 else ROSE)
	draw_order.append("players")
	for c in game.items:
		if c.holder is String and c.holder.begins_with("slot-"):
			if c.get("kind","")=="shaker": draw_shaker(world(game.map.by_id(c.holder).rect.get_center())+Vector2(3,-11),c)
			else: draw_cup(world(game.map.by_id(c.holder).rect.get_center())+Vector2(3,-9),MINT if c.get("recipe","")=="tap-water" else AMBER,c.get("dirty",false))
	if game.pilot: draw_shelf_labels()
	draw_order.append("shelf_labels")
	if not reduced_motion:
		for f in flash:
			var p=game.players[f.player-1]
			text(world(p.position)+Vector2(-28,-35-roundi((0.7-(f.until-anim))*8)),f.text,AMBER)
	draw_order.append("flash")
	if game.pilot: draw_cabinet_tags()
	draw_order.append("cabinet_tags")
	draw_set_transform(Vector2.ZERO)
	draw_context_hints()
	draw_floating_dialogues()
	if game.pos_owner:
		buttons.clear()
		draw_pos()
	draw_guest_feedback()
	if customer_mode=="agent" and game.comparison.is_empty(): text(Vector2(16,76),agent_connection_status(),AMBER,10)
	if game.guessing(): text(Vector2(16,59),"J diary   E greet, got it, take, place, pour, serve   R ask, add   Q shake   Esc pause",MUTED)
	elif game.pilot: text(Vector2(16,59),"J diary   E/Enter take, place, pour, serve   R/Right Shift add   Q/Slash shake   Esc pause",MUTED)
	else: text(Vector2(16,59),"J diary   E/Enter use   R/Shift take/place   Q/Slash pass   Esc pause",MUTED)

func agent_connection_status() -> String:
	var replies=0
	var fallbacks=0
	var last="Awaiting first conversation" if provider.configured() else provider.configuration_issue()
	for event in game.records:
		if event.type=="customer_agent_reply": replies+=1; last="Model reply accepted"
		elif event.type=="customer_agent_fallback": fallbacks+=1; last=event.reason
		elif event.type=="guess_dialogue":
			if event.get("source")=="model": replies+=1; last="Model line accepted"
			elif event.get("reason") in ["missing-config","call-cap","reservation-cap","input-cap","timeout","network-error","invalid-json","illegal-clue","banned-content","stale"]: fallbacks+=1; last=event.reason
	if not game.pending.is_empty() or not game.reaction_tasks.is_empty(): last="Waiting for model"
	return "Guest AI: %d live / %d fallback | %s" % [replies,fallbacks,last]

func guest_feedback() -> Array:
	# Every waiting guest has an unobstructed marker, even under a dialogue card.
	var markers=[]
	var width=936.0/maxi(1,game.queue.size())
	for i in range(game.queue.size()):
		var order=game.queue[i]
		var wait=game.patience(order)
		markers.append({"orderId":order.id,"rect":Rect2(16+i*width,80,width-8,26),"fraction":wait.fraction,"remaining":wait.seconds,"label":"#%02d / %s / %ds" % [order.customerNumber,game.map.by_id(order.seatId).label.capitalize(),ceili(wait.seconds)]})
	return markers

func draw_guest_feedback():
	for marker in guest_feedback():
		var rect=marker.rect
		draw_rect(rect,INK)
		text(rect.position+Vector2(8,12),marker.label,CREAM)
		var color=RED if marker.fraction<=0.2 else AMBER if marker.fraction<=0.5 else MINT
		draw_rect(Rect2(rect.position+Vector2(8,18),Vector2(rect.size.x-16,4)),RAISED)
		draw_rect(Rect2(rect.position+Vector2(8,18),Vector2(roundi((rect.size.x-16)*marker.fraction),4)),color)

func conversation_for_player(i: int) -> Dictionary:
	var near=game.map.nearby_seat(game.players[i].position)
	var nearby={}
	for order in game.queue:
		var owner=order.get("talk",order.get("conversation",{})).get("owner",0)
		if owner==i+1 and order.prepStep==0: return order
		if owner in [0,i+1] and order.seatId==near.get("id","") and order.prepStep==0: nearby=order
	return nearby

func dialogue_rect(i: int,order: Dictionary) -> Rect2:
	var anchor=world(game.map.by_id(order.seatId).customer)+Vector2(158,0)
	var x=clampf(anchor.x-150,16,164) if i==0 else clampf(anchor.x-150,496,644)
	return Rect2(x,clampf(anchor.y+26 if anchor.y<220 else anchor.y-150,112,350),300,132)

func floating_dialogues() -> Array:
	var cards=[]
	for i in range(2):
		var order=conversation_for_player(i)
		if not order.is_empty(): cards.append({"player":i+1,"order":order,"rect":dialogue_rect(i,order)})
	return cards

func compact_dialogue(order: Dictionary) -> Dictionary:
	var line=order.get("dialogue",{}).get("text","")
	var pending=order.get("customerReplyPending",false)
	if game.guessing(): return {"text":line,"pages":dialogue_text_pages(line),"choices":[],"pending":pending}
	return {"text":line,"pages":dialogue_text_pages(line),"choices":[] if pending else Conversation.choices(game,order),"pending":pending}

func draw_floating_dialogues():
	for card in floating_dialogues():
		var i=card.player-1
		var current=card.order
		var rect=card.rect
		var at=rect.position
		var color=MINT if i==0 else ROSE
		var anchor=world(game.map.by_id(current.seatId).customer)+Vector2(158,0)
		draw_line(anchor,Vector2(clampf(anchor.x,rect.position.x+14,rect.end.x-14),rect.position.y if anchor.y<rect.position.y else rect.end.y),color,1)
		panel(rect,color)
		text(at+Vector2(10,15),"P%d" % [i+1],color,10)
		var view=compact_dialogue(current)
		var page=dialogue_pages[i]%view.pages.size()
		draw_wrapped(at+Vector2(10,34),view.pages[page],280,CREAM,12,3)
		if view.pages.size()>1:
			var reader=i
			button(Rect2(at+Vector2(224,3),Vector2(66,18)),("T " if i==0 else "P ")+"%d/%d" % [page+1,view.pages.size()],func():dialogue_pages[reader]+=1,AMBER)
		for n in range(view.choices.size()):
			var choice=n
			var oid=current.id
			var rev=current.conversation.revision
			var pid=i+1
			var key=("F" if n==0 else "G") if i==0 else ("K" if n==0 else "L") if router.modes[1]=="keyboard" else ("LB" if n==0 else "RB")
			button(Rect2(at+Vector2(10,79+n*24),Vector2(280,22)),"["+key+"] "+choice_label(view.choices[n]),func():click_choice(pid,oid,rev,choice+1),color)
		if game.guessing():
			draw_guess_choices(i,current,at,color)
			continue
		if view.choices.is_empty(): text(at+Vector2(10,107),"Waiting for reply…" if view.pending else "E / Enter / A to confirm",AMBER)

func action_keys(i: int) -> Array:
	# [E-role key, R-role key] labels for this player's current device.
	if i==0: return ["E","R"]
	return ["Enter","R-Shift"] if router.modes[1]=="keyboard" else ["A","X"]

func clue_chips(order: Dictionary) -> String:
	return "  ".join(order.get("clues",[]).map(func(k): return "["+k.keyword+"]"))

func draw_guess_choices(i: int,order: Dictionary,at: Vector2,color: Color):
	# Two choices: take the order, or ask for one more clue (costs patience).
	var keys=action_keys(i)
	text(at+Vector2(10,74),clue_chips(order),AMBER,11)
	var pid=i+1
	if not order.has("talk"):
		button(Rect2(at+Vector2(10,82),Vector2(280,22)),"[%s] Greet" % keys[0],func():queued_choices[pid]={"interact":true},color)
		return
	if order.talk.owner!=pid: text(at+Vector2(10,107),"Your partner is taking this order",MUTED); return
	var left=int(game.rules.maxAsks)-int(order.asks)
	if order.get("customerReplyPending",false):
		# T20 LD-06: while the guest is speaking R waits; E interrupts at the ask cost.
		button(Rect2(at+Vector2(10,82),Vector2(280,22)),"[%s] Got it (interrupt, -%ds)" % [keys[0],int(game.rules.askPatienceCost)],func():queued_choices[pid]={"interact":true},color)
		button(Rect2(at+Vector2(10,106),Vector2(280,22)),"Guest is speaking…",func():pass,color,false,true)
		return
	button(Rect2(at+Vector2(10,82),Vector2(280,22)),"[%s] Got it" % keys[0],func():queued_choices[pid]={"interact":true},color)
	if game.has_named_drink(order): return
	button(Rect2(at+Vector2(10,106),Vector2(280,22)),("[%s] Could you tell me more? (%d left, -%ds)" % [keys[1],left,int(game.rules.askPatienceCost)]) if left>0 else "No more questions",func():queued_choices[pid]={"pickup":true},color,false,left<=0)

func guess_hint(cup: Dictionary,order: Dictionary) -> String:
	# Only what the players know: the clues and what is in the glass.
	var clues="Clues: "+clue_chips(order)+"  /  " if not order.get("clues",[]).is_empty() else ""
	if cup.get("rejected",false): return clues+"Handed back: pour out at the sink, or serve another guest (E)"
	if int(cup.get("prepStep",0))<3: return clues+"Add ice (R)"
	if cup.consumed.is_empty(): return clues+"Iced glass: add ingredients (R), or pour from the shaker"
	var parts=[]
	for k in cup.consumed: parts.append("%s %d" % [game.ingredient_name(k),cup.consumed[k]])
	var made=cup.get("recipe","")
	return clues+", ".join(parts)+(" = "+game.MENU[made].name+" (serve with E)" if made!="" else "")

func free_shaker_hint(s: Dictionary) -> String:
	if s.consumed.is_empty(): return "Shaker: add ingredients at the shelves (R)"
	var parts=[]
	for k in s.consumed: parts.append("%s %d" % [game.ingredient_name(k),s.consumed[k]])
	if s.shaken: return "Shaker: "+", ".join(parts)+" / shaken: E on an iced glass to pour"
	return "Shaker: "+", ".join(parts)+" / Q to shake  %d/%d" % [s.progress,game.SHAKES_REQUIRED]

func draw_context_hints():
	for i in range(2):
		var color=MINT if i==0 else ROSE
		var at=Vector2(16+i*474,494)
		draw_rect(Rect2(at,Vector2(458,42)),INK)
		if game.pilot: text(at+Vector2(8,14),"P%d%s" % [i+1,pilot_here_text(i)],color)
		else: text(at+Vector2(8,14),"P%d / %s" % [i+1,router.recipes[i]],color)
		# All required materials remain readable rather than clipping late recipes.
		draw_wrapped(at+Vector2(8,28),context_hint(i),442,MUTED,10,2)

func context_hint(i: int) -> String:
	# Second hint line for player i.
	var cup=game.held_by(i+1)
	if cup.is_empty():
		var slot=game.map.nearby(game.players[i].position,game.map.slots)
		for item in game.items:
			if is_same(item.holder,slot.get("id","")): cup=item; break
	var hint=("Stand at an ingredient / R add" if i==0 else "Stand at an ingredient / Right Shift add (Pad X)") if game.pilot else ("V/C select / E add" if i==0 else "I/O select / Enter add (Pad y/a)")
	if cup.get("kind","")=="shaker": hint=free_shaker_hint(cup) if game.guessing() else shaker_hint(cup)
	elif cup.get("dirty",false): hint="Dirty cup / wash at sink"
	elif not cup.is_empty():
		var order=game.find_order(cup.get("orderId",""))
		if not order.is_empty() and game.guessing(): hint=guess_hint(cup,order) if int(order.prepStep)>=2 else "Take a glass (E)"
		elif not order.is_empty():
			var step=clampi(int(order.prepStep),0,8)
			hint=["Greet guest","Take glass","Add ice","Add ingredients","Place + mix","Pour","Finish","Deliver to guest", "Wash at sink"][step]
			if game.pilot:
				hint=["Greet guest (E)","Take glass (E)","Add ice (R)","Add ingredients (R)","Shake the shaker (Q)","Pour from the shaker (E)","Finish (R)","Deliver to guest (E)","Wash at sink (E)"][step]
			if game.pilot and step==3 and game.MENU[order.drink].get("mixing","")=="shake":
				hint="Shaker drink: put the glass on the bench (E), then fill the shaker at each ingredient (R)"
			elif game.pilot and step in [3,6]:
				var remaining=game.remaining_ingredients(cup,order,step)
				var parts=[]
				for k in remaining:
					if remaining[k]>0: parts.append("%s %d" % [game.ingredient_name(k),remaining[k]])
				hint=("Add: " if step==3 else "Finish: ")+", ".join(parts) if not parts.is_empty() else "Use to continue"
		elif cup.get("kind","")=="courtesy": hint="Water for a waiting guest"
	if game.map.nearby_pos(game.players[i].position):
		var pos_key="A" if router.modes[i]=="gamepad" else "E" if i==0 else "Enter"
		if game.pos_owner==0: hint="Open POS (%s)" % pos_key
		elif game.pos_owner!=i+1: hint="POS in use by P%d" % game.pos_owner
	if game.pilot and game.players[i].cabinetOpen: hint=cabinet_controls(i)
	# L-22: in cabinet reach with the cabinet closed, offer only opening it (no R/add wording).
	elif game.pilot and game.map.cabinet_reach(game.players[i].position): hint="E open cabinet" if i==0 else "Enter open cabinet (Pad A)"
	return hint

func pilot_here_text(i: int) -> String:
	# What the player would use: the selected cabinet bottle while open, else the prep spot in reach.
	var p=game.players[i]
	if p.cabinetOpen:
		var cell=game.map.cabinet_cell(p.cabinetCell)
		return " / %s / stock %d" % [game.ingredient_name(cell.ingredient),game.stock.get(cell.ingredient,0)]
	if game.map.cabinet_reach(p.position): return " / Liquor cabinet (%s open)" % ("A" if router.modes[i]=="gamepad" else "E" if i==0 else "Enter")
	var spot=game.map.shelf_at(p.position)
	if spot.is_empty(): return ""
	return " / %s / stock %d" % [game.ingredient_name(spot.ingredient),game.stock.get(spot.ingredient,0)]

func cabinet_controls(i: int) -> String:
	# L-17: the open cabinet's controls replace the "Stand at an ingredient" hint.
	if router.modes[i]=="gamepad": return "Stick / D-pad choose · X add · A close"
	return "WASD choose · R add · E close" if i==0 else "Arrows choose · Right Shift add · Enter close"

func shaker_hint(s: Dictionary) -> String:
	if game.shaker_stale(s): return "Old shaker contents / E at the sink to empty"
	var o=game.find_order(s.orderId) if s.orderId!="" else game.shaker_candidate()
	if o.is_empty(): return "Shaker / for shaken drinks only: take a glass and ice first"
	var label="Shaker for %s %s" % [game.label(o),game.MENU[o.drink].name]
	match int(o.prepStep):
		3:
			var parts=[]
			var remaining=game.shaker_remaining(o,s)
			for k in remaining: parts.append("%s %d" % [game.ingredient_name(k),remaining[k]])
			return label+" / R add: "+", ".join(parts)
		4: return label+" / press Q to shake  %d/%d" % [s.progress,game.SHAKES_REQUIRED]
		5: return label+" / shaken: E on the glass to pour"
	return label

func dialogue_text_pages(line: String) -> Array:
	var lines=wrap_lines(line,280,12)
	var pages=[]
	for i in range(0,lines.size(),3): pages.append("\n".join(lines.slice(i,mini(i+3,lines.size()))))
	return pages if not pages.is_empty() else [""]

func choice_label(choice: Dictionary) -> String:
	var drink=game.MENU.get(choice.get("drink",""),{}).get("name","")
	return {"ask":"Ask about tastes","suggest":"Suggest "+drink,"explain":"Explain "+drink,"keep":"Respect original choice","finish":"Take the order","clarify":"Clarify "+drink,"recall":"Recall verified liking"}.get(choice.id,choice.text)

func click_choice(id: int,order_id: String,rev: int,choice: int):
	if paused or not focused or router.modes[id-1]=="agent": return
	# Queue an input edge for the next shared simulation tick; never mutate rules here.
	queued_choices[id]={"choiceOrderId":order_id,"choiceRevision":rev,"choice":choice}

var queued_choices: Dictionary={}

func draw_pos():
	var owner=game.pos_owner
	panel(Rect2(112,144,520,274),AMBER)
	text(Vector2(128,169),"P%d / POS terminal" % owner,AMBER)
	text(Vector2(128,190),"Cash $%d" % game.cash,MUTED)
	text(Vector2(348,190),"Current stock",AMBER)
	var keys=game.unlocked_ingredients() if game.pilot else game.stock.keys()
	var per_column=ceili(keys.size()/2.0)
	for i in range(keys.size()):
		var key=keys[i]
		var x=348+int(i/per_column)*133
		var y=212+(i%per_column)*16
		text(Vector2(x,y),game.ingredient_name(key),MUTED)
		text(Vector2(x+103,y),str(game.stock[key]),CREAM)
	var labels=[]
	for i in range(game.menu_options().size()): labels.append(menu_preset_label(i))
	var end_row=labels.size()
	labels.append_array(["End shift now","Close POS"])
	for i in range(labels.size()):
		var row=i
		button(Rect2(128,207+i*29,204,24),labels[i],func():pos_row=row; pos_confirm(),RED if i==end_row else CREAM,pos_row==i)

func recipe_book_available() -> bool:
	return started and game.pilot and (game.phase=="planning" or game.active())

func close_recipe_book():
	if recipe_book_tween: recipe_book_tween.kill()
	recipe_book_page=-1
	recipe_book_turn=1.0
	queue_redraw()

func turn_recipe_page(page: int):
	if not recipe_book_available() or paused or not focused: return
	if page<0 or page>=game.unlocked_drinks().size() or page==recipe_book_page: return
	if recipe_book_tween: recipe_book_tween.kill()
	diary=false
	recipe_book_previous=recipe_book_page
	recipe_book_page=page
	recipe_book_turn=1.0 if reduced_motion else 0.0
	if not reduced_motion:
		recipe_book_tween=create_tween()
		recipe_book_tween.tween_property(self,"recipe_book_turn",1.0,0.30)
	queue_redraw()

func draw_recipe_book_button():
	var rect=Rect2(910,9,38,30)
	art.button_base(self,rect,true)
	var spine=Vector2(929,29)
	for side in [-1,1]:
		var leaf=PackedVector2Array([spine+Vector2(0,-12),spine+Vector2(side*9,-15),spine+Vector2(side*9,-3),spine])
		draw_colored_polygon(leaf,BOOK_PAPER)
		leaf.append(leaf[0])
		draw_polyline(leaf,BOOK_INK,1.5,true)
		draw_line(spine+Vector2(side*3,-8),spine+Vector2(side*7,-10),BOOK_INK,1,true)
	if rect.has_point(get_global_mouse_position()):
		draw_rect(Rect2(805,45,143,24),INK)
		text(Vector2(815,61),"Recipe book",CREAM)
	buttons.append({"rect":rect,"label":"Recipe book","action":func():turn_recipe_page(0)})

func recipe_book_steps(drink: String) -> Array:
	var shaken=game.MENU[drink].mixing=="shake"
	var garnish=recipe_portions(game.stage_ingredients(drink,6))
	var steps=["Take a glass at Glasses. Add ice at Ice."]
	if shaken:
		steps.append("Set the iced glass on the workbench. Pick up the shaker.")
		steps.append("Add the mix ingredients to the shaker.")
		steps.append("Shake %d times, then interact with the glass to pour." % game.SHAKES_REQUIRED)
		steps.append("Put the shaker down and pick up the glass.")
	else:
		steps.append("Add the mix ingredients directly to the iced glass at their shelves.")
	if not garnish.is_empty(): steps.append("Hold the glass and add the finishing ingredients.")
	steps.append("Serve the finished drink to the guest.")
	return steps

func draw_recipe_book():
	var drinks=game.unlocked_drinks()
	var shown_page=recipe_book_previous if recipe_book_previous>=0 and recipe_book_turn<0.5 else recipe_book_page
	var drink=drinks[shown_page]
	var entry=game.MENU[drink]
	draw_rect(Rect2(0,43,960,497),Color(0.12,0.05,0.10,0.65))
	art.rounded(self,Rect2(103,76,754,398),PANEL,WOOD,10)
	draw_rect(Rect2(115,85,730,372),Color("c59b74"))
	draw_rect(Rect2(117,82,726,369),BOOK_PAPER)
	draw_rect(Rect2(474,82,12,369),Color("dbbc95"))
	draw_line(Vector2(480,84),Vector2(480,449),Color("bd956f"),1)
	var accent=Color("894c54")
	var y=113.0
	text(Vector2(144,y),"Recipe book",accent,13)
	y+=39
	text(Vector2(144,y),entry.name,BOOK_INK,26)
	y+=28
	text(Vector2(144,y),"Shaken" if entry.mixing=="shake" else "Built in the glass",accent,13)
	y+=35
	text(Vector2(144,y),"Mix ingredients",BOOK_INK,15)
	for ingredient in recipe_portions(game.stage_ingredients(drink,3)):
		y+=22
		text(Vector2(144,y),ingredient,BOOK_INK,13)
	var garnish=recipe_portions(game.stage_ingredients(drink,6))
	if not garnish.is_empty():
		y+=31
		text(Vector2(144,y),"Finish",BOOK_INK,15)
		for ingredient in garnish:
			y+=22
			text(Vector2(144,y),ingredient,BOOK_INK,13)
	text(Vector2(510,120),"Preparation",BOOK_INK,20)
	y=151
	var steps=recipe_book_steps(drink)
	for i in range(steps.size()):
		text(Vector2(510,y),str(i+1),accent,13)
		y+=draw_wrapped(Vector2(532,y),steps[i],281,BOOK_INK,13,3)+8
	text(Vector2(510,399),"Take / place / pour / serve   E · Enter · A",accent,11)
	text(Vector2(510,417),"Add   R · Right Shift · X     Shake   Q · / · B",accent,11)
	if recipe_book_turn<1.0: draw_recipe_book_turn()
	text(Vector2(449,444),"%d / %d" % [recipe_book_page+1,drinks.size()],BOOK_INK,12)
	button(Rect2(126,427,100,27),"Previous",func():turn_recipe_page(recipe_book_page-1),CREAM,false,recipe_book_page==0)
	button(Rect2(734,427,100,27),"Next",func():turn_recipe_page(recipe_book_page+1),CREAM,false,recipe_book_page==drinks.size()-1)
	button(Rect2(763,48,87,25),"Close book",close_recipe_book)

func draw_recipe_book_turn():
	var opening=recipe_book_previous<0
	var direction=1.0 if recipe_book_page>=recipe_book_previous else -1.0
	var width=cos(recipe_book_turn*PI)*direction*360.0
	if absf(width)<1.0: return
	var lift=sin(recipe_book_turn*PI)*12.0
	var leaf=PackedVector2Array([Vector2(480,82),Vector2(480+width,82-lift),Vector2(480+width,451-lift),Vector2(480,451)])
	var color=PANEL if opening and recipe_book_turn<0.5 else Color("ead3ab")
	draw_colored_polygon(leaf,color)
	leaf.append(leaf[0])
	draw_polyline(leaf,WOOD,1.0,true)

func menu_preset_label(index: int) -> String:
	if not game.pilot: return ["Gin + water","Whiskey + water","All three drinks"][index]
	if index==game.menu_options().size()-1: return "All unlocked"
	if index==0: return "Starter drinks"
	if index==1: return game.MENU[game.new_drinks().back()].name+" + Water"
	return "Custom"

func draw_diary():
	panel(Rect2(96,80,768,408),WOOD)
	text(Vector2(120,112),"The shared diary",AMBER,20)
	text(Vector2(120,135),"Heard clues and verified outcomes / the Shift continues",MUTED)
	var rows_diary=game.public_diary()
	if rows_diary.is_empty(): text(Vector2(120,175),"Greet a guest to begin your notes.",MUTED)
	var page_size=3
	var pages=maxi(1,ceili(float(rows_diary.size())/page_size))
	diary_page=clampi(diary_page,0,pages-1)
	for i in range(diary_page*page_size,mini(rows_diary.size(),(diary_page+1)*page_size)):
		var r=rows_diary[i]
		var y=170+(i%page_size)*91
		text(Vector2(120,y),r.name+" / familiarity %d" % r.familiarity,MINT)
		draw_wrapped(Vector2(120,y+19),r.clue,710,CREAM,10,2)
		var line=""
		for e in r.encounters: line+="Day %d %s %s. " % [e.day,e.drink,e.outcome]
		draw_wrapped(Vector2(120,y+53),line if line!="" else "No completed encounters yet.",710,MUTED,10,2)
	button(Rect2(120,444,116,25),"< Previous",func():diary_page=maxi(0,diary_page-1),MUTED)
	text(Vector2(254,462),"%d / %d" % [diary_page+1,pages],MUTED)
	button(Rect2(348,444,116,25),"Next >",func():diary_page=mini(pages-1,diary_page+1),MUTED)
	button(Rect2(664,444,172,25),"J / close",func():diary=false,AMBER)

func summary_rows() -> Array:
	# LD-14: Pilot guess ordering only; rows are the engine's receipt values.
	if not game.pilot or not game.guessing() or game.receipts.is_empty(): return []
	if game.phase!="result": return game.receipts.back().get("guests",[])
	var all=[]
	for r in game.receipts:
		all.append({"header":"Day %d" % r.day})
		all.append_array(r.get("guests",[]))
	return all

func summary_layout() -> Dictionary:
	var count=summary_rows().size()
	var visible=int(SUMMARY_WINDOW.size.y/SUMMARY_ROW)
	return {"window":SUMMARY_WINDOW,"visible":visible,"first":summary_scroll,"maxFirst":maxi(0,count-visible),"rows":count,"button":SUMMARY_BUTTON,"totals":SUMMARY_TOTALS}

func scroll_summary(delta: int):
	# Presentation only: never sends a command or changes game state.
	summary_scroll=clampi(summary_scroll+delta,0,summary_layout().maxFirst)
	queue_redraw()

func summary_scroll_input(i: int,input: Dictionary):
	if router.modes[i]=="agent": return
	var y=signf(input.move.y) if absf(input.move.y)>0.5 else 0.0
	var before=previous_inputs[i].move.y
	var prev=signf(before) if absf(before)>0.5 else 0.0
	if y!=0 and y!=prev: scroll_summary(int(y))

func fit_text(line: String,width: float,size: int=10) -> String:
	if font==null or font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=width: return line
	var shown=line
	while shown!="" and font.get_string_size(shown+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width: shown=shown.left(-1)
	return shown+"…"

const SUMMARY_COLUMNS=[["Guest",132,100],["Wanted",236,112],["Served",352,176],["Result",532,54],["Asks",590,30],["Tip",624,200]]

func draw_summary_list():
	var rows_s=summary_rows()
	var lay=summary_layout()
	var win: Rect2=lay.window
	for c in SUMMARY_COLUMNS: text(Vector2(c[1],win.position.y-5),c[0],AMBER,10)
	draw_rect(win,Color(0.05,0.04,0.08,0.55))
	if rows_s.is_empty(): text(win.position+Vector2(8,15),"No guests today.",MUTED,10)
	# Whole rows only, so nothing is drawn outside the window.
	for k in range(lay.visible):
		var idx=lay.first+k
		if idx>=rows_s.size(): break
		var r=rows_s[idx]
		var y=win.position.y+k*SUMMARY_ROW+14
		if r.has("header"): text(Vector2(132,y),r.header,AMBER,10); continue
		var values=[r.guest,r.wanted,r.servedText,r.resultText,str(r.asks),r.tipText]
		for c in range(values.size()):
			text(Vector2(SUMMARY_COLUMNS[c][1],y),fit_text(values[c],SUMMARY_COLUMNS[c][2]-4),CREAM if c!=1 else MINT,10)
	if rows_s.size()>lay.visible:
		var track=Rect2(win.end.x-5,win.position.y+2,3,win.size.y-4)
		draw_rect(track,RAISED)
		var h=maxf(8.0,track.size.y*lay.visible/rows_s.size())
		var at=track.position.y+(track.size.y-h)*lay.first/maxf(1,lay.maxFirst)
		draw_rect(Rect2(track.position.x,at,3,h),AMBER)

func draw_settlement():
	art.background(self)
	art.receipt(self)
	draw_header()
	if game.pilot and game.guessing():
		draw_guess_settlement(); return
	text(Vector2(130,110),"The week in review" if game.phase=="result" else "Closing the bar",AMBER,20)
	var receipt=game.receipts.back()
	text(Vector2(130,146),game.result if game.phase=="result" else "Day %02d receipt" % game.day,CREAM,20)
	var total=game.totals() if game.phase=="result" else receipt
	var labels=["Sales       $%d" % total.sales,"Purchases   $%d" % total.purchases,"Rent        $%d" % total.rent,"Profit      $%d" % total.profit]
	for i in range(4): text(Vector2(130,190+i*34),labels[i],CREAM,20 if i==3 else 10)
	text(Vector2(500,190),"Shared cash $%d" % game.cash,MINT,20)
	text(Vector2(500,228),"Today lost %d / unserved %d" % [receipt.lost,receipt.unserved],MUTED)
	text(Vector2(500,254),"Dirty seats %d" % receipt.dirtySeats,MUTED)
	draw_wrapped(Vector2(500,285),"Unwashed cups stay dirty into tomorrow. A new evening does not reset your guests' history.",310,MUTED)
	button(Rect2(290,386,380,36),"Back to setup" if game.phase=="result" else "E / Enter / next day",reset_game if game.phase=="result" else func():do_command({"type":"next"}),AMBER)
	text(Vector2(130,458),"%d payments / %d daily receipts" % [game.payments.size(),game.receipts.size()],MUTED)

func draw_guess_settlement():
	# T20 LD-14: scroll window at the top, the original totals fixed below, button unchanged.
	text(Vector2(130,106),"The week in review" if game.phase=="result" else "Closing the bar",AMBER,20)
	text(Vector2(520,106),game.result if game.phase=="result" else "Day %02d receipt" % game.day,CREAM,20)
	draw_summary_list()
	var receipt=game.receipts.back()
	var total=game.totals() if game.phase=="result" else receipt
	var t: Rect2=SUMMARY_TOTALS
	var labels=["Sales       $%d" % total.sales,"Purchases   $%d" % total.purchases,"Rent        $%d" % total.rent]
	for i in range(3): text(t.position+Vector2(6,14+i*18),labels[i],CREAM,10)
	text(t.position+Vector2(6,82),"Profit      $%d" % total.profit,CREAM,20)
	text(t.position+Vector2(376,18),"Shared cash $%d" % game.cash,MINT,20)
	text(t.position+Vector2(376,40),"Today lost %d / unserved %d" % [receipt.lost,receipt.unserved],MUTED)
	text(t.position+Vector2(376,58),"Dirty seats %d" % receipt.dirtySeats,MUTED)
	draw_wrapped(t.position+Vector2(376,76),"Unwashed cups stay dirty into tomorrow. A new evening does not reset your guests' history.",330,MUTED,10,2)
	button(SUMMARY_BUTTON,"Back to setup" if game.phase=="result" else "E / Enter / next day",reset_game if game.phase=="result" else func():do_command({"type":"next"}),AMBER)
	text(Vector2(130,458),"%d payments / %d daily receipts" % [game.payments.size(),game.receipts.size()],MUTED)

# --- T22 held-cup panels (design/HELD-CUP-PANEL-SPEC.md v2: H1-A, H2, H3, H4, H5-A, H6-A, H7-C) ---
# held_cup_view() is pure: it only reads the held item (and, outside guess mode, the public order
# drink). The drawing uses nothing but the view. Guess mode never reads the order's drink, recipe,
# ingredients, price, target, clues or match, nor the remaining/stage/identify helpers (CP-12).
const CUP_PANELS=[Rect2(4,108,96,103),Rect2(860,108,96,103)]
const CUP_BODY=Rect2(8,22,32,54)
const CUP_RIM=Rect2(8,14,32,8)
const CUP_ICE=Rect2(8,76,32,9)
const CUP_GROW_SLOTS=6
const CUP_LABEL_WIDTH=88.0
const CUP_HEADER_WIDTH=86.0
const CUP_ICE_COLOUR=Color("e8f4f8")
const CUP_WATER_COLOUR=Color("8fc9e8")
const CUP_LEAF=Color("6cbf3a")
var held_cup_drawn: Array=[]
var held_cup_primitives: Array=[]
var cup_recording=-1

func cup_rim_set() -> Array:
	# CP-07: garnish (rim) ingredients never count as body segments.
	return game.garnish_ingredients if game.pilot else ["garnish"]

func cup_body_count(drink: String) -> int:
	# CP-08 display helper from the catalog only.
	var rim=cup_rim_set()
	var n=0
	for k in game.MENU[drink].recipe:
		if not k in rim: n+=int(game.MENU[drink].recipe[k])
	return n

func cup_customer_number(order_id: String) -> String:
	# CP-06/CP-12: customerNumber is the only order field read in every mode.
	var order=game.find_order(order_id)
	return "" if order.is_empty() else "#%02d" % int(order.customerNumber)

func public_cup_segments(item: Dictionary) -> int:
	# Standard and Pilot recommend only: the order's drink is public there (CP-08, CP-12).
	var order=game.find_order(String(item.get("orderId","")))
	if order.is_empty() or not game.MENU.has(String(order.get("drink",""))): return 0
	return cup_body_count(String(order.drink))

func guess_cup_segments(item: Dictionary) -> int:
	# H7-C: grow (0) until the player's own mix forms a recipe (engine-set item.recipe), then fit it.
	var formed=String(item.get("recipe",""))
	if formed!="" and formed!="tap-water" and game.MENU.has(formed): return cup_body_count(formed)
	return 0

func cup_label(item: Dictionary) -> String:
	# CP-11 (H2): what the glass is, from the engine's item.recipe; never computed here.
	var formed=String(item.get("recipe",""))
	if formed=="" or formed=="tap-water" or not game.MENU.has(formed): return ""
	return "= "+String(game.MENU[formed].name)

func fit_cup_label(label: String) -> String:
	# CP-11: drop "= " past 88 px, then truncate with "…".
	if label=="" or font==null: return label
	if font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x<=CUP_LABEL_WIDTH: return label
	return fit_text(label.trim_prefix("= "),CUP_LABEL_WIDTH,10)

func held_cup_view(i: int) -> Dictionary:
	if game==null or i<0 or i>=game.players.size(): return {}
	var item=game.held_by(game.players[i].id)
	if item.is_empty() or item.get("dirty",false): return {}
	var kind=String(item.get("kind",""))
	var view={"player":i,"rect":CUP_PANELS[i],"tag":"P%d" % (i+1),"colour":MINT if i==0 else ROSE,"kind":"","header":"","flag":"","ice":"none","mode":"none","segments":0,"filled":0,"groups":[],"rim":[],"overflow":0,"label":"","labelShown":"","outline":"glass"}
	var segments=0
	if kind=="courtesy":
		var filled=String(item.get("recipe",""))=="tap-water"
		view.kind="water" if filled else "spare"; view.header="Water" if filled else "Spare glass"
		view.mode="water" if filled else "none"
		return view
	elif kind=="shaker":
		view.kind="shaker"; view.outline="shaker"; view.header="Shaker"
		if item.get("shaken",false): view.header+=" shaken"
		elif int(item.get("progress",0))>0: view.header+=" %d/%d" % [int(item.progress),int(game.SHAKES_REQUIRED)]
	elif kind=="":
		view.kind="glass"
		view.header=cup_customer_number(String(item.get("orderId","")))
		if int(item.get("prepStep",0))>=3 and item.get("shaken",false): view.header+=" shaken"
		view.ice="filled" if int(item.get("prepStep",0))>=3 else "empty"
		if item.get("rejected",false):
			view.outline="rejected"
			var refusers: Array=item.get("handedBackBy",[])
			if not refusers.is_empty():
				view.flag=" back "+cup_customer_number(String(refusers[0]))+("+%d" % (refusers.size()-1) if refusers.size()>1 else "")
		segments=guess_cup_segments(item) if game.guessing() else public_cup_segments(item)
		view.label=cup_label(item); view.labelShown=fit_cup_label(view.label)
	else: return {}
	# CP-07/CP-09: body groups in consumed (first-added) order; rim portions separately.
	var rim_keys=cup_rim_set()
	var total=0
	for k in item.get("consumed",{}):
		var n=int(item.consumed[k])
		if n<=0: continue
		if k in rim_keys:
			for r in range(n): view.rim.append(k)
		else:
			view.groups.append({"id":k,"count":n}); total+=n
	if segments<=0:
		view.mode="grow"; view.segments=CUP_GROW_SLOTS
	else:
		view.mode="fit"; view.segments=segments
	view.filled=mini(total,view.segments)
	view.overflow=maxi(0,total-view.segments)
	return view

func cup_segment_rect(origin: Vector2,index: int,count: int) -> Rect2:
	# Segment `index` counted from the bottom (0), with `count` equal segments in the body.
	var h=CUP_BODY.size.y/float(count)
	return Rect2(origin+Vector2(CUP_BODY.position.x,CUP_BODY.end.y-(index+1)*h),Vector2(CUP_BODY.size.x,h))

func cup_icon_rects(view: Dictionary) -> Array:
	# CP-10: one 9x9 icon per visible group, centred on its filled segments (panel-relative to the screen).
	var rects=[]
	var origin=view.rect.position
	var start=0
	for g in view.groups:
		var shown=mini(int(g.count),view.segments-start)
		if shown<=0: break
		var low=cup_segment_rect(origin,start,view.segments)
		var high=cup_segment_rect(origin,start+shown-1,view.segments)
		var centre_y=(low.end.y+high.position.y)/2.0
		rects.append({"id":g.id,"count":int(g.count),"rect":Rect2(origin.x+44,roundf(centre_y-4.5),9,9)})
		start+=shown
	return rects

func draw_cup_icon(key: String,area: Rect2):
	if key=="garnish":
		# Standard's garnish has no shelf icon: a small leaf mark (CP-09).
		var c=area.get_center()
		var leaf=PackedVector2Array([c+Vector2(-area.size.x/2+1,area.size.y/2-1),c+Vector2(-1,-area.size.y/2+1),c+Vector2(area.size.x/2-1,-area.size.y/2+1),c+Vector2(1,area.size.y/2-2)])
		draw_colored_polygon(leaf,CUP_LEAF)
		draw_line(leaf[0],leaf[2],IngredientArt.OUTLINE,1)
		cup_mark("leaf",cup_points_bounds(leaf),CUP_LEAF,key)
		return
	# The shelf icons span about 16 px (drawn within ±9 of their centre); scale them into the box.
	var scale=area.size.x/16.0
	var centre=area.get_center().round()
	draw_set_transform(centre,0,Vector2(scale,scale))
	IngredientArt.draw(self,key,Rect2(-9,-9,18,18))
	draw_set_transform(Vector2.ZERO)
	cup_mark("icon",Rect2(centre-Vector2(9,9)*scale,Vector2(18,18)*scale),Color.WHITE,key)

func draw_held_cups():
	draw_set_transform(Vector2.ZERO)
	for i in range(2):
		var view=held_cup_view(i)
		if view.is_empty(): continue
		cup_recording=i
		draw_held_cup(view)
		cup_recording=-1
		held_cup_drawn.append({"player":i,"rect":view.rect})

# CP-18 (v2.1): every primitive of a held-cup panel goes through these helpers, which also record
# its bounds (UI-only list `held_cup_primitives`) so tests can prove nothing draws outside the rect.
func cup_mark(kind: String,bounds: Rect2,colour: Color=Color.WHITE,detail: String="",at: Vector2=Vector2.ZERO):
	if cup_recording>=0: held_cup_primitives.append({"player":cup_recording,"kind":kind,"rect":bounds,"colour":colour,"detail":detail,"at":at})

func cup_points_bounds(points: PackedVector2Array,width: float=0.0) -> Rect2:
	var bounds=Rect2(points[0],Vector2.ZERO)
	for point in points: bounds=bounds.expand(point)
	return bounds.grow(width/2.0)

func stylebox_bounds(style: StyleBoxFlat,rect: Rect2) -> Rect2:
	# The area a StyleBoxFlat can paint: the rect plus expand margins, plus the shadow (size, offset).
	var box=Rect2(rect.position-Vector2(style.get_expand_margin(SIDE_LEFT),style.get_expand_margin(SIDE_TOP)),rect.size+Vector2(style.get_expand_margin(SIDE_LEFT)+style.get_expand_margin(SIDE_RIGHT),style.get_expand_margin(SIDE_TOP)+style.get_expand_margin(SIDE_BOTTOM)))
	if style.shadow_size>0 or style.shadow_offset!=Vector2.ZERO: box=box.merge(Rect2(box.position+style.shadow_offset,box.size).grow(style.shadow_size))
	return box

func cup_panel_style(edge: Color) -> StyleBoxFlat:
	# V1-A: fill PANEL, 1 px border in the player colour, radius 4, anti-aliasing, no shadow or expansion.
	return art.panel_style(PANEL,edge,4,false)

func cup_text(at: Vector2,line: String,colour: Color):
	if line=="": return
	text(at,line,colour,10)
	cup_mark("text",cup_ink_bounds(at.round(),display_text(line),10),colour,line,at.round())

func cup_ink_bounds(at: Vector2,line: String,size: int) -> Rect2:
	# The painted glyph boxes (TextServer glyph offset and size per shaped glyph), not the line's
	# ascent/descent metrics, so the CP-18 bounds record what the text actually draws.
	var server=TextServerManager.get_primary_interface()
	var shaped=server.create_shaped_text()
	server.shaped_text_add_string(shaped,line,font.get_rids(),size,font.opentype_features)
	var pen=at
	var bounds=Rect2()
	var first=true
	for glyph in server.shaped_text_get_glyphs(shaped):
		var key=Vector2i(size,0)
		var box=Rect2(pen+glyph.offset+server.font_get_glyph_offset(glyph.font_rid,key,glyph.index),server.font_get_glyph_size(glyph.font_rid,key,glyph.index))
		if box.size.x>0 and box.size.y>0:
			bounds=box if first else bounds.merge(box)
			first=false
		pen.x+=glyph.advance
	server.free_rid(shaped)
	return bounds if not first else Rect2(at,Vector2.ZERO)

func cup_rect(r: Rect2,colour: Color,filled: bool=true):
	draw_rect(r,colour,filled,-1.0 if filled else 1.0)
	cup_mark("rect",r if filled else r.grow(0.5),colour)

func cup_line(a: Vector2,b: Vector2,colour: Color):
	draw_line(a,b,colour,1)
	cup_mark("line",cup_points_bounds(PackedVector2Array([a,b]),1.0),colour)

func cup_polyline(points: PackedVector2Array,colour: Color):
	draw_polyline(points,colour,1)
	cup_mark("polyline",cup_points_bounds(points,1.0),colour)

func draw_held_cup(view: Dictionary):
	var rect: Rect2=view.rect
	var o=rect.position
	var style=cup_panel_style(view.colour)
	draw_style_box(style,rect)
	cup_mark("panel",stylebox_bounds(style,rect),view.colour)
	# Header: tag in the player's colour, then the cup text, then a red handed-back flag.
	cup_text(o+Vector2(6,11),view.tag,view.colour)
	var x=6+font.get_string_size(view.tag+" ",HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
	var room=CUP_HEADER_WIDTH-(x-6)
	var header=fit_text(view.header,room,10)
	cup_text(o+Vector2(x,11),header,CREAM)
	if view.flag!="":
		var fx=x+font.get_string_size(header,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
		cup_text(o+Vector2(fx,11),fit_text(view.flag,maxf(0,CUP_HEADER_WIDTH-(fx-6)),10),RED)
	var body=Rect2(o+CUP_BODY.position,CUP_BODY.size)
	var edge=RED if view.outline=="rejected" else MUTED
	# Empty glass is a faint tint, never a colour that hints at an ingredient (CP-07).
	if view.kind in ["glass","spare","shaker"]: cup_rect(body,Color(1,1,1,0.07))
	if view.kind=="water": cup_rect(body,CUP_WATER_COLOUR)
	# Ice (CP-07): its own bottom segment on order glasses only.
	if view.ice!="none":
		var ice=Rect2(o+CUP_ICE.position,CUP_ICE.size)
		if view.ice=="filled":
			cup_rect(ice,CUP_ICE_COLOUR)
			for cube in [Vector2(3,2),Vector2(13,3),Vector2(23,2)]: cup_rect(Rect2(ice.position+cube,Vector2(5,5)),Color("9fc3d1"),false)
		cup_rect(ice,IngredientArt.OUTLINE,false)
	# Body segments, bottom-up in group order (CP-07, CP-08).
	if view.mode in ["fit","grow"]:
		var index=0
		for g in view.groups:
			var colour=IngredientArt.SPECS.get(g.id,{}).get("body",MUTED)
			for n in range(int(g.count)):
				if index>=view.segments: break
				var seg=cup_segment_rect(o,index,view.segments)
				# The shaker body tapers by 3 px; keep its segments inside the outline.
				if view.kind=="shaker": seg=seg.grow_individual(-3,0,-3,0)
				cup_rect(seg,colour)
				index+=1
		# Dividers: between every segment when fitted; in grow mode only up to the fill (no total shown).
		var lines=view.segments-1 if view.mode=="fit" else mini(view.filled,view.segments-1)
		for j in range(1,lines+1):
			var y=cup_segment_rect(o,j,view.segments).end.y
			cup_line(Vector2(body.position.x,y),Vector2(body.end.x,y),IngredientArt.OUTLINE)
		for icon in cup_icon_rects(view):
			draw_cup_icon(icon.id,icon.rect)
			if icon.count>=2: cup_text(Vector2(o.x+55,icon.rect.end.y),"×%d" % icon.count,CREAM)
	# Glass and shaker outlines last, so fills never cover them (red for a handed-back glass).
	if view.kind in ["water","spare","glass"]:
		var bottom=(o+CUP_ICE.position+Vector2(0,CUP_ICE.size.y)) if view.kind=="glass" else body.end-Vector2(body.size.x,0)
		cup_polyline(PackedVector2Array([Vector2(body.position.x-1,body.position.y),Vector2(body.position.x-1,bottom.y),Vector2(body.end.x,bottom.y),Vector2(body.end.x,body.position.y)]),edge)
	if view.kind=="shaker":
		var cap=Rect2(o+Vector2(16,15),Vector2(16,6))
		cup_rect(cap,MUTED); cup_rect(cap,IngredientArt.OUTLINE,false)
		cup_polyline(PackedVector2Array([body.position+Vector2(-1,0),body.position+Vector2(3,body.size.y),body.end+Vector2(-3,0),Vector2(body.end.x,body.position.y),body.position+Vector2(-1,0)]),edge)
	# Rim (CP-09): up to three garnish marks, then +N muted; the body overflow +k in red.
	for r in range(mini(3,view.rim.size())):
		draw_cup_icon(view.rim[r],Rect2(o+CUP_RIM.position+Vector2(r*10,0),Vector2(8,8)))
	var mark_x=o.x+42
	if view.rim.size()>3:
		var extra="+%d" % (view.rim.size()-3)
		cup_text(Vector2(mark_x,o.y+21),extra,MUTED)
		mark_x+=font.get_string_size(extra+" ",HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
	if view.overflow>0: cup_text(Vector2(mark_x,o.y+21),"+%d" % view.overflow,RED)
	if view.labelShown!="": cup_text(o+Vector2(4,99),view.labelShown,AMBER)

# --- T22 capture staging (engine inputs only, as the other capture screens) ---

func capture_step(id: int,target: String,action: String,extra: Dictionary={}):
	game.players[id-1].position=game.map.by_id(target).point
	game.resolve([{"playerId":id,"action":action}.merged(extra,true)])

func tables_first_seat() -> String:
	for t in game.seats:
		if t.kind=="table": return t.id
	return ""

func stage_cup_capture(screen: String,o: Dictionary):
	if screen in ["cup-recommend-half","cup-book"]:
		# Pilot recommend, Gin & Tonic order, iced glass with gin only (the spec mock).
		o.drink="gin"; game.update_recipe(o); o.prepStep=1
		capture_step(1,"glass","interact"); capture_step(1,"ice","pickup")
		capture_add(1,"gin")
		if screen=="cup-book":
			turn_recipe_page(game.unlocked_drinks().find("gin"))
			if recipe_book_tween: recipe_book_tween.kill()
			recipe_book_turn=1.0
		return
	if screen=="cup-standard":
		# Standard: one press at Ingredients measures the whole Gin & Tonic.
		o.drink="gin"; game.update_recipe(o); o.prepStep=1
		for target in ["glass","ice","materials"]: capture_step(1,target,"interact",{"recipe":"gin"})
		return
	if screen=="cup-shaker":
		# P2 holding the free shaker with rum, lime and sugar, three shakes in.
		capture_step(2,game.SHAKER_HOME,"interact")
		for k in ["rum","lime","sugar"]: capture_add(2,k)
		for i in range(3): game.resolve([{"playerId":2,"action":"pass"}])
		game.players[1].position=game.map.by_id("slot-2").point
		return
	# Guess ordering: take the order (E) after the greeting, then an iced glass.
	if screen=="cup-handed-back":
		o.targetDrink="water"; o.drink="water"; game.update_recipe(o)
		o.clues=[]; game.reveal_clue(o,{"type":"restriction","value":"alcohol-free","id":"restriction:alcohol-free"})
	game.resolve([{"playerId":1,"action":"interact"}])
	capture_step(1,"glass","interact"); capture_step(1,"ice","pickup")
	match screen:
		"cup-guess-half": capture_add(1,"gin"); capture_add(1,"soda")
		"cup-guess-formed": capture_add(1,"gin"); capture_add(1,"tonic")
		"cup-handed-back":
			capture_add(1,"gin"); capture_add(1,"tonic")
			capture_step(1,o.seatId,"interact")
			game.players[0].position=game.map.by_id("ice").point
		"cup-both":
			capture_add(1,"gin")
			capture_step(2,"glass","interact"); capture_step(2,"tap","interact")
