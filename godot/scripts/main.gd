extends Node2D
const Game = preload("res://scripts/game.gd")
const Agent = preload("res://scripts/agent.gd")
const Router = preload("res://scripts/input_router.gd")
const Provider = preload("res://scripts/customer_provider.gd")
const Conversation = preload("res://scripts/conversation.gd")
const Comparison = preload("res://scripts/comparison.gd")
const BarAudio = preload("res://scripts/bar_audio.gd")
const IngredientArt=preload("res://scripts/ingredient_art.gd")
const RoomArt=preload("res://scripts/room_art.gd")
var art=preload("res://scripts/held_cup_art.gd").new()
const PANEL=Color("173e43")
const RAISED=Color("f5cb88")
var kit=preload("res://scripts/resin.gd").new()
var gestures=preload("res://scripts/service_motion.gd").new()
var lounge=preload("res://scripts/lounge.gd").new()
const INK=Color("153a41")
const JADE=Color("117066")
const CORAL=Color("ae433d")
const WOOD=Color("e2b87a")
const CREAM=Color("fff5dc")
const RECIPE_PAPER=Color("fff9e8")
const RECIPE_PAPER_EDGE=Color("ffdfad")
const RECIPE_PAGE_DEPTH=Color("dfb881")
const RECIPE_INSET=Color("f8e8cb")
const RECIPE_INSET_EDGE=Color("e4c28c")
const MUTED=Color("496660")
const AMBER=Color("ffd977")
const MINT=Color("8ee9c9")
const ROSE=Color("ff947f")
const RED=Color("d64d39")

const DEPARTED_REPLY_NOTICE_SECONDS=3.0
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
var harbor=preload("res://scripts/harbor_menu.gd").new()
var beginner_tutorial=preload("res://scripts/beginner_tutorial.gd").new()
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
	regular.variation_opentype={0x77676874:500.0}
	font=regular
	harbor.prepare(self)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var args=OS.get_cmdline_user_args()
	bar_audio.set_suspended(not focused or "--verify-pack" in args or Array(args).any(func(arg): return arg.begins_with("--capture=")))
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
		if game!=null and game.active(): harbor.set_title_scale(get_window(),true)
		capture_smoke.call_deferred()
	elif "--return-preview" in args:
		focused=true
		preload("res://scripts/return_preview.gd").prepare(self)
	elif "--motion-preview" in args:
		focused=true
		prepare_motion_preview()
	elif "--lounge-preview" in args:
		focused=true
		prepare_capture("tables")
		phase_changed()
	queue_redraw()

func prepare_motion_preview():
	# Build both props through normal game interactions. No changes to normal shifts.
	prepare_capture("guess-dialogue")
	var g=game
	g.resolve([{"playerId":1,"action":"interact"}])
	for pair in [["glass","interact"],["ice","pickup"],["slot-2","interact"],[g.SHAKER_HOME,"interact"]]:
		g.players[0].position=g.map.by_id(pair[0]).point
		g.resolve([{"playerId":1,"action":pair[1]}])
	capture_add(1,"rum")
	capture_add(1,"lime")
	capture_add(1,"sugar")
	for place in ["glass","tap"]:
		g.players[1].position=g.map.by_id(place).point
		g.resolve([{"playerId":2,"action":"interact"}])
	g.players[0].position=Vector2(454,620)
	g.players[1].position=g.map.by_id("sink").point
	phase_changed()
	gestures.reset()
	last_records=g.records.size()
	message("P1    Q × 8 then E to pour      /      P2    Enter to empty the glass")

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
	if screen=="setup": anim=2.03; return
	if screen=="settings": setup_settings=true; return
	if screen in ["standard-dialogue","cup-standard","cup-standard-finished"]: pilot=false
	if screen in ["dialogue","dual-dialogue","long-dialogue","shaker","cup-recommend-half","cup-book"]: ordering="recommend"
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
	if screen in ["shaker","tutorial-shaker","tutorial-shaker-3","cup-shaker","cup-overflow"]:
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
		for _step in 12:
			var missing=game.shaker_remaining(o,game.shaker_item())
			if o.prepStep!=3 or missing.is_empty(): break
			capture_add(1,missing.keys()[0])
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
	router.clear(); previous_inputs=[Game.neutral(),Game.neutral()]
	queued_choices.clear()
	if game!=null: game.clear_input(reason)

func start_game(practice: bool=false):
	if comparison_error: return
	restore_practice_controls()
	if practice:
		beginner_tutorial.saved_modes=router.modes.duplicate()
		if router.modes[0]=="agent" and (router.modes[1]=="agent" or (router.modes[1]=="gamepad" and router.pad_id<0)):
			router.modes[0]="keyboard"
	gestures.reset()
	harbor.set_title_scale(get_window(),false)
	provider.cancel_all()
	if game!=null: game.record_emitted.disconnect(present_record)
	var scenario_seed=int(comparison.scenarioSeed) if not comparison.is_empty() else randi()&0xffffffff
	game=Game.new(days,pilot or practice,scenario_seed)
	game.ordering="guess" if practice else ordering
	game.record_emitted.connect(present_record)
	if practice: game.start_practice()
	else: game.comparison=comparison.duplicate(true)
	router.recipe_choices=game.MENU.keys()
	router.recipes=[game.menu[0],game.menu[0]]
	router.ingredients=["",""]
	refresh_ingredient_choices()
	game.customer_mode="authored" if practice else customer_mode
	game.provider_available=game.customer_mode=="agent" and provider.configured()
	if game.provider_available: game.provider_configuration=provider.generation_settings()
	game.customer_request.connect(provider.dispatch.bind(game.provider_configuration))
	game.emit_event("session_start",{"engine":Engine.get_version_info().string,"controllers":router.modes.duplicate(),"arrivalSeed":game.seed_value,"customerMode":game.customer_mode})
	started=true; paused=false; diary=false; rows=[0,0]; pos_row=0; anim=0; last_records=0; flash.clear(); feedback=""
	close_recipe_book()
	undrawn_matched_replies.clear(); departed_reply_notices.clear(); reply_notice_time=0.0
	buttons.clear()
	clear_controls("session_start")
	queue_redraw()

func reset_game():
	restore_practice_controls()
	provider.cancel_all(); started=false; paused=false; diary=false
	setup_settings=false
	setup_row=0
	harbor.set_title_scale(get_window(),true)
	close_recipe_book()
	if game!=null: game.record_emitted.disconnect(present_record)
	game=null; clear_controls("setup"); feedback=""; quantity_edit.clear()
	bar_audio.stop_effects()
	bar_audio.set_suspended(not focused)

func present_record(record: Dictionary):
	if record.type=="interaction" and record.get("playerId")==1 and feedback==preload("res://scripts/return_preview.gd").PROMPT:
		feedback=""
	gestures.react(self,record)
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
	gestures.reset()
	harbor.set_title_scale(get_window(),game.active())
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

# Several fixed ticks can precede one display frame. Paint the final state only.
var pending_frame=false
func _process(_delta):
	if pending_frame:
		sync_room()
		pending_frame=false
		queue_redraw()

func _physics_process(dt):
	if smoke_capture!="": return
	if not focused or paused: pending_frame=true; return
	if not quantity_edit.is_empty(): pending_frame=true; return
	if not reduced_motion: anim+=dt
	if not started: pending_frame=true; return
	if game.practice_shift and beginner_tutorial.complete(game): pending_frame=true; return
	reply_notice_time+=dt
	agent_time+=dt
	if not game.practice_shift and agent_time>=0.15:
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
		pending_frame=true
		return
	var inputs=[]
	for i in range(2):
		var input=agent.input(game,i+1,router.modes) if router.modes[i]=="agent" and not game.practice_shift else router.sample(i)
		if game.phase=="planning": handle_panel_input(i,input,"planning")
		elif game.pos_owner==i+1: handle_panel_input(i,input,"pos")
		elif game.phase=="settlement":
			summary_scroll_input(i,input)
			if input.interact and not previous_inputs[i].interact: do_command({"type":"next"},i+1)
		elif game.phase=="result":
			summary_scroll_input(i,input)
			if input.interact and not previous_inputs[i].interact:
				reset_game(); pending_frame=true; return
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
	var origins=[game.players[0].position,game.players[1].position]
	game.step(inputs,dt)
	if game.phase!=before: phase_changed()
	elif game.active():
		for i in 2: gestures.travel(i,game.players[i].position-origins[i],dt,reduced_motion)
	for n in range(last_records,game.records.size()):
		var event=game.records[n]
		if event.type=="interaction":
			if reduced_motion or event.action in gestures.TIPS: continue
			flash=flash.filter(func(f):return f.player!=event.playerId)
			flash.append({"player":event.playerId,"text":event.action.replace("_"," ").capitalize(),"until":anim+0.7})
		elif event.type=="interaction_missed": message("P%d: %s" % [event.playerId,event.reason.replace("_"," ")])
		elif event.get("scheduledDelayMs")!=null and event.has("displayedAtShiftMs"):
			var order=game.find_order(event.orderId)
			var line=order.get("dialogue",{}).get("text","")
			if line!="": undrawn_matched_replies[order.id]={"label":"Guest","line":line}
		elif event.type=="guess_dialogue" and event.get("turnKind","")=="reaction" and event.get("reason")!="stale":
			show_guess_reaction(event)
	last_records=game.records.size()
	flash=flash.filter(func(f):return f.until>anim)
	pending_frame=true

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
	if event is InputEventKey and event.pressed and not event.echo and focused and event.physical_keycode in [KEY_F6,KEY_F7]:
		if event.physical_keycode==KEY_F6: bar_audio.toggle_music()
		else: bar_audio.toggle_effects()
		queue_redraw()
		return
	if focused and started and not paused and game.practice_shift and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_F2:
		start_game()
		return
	if focused and started and not paused and game.practice_shift and beginner_tutorial.complete(game):
		if event is InputEventKey and event.pressed and not event.echo:
			if event.physical_keycode in [KEY_ENTER,KEY_E,KEY_SPACE]: start_game()
			elif event.physical_keycode==KEY_ESCAPE: reset_game()
			return
		if event is InputEventJoypadButton and event.pressed and router.modes[1]=="gamepad" and event.device==router.pad_id:
			if event.button_index==JOY_BUTTON_A: start_game()
			elif event.button_index==JOY_BUTTON_B: reset_game()
			return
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
			if not started and setup_settings:
				setup_change(7,1)
				queue_redraw()
			elif recipe_book_page>=0 and not paused: close_recipe_book()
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
				elif setup_row==8: open_beginner_tutorial()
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
		if not started:
			if harbor.click(self,event.position):
				queue_redraw()
				get_viewport().set_input_as_handled()
			return
		var mouse=get_global_mouse_position()
		for b in buttons:
			if b.rect.has_point(mouse):
				b.action.call(); queue_redraw(); get_viewport().set_input_as_handled(); break

func setup_rows() -> Array:
	return [0,1,2,3,4,5,7,6] if setup_settings else [0,1,7,6,8]

func open_beginner_tutorial():
	start_game(true)

func restore_practice_controls():
	if beginner_tutorial.saved_modes.is_empty(): return
	router.modes=beginner_tutorial.saved_modes
	beginner_tutorial.saved_modes=[]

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
	if game==null or game.practice_shift: return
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

func panel(rect:Rect2,edge:Color=WOOD):
	art.rounded(self,rect,PANEL,edge)

func cap(r:Rect2,s:String,sz:int=12,c:Color=INK,align:int=HORIZONTAL_ALIGNMENT_LEFT):
	while sz>9 and harbor.bold.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>r.size.x: sz-=1
	harbor.caption(self,r,s,sz,c,align)

func chip(r:Rect2,s:String,fill:Color=INK,sz:int=11,c:Color=CREAM):
	harbor.box(self,r,fill,Color("ffe7b1"),int(r.size.y/2),1,1)
	cap(r.grow_individual(-4,0,-4,0),s,sz,c,HORIZONTAL_ALIGNMENT_CENTER)

func button(rect:Rect2,label:String,action:Callable,color:Color=CREAM,selected:bool=false,disabled:bool=false):
	var hover=rect.has_point(get_global_mouse_position()) and not disabled
	var primary=label in ["E / Enter / next day","Plan Shift","Next recipe","Save","Esc / resume"] or rect==SUMMARY_BUTTON
	var base=JADE if primary or color==MINT else CORAL if color in [RED,ROSE] else harbor.TEAL
	if selected or hover: base=base.lightened(0.13)
	if disabled: base=Color("d8d3b9")
	harbor.keycap(self,rect,base,selected or hover,disabled)
	var size=16 if rect.size.y>=35 else 13 if rect.size.y>=26 else 11
	if label in ["-","+"]: size=14
	if primary and rect.size.x>=150:
		for side in [-1,1]: harbor.glint(self,rect.get_center()+Vector2(side*(rect.size.x/2-18),0),5,AMBER)
	cap(rect.grow_individual(-4,0,-4,0),label,size,MUTED if disabled else CREAM,HORIZONTAL_ALIGNMENT_CENTER)
	if not disabled: buttons.append({"rect":rect,"label":label,"action":action})

func veil(alpha:float=0.53):
	draw_rect(Rect2(0,0,960,540),Color(0.05,0.18,0.18,alpha))

func toy(id:int,center:Vector2,size:float):
	kit.toy(self,id,center,size)

func draw_quantity():
	panel(Rect2(272,164,416,212))
	toy(5,Vector2(330,200),58)
	cap(Rect2(369,174,285,48),"Buy "+game.ingredient_name(quantity_edit.ingredient),21)
	harbor.box(self,Rect2(306,237,348,40),Color("fffef4"),WOOD,15,2)
	kit.ingredient(self,quantity_edit.ingredient,Vector2(332,257),33)
	cap(Rect2(360,237,240,40),quantity_edit.text+"_",21,JADE,HORIZONTAL_ALIGNMENT_CENTER)
	cap(Rect2(300,281,360,29),"Type 0–999     Enter to save     Esc to cancel",12,MUTED,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(306,319,166,32),"Save",submit_quantity,MINT)
	button(Rect2(488,319,166,32),"Cancel",func():quantity_edit.clear(); clear_controls("quantity_cancel"),MUTED)

func draw_pause():
	panel(Rect2(270,123,420,294))
	toy(9,Vector2(480,129),90)
	cap(Rect2(288,176,384,36),"Paused" if focused else "Window inactive",24,INK,HORIZONTAL_ALIGNMENT_CENTER)
	cap(Rect2(288,217,384,22),"Both players and the clock are paused.",13,MUTED,HORIZONTAL_ALIGNMENT_CENTER)
	cap(Rect2(288,238,384,20),"Release controls before returning.",12,MUTED,HORIZONTAL_ALIGNMENT_CENTER)
	draw_audio_controls(Vector2(302,272),356)
	button(Rect2(302,310,356,38),"Esc / resume",toggle_pause)
	button(Rect2(361,363,238,28),"Back to setup",reset_game,MUTED)



var room:RoomArt
func sync_room():
	var active=started and game!=null and game.active()
	if active and room==null:
		room=RoomArt.new()
		room.harbor=harbor
		room.kit=kit
		room.z_index=-1
		add_child(room)
	if room==null: return
	room.visible=active
	if active and room.layout!=game.map:
		room.layout=game.map
		room.queue_redraw()



func _draw():
	if font==null: return
	buttons.clear()
	held_cup_drawn.clear()
	held_cup_primitives.clear()
	if not started or not game.active(): draw_rect(Rect2(0,0,960,540),INK)
	if not started: draw_setup(); return
	draw_header()
	if game.phase=="tutorial": draw_recipe_tutorial()
	elif game.phase=="planning": draw_planning()
	elif game.phase in ["settlement","result"]: draw_settlement()
	else: draw_service()
	if diary:
		buttons.clear()
		veil(0.39)
		draw_diary()
	if focused and not paused and quantity_edit.is_empty(): draw_departed_reply_notices()
	if recipe_book_available():
		if recipe_book_page>=0:
			buttons.clear()
			veil()
			draw_recipe_book()
		else: draw_recipe_book_button()
	# Keep the held item readable over the book and below pause.
	if game.active() and not diary: draw_held_cups()
	if game.practice_shift and beginner_tutorial.complete(game):
		beginner_tutorial.draw_complete(self)
	if not quantity_edit.is_empty():
		buttons.clear()
		veil()
		draw_quantity()
	if paused or not focused:
		buttons.clear()
		veil()
		draw_pause()

	if feedback!="" and Time.get_ticks_msec()/1000.0<feedback_until:
		chip(Rect2(276,11,444,29) if game.active() and not paused and not diary else Rect2(90,507,780,27),feedback,INK,12,AMBER)

func show_guess_reaction(event: Dictionary):
	# T20 LD-06/LD-07: the delivery reaction appears when it is resolved (model line or template).
	# LD-13: no target name is added; targets are shown only on the settlement list.
	var order=game.find_order(event.orderId)
	if order.is_empty(): return
	var line=String(event.get("line",""))
	departed_reply_notices=departed_reply_notices.filter(func(notice): return notice.orderId!=order.id)
	departed_reply_notices.append({"orderId":order.id,"label":"Guest","line":line,"until":reply_notice_time+DEPARTED_REPLY_NOTICE_SECONDS})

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
		var height=98
		if game.active() and not diary:
			height=30+15*mini(5,wrap_lines(notice.line,width-30,10).size())
			at.y=487-height
		panel(Rect2(at,Vector2(width-6,height)),AMBER)
		text(at+Vector2(12,17),notice.label,JADE)
		draw_wrapped(at+Vector2(12,34),notice.line,width-30,INK,10,5)

func draw_header():
	if game.active():
		if room==null or not room.visible or room.layout!=game.map: RoomArt.paint(self,self)
		if game.practice_shift: beginner_tutorial.draw_header(self)
		else: lounge.status(self)
		return
	draw_texture_rect(harbor.SCENE,Rect2(0,0,960,540),false)
	veil(0.27)
	lounge.status(self)


func draw_setup():
	harbor.paint(self)

func draw_audio_controls(at: Vector2,width: float):
	var half := (width-8)/2
	button(Rect2(at,Vector2(half,24)),"F6 music "+("On" if bar_audio.music_enabled else "Off"),bar_audio.toggle_music,MUTED)
	button(Rect2(at+Vector2(half+8,0),Vector2(half,24)),"F7 SFX "+("On" if bar_audio.effects_enabled else "Off"),bar_audio.toggle_effects,MUTED)

func draw_recipe_tutorial():
	var drinks=game.new_drinks()
	var drink=drinks[game.tutorial_page]
	var entry=game.MENU[drink]
	panel(Rect2(30,65,900,438))
	toy(4,Vector2(90,109),78)
	cap(Rect2(144,80,425,39),entry.name,27)
	cap(Rect2(145,120,473,22),entry.flavor.capitalize(),13,MUTED)
	chip(Rect2(714,85,184,26),"New recipe    %d / %d" % [game.tutorial_page+1,drinks.size()],JADE,13)


	# T18: only shaken drinks use the shaker; stirred drinks are built in the glass for now.
	var shaken=entry.mixing=="shake"
	var garnish=game.stage_ingredients(drink,6)
	var steps=[
		["Glass + ice",["Take a glass (E) at Glasses","Add ice (R) at Ice"]+(["Glass on the workbench (E)","Pick up the shaker (E)"] if shaken else [])],
		["Fill the shaker" if shaken else "Ingredients",recipe_portions(game.stage_ingredients(drink,3))],
		["Shake + pour" if shaken else "Build",["Press Q %d times to shake" % game.SHAKES_REQUIRED,"E on the glass to pour","Put the shaker back (E)"] if shaken else ["No shaker: everything goes","straight into the glass"]],
		["Finish + serve",(recipe_portions(garnish) if not garnish.is_empty() else ["No garnish"]) + ["Pick up (E) and serve (E)"]]
	]
	chip(Rect2(714,119,184,22),"Shaken" if shaken else "Built in the glass",INK,11)
	for i in 4:
		var x=54+216*i
		var surface=Rect2(x,159,202,211)
		var tint=[Color("dfefdc"),Color("ffdfbe"),Color("d6ebe5"),Color("ffd7c4")][i]
		harbor.box(self,surface,Color("fffdf0"),WOOD,18,1,3)
		harbor.box(self,Rect2(x+4,163,194,85),tint,Color.TRANSPARENT,15,0)
		chip(Rect2(x+11,169,26,26),str(i+1),JADE if i%2==0 else CORAL,13)
		var p=Vector2(x+101,205)
		if i==3: kit.drink(self,drink,p,80)
		elif i==1:
			var ingredients=game.stage_ingredients(drink,3).keys()
			var spacing=mini(48,136/maxi(1,ingredients.size()))
			for j in ingredients.size():
				kit.ingredient(self,ingredients[j],p+Vector2(8+(j-(ingredients.size()-1)*0.5)*spacing,0),spacing)
		else: toy(0 if i==0 else 2 if shaken else 12,p,88)
		cap(Rect2(x+14,250,176,28),steps[i][0],15)
		var y=293
		for line in steps[i][1]:
			y+=draw_wrapped(Vector2(x+14,y),line,175,MUTED,11,2)+1
	cap(Rect2(58,383,850,21),"Liquor cabinet    E to open or close     •     Directions to select     •     R to add     /     Fruit and pantry    R at the prep table",11,MUTED)
	cap(Rect2(58,405,850,21),"Take, place or serve    E     •     Add    R     •     Shake    Q      /      P2    Enter, Right Shift, Slash      /      Gamepad    A, X, B",11,MUTED)
	var last=game.tutorial_page+1==drinks.size()
	if game.tutorial_page>0: button(Rect2(56,444,128,33),"Back",func():do_command({"type":"tutorial-back"}))
	button(Rect2(357,438,246,40),"Plan Shift" if last else "Next recipe",func():do_command({"type":"tutorial-next"}),MINT)


func recipe_portions(parts: Dictionary) -> Array:
	var lines=[]
	for key in parts: lines.append("%d x %s" % [parts[key],game.ingredient_name(key)])
	return lines

func planners(row:int,x:float,y:float):
	for i in 2:
		if rows[i]==row: chip(Rect2(x+16*i,y-8,16,16),str(i+1),JADE if i==0 else CORAL,10)

func draw_planning():
	panel(Rect2(26,61,600,425))
	panel(Rect2(642,61,292,425))
	toy(5,Vector2(78,102),66)
	cap(Rect2(126,74,410,31),"Before the evening",23)
	cap(Rect2(127,105,450,22),"Set the menu and order supplies together. Both players confirm.",11,MUTED)
	var keys=game.planning_ingredients()
	var options=game.menu_options()
	var menu_label=("All unlocked" if game.menu==options.back() else menu_preset_label(options.find(game.menu))) if game.pilot else " / ".join(game.menu)
	harbor.box(self,Rect2(47,138,558,32),Color("dcebdd"),Color("b4cdb4"),14)
	planners(0,53,154)
	cap(Rect2(96,138,410,32),"Menu     "+menu_label,14,JADE)
	if options.size()>1:
		for j in 2:
			var delta=j*2-1
			button(Rect2(535+34*j,140,27,26),"-" if j==0 else "+",func():plan_edit(0,delta,1),MINT)
	var columns=1 if keys.size()<=6 else 2
	var count=ceili(keys.size()/float(columns))
	var stride=284 if columns==2 else 568
	var h=mini(47,244/maxi(count,1))
	var factor=1 if columns==2 else 2
	for j in columns:
		var x=46+j*stride
		for item in [[28,"Ingredient"],[131,"Price"],[160,"Stock"],[195,"Buy"]]:
			cap(Rect2(x+item[0]*factor,173,48,22),item[1],10,MUTED)
	for n in keys.size():
		var row=n+1
		var key=keys[n]
		var x=46+int(n/count)*stride
		var y=196+(n%count)*h
		var cy=y+(h-3)*0.5
		var bg=Rect2(x,y,stride-9,h-3)
		harbor.box(self,bg,Color("d9eddf") if row in rows else Color("fae9c9"),Color.TRANSPARENT,mini(12,h/2),0)
		kit.ingredient(self,key,Vector2(x+15*factor,cy),mini(h-4,37))
		cap(Rect2(x+28*factor,y,99*factor,h-3),game.ingredient_name(key),13 if columns==1 else 10)
		for item in [[132,"$%d"%game.PRICES[key]],[164,str(game.stock[key])]]:
			cap(Rect2(x+item[0]*factor,y,30*factor,h-3),item[1],12 if columns==1 else 10,MUTED)
		var buy=Rect2(x+187*factor,cy-minf(15,(h-4)/2.0),34*factor,mini(30,h-4))
		harbor.box(self,buy,Color("fffef5"),WOOD,8,1)
		cap(buy,str(game.draft[key]),13 if columns==1 else 10,JADE,HORIZONTAL_ALIGNMENT_CENTER)
		buttons.append({"rect":buy,"label":"Buy "+key,"action":func():quantity_edit={"ingredient":key,"text":str(game.draft[key]),"replace":true}})
		for j in 2:
			var delta=j*2-1
			var d=mini(h-5,mini(23*factor,31))
			button(Rect2(x+(236+j*27)*factor-d*0.5,cy-d*0.5,d,d),"-" if j==0 else "+",func():plan_edit(row,delta,1),MINT)
		if row in rows:
			for i in 2:
				if rows[i]==row: harbor.box(self,Rect2(x+i*4,y+2,4,h-7),JADE if i==0 else CORAL,Color.TRANSPARENT,2,0)
	if columns==1 and keys.size()<=4:
		var bottom=196+count*h
		for i in 2:
			var r=Rect2(45+i*284,bottom+9,275,418-bottom)
			var src=lounge.DOLLS[i]
			kit.fit(self,lounge.CAST,src,r.get_center(),95,mini(87,r.size.y))
	for i in 2:
		var pid=i+1
		button(Rect2(48+i*284,440,272,27),"P%d %s" % [pid,"Confirmed" if pid in game.ready else "Confirm"],func():do_command({"type":"ready","revision":game.revision},pid),MINT if i==0 else ROSE,rows[i]==keys.size()+1)
	toy(6,Vector2(691,99),57)
	cap(Rect2(730,77,181,34),"Shared budget",19)
	cap(Rect2(731,108,177,20),"Cash $%d    /    Buy $%d"%[game.cash,game.cost()],12,MUTED)
	chip(Rect2(666,137,244,32),"Remaining     $%d"%(game.cash-game.cost()),JADE,16)
	cap(Rect2(665,175,247,24),"Tonight’s flavors",14)
	var spacing=mini(57,235/maxi(1,game.menu.size()))
	for n in game.menu.size():
		var d=game.menu[n]
		var y=199+spacing*n
		var facts: Dictionary=game.MENU[d].get("dialogueTags",{})
		var tags: Array=["classic"] if facts.is_empty() else facts.flavors+[facts.strength]
		kit.drink(self,d,Vector2(690,y+spacing*0.5),spacing-2)
		cap(Rect2(725,y+spacing*0.5-15,188,16),game.MENU[d].name,12)
		cap(Rect2(725,y+spacing*0.5,188,14),", ".join(tags),10,MUTED)
	button(Rect2(669,440,239,27),"Back to setup",reset_game)
	chip(Rect2(185,504,590,27),"W / S or arrows    Select       A / D or ← / →    Edit       Click a quantity to type       E / Enter    Confirm",INK,11)


func submit_quantity():
	var result=game.command({"type":"draft","ingredient":quantity_edit.ingredient,"quantity":int(quantity_edit.text)},1)
	if result.ok: quantity_edit.clear(); clear_controls("quantity_saved")
	else: message(result.reason.replace("_"," "))

func world(p: Vector2) -> Vector2: return (Vector2(12,56)+p*0.5).round()

func draw_cup(at:Vector2,color:Color=AMBER,dirty:bool=false,key:String=""):
	var p=at+Vector2(4,2)
	if dirty: toy(14,p,18)
	elif key in kit.DRINKS: kit.drink(self,key,p,18)
	else: toy(0 if color==MINT or key=="" else 3,p,19)

func draw_shaker(at: Vector2,s: Dictionary):
	at=at.round()
	draw_texture_rect_region(lounge.SET,Rect2(at+Vector2(-3,-8),Vector2(15,24)),lounge.SHAPES[11])
	if s.progress>0 and not s.shaken:
		draw_rect(Rect2(at+Vector2(-4,-8),Vector2(18,3)),INK)
		draw_rect(Rect2(at+Vector2(-4,-8),Vector2(roundi(18.0*s.progress/game.SHAKES_REQUIRED),3)),AMBER)
	elif s.shaken: draw_rect(Rect2(at+Vector2(-4,-8),Vector2(18,3)),MINT)

func draw_shelves():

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
			harbor.box(self,tag,color if mark.alpha>=1.0 else color.lerp(CREAM,0.55),INK,5)
			text(tag.position+Vector2(3,9),mark.label,INK,9)

func draw_shelf_labels():
	# Prep-spot name tags, drawn after the players so the P1/P2 markers never hide them.
	for i in range(2):
		var color=MINT if i==0 else ROSE
		if game.players[i].cabinetOpen: continue
		var cell=game.map.shelf_at(game.players[i].position)
		if cell.is_empty(): continue
		var name=game.ingredient_name(cell.ingredient)
		var tag=shelf_label_rect(cell,name)
		harbor.box(self,tag,color,INK,5)
		text(tag.position+Vector2(3,9),name,INK,9)

func draw_service():
	draw_set_transform(Vector2(158,0))
	for seat in game.seats:
		if not game.dirty_cup_at_seat(seat).is_empty():
			var fixture=game.map.by_id(seat.id)
			var r=Rect2(world(fixture.rect.position),fixture.rect.size*0.5)
			draw_cup(r.get_center()+Vector2(-4,-8),WOOD,true)

	if game.pilot: draw_shelves()
	draw_order.clear(); draw_order.append("shelves")
	for t in game.seats:
		if t.state not in ["Occupied","Eating"]: continue
		var o=game.find_order(t.orderId)
		lounge.customer(self,world(guest_point(o)),o.customerNumber)
	draw_order.append("guests")
	for i in range(2):
		var p=game.players[i]
		var at=world(p.position)
		at.y-=lounge.counter_clearance(p.position,game.map.stations)
		gestures.draw_player(self,at,i,game.held_by(p.id))

	draw_order.append("players")
	draw_reach_tags()
	draw_order.append("reach_tags")
	for c in game.items:
		if c.holder is String and c.holder.begins_with("slot-"):
			if c.get("kind","")=="shaker": draw_shaker(world(game.map.by_id(c.holder).rect.get_center())+Vector2(3,-11),c)
			else:
				var key="" if gestures.filling(c.id,anim) else c.get("recipe","")
				draw_cup(world(game.map.by_id(c.holder).rect.get_center())+Vector2(3,-9),MINT if key=="tap-water" else AMBER,c.get("dirty",false),key)
	if game.pilot: draw_shelf_labels()
	draw_order.append("shelf_labels")
	# Interaction feedback is drawn inside the two status bars, outside the playfield.

	draw_order.append("flash")
	if game.pilot: draw_cabinet_tags()
	draw_order.append("cabinet_tags")
	draw_set_transform(Vector2.ZERO)
	draw_context_hints()
	if not paused and not diary and not game.pos_owner: lounge.hud.cabinet(self)
	draw_floating_dialogues()
	# Wait markers belong to the room, so the open POS covers them instead of losing stock counts behind them.
	draw_guest_feedback()
	if game.pos_owner:
		buttons.clear()
		draw_pos()
	if game.customer_mode=="agent" and game.comparison.is_empty(): lounge.banner(self,Rect2(12,49,310,20),agent_connection_status(),9)
	if game.practice_shift and not beginner_tutorial.complete(game):
		beginner_tutorial.draw_hint(self)
	elif not paused and not diary and not game.pos_owner and floating_dialogues().is_empty():
		lounge.hud.guide(self)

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

func guest_point(o: Dictionary) -> Vector2:
	# World position the guest is drawn at: on its route while walking in, then at its seat.
	var target=game.map.by_id(o.seatId)
	return game.map.route_position(o.customerRoute,(game.seconds-o.walkStartedAt)/3.0) if game.seconds<o.seatedAt else target.customer

const PATIENCE_SIZE=Vector2(40,16)
func guest_feedback() -> Array:
	# Each waiting guest's patience sits above its own head. While a dialogue card covers that guest,
	# the same marker moves into the card's header row so it stays visible.
	if game.practice_shift: return []
	var markers=[]
	var cards=floating_dialogues()
	for order in game.queue:
		var wait=game.patience(order)
		var head=world(guest_point(order))+Vector2(158,0)
		var rect=Rect2(head+Vector2(-PATIENCE_SIZE.x/2.0,-54),PATIENCE_SIZE)
		var in_card=false
		var above_card=0
		for card in cards:
			if card.order.id==order.id:
				rect=Rect2(card.rect.position+Vector2(48,5),PATIENCE_SIZE); in_card=true
		if not in_card:
			# Another player's card covers this guest's head: the marker rests on that card's top edge, over the guest.
			for card in cards:
				if card.rect.intersects(rect):
					rect=Rect2(clampf(head.x-PATIENCE_SIZE.x/2.0,card.rect.position.x+4,card.rect.end.x-PATIENCE_SIZE.x-4),card.rect.position.y-PATIENCE_SIZE.y-2,PATIENCE_SIZE.x,PATIENCE_SIZE.y)
					above_card=card.player
		markers.append({"orderId":order.id,"rect":rect,"inCard":in_card,"aboveCard":above_card,"fraction":wait.fraction,"remaining":wait.seconds,"label":"%ds" % ceili(wait.seconds)})
	return markers

func reach_tags(i: int) -> Array:
	# Name tags for what player i can use from where it stands (the same reach tests the engine uses).
	var p=game.players[i]
	var map=game.map
	if p.cabinetOpen: return []
	var things=[]
	var station=map.nearby(p.position,map.stations)
	if not station.is_empty() and station.id!="work": things.append(station)
	var slot=map.nearby(p.position,map.slots)
	if not slot.is_empty(): things.append(slot)
	var seat=map.nearby_seat(p.position)
	if not seat.is_empty(): things.append(seat)
	if not game.practice_shift and map.nearby_pos(p.position): things.append(map.pos)
	var tags=[]
	for thing in things:
		var tag=lounge.fixture_tag(self,thing,Rect2(world(thing.rect.position),thing.rect.size*0.5))
		if not tag.is_empty(): tags.append(tag)
	return tags

func draw_reach_tags():
	var drawn={}
	for i in range(2):
		for tag in reach_tags(i):
			if drawn.has(tag.id): continue
			drawn[tag.id]=true
			lounge.fixture_banner(self,tag)

func draw_guest_feedback():
	if game.pos_owner: draw_order.append("patience")
	for marker in guest_feedback():
		lounge.patience(self,marker)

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
	# Leave the right counter column and both bartenders visible during service.
	if order.seatId in ["seat-8","seat-9"]:
		var right_limit=CUP_PANELS[1].position.x-300.0-16.0
		return Rect2(minf(x,right_limit),154,300,139)
	return Rect2(x,clampf(anchor.y+26 if anchor.y<220 else anchor.y-150,112,350),300,139)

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
		var pin=Vector2(clampf(anchor.x,rect.position.x+14,rect.end.x-14),rect.position.y if anchor.y<rect.position.y else rect.end.y)
		if current.seatId in ["seat-8","seat-9"]:
			# Route both leaders around the counter instead of across the upper seat.
			var lane=anchor.x+(56 if current.seatId=="seat-9" else 0)
			var tip=anchor+(Vector2(18,-24) if current.seatId=="seat-9" else Vector2(0,-38))
			draw_polyline(PackedVector2Array([tip,Vector2(lane,tip.y-4),Vector2(lane,rect.end.y+12+i*6),Vector2(pin.x,rect.end.y+12+i*6),pin]),color,1)
		else: draw_line(anchor,pin,color,1)
		panel(rect,color)
		chip(Rect2(at+Vector2(8,4),Vector2(34,18)),"P%d"%(i+1),JADE if i==0 else CORAL,10)
		var view=compact_dialogue(current)
		var page=dialogue_pages[i]%view.pages.size()
		draw_wrapped(at+Vector2(10,34),view.pages[page],280,INK,12,3)
		if view.pages.size()>1:
			var reader=i
			button(Rect2(at+Vector2(224,3),Vector2(66,18)),("T " if i==0 else "P ")+"%d/%d" % [page+1,view.pages.size()],func():dialogue_pages[reader]+=1,AMBER)
		for n in range(view.choices.size()):
			var choice=n
			var oid=current.id
			var rev=current.conversation.revision
			var pid=i+1
			var key=("F" if n==0 else "G") if i==0 else ("K" if n==0 else "L") if router.modes[1]=="keyboard" else ("LB" if n==0 else "RB")
			button(Rect2(at+Vector2(10,81+n*26),Vector2(280,22)),"["+key+"] "+choice_label(view.choices[n]),func():click_choice(pid,oid,rev,choice+1),color)
		if game.guessing():
			draw_guess_choices(i,current,at,color)
			continue
		if view.choices.is_empty(): text(at+Vector2(10,107),"Waiting for reply…" if view.pending else "E / Enter / A to confirm",JADE)

func action_keys(i: int) -> Array:
	# [E-role key, R-role key] labels for this player's current device.
	if i==0: return ["E","R"]
	return ["Enter","R-Shift"] if router.modes[1]=="keyboard" else ["A","X"]

func clue_chips(order: Dictionary) -> String:
	return "  ".join(order.get("clues",[]).map(func(k): return "["+k.keyword+"]"))

func draw_guess_choices(i: int,order: Dictionary,at: Vector2,color: Color):
	# Two choices: take the order, or ask for one more clue (costs patience).
	var keys=action_keys(i)
	cap(Rect2(at+Vector2(11,68),Vector2(278,13)),clue_chips(order),10,CORAL)
	var pid=i+1
	if not order.has("talk"):
		button(Rect2(at+Vector2(10,82),Vector2(280,22)),"[%s] Greet" % keys[0],func():queued_choices[pid]={"interact":true},color)
		return
	if order.talk.owner!=pid: text(at+Vector2(10,107),"Your partner is taking this order",MUTED); return
	var left=int(game.rules.maxAsks)-int(order.asks)
	if order.get("customerReplyPending",false):
		# T20 LD-06: while the guest is speaking R waits; E interrupts at the ask cost.
		button(Rect2(at+Vector2(10,82),Vector2(280,22)),"[%s] Got it (interrupt, -%ds)" % [keys[0],int(game.rules.askPatienceCost)],func():queued_choices[pid]={"interact":true},color)
		button(Rect2(at+Vector2(10,109),Vector2(280,22)),"Guest is speaking…",func():pass,color,false,true)
		return
	button(Rect2(at+Vector2(10,82),Vector2(280,22)),"[%s] Got it" % keys[0],func():queued_choices[pid]={"interact":true},color)
	if game.has_named_drink(order): return
	var ask_label="[%s] Could you tell me more?" % keys[1]
	if not game.practice_shift: ask_label+=" (%d left, -%ds)" % [left,int(game.rules.askPatienceCost)]
	button(Rect2(at+Vector2(10,109),Vector2(280,22)),ask_label if left>0 else "No more questions",func():queued_choices[pid]={"pickup":true},color,false,left<=0)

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
		var here="P%d%s" % [i+1,pilot_here_text(i)] if game.pilot else "P%d / %s" % [i+1,router.recipes[i]]
		lounge.context(self,i,here,context_hint(i))

func context_hint(i: int) -> String:
	# Second hint line for player i.
	var cup=game.held_by(i+1)
	if not game.players[i].cabinetOpen and not cup.is_empty() and game.map.nearby(game.players[i].position,game.map.stations).get("id","")=="sink":
		var key=action_keys(i)[0]
		return key+"  /  "+("Wash glass" if cup.get("dirty",false) else "Empty shaker" if cup.get("kind","")=="shaker" else "Empty glass")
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
		elif cup.get("kind","")=="courtesy": hint="Pour this out at the Sink" if game.practice_shift else "Water for a waiting guest"
	if not game.practice_shift and game.map.nearby_pos(game.players[i].position):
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
	var label="Shaker for %s" % game.MENU[o.drink].name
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
	draw_order.append("pos")
	var owner=game.pos_owner
	panel(Rect2(144,124,672,330))
	toy(7,Vector2(213,177),80)
	cap(Rect2(261,149,141,35),"P%d  /  POS"%owner,21)
	cap(Rect2(262,183,137,24),"Cash   $%d"%game.cash,16,JADE)
	chip(Rect2(419,141,370,29),"Current stock",JADE,14)
	var keys=game.unlocked_ingredients() if game.pilot else game.stock.keys()
	var count=ceili(keys.size()/2.0)
	for i in keys.size():
		var key=keys[i]
		var x=420+int(i/count)*187
		var y=177+(i%count)*21
		if (i%count)%2==0: harbor.box(self,Rect2(x,y,182,21),Color("f7e8c8"),Color.TRANSPARENT,9,0)
		kit.ingredient(self,key,Vector2(x+15,y+10),19)
		cap(Rect2(x+31,y,112,20),game.ingredient_name(key),11)
		cap(Rect2(x+145,y,28,20),str(game.stock[key]),11,JADE,HORIZONTAL_ALIGNMENT_RIGHT)
	var labels=[]
	for i in game.menu_options().size(): labels.append(menu_preset_label(i))
	var end_row=labels.size()
	labels.append_array(["End shift now","Close POS"])
	for i in labels.size():
		var row=i
		button(Rect2(171,224+i*40,224,31),labels[i],func():pos_row=row; pos_confirm(),RED if i==end_row else MINT if pos_row==i else CREAM,pos_row==i)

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
	harbor.keycap(self,rect,CREAM,rect.has_point(get_global_mouse_position()))
	toy(4,rect.get_center(),30)
	if rect.has_point(get_global_mouse_position()):
		chip(Rect2(814,47,133,24),"Recipe book")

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
	harbor.frame(self,Rect2(110,69,740,402),JADE,harbor.GOLD,21)
	for x in [113,480]:
		harbor.box(self,Rect2(x,87,367,371),RECIPE_PAGE_DEPTH,WOOD,14)
		harbor.box(self,Rect2(x,82,367,372),RECIPE_PAPER,RECIPE_PAPER_EDGE,13,2)
	for i in 12:
		for side in [-1,1]:
			draw_line(Vector2(480+i*side,85),Vector2(480+i*side,449),Color(0.51,0.29,0.10,0.18-i*0.014),1.1)
	chip(Rect2(137,99,121,25),"Recipe book",JADE,12)
	cap(Rect2(137,129,320,36),entry.name,23)
	cap(Rect2(138,167,316,22),"Shaken" if entry.mixing=="shake" else "Built in the glass",12,CORAL)
	harbor.box(self,Rect2(331,203,122,169),RECIPE_INSET,RECIPE_INSET_EDGE,58)
	kit.drink(self,drink,Vector2(392,284),112)
	harbor.glint(self,Vector2(434,231),8,Color("f5ad43"))
	var y=196
	for stage in [3,6]:
		var parts=game.stage_ingredients(drink,stage)
		if parts.is_empty(): continue
		cap(Rect2(139,y,184,24),"Mix ingredients" if stage==3 else "Finish",14,JADE)
		y+=26
		for k in parts:
			kit.ingredient(self,k,Vector2(151,y+11),22)
			cap(Rect2(169,y,156,24),"%d × %s"%[parts[k],game.ingredient_name(k)],12)
			y+=25
		y+=5
	cap(Rect2(508,92,295,36),"Preparation",21)
	y=149
	var steps=recipe_book_steps(drink)
	for i in steps.size():
		chip(Rect2(507,y-13,20,20),str(i+1),JADE,11)
		y+=draw_wrapped(Vector2(535,y),steps[i],288,INK,12,3)+9
	cap(Rect2(509,380,316,19),"Take / place / pour / serve    E · Enter · A",11,MUTED)
	cap(Rect2(509,398,316,19),"Add   R · Right Shift · X      Shake   Q · / · B",11,MUTED)
	if recipe_book_turn<1.0: draw_recipe_book_turn()
	chip(Rect2(442,425,76,24),"%d / %d" % [recipe_book_page+1,drinks.size()],JADE,12)


	button(Rect2(126,427,100,27),"Previous",func():turn_recipe_page(recipe_book_page-1),CREAM,false,recipe_book_page==0)
	button(Rect2(734,427,100,27),"Next",func():turn_recipe_page(recipe_book_page+1),CREAM,false,recipe_book_page==drinks.size()-1)
	button(Rect2(749,41,103,25),"Close book",close_recipe_book)

func draw_recipe_book_turn():
	var opening=recipe_book_previous<0
	var direction=1.0 if recipe_book_page>=recipe_book_previous else -1.0
	var width=cos(recipe_book_turn*PI)*direction*360.0
	if absf(width)<1.0: return
	var lift=sin(recipe_book_turn*PI)*12.0
	var leaf=PackedVector2Array([Vector2(480,82),Vector2(480+width,82-lift),Vector2(480+width,451-lift),Vector2(480,451)])
	var color=JADE if opening and recipe_book_turn<0.5 else Color("ead3ab")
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
	panel(Rect2(91,72,778,410))
	toy(10,Vector2(147,113),69)
	cap(Rect2(196,88,398,34),"The shared diary",22)
	cap(Rect2(197,121,532,20),"Guest clues and past visits",12,MUTED)
	chip(Rect2(626,100,209,26),"Service continues",CORAL,12)
	var rows_diary=game.public_diary()
	var pages=maxi(1,ceili(rows_diary.size()/3.0))
	diary_page=clampi(diary_page,0,pages-1)
	if rows_diary.is_empty():
		toy(8,Vector2(480,245),115)
		cap(Rect2(180,320,600,32),"Greet a guest to begin your notes.",17,MUTED,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(3*diary_page,mini(rows_diary.size(),3*diary_page+3)):
		var r=rows_diary[i]
		var y=151+(i%3)*90
		harbor.box(self,Rect2(115,y,730,85),Color("fffdf1"),Color("eace9f"),14)
		var id=2+posmod(int(r.portrait)-1,4) if int(r.get("portrait",0))>0 else -1
		if id>=0: kit.fit(self,lounge.CAST,lounge.DOLLS[id],Vector2(161,y+42),65,75)
		else: toy(10,Vector2(161,y+42),58)
		cap(Rect2(211,y+3,361,18),r.name,13,JADE)
		cap(Rect2(614,y+3,211,18),"Familiarity   %d"%r.familiarity,11,CORAL,HORIZONTAL_ALIGNMENT_RIGHT)
		draw_wrapped(Vector2(211,y+33),r.clue,610,INK,10,2)
		var line=""
		for e in r.encounters: line+="Day %d  %s  %s.  "%[e.day,e.drink,e.outcome]
		draw_wrapped(Vector2(211,y+63),line if line!="" else "No completed encounters yet.",610,MUTED,10,2)
	button(Rect2(121,431,116,27),"‹ Previous",func():diary_page=maxi(0,diary_page-1),MUTED,false,diary_page==0)
	cap(Rect2(240,431,100,27),"%d / %d"%[diary_page+1,pages],13,JADE,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(344,431,116,27),"Next ›",func():diary_page=mini(pages-1,diary_page+1),MUTED,false,diary_page==pages-1)
	button(Rect2(663,431,172,27),"J / close",func():diary=false,MINT)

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
	for c in SUMMARY_COLUMNS: text(Vector2(c[1],win.position.y-5),c[0],JADE,11)
	harbor.box(self,win,Color("fffdf4"),WOOD,9,1)
	if rows_s.is_empty(): text(win.position+Vector2(8,15),"No guests today.",MUTED,10)
	# Whole rows only, so nothing is drawn outside the window.
	for k in range(lay.visible):
		var idx=lay.first+k
		if idx>=rows_s.size(): break
		var r=rows_s[idx]
		var y=win.position.y+k*SUMMARY_ROW+14
		if r.has("header"): chip(Rect2(130,y-13,94,17),r.header,JADE,10); continue
		var values=[r.guest,r.wanted,r.servedText,r.resultText,str(r.asks),r.tipText]
		for c in range(values.size()):
			text(Vector2(SUMMARY_COLUMNS[c][1],y),fit_text(values[c],SUMMARY_COLUMNS[c][2]-4),INK if c!=1 else JADE,10)
	if rows_s.size()>lay.visible:
		var track=Rect2(win.end.x-5,win.position.y+2,3,win.size.y-4)
		draw_rect(track,WOOD)
		var h=maxf(8.0,track.size.y*lay.visible/rows_s.size())
		var at=track.position.y+(track.size.y-h)*lay.first/maxf(1,lay.maxFirst)
		draw_rect(Rect2(track.position.x,at,3,h),JADE)

func draw_settlement():
	var weekly=game.phase=="result"
	var details=game.pilot and game.guessing()
	var receipt=game.receipts.back()
	var total=game.totals() if weekly else receipt
	panel(Rect2(98,59,764,423))
	toy(11 if weekly and total.profit>=0 else 10,Vector2(149,79),73)
	cap(Rect2(200,68,355,40),"The week in review" if weekly else "Closing the bar",22)
	chip(Rect2(581,76,251,27),game.result if weekly else "Day %02d receipt"%game.day,JADE if total.profit>=0 else CORAL,13)
	if details: draw_summary_list()
	else:
		for i in 2: kit.fit(self,lounge.CAST,lounge.DOLLS[i],Vector2(370+220*i,173),110,119)
		toy(6,Vector2(480,180),100)
	for i in 2:
		harbor.box(self,Rect2(124+i*362,242,350,124),Color("f7e6c5") if i==0 else Color("dcecd9"),Color.TRANSPARENT,17,0)
	for i in 3:
		cap(Rect2(146,250+i*20,124,18),["Sales","Purchases","Rent"][i],12,MUTED)
		cap(Rect2(300,250+i*20,146,18),"$%d"%[total.sales,total.purchases,total.rent][i],13,INK,HORIZONTAL_ALIGNMENT_RIGHT)
	harbor.box(self,Rect2(138,316,320,38),JADE if total.profit>=0 else CORAL,Color.TRANSPARENT,16,0)
	cap(Rect2(154,316,120,38),"Profit",17,CREAM)
	cap(Rect2(282,316,159,38),"$%d"%total.profit,20,CREAM,HORIZONTAL_ALIGNMENT_RIGHT)
	toy(6,Vector2(524,270),53)
	cap(Rect2(561,248,254,36),"Shared cash   $%d"%game.cash,20,JADE)
	cap(Rect2(506,292,312,22),"%s   Lost %d   Unserved %d   Dirty seats %d"%["Final day" if game.phase=="result" else "Today",receipt.lost,receipt.unserved,receipt.dirtySeats],12)
	draw_wrapped(Vector2(506,331),"Unwashed cups stay dirty overnight. Guests remember their previous visits.",310,MUTED,11,2)
	button(SUMMARY_BUTTON,"Back to setup" if weekly else "E / Enter / next day",reset_game if weekly else func():do_command({"type":"next"}),AMBER)
	var hint="     •     Scroll to see more" if summary_layout().maxFirst>0 else ""
	cap(Rect2(130,435,700,25),"%d payments    /    %d daily receipts"%[game.payments.size(),game.receipts.size()]+hint,12,MUTED,HORIZONTAL_ALIGNMENT_CENTER)

# --- T22 held-cup panels (design/HELD-CUP-PANEL-SPEC.md v2.4, C-MENU-DECISION, C-1216-CUPd/e) ---
# held_cup_view() is pure: it only reads the held item (and, outside guess mode, the public order
# drink). The drawing uses nothing but the view. Guess mode never reads the order's drink, recipe,
# ingredients, price, target, clues or match, nor the remaining/stage/identify helpers (CP-12).
const CUP_PANELS=[Rect2(4,108,96,103),Rect2(860,108,96,103)]
const CUP_BODY=Rect2(6,28,50,47)
const CUP_ICE=Rect2(6,75,50,10)
const CUP_LEGEND=Rect2(59,28,33,60)
const CUP_LABEL_WIDTH=86.0
const CUP_WELL=Color("f5e5c1")
const CUP_WELL_EDGE=Color("e5c693")
const CUP_GLASS_EDGE=Color("668789")
const CUP_LEAF=Color("659c46")
# CP-21 (v2.4, R1-B): only an exact glass (engine fact) gets its confirmed CP-04a shape; every other
# order glass and the courtesy glass (R2-A) is the CP-04b rectangle. The shaker keeps its profile (R3-A).
const CUP_NEUTRAL_PROFILE="rectangle"
const CUP_RECIPE_PROFILES={"gin":"balloon","daiquiri":"coupe","margarita":"coupe","espresso-martini":"martini","mojito":"highball","whiskey":"highball","water":"highball"}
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

func cup_grow_capacity() -> int:
	var capacity=0
	for drink in game.MENU: capacity=maxi(capacity,cup_body_count(drink))
	return capacity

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

func cup_text_width(line: String,size: int) -> float:
	# CP-18 bounds the painted ink, and bold glyphs can overhang their advance (for example
	# "Whiskey Highball": 85 px advance, 86.5 px ink at 10 px), so fit on whichever is wider.
	var advance=harbor.bold.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	return maxf(advance,cup_ink_bounds(Vector2.ZERO,line,size).size.x)

func cup_ellipsize(line: String,width: float,size: int) -> String:
	if cup_text_width(line,size)<=width: return line
	while not line.is_empty() and cup_text_width(line+"…",size)>width: line=line.left(-1)
	return line+"…" if not line.is_empty() else ""

func fit_cup_label(label: String) -> Dictionary:
	# CP-11b (v2.4): the bare name. 10 px if max(advance, ink) <= 86, else 9 px, else 9 px with "…".
	if label.is_empty(): return {"text":"","px":0}
	if cup_text_width(label,10)<=CUP_LABEL_WIDTH: return {"text":label,"px":10}
	return {"text":cup_ellipsize(label,CUP_LABEL_WIDTH,9),"px":9}

func held_cup_view(i: int) -> Dictionary:
	if game==null or i<0 or i>=game.players.size(): return {}
	var item=game.held_by(game.players[i].id)
	if item.is_empty() or item.get("dirty",false): return {}
	var kind=String(item.get("kind",""))
	var view={"player":i,"rect":CUP_PANELS[i],"tag":"P%d" % (i+1),"colour":MINT if i==0 else ROSE,"kind":"","header":"","flag":"","ice":"none","mode":"none","segments":0,"filled":0,"groups":[],"rim":[],"overflow":0,"label":"","labelShown":"","labelSize":0,"outline":"glass","recipe":"","profile":CUP_NEUTRAL_PROFILE,"layoutLimit":false}
	var segments=0
	if kind=="courtesy":
		var filled=String(item.get("recipe",""))=="tap-water"
		view.kind="water" if filled else "spare"; view.header="Water" if filled else "Spare glass"
		view.mode="water" if filled else "none"
		view.profile=CUP_NEUTRAL_PROFILE
		return view
	elif kind=="shaker":
		view.kind="shaker"; view.outline="shaker"; view.header="Shaker"; view.profile="shaker"
		if item.get("shaken",false): view.header+=" shaken"
		elif int(item.get("progress",0))>0: view.header+=" %d/%d" % [int(item.progress),int(game.SHAKES_REQUIRED)]
	elif kind=="":
		view.kind="glass"
		if int(item.get("prepStep",0))>=3 and item.get("shaken",false) and not item.get("rejected",false): view.header+=" shaken"
		view.ice="filled" if int(item.get("prepStep",0))>=3 else "empty"
		if item.get("rejected",false):
			view.outline="rejected"
			var refusers: Array=item.get("handedBackBy",[])
			if not refusers.is_empty():
				view.flag=" back"+(" ×%d" % refusers.size() if refusers.size()>1 else "")
		segments=guess_cup_segments(item) if game.guessing() else public_cup_segments(item)
		view.recipe=game.held_cup_exact_recipe(item)
		if view.recipe!="":
			view.profile=CUP_RECIPE_PROFILES.get(view.recipe,"rocks")
			view.label=String(game.MENU[view.recipe].name)
			var fitted=fit_cup_label(view.label)
			view.labelShown=fitted.text; view.labelSize=fitted.px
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
	if kind=="shaker" or (game.guessing() and segments<=0):
		view.mode="grow"; view.segments=cup_grow_capacity()
	else:
		view.mode="fit"; view.segments=segments
	view.filled=mini(total,view.segments)
	view.overflow=maxi(0,total-view.segments)
	var visible_groups=cup_visible_groups(view).size()
	view.layoutLimit=view.segments>CUP_BODY.size.y/4.0 or visible_groups>CUP_LEGEND.size.y/7.0
	return view

func cup_segment_rect(origin: Vector2,index: int,count: int) -> Rect2:
	# Segment `index` counted from the bottom (0), with `count` equal segments in the body.
	var h=CUP_BODY.size.y/float(count)
	return Rect2(origin+Vector2(CUP_BODY.position.x,CUP_BODY.end.y-(index+1)*h),Vector2(CUP_BODY.size.x,h))

func cup_visible_groups(view: Dictionary) -> Array:
	var groups=[]
	var start=0
	for g in view.groups:
		var shown=mini(int(g.count),view.segments-start)
		if shown<=0: break
		groups.append({"id":g.id,"count":int(g.count),"start":start,"shown":shown})
		start+=shown
	return groups

func cup_icon_rects(view: Dictionary) -> Array:
	var rects=[]
	var groups=cup_visible_groups(view)
	if groups.is_empty() or view.layoutLimit: return rects
	var pitch=minf(10.0,floorf(CUP_LEGEND.size.y/groups.size()))
	var origin: Vector2=view.rect.position
	var previous=CUP_LEGEND.end.y
	for i in range(groups.size()):
		var g=groups[i]
		var low=cup_segment_rect(Vector2.ZERO,g.start,view.segments)
		var high=cup_segment_rect(Vector2.ZERO,g.start+g.shown-1,view.segments)
		var target=roundf((low.end.y+high.position.y-pitch)/2.0)
		var top=clampf(target,CUP_LEGEND.position.y+pitch*(groups.size()-1-i),previous-pitch)
		rects.append({"id":g.id,"count":g.count,"rect":Rect2(origin+Vector2(64,top),Vector2(pitch,pitch))})
		previous=top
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
	art.icon(self,kit,key,area)
	cup_mark("icon",area,Color.WHITE,key)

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

func cup_panel_style() -> StyleBoxFlat:
	return art.panel_style(harbor.TEAL,harbor.GOLD,8,false)

func cup_box(rect: Rect2,fill: Color,edge: Color,radius: int,kind: String="box"):
	var style=art.panel_style(fill,edge,radius,false)
	draw_style_box(style,rect)
	cup_mark(kind,stylebox_bounds(style,rect),fill)

func cup_text(at: Vector2,line: String,colour: Color,size: int=10):
	if line=="": return
	var baseline=at.round()
	draw_string(harbor.bold,baseline,line,HORIZONTAL_ALIGNMENT_LEFT,-1,size,colour)
	cup_mark("text",cup_ink_bounds(baseline,line,size),colour,line,baseline)

func cup_ink_bounds(at: Vector2,line: String,size: int) -> Rect2:
	# The painted glyph boxes (TextServer glyph offset and size per shaped glyph), not the line's
	# ascent/descent metrics, so the CP-18 bounds record what the text actually draws.
	var server=TextServerManager.get_primary_interface()
	var shaped=server.create_shaped_text()
	server.shaped_text_add_string(shaped,line,harbor.bold.get_rids(),size,harbor.bold.opentype_features)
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

func cup_line(a: Vector2,b: Vector2,colour: Color):
	draw_line(a,b,colour,1)
	cup_mark("line",cup_points_bounds(PackedVector2Array([a,b]),1.0),colour)

func cup_polyline(points: PackedVector2Array,colour: Color):
	draw_polyline(points,colour,1)
	cup_mark("polyline",cup_points_bounds(points,1.0),colour)

func cup_polygon(points: PackedVector2Array,colour: Color,kind: String="polygon",detail: String=""):
	draw_colored_polygon(points,colour)
	cup_mark(kind,cup_points_bounds(points),colour,detail)

func cup_body_line(origin: Vector2,profile: String,y: float,colour: Color,inset: float=0.0):
	var sides=art.vessel_edges(origin,profile,y,inset)
	cup_line(Vector2(sides.x,origin.y+y),Vector2(sides.y,origin.y+y),colour)

func cup_meniscus(origin: Vector2,profile: String,y: float,colour: Color):
	var edges=art.vessel_edges(origin,profile,y,2.0)
	var lift=(edges.y-edges.x)*0.12
	cup_line(Vector2(edges.x,origin.y+y),Vector2(edges.x+lift,origin.y+y),colour)
	cup_line(Vector2(edges.y-lift,origin.y+y),Vector2(edges.y,origin.y+y),colour)

func cup_vessel_edge(origin: Vector2,profile: String,bottom: float,colour: Color):
	if profile=="rectangle":
		cup_rectangle_glints(origin,bottom)
		cup_rectangle_outline(origin,bottom,colour)
		return
	var outline=art.vessel_band(origin,profile,CUP_BODY.position.y,bottom)
	outline.append(outline[0])
	cup_polyline(outline,colour)
	cup_body_line(origin,profile,29.0,Color("fffbed"),2.0)
	cup_body_line(origin,profile,bottom-1.5,Color("e6b275"),2.0)
	for y in [33.0,43.0,53.0,63.0]:
		var start=art.vessel_edges(origin,profile,y,2.0)
		var finish=art.vessel_edges(origin,profile,y+8.0,2.0)
		cup_line(Vector2(start.x,origin.y+y),Vector2(finish.x,origin.y+y+8.0),Color(1,1,0.95,0.55))
		cup_line(Vector2(start.y,origin.y+y),Vector2(finish.y,origin.y+y+8.0),Color(0.9,0.97,1,0.40))
	if profile in ["balloon","coupe","martini"]:
		cup_line(origin+Vector2(31,85),origin+Vector2(31,87),colour)
		cup_box(Rect2(origin+Vector2(23,86),Vector2(16,2)),harbor.MILK,colour,1)

func cup_rectangle_glints(origin: Vector2,bottom: float):
	# The same depth marks as the CP-04a helpers below (inset 2), placed on pixel centres so they paint
	# the intended row 29, row bottom-2 and columns 12 and 50 (2 px inside each outline column).
	cup_line(origin+Vector2(12,29.5),origin+Vector2(51,29.5),Color("fffbed"))
	cup_line(origin+Vector2(12,bottom-1.5),origin+Vector2(51,bottom-1.5),Color("e6b275"))
	for y in [33.0,43.0,53.0,63.0]:
		cup_line(origin+Vector2(12.5,y),origin+Vector2(12.5,y+8.0),Color(1,1,0.95,0.55))
		cup_line(origin+Vector2(50.5,y),origin+Vector2(50.5,y+8.0),Color(0.9,0.97,1,0.40))

func cup_rectangle_outline(origin: Vector2,bottom: float,colour: Color):
	# CP-04b / spec 7.6 item 7 (QA T22 Finding 2): the 1 px outline paints exactly pixel columns 10
	# and 52 and rows 28 and bottom-1 (84, or 74 for a courtesy glass), panel-local. Row 85 stays
	# unpainted so the bottom corners keep clear of the well's corner arcs (spec 7.8). A 1 px line on
	# integer coordinates lands in the pixel left of or above it, so the edge is four pixel-aligned
	# 1 px rects instead. Recorded as one closed outline ("polyline") with its painted pixel bounds.
	var outer=Rect2(origin+Vector2(10,CUP_BODY.position.y),Vector2(43,bottom-CUP_BODY.position.y))
	draw_rect(Rect2(outer.position,Vector2(outer.size.x,1)),colour)
	draw_rect(Rect2(outer.position+Vector2(0,outer.size.y-1.0),Vector2(outer.size.x,1)),colour)
	draw_rect(Rect2(outer.position,Vector2(1,outer.size.y)),colour)
	draw_rect(Rect2(outer.position+Vector2(outer.size.x-1.0,0),Vector2(1,outer.size.y)),colour)
	cup_mark("polyline",outer,colour,"rectangle")

func cup_ice_facets(origin: Vector2,profile: String):
	var inner=art.vessel_edges(origin,profile,83.5,1.5)
	var span=inner.y-inner.x
	var w=minf(7.0,span*0.2)
	for i in range(3):
		var x=inner.x+span*(i+0.5)/3.0-w/2.0
		var y=origin.y+77.5+float(i%2)
		var points=PackedVector2Array([Vector2(x,y+2),Vector2(x+w*0.35,y),Vector2(x+w,y+1),Vector2(x+w,y+4),Vector2(x+w*0.6,y+5),Vector2(x,y+4)])
		cup_polygon(points,Color("a9cede"),"facet")
		cup_polygon(PackedVector2Array([points[0],points[1],points[2],Vector2(x+w*0.55,y+2.5)]),Color("fffbed"))
		points.append(points[0])
		cup_polyline(points,Color("708fa4"))

func cup_draw_layers(view: Dictionary):
	var origin: Vector2=view.rect.position
	var profile: String=view.profile
	var colours: Array[Color]=[]
	for g in cup_visible_groups(view):
		var colour=art.ingredient_colour(g.id,MUTED)
		for index in range(g.start,g.start+g.shown):
			var seg=cup_segment_rect(Vector2.ZERO,index,view.segments)
			cup_polygon(art.vessel_band(origin,profile,seg.position.y,seg.end.y,1.0),colour,"band",g.id)
			colours.append(colour)
			cup_meniscus(origin,profile,seg.position.y+1.0,Color(1,1,0.93,0.37))
	var lines=view.segments-1 if view.mode=="fit" else mini(view.filled,view.segments-1)
	for j in range(1,lines+1):
		var y=cup_segment_rect(Vector2.ZERO,j,view.segments).end.y
		var lower_dark=j<=colours.size() and colours[j-1].get_luminance()<0.28
		var upper_dark=j<colours.size() and colours[j].get_luminance()<0.28
		if lower_dark!=upper_dark:
			cup_meniscus(origin,profile,y+(1.0 if lower_dark else -1.0),Color(1,0.96,0.85,0.6))
		else: cup_body_line(origin,profile,y,harbor.MILK if lower_dark else harbor.INK,1.0)

func cup_draw_legend(view: Dictionary):
	var origin: Vector2=view.rect.position
	for icon in cup_icon_rects(view):
		var center_y=icon.rect.get_center().y
		var row=Rect2(Vector2(origin.x+58.5,center_y-icon.rect.size.y/2),Vector2(33 if icon.count>=2 else 17,icon.rect.size.y))
		cup_box(row,Color("fffdf1"),Color("edd4a3"),4)
		var swatch=Rect2(Vector2(origin.x+59,center_y-3),Vector2(4,6))
		cup_box(swatch,art.ingredient_colour(icon.id,MUTED),CUP_WELL_EDGE,1,"swatch")
		draw_cup_icon(icon.id,icon.rect)
		if icon.count>=2:
			var label="×%d" % icon.count
			cup_text(Vector2(origin.x+75,center_y+3),label,harbor.INK,cup_count_size(label,17))

func cup_draw_rim(view: Dictionary):
	var origin: Vector2=view.rect.position
	var shaker: bool=view.kind=="shaker"
	var slots=[31,41] if shaker else [8,19,30]
	if shaker:
		art.inlay(self,origin,"lid")
	for i in range(mini(slots.size(),view.rim.size())):
		draw_cup_icon(view.rim[i],Rect2(origin+Vector2(slots[i],19),Vector2(9,9)))
	if view.rim.size()>slots.size():
		var x=50 if shaker else 42
		cup_count_chip(Rect2(origin+Vector2(x,18),Vector2(66-x,10)),view.rim.size()-slots.size(),MUTED)
	if view.overflow>0:
		cup_count_chip(Rect2(origin+Vector2(67,18),Vector2(25,10)),view.overflow,CORAL)

func cup_count_chip(rect: Rect2,count: int,colour: Color):
	cup_box(rect,harbor.MILK,colour if colour==CORAL else CUP_WELL_EDGE,4)
	var label="+%d" % count
	var size=cup_count_size(label,rect.size.x-2)
	cup_text(Vector2(rect.get_center().x-cup_text_width(label,size)/2,rect.position.y+8),label,colour,size)

func cup_count_size(label: String,width: float) -> int:
	var size=9
	while size>6 and cup_text_width(label,size)>width: size-=1
	return size

func draw_held_cup(view: Dictionary):
	var rect: Rect2=view.rect
	var origin=rect.position
	var style=cup_panel_style()
	draw_style_box(style,rect)
	cup_mark("panel",stylebox_bounds(style,rect),style.bg_color)
	cup_box(rect.grow(-2),harbor.MILK,Color("fffbed"),6)
	art.inlay(self,origin,("frame-plain" if view.header=="" and view.flag=="" else "frame")+view.tag)
	cup_text(origin+Vector2(8,13),view.tag,Color("fffdf1"),9)
	var header=String(view.flag if view.flag!="" else view.header).strip_edges()
	if header=="":
		cup_line(origin+Vector2(30,10),origin+Vector2(78,10),Color("74978a"))
	else:
		cup_text(origin+Vector2(27,13),cup_ellipsize(header,64,9),ROSE if view.flag!="" else harbor.MILK,9)

	var profile: String=view.profile
	if view.layoutLimit:
		cup_text(origin+Vector2(17,58),"Layout limit",CORAL)
	else:
		var bottom=CUP_ICE.end.y if view.ice!="none" else CUP_BODY.end.y
		var surface=Color("efede1") if profile=="shaker" else Color("fffbed")
		if view.kind=="water": surface=art.PIGMENTS.plain_water
		cup_polygon(art.vessel_band(origin,profile,CUP_BODY.position.y,bottom,1.0),surface)
		if view.ice!="none":
			var ice_colour=art.PIGMENTS.ice if view.ice=="filled" else CUP_WELL
			cup_polygon(art.vessel_band(origin,profile,CUP_ICE.position.y,CUP_ICE.end.y,1.0),ice_colour,"ice")
			cup_body_line(origin,profile,CUP_ICE.position.y,CUP_GLASS_EDGE,1.0)
			if view.ice=="filled": cup_ice_facets(origin,profile)
		if view.segments>0: cup_draw_layers(view)
		cup_vessel_edge(origin,profile,bottom,CORAL if view.outline=="rejected" else CUP_GLASS_EDGE)
		art.inlay(self,origin,profile+"/"+str(int(bottom)))
		cup_draw_legend(view)
	cup_draw_rim(view)
	if view.labelShown!="":
		cup_box(Rect2(origin+Vector2(3,89),Vector2(90,12)),Color("155d55"),Color("f4cf86"),5)
		var size: int=view.labelSize
		cup_text(origin+Vector2(48-cup_text_width(view.labelShown,size)/2,98),view.labelShown,harbor.MILK,size)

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
	if screen in ["cup-standard","cup-standard-finished"]:
		# Standard: one press at Ingredients measures the whole Gin & Tonic.
		o.drink="gin"; game.update_recipe(o); o.prepStep=1
		for target in ["glass","ice","materials"]: capture_step(1,target,"interact",{"recipe":"gin"})
		if screen=="cup-standard-finished":
			capture_step(1,"slot-1","pickup")
			for bench_step in range(3): capture_step(1,"slot-1","interact")
			capture_step(1,"slot-1","pickup")
		return
	if screen in ["cup-shaker","cup-overflow"]:
		# P2 holding the free shaker with rum, lime and sugar, three shakes in.
		capture_step(2,game.SHAKER_HOME,"interact")
		for k in ["rum","lime","sugar"]: capture_add(2,k)
		if screen=="cup-overflow":
			# Use the purchased portions from the same service setup.
			for k in ["rum","rum","lime","lime","sugar","salt","orange","cherry","coffee_beans","lime_slice"]: capture_add(2,k)
		for i in range(3): game.resolve([{"playerId":2,"action":"pass"}])
		game.players[1].position=game.map.by_id("slot-2").point
		return
	# Guess ordering: take the order (E) after the greeting, then an iced glass.
	if screen in ["cup-handed-back","cup-handed-back-partial"]:
		o.targetDrink="water"; o.drink="water"; game.update_recipe(o)
		o.clues=[]; game.reveal_clue(o,{"type":"restriction","value":"alcohol-free","id":"restriction:alcohol-free"})
	game.resolve([{"playerId":1,"action":"interact"}])
	capture_step(1,"glass","interact"); capture_step(1,"ice","pickup")
	match screen:
		"cup-guess-half": capture_add(1,"gin"); capture_add(1,"soda")
		"cup-guess-formed": capture_add(1,"gin"); capture_add(1,"tonic")
		"cup-handed-back","cup-handed-back-partial":
			# Complete Gin & Tonic, or (v2.4 CP-21) gin only: an incomplete glass handed back.
			capture_add(1,"gin")
			if screen=="cup-handed-back": capture_add(1,"tonic")
			capture_step(1,o.seatId,"interact")
			game.players[0].position=game.map.by_id("ice").point
		"cup-both":
			capture_add(1,"gin")
			capture_step(2,"glass","interact"); capture_step(2,"tap","interact")
