extends Node2D
const Game = preload("res://scripts/game.gd")
const Agent = preload("res://scripts/agent.gd")
const Router = preload("res://scripts/input_router.gd")
const Provider = preload("res://scripts/customer_provider.gd")
const Conversation = preload("res://scripts/conversation.gd")
const Comparison = preload("res://scripts/comparison.gd")
const BarAudio = preload("res://scripts/bar_audio.gd")
const INK=Color("171622")
const PANEL=Color("252338")
const RAISED=Color("37334d")
const WOOD=Color("765041")
const CREAM=Color("f4e5c6")
const MUTED=Color("ac9fad")
const AMBER=Color("e9ae54")
const MINT=Color("74c6ae")
const ROSE=Color("dc7887")
const RED=Color("df6066")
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
var reduced_motion=false
var buttons: Array=[]
var rows: Array=[0,0]
var pos_row=0
var setup_row=0
var setup_settings=false
var days=7
var pilot=true
var customer_mode="authored"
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

func _ready():
	font=load("res://assets/font/sip-pixel.fnt")
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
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

func prepare_capture(screen: String):
	if screen=="setup": return
	if screen=="settings": setup_settings=true; return
	start_game()
	if screen=="day7-ingredients":
		game.day=7; game.total_days=7; game.cash=1000
		game.menu=game.unlocked_drinks()
		refresh_ingredient_choices()
	if screen=="tutorial": return
	while game.phase=="tutorial": do_command({"type":"tutorial-next"})
	if screen=="planning": return
	if screen=="quantity": quantity_edit={"ingredient":"gin","text":"3","replace":true}; return
	for k in game.PRICES: game.command({"type":"draft","ingredient":k,"quantity":3})
	game.command({"type":"ready"},1); game.command({"type":"ready"},2)
	game.advance(0); game.advance(3)
	var o=game.queue[0]
	game.players[0].position=game.map.by_id(o.seatId).point
	game.resolve([{"playerId":1,"action":"interact"}])
	if screen in ["dialogue","dual-dialogue"]:
		if screen=="dual-dialogue":
			game.advance(15)
			game.advance(3)
			if game.queue.size()>1:
				var second=game.queue[1]
				game.players[1].position=game.map.by_id(second.seatId).point
				game.resolve([{ "playerId":2,"action":"interact"}])
		# A legal authored turn supplies the committed player speech and guest reply.
		game.resolve([{ "playerId":1,"action":"choose","choice":1,"choiceOrderId":o.id,"choiceRevision":o.conversation.revision}])
		if game.pending.has(o.id): game.advance(maxf(0.0,game.pending[o.id].displayAt-game.seconds))
	elif screen in ["ingredients","day7-ingredients"]:
		o.drink="mojito" if screen=="day7-ingredients" else "gin"; game.update_recipe(o); o.prepStep=1
		for target in (["glass","ice"] if screen=="day7-ingredients" else ["glass","ice","materials"]):
			game.players[0].position=game.map.by_id(target).point
			game.resolve([{"playerId":1,"action":"interact","ingredient":"gin"}])
		if screen=="day7-ingredients": game.players[0].position=game.map.by_id("materials").point
	elif screen=="pos":
		game.players[1].position=game.map.pos.point
		game.resolve([{"playerId":2,"action":"interact"}])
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
	message("P2 CONTROLLER CONNECTED" if connected else "CONTROLLER DISCONNECTED - P2 INPUT STOPPED")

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
	undrawn_matched_replies.clear(); departed_reply_notices.clear(); reply_notice_time=0.0
	clear_controls("session_start")
	queue_redraw()

func reset_game():
	provider.cancel_all(); started=false; paused=false; diary=false
	if game!=null: game.record_emitted.disconnect(play_audio_record)
	game=null; clear_controls("setup"); feedback=""; quantity_edit.clear()
	bar_audio.stop_effects()
	bar_audio.set_suspended(not focused)

func play_audio_record(record: Dictionary):
	bar_audio.play_event(record,game.result,game.pilot)

func message(text: String):
	feedback=text.to_upper(); feedback_until=Time.get_ticks_msec()/1000.0+4.0

func refresh_ingredient_choices():
	router.ingredient_choices=game.unlocked_ingredients() if game.pilot else []
	if router.ingredient_choices.is_empty(): return
	for i in range(2):
		if not router.ingredients[i] in router.ingredient_choices:
			router.ingredients[i]=router.ingredient_choices[0]

func phase_changed():
	clear_controls("screen_change")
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
			if input.interact and not previous_inputs[i].interact: do_command({"type":"next"},i+1)
		elif game.phase=="result":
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
	if game.phase!=before: clear_controls("screen_change")
	for n in range(last_records,game.records.size()):
		var event=game.records[n]
		if event.type=="interaction":
			flash.append({"player":event.playerId,"text":event.action.replace("_"," ").to_upper(),"until":anim+0.7})
		elif event.type=="interaction_missed": message("P%d: %s" % [event.playerId,event.reason.replace("_"," ")])
		elif event.get("scheduledDelayMs")!=null and event.has("displayedAtShiftMs"):
			var order=game.find_order(event.orderId)
			var line=order.get("dialogue",{}).get("text","")
			if line!="": undrawn_matched_replies[order.id]={"label":game.label(order),"line":line}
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
	if router.modes[i]=="agent": return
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
			if event.button_index==JOY_BUTTON_BACK: diary=not diary
			if event.button_index==JOY_BUTTON_RIGHT_STICK: dialogue_pages[1]+=1
	if event is InputEventKey and event.physical_keycode==KEY_SHIFT and event.location==KEY_LOCATION_RIGHT: router.right_shift=event.pressed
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
			if started and game.pos_owner and not paused: do_command({"type":"pos-close"},game.pos_owner); clear_controls("pos_close")
			else: toggle_pause()
			return
		if paused: return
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
	if file==null: message("EXPORT FAILED"); return
	var data=game.export_session(router.modes)
	data.engineVersion=Engine.get_version_info().string
	data.device={"p2Gamepad":Input.get_joy_name(router.pad_id) if router.pad_id>=0 else "none"}
	file.store_string(JSON.stringify(data,"  ")); file.close()
	message("EXPORTED TO USER DATA FOLDER")
	print("SESSION EXPORT: ",ProjectSettings.globalize_path(path))
	OS.shell_open(ProjectSettings.globalize_path("user://"))

func text(at: Vector2,line: String,color: Color=CREAM,size: int=10):
	line=line.replace("’","'").replace("“","\"").replace("”","\"").replace("–","-").replace("—","-").replace("…","...").replace("·","/")
	draw_string(font,at.round(),line.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func draw_wrapped(at: Vector2,line: String,width: int,color: Color=CREAM,size: int=10,max_lines: int=8) -> float:
	var chars=maxi(1,int(width/(6.0*size/10)))
	var lines=[]
	var current=""
	for word in line.replace("\n"," \n ").split(" ",false):
		if word=="\n" or current.length()+word.length()+1>chars:
			lines.append(current); current="" if word=="\n" else word
		else: current+=(" " if current!="" else "")+word
	if current!="": lines.append(current)
	for i in range(mini(lines.size(),max_lines)):
		var shown=lines[i]
		if i==max_lines-1 and lines.size()>max_lines: shown=shown.left(maxi(0,chars-3))+"..."
		text(at+Vector2(0,i*(size+5)),shown,color,size)
	return mini(lines.size(),max_lines)*(size+5)

func panel(rect: Rect2,edge: Color=RAISED):
	draw_rect(Rect2(rect.position+Vector2(3,3),rect.size),Color("0e0e17"))
	draw_rect(rect,PANEL); draw_rect(rect,edge,false,2)
	draw_line(rect.position+Vector2(2,2),Vector2(rect.end.x-2,rect.position.y+2),edge.lightened(0.12))

func button(rect: Rect2,label: String,action: Callable,color: Color=CREAM,selected: bool=false,disabled: bool=false):
	var hover=rect.has_point(get_global_mouse_position()) and not disabled
	draw_rect(rect,RAISED.lightened(0.12) if hover else RAISED)
	draw_rect(rect,color if selected or hover else PANEL,false,1)
	text(rect.position+Vector2(8,rect.size.y/2+3),label,MUTED if disabled else color)
	if not disabled: buttons.append({"rect":rect,"label":label,"action":action})

func _draw():
	if font==null: return
	buttons.clear(); draw_rect(Rect2(0,0,960,540),INK)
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
	if not quantity_edit.is_empty():
		buttons.clear()
		draw_rect(Rect2(0,0,960,540),Color(0.03,0.03,0.06,0.8))
		panel(Rect2(282,170,396,194),AMBER)
		text(Vector2(306,202),"BUY "+game.ingredient_name(quantity_edit.ingredient),AMBER,20)
		draw_rect(Rect2(306,218,348,42),INK)
		text(Vector2(322,248),quantity_edit.text+"_",CREAM,20)
		text(Vector2(306,281),"TYPE 0-999 / ENTER SAVE / ESC CANCEL",MUTED)
		button(Rect2(306,308,166,30),"SAVE",submit_quantity,MINT)
		button(Rect2(488,308,166,30),"CANCEL",func():quantity_edit.clear(); clear_controls("quantity_cancel"),MUTED)
	if paused or not focused:
		buttons.clear()
		draw_rect(Rect2(0,0,960,540),Color(0.035,0.03,0.06,0.9))
		panel(Rect2(270,170,420,218),AMBER)
		text(Vector2(302,210),"PAUSED" if focused else "WINDOW INACTIVE",AMBER,20)
		draw_wrapped(Vector2(302,242),"The shift and both players are frozen. Release controls before returning.",350,MUTED)
		draw_audio_controls(Vector2(302,274),350)
		button(Rect2(302,310,350,28),"ESC / RESUME",toggle_pause)
		button(Rect2(302,348,350,24),"BACK TO SETUP",reset_game,MUTED)
	if feedback!="" and Time.get_ticks_msec()/1000.0<feedback_until:
		draw_rect(Rect2(12,514,936,22),INK)
		text(Vector2(20,529),feedback,AMBER)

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
	text(Vector2(16,29),"SIP DIARY",CREAM,20)
	text(Vector2(150,27),"A WEEK, TOGETHER",MUTED)
	text(Vector2(395,27),"DAY %02d / %02d" % [game.day,game.total_days],AMBER)
	var minutes=(1200+mini(240,int(game.seconds*2)))%1440
	text(Vector2(515,27),"%02d:%02d" % [minutes/60,minutes%60],CREAM,20)
	text(Vector2(626,27),"CASH $%d" % game.cash,CREAM)
	if not game.phase in ["settlement","result"]: button(Rect2(746,13,70,22),"F5 SAVE",export_log,MUTED)
	if not game.phase in ["settlement","result"]: button(Rect2(824,13,124,22),"ESC PAUSE",toggle_pause,MUTED)
	draw_line(Vector2(12,43),Vector2(948,43),WOOD,2)

func draw_setup():
	for y in range(0,540,24):
		for x in range(0,960,32):
			draw_rect(Rect2(x,y,31,23),Color("201e2c") if (x/32+y/24)%2 else Color("1b1926"))
	text(Vector2(70,110),"SIP DIARY",CREAM,40)
	text(Vector2(72,142),"TWO HANDS. ONE BAR.",AMBER)
	draw_wrapped(Vector2(72,188),"Listen to your guests. Share the counter. Make a week of evenings your own.",300,MUTED,10,5)
	for i in range(7):
		var x=86+i*39
		draw_rect(Rect2(x,304-(i%3)*12,15,54+(i%3)*12),[MINT,AMBER,ROSE][i%3].darkened(0.45))
		draw_rect(Rect2(x+4,292-(i%3)*12,7,14),[MINT,AMBER,ROSE][i%3])
		draw_rect(Rect2(x+2,323,11,16),CREAM)
	draw_rect(Rect2(65,360,320,12),WOOD)
	draw_rect(Rect2(76,374,298,71),Color("493441"))
	text(Vector2(72,482),"W/S SELECT   A/D CHANGE",MUTED)
	text(Vector2(72,502),"E / ENTER CONFIRM",AMBER)
	panel(Rect2(430,66,464,438),WOOD)
	text(Vector2(454,99),"YOUR EVENING",CREAM,20)
	var labels=["P1  "+router.modes[0],"P2  "+router.modes[1],"GUESTS  "+("SCRIPTED" if customer_mode=="authored" else "AGENT + FALLBACK"),"DIALOGUE  "+("PERSONALITY PILOT" if pilot else "STANDARD"),"WEEK  %d DAYS" % days,"REDUCED MOTION  "+("ON" if reduced_motion else "OFF")]
	var visible=setup_rows()
	for n in range(visible.size()-1):
		var row=visible[n]
		var label=("< LESS SETTINGS" if setup_settings else "SETTINGS >") if row==7 else "<  "+labels[row]+"  >"
		var y=115+n*34 if setup_settings else 142+n*48
		button(Rect2(454,y,416,28 if setup_settings else 36),label,func():setup_row=row; setup_change(row,1),MINT if row==0 else ROSE if row==1 else MUTED,setup_row==row)
	if setup_settings:
		draw_audio_controls(Vector2(454,357),416)
		if customer_mode=="agent": draw_wrapped(Vector2(454,399),"Model ready to connect (unverified)." if provider.configured() else "Script fallback: "+provider.configuration_issue(),416,AMBER,10,2)
		else: text(Vector2(454,404),"SCRIPTED / NO ACCOUNT REQUIRED",MUTED)
	else:
		text(Vector2(454,326),"%d EVENINGS / %s GUESTS" % [days,"SCRIPTED" if customer_mode=="authored" else "AGENT"],MUTED)
		var pad_name=Input.get_joy_name(router.pad_id) if router.pad_id>=0 else "NO GAMEPAD CONNECTED"
		draw_wrapped(Vector2(454,353),"P2 DEVICE: "+pad_name,416,MUTED,10,2)
	button(Rect2(454,432,416,36),"OPEN THE DOORS",start_game,AMBER,setup_row==6)
	if comparison_error: text(Vector2(454,490),"INVALID COMPARISON FILE",RED)
	elif not comparison.is_empty(): text(Vector2(454,490),"MATCHED RESPONSE DELAYS",AMBER)

func draw_audio_controls(at: Vector2,width: float):
	var half := (width-8)/2
	button(Rect2(at,Vector2(half,24)),"F6 MUSIC "+("ON" if bar_audio.music_enabled else "OFF"),bar_audio.toggle_music,MUTED)
	button(Rect2(at+Vector2(half+8,0),Vector2(half,24)),"F7 SFX "+("ON" if bar_audio.effects_enabled else "OFF"),bar_audio.toggle_effects,MUTED)

func draw_recipe_tutorial():
	var drinks=game.new_drinks()
	var drink=drinks[game.tutorial_page]
	var entry=game.MENU[drink]
	var accent=MINT if entry.alcoholFree else AMBER
	panel(Rect2(32,62,896,430),WOOD)
	text(Vector2(56,94),"NEW RECIPE  %d / %d" % [game.tutorial_page+1,drinks.size()],accent)
	text(Vector2(56,132),entry.name,CREAM,28)
	text(Vector2(56,158),entry.flavor.capitalize(),MUTED,12)
	var mixing={"build":"Build in the glass","shake":"Shake","stir":"Stir"}[entry.mixing]
	var garnish=game.stage_ingredients(drink,6)
	var steps=[
		["GLASS + ICE",["Take a glass at GLASS","Add ice at ICE"]],
		["INGREDIENTS",recipe_portions(game.stage_ingredients(drink,3))],
		["MIX + POUR",["Place cup with R / Right Shift / X",mixing+" with Use","Press Use again to pour"]],
		["FINISH + SERVE",(recipe_portions(garnish) if not garnish.is_empty() else ["Press Use to finish"]) + ["Pick up cup and serve"]]
	]
	for i in range(steps.size()):
		var at=Vector2(56+i*218,181)
		draw_rect(Rect2(at,Vector2(194,218)),RAISED)
		draw_rect(Rect2(at,Vector2(194,4)),accent)
		draw_recipe_icon(at+Vector2(97,65),i,accent,entry.mixing)
		text(at+Vector2(14,119),steps[i][0],CREAM,14)
		var y=142
		for line in steps[i][1]:
			y+=draw_wrapped(at+Vector2(14,y),line,166,MUTED,10,2)+2
		if i<steps.size()-1:
			draw_polyline(PackedVector2Array([at+Vector2(201,58),at+Vector2(210,65),at+Vector2(201,72)]),accent,2)
	text(Vector2(56,423),"SELECT MATERIAL  V/C   I/O   PAD Y",MUTED)
	text(Vector2(56,444),"USE  E   ENTER   PAD A    /    ADD ONE PORTION PER PRESS",CREAM)
	var last=game.tutorial_page+1==drinks.size()
	if game.tutorial_page>0:
		button(Rect2(628,449,94,28),"BACK",func():do_command({"type":"tutorial-back"}),MUTED)
	button(Rect2(732,449,170,28),"PLAN SHIFT" if last else "NEXT RECIPE",func():do_command({"type":"tutorial-next"}),accent)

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
	text(Vector2(52,91),"BEFORE THE EVENING",AMBER,20)
	text(Vector2(52,113),"NO TIMER. EDIT TOGETHER, THEN BOTH CONFIRM.",MUTED)
	var keys=game.planning_ingredients()
	var confirm_row=keys.size()+1
	var options=game.menu_options()
	var menu_label=("ALL UNLOCKED" if game.menu==options.back() else menu_preset_label(options.find(game.menu))) if game.pilot else " / ".join(game.menu)
	text(Vector2(64,148),"MENU: "+menu_label,CREAM)
	for i in range(2):
		if rows[i]==0: text(Vector2(36+i*12,148),str(i+1),MINT if i==0 else ROSE)
	if options.size()>1:
		button(Rect2(544,128,24,26),"-",func():plan_edit(0,-1,1),MINT)
		button(Rect2(576,128,24,26),"+",func():plan_edit(0,1,1),MINT)
	text(Vector2(64,173),"INGREDIENT / $ / STOCK / BUY     CLICK BUY TO TYPE",MUTED)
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
		button(Rect2(52+i*278,444,272,30),"P%d %s" % [pid,"CONFIRMED" if pid in game.ready else "CONFIRM"],func():do_command({"type":"ready","revision":game.revision},pid),MINT if i==0 else ROSE,rows[i]==confirm_row)
	panel(Rect2(648,62,280,430))
	text(Vector2(668,92),"SHARED BUDGET",CREAM,20)
	text(Vector2(668,120),"CASH $%d / BUY $%d" % [game.cash,game.cost()],AMBER)
	text(Vector2(668,143),"REMAINING $%d" % (game.cash-game.cost()),MINT)
	text(Vector2(668,173),"TONIGHT'S FLAVORS",AMBER)
	var n=0
	for d in game.menu:
		text(Vector2(668,196+n*32),game.MENU[d].name,CREAM)
		text(Vector2(668,207+n*32),", ".join(game.MENU[d].get("tags",["classic"])),MUTED)
		n+=1
	button(Rect2(668,441,240,32),"BACK TO SETUP",reset_game,MUTED)
	text(Vector2(32,517),"W/S OR ARROWS: SELECT  A/D OR LEFT/RIGHT: EDIT  E/ENTER: CONFIRM",MUTED)

func submit_quantity():
	var result=game.command({"type":"draft","ingredient":quantity_edit.ingredient,"quantity":int(quantity_edit.text)},1)
	if result.ok: quantity_edit.clear(); clear_controls("quantity_saved")
	else: message(result.reason.replace("_"," "))

func world(p: Vector2) -> Vector2: return (Vector2(12,56)+p*0.5).round()

func draw_person(p: Vector2,color: Color,number: int=0,moving: bool=false):
	var at=world(p)
	var step_frame=int(anim*8)%4 if moving and not reduced_motion else 0
	draw_rect(Rect2(at+Vector2(-7,5),Vector2(15,5)),Color("171622"))
	draw_rect(Rect2(at+Vector2(-6,-16),Vector2(12,6)),INK)
	draw_rect(Rect2(at+Vector2(-5,-10),Vector2(10,8)),Color("d5a486"))
	if reduced_motion or int(anim*2)%9!=8:
		draw_rect(Rect2(at+Vector2(-3,-8),Vector2(1,1)),INK); draw_rect(Rect2(at+Vector2(3,-8),Vector2(1,1)),INK)
	draw_rect(Rect2(at+Vector2(-7,-2),Vector2(14,11)),color)
	draw_rect(Rect2(at+Vector2(-3,0),Vector2(6,9)),CREAM.darkened(0.12))
	draw_rect(Rect2(at+Vector2(-5,9),Vector2(4,4+(step_frame%2)*2)),INK)
	draw_rect(Rect2(at+Vector2(2,9),Vector2(4,6-(step_frame%2)*2)),INK)
	if number:
		if number==1: draw_rect(Rect2(at+Vector2(-9,-30),Vector2(18,11)),color)
		else: draw_colored_polygon(PackedVector2Array([at+Vector2(0,-33),at+Vector2(12,-25),at+Vector2(0,-17),at+Vector2(-12,-25)]),color)
		text(at+Vector2(-6,-22),"P%d" % number,INK)

func draw_cup(at: Vector2,color: Color=AMBER,dirty: bool=false):
	at=at.round()
	draw_rect(Rect2(at,Vector2(8,10)),MUTED if dirty else CREAM)
	draw_rect(Rect2(at+Vector2(2,2),Vector2(4,5)),WOOD if dirty else color)
	draw_rect(Rect2(at+Vector2(2,10),Vector2(4,2)),CREAM)

func draw_service():
	draw_set_transform(Vector2(158,0))
	# Floor and fixtures use the same authoritative geometry as collisions.
	draw_rect(Rect2(12,56,620,450),Color("302937"))
	for y in range(114,500,24):
		draw_line(Vector2(20,y),Vector2(624,y),Color("25202e"))
		for x in range(20+(16 if y%48 else 0),624,32): draw_line(Vector2(x,y),Vector2(x,y+24),Color("25202e"))
	draw_rect(Rect2(20,64,604,42),PANEL)
	text(Vector2(36,88),"THE EVENING ROOM",MUTED)
	text(Vector2(505,88),"OPEN 20-00",AMBER)
	# Hard-edged shelf bottles and wall lights share the font/icon pixel grid.
	for i in range(9):
		var x=260+i*23
		draw_rect(Rect2(x,81,8,14),[MINT,AMBER,ROSE][i%3].darkened(0.35))
		draw_rect(Rect2(x+2,77,4,5),[MINT,AMBER,ROSE][i%3])
		draw_rect(Rect2(x+1,86,6,4),CREAM)
	draw_rect(Rect2(252,97,217,3),WOOD)
	draw_rect(Rect2(world(Vector2(40,490)),Vector2(500,195)),Color("252b36"))
	for y in range(308,496,16): draw_line(Vector2(32,y),Vector2(532,y),Color("1c202b"))
	for fixture in game.map.colliders:
		var r=Rect2(world(fixture.rect.position),fixture.rect.size*0.5)
		draw_rect(Rect2(r.position+Vector2(0,4),r.size),INK)
		draw_rect(r,WOOD if fixture.id.begins_with("seat-") or fixture.id.begins_with("slot-") or fixture.id=="return" else RAISED)
		draw_line(r.position+Vector2(2,2),Vector2(r.end.x-2,r.position.y+2),Color("946749") if fixture.id.begins_with("seat-") else MUTED)
		if fixture.id.begins_with("seat-") or fixture.id=="return":
			for yy in range(int(r.position.y)+12,int(r.end.y)-3,12):
				draw_line(Vector2(r.position.x+3,yy),Vector2(r.end.x-3,yy),Color("67473c"))
			if fixture.id.begins_with("seat-") and fixture.kind=="table":
				draw_rect(Rect2(r.get_center()+Vector2(-3,-10),Vector2(6,9)),AMBER)
				draw_rect(Rect2(r.get_center()+Vector2(-1,-13),Vector2(2,4)),CREAM)
		if fixture.label!="":
			var label=fixture.label
			if fixture.id.begins_with("seat-"):
				label=fixture.label
				var t=game.seat_state(fixture.id)
				if t.state=="Dirty": draw_cup(r.get_center()+Vector2(-4,-8),WOOD,true)
			text(Vector2(r.position.x+4,r.end.y-5),label,CREAM)
		elif fixture.id.begins_with("slot-"): text(r.position+Vector2(4,20),fixture.label,MUTED)
		elif fixture.id in ["glass","ice","materials","sink","tap"]:
			text(Vector2(r.position.x+4,r.end.y-5),fixture.label,CREAM)
			if fixture.id=="glass": draw_cup(r.position+Vector2(8,5)); draw_cup(r.position+Vector2(25,5))
			if fixture.id=="ice":
				draw_rect(Rect2(r.position+Vector2(8,5),Vector2(10,8)),Color("a2c4cf")); draw_rect(Rect2(r.position+Vector2(25,9),Vector2(10,8)),CREAM)
			if fixture.id=="materials":
				for i in range(5):
					draw_rect(Rect2(r.position+Vector2(7+i*18,6),Vector2(8,10)),[MINT,AMBER,ROSE][i%3]); draw_rect(Rect2(r.position+Vector2(9+i*18,3),Vector2(4,3)),CREAM)
			if fixture.id=="sink":
				draw_rect(Rect2(r.position+Vector2(7,6),Vector2(24,12)),INK); draw_rect(Rect2(r.position+Vector2(10,8),Vector2(18,8)),Color("547284"))
			if fixture.id=="tap":
				draw_rect(Rect2(r.position+Vector2(8,4),Vector2(3,12)),MUTED); draw_rect(Rect2(r.position+Vector2(8,4),Vector2(12,3)),CREAM)
		if fixture.id=="pos":
			draw_rect(Rect2(r.position+Vector2(8,7),Vector2(34,22)),INK); draw_rect(Rect2(r.position+Vector2(11,10),Vector2(28,14)),MINT)
	text(Vector2(42,368),"WORK",MUTED)
	text(Vector2(227,285),"PASSAGE",AMBER)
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
	for i in range(2):
		var p=game.players[i]
		draw_person(p.position,MINT if i==0 else ROSE,p.id,previous_inputs[i].get("move",Vector2.ZERO)!=Vector2.ZERO)
		var c=game.held_by(p.id)
		if not c.is_empty(): draw_cup(world(p.position)+Vector2(7,-1),MINT if c.recipe=="tap-water" else AMBER,c.get("dirty",false))
		var nearby=game.map.nearby(p.position,game.map.stations)
		var seat=game.map.nearby_seat(p.position)
		if not seat.is_empty(): nearby=seat
		if game.map.nearby_pos(p.position): nearby=game.map.pos
		if not nearby.is_empty(): text(world(p.position)+Vector2(-18,25),nearby.label,MINT if i==0 else ROSE)
	for c in game.items:
		if c.holder is String and c.holder.begins_with("slot-"):
			draw_cup(world(game.map.by_id(c.holder).rect.get_center())+Vector2(3,-9))
	if not reduced_motion:
		for f in flash:
			var p=game.players[f.player-1]
			text(world(p.position)+Vector2(-28,-35-roundi((0.7-(f.until-anim))*8)),f.text,AMBER)
	draw_set_transform(Vector2.ZERO)
	draw_context_hints()
	draw_floating_dialogues()
	if game.pos_owner:
		buttons.clear()
		draw_pos()
	draw_guest_feedback()
	if customer_mode=="agent" and game.comparison.is_empty(): text(Vector2(16,76),agent_connection_status(),AMBER,10)
	text(Vector2(16,59),"J DIARY   E/ENTER USE   R/SHIFT TAKE/PLACE   Q/SLASH PASS   ESC PAUSE",MUTED)

func agent_connection_status() -> String:
	var replies=0
	var fallbacks=0
	var last="Awaiting first conversation" if provider.configured() else provider.configuration_issue()
	for event in game.records:
		if event.type=="customer_agent_reply": replies+=1; last="Model reply accepted"
		elif event.type=="customer_agent_fallback": fallbacks+=1; last=event.reason
	if not game.pending.is_empty(): last="Waiting for model"
	return "GUEST AI: %d LIVE / %d FALLBACK | %s" % [replies,fallbacks,last]

func guest_feedback() -> Array:
	# Every waiting guest has an unobstructed marker, even under a dialogue card.
	var markers=[]
	var width=936.0/maxi(1,game.queue.size())
	for i in range(game.queue.size()):
		var order=game.queue[i]
		var wait=game.patience(order)
		markers.append({"orderId":order.id,"rect":Rect2(16+i*width,80,width-8,26),"fraction":wait.fraction,"remaining":wait.seconds,"label":"#%02d / %s / %ds" % [order.customerNumber,game.map.by_id(order.seatId).label,ceili(wait.seconds)]})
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
		var owner=order.get("conversation",{}).get("owner",0)
		if owner==i+1 and order.prepStep==0: return order
		if owner in [0,i+1] and order.seatId==near.get("id","") and order.prepStep==0: nearby=order
	return nearby

func dialogue_rect(i: int,order: Dictionary) -> Rect2:
	var anchor=world(game.map.by_id(order.seatId).customer)+Vector2(158,0)
	# Separate horizontal lanes keep both players' complete exchanges readable.
	var x=clampf(anchor.x-170,16,124) if i==0 else clampf(anchor.x-170,496,604)
	return Rect2(x,clampf(anchor.y+26 if anchor.y<220 else anchor.y-224,110,270),340,206)

func floating_dialogues() -> Array:
	var cards=[]
	for i in range(2):
		var order=conversation_for_player(i)
		if not order.is_empty(): cards.append({"player":i+1,"order":order,"rect":dialogue_rect(i,order)})
	return cards

func draw_floating_dialogues():
	for card in floating_dialogues():
		var i=card.player-1
		var current=card.order
		var rect=card.rect
		var at=rect.position
		var color=MINT if i==0 else ROSE
		var anchor=world(game.map.by_id(current.seatId).customer)+Vector2(158,0)
		draw_line(anchor,Vector2(clampf(anchor.x,rect.position.x+14,rect.end.x-14),rect.position.y if anchor.y<rect.position.y else rect.end.y),color,2)
		panel(rect,color)
		text(at+Vector2(12,18),"P%d / %s" % [i+1,game.label(current)],color)
		var pages=dialogue_text_pages(current.get("dialogue",{}).get("text","Greet the guest at their seat."))
		var memory=current.get("conversation",{}).get("memory",{})
		if not memory.is_empty(): pages.append_array(dialogue_text_pages("VERIFIED MEMORY: "+memory.text))
		var transcript=current.get("conversation",{}).get("transcript",[])
		var player_pages=dialogue_text_pages(transcript.back().playerText) if not transcript.is_empty() else [""]
		var page_count=maxi(pages.size(),player_pages.size())
		var page=dialogue_pages[i]%pages.size()
		draw_wrapped(at+Vector2(12,38),pages[page],316,CREAM,10,3)
		if page_count>1:
			var reader=i
			button(Rect2(at+Vector2(272,5),Vector2(58,18)),("T " if i==0 else "P ")+"%d/%d" % [dialogue_pages[i]%page_count+1,page_count],func():dialogue_pages[reader]+=1,AMBER)
		draw_rect(Rect2(at+Vector2(10,84),Vector2(320,63)),RAISED)
		text(at+Vector2(18,99),"P%d" % [i+1],color)
		if not transcript.is_empty():
			draw_wrapped(at+Vector2(18,115),player_pages[dialogue_pages[i]%player_pages.size()],304,CREAM,10,3)
		else: text(at+Vector2(18,120),"CHOOSE YOUR REPLY BELOW",MUTED)
		var choices=[] if current.get("customerReplyPending",false) else Conversation.choices(game,current)
		for n in range(choices.size()):
			var choice=n
			var oid=current.id
			var rev=current.conversation.revision
			var pid=i+1
			var key=("F" if n==0 else "G") if i==0 else ("K" if n==0 else "L") if router.modes[1]=="keyboard" else ("LB" if n==0 else "RB")
			button(Rect2(at+Vector2(10,153+n*23),Vector2(320,21)),"["+key+"] "+choice_label(choices[n]),func():click_choice(pid,oid,rev,choice+1),color)
		if choices.is_empty(): text(at+Vector2(12,178),"WAITING FOR REPLY..." if current.get("customerReplyPending",false) else "E / ENTER / A TO CONFIRM",AMBER)

func draw_context_hints():
	for i in range(2):
		var color=MINT if i==0 else ROSE
		var at=Vector2(16+i*474,494)
		draw_rect(Rect2(at,Vector2(458,42)),INK)
		var cup=game.held_by(i+1)
		if cup.is_empty():
			var slot=game.map.nearby(game.players[i].position,game.map.slots)
			for item in game.items:
				if is_same(item.holder,slot.get("id","")): cup=item; break
		var selected=game.ingredient_name(router.ingredients[i]) if game.pilot else router.recipes[i]
		text(at+Vector2(8,14),"P%d / %s%s" % [i+1,selected," / STOCK %d" % game.stock.get(router.ingredients[i],0) if game.pilot else ""],color)
		var hint="V/C SELECT / E ADD" if i==0 else "I/O SELECT / ENTER ADD (PAD Y/A)"
		if cup.get("dirty",false): hint="DIRTY CUP / WASH AT SINK"
		elif not cup.is_empty():
			var order=game.find_order(cup.get("orderId",""))
			if not order.is_empty():
				var step=clampi(int(order.prepStep),0,8)
				hint=["GREET GUEST","TAKE GLASS","ADD ICE","ADD INGREDIENTS","PLACE + MIX","POUR","FINISH","DELIVER TO GUEST", "WASH AT SINK"][step]
				if game.pilot and step in [3,6]:
					var remaining=game.remaining_ingredients(cup,order,step)
					var parts=[]
					for k in remaining:
						if remaining[k]>0: parts.append("%s %d" % [game.ingredient_name(k),remaining[k]])
					hint=("ADD: " if step==3 else "FINISH: ")+", ".join(parts) if not parts.is_empty() else "USE TO CONTINUE"
			elif cup.get("kind","")=="courtesy": hint="WATER FOR A WAITING GUEST"
		# All required materials remain readable rather than clipping late recipes.
		draw_wrapped(at+Vector2(8,28),hint,442,MUTED,10,2)

func dialogue_text_pages(line: String) -> Array:
	var lines=[]
	var current=""
	for word in line.split(" ",false):
		if current.length()+word.length()+1>46: lines.append(current); current=word
		else: current+=(" " if current!="" else "")+word
	if current!="": lines.append(current)
	var pages=[]
	for i in range(0,lines.size(),3): pages.append("\n".join(lines.slice(i,mini(i+3,lines.size()))))
	return pages if not pages.is_empty() else [""]

func choice_label(choice: Dictionary) -> String:
	var drink=game.MENU.get(choice.get("drink",""),{}).get("name","").to_upper()
	return {"ask":"ASK ABOUT TASTES","suggest":"SUGGEST "+drink,"explain":"EXPLAIN "+drink,"keep":"RESPECT ORIGINAL CHOICE","finish":"TAKE THE ORDER","clarify":"CLARIFY "+drink,"recall":"RECALL VERIFIED LIKING"}.get(choice.id,choice.text)

func click_choice(id: int,order_id: String,rev: int,choice: int):
	if paused or not focused or router.modes[id-1]=="agent": return
	# Queue an input edge for the next shared simulation tick; never mutate rules here.
	queued_choices[id]={"choiceOrderId":order_id,"choiceRevision":rev,"choice":choice}

var queued_choices: Dictionary={}

func draw_pos():
	var owner=game.pos_owner
	panel(Rect2(112,144,520,274),AMBER)
	text(Vector2(128,169),"P%d / POS TERMINAL" % owner,AMBER)
	text(Vector2(128,190),"CASH $%d" % game.cash,MUTED)
	text(Vector2(348,190),"CURRENT STOCK",AMBER)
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
	labels.append_array(["END SHIFT NOW","CLOSE POS"])
	for i in range(labels.size()):
		var row=i
		button(Rect2(128,207+i*29,204,24),labels[i],func():pos_row=row; pos_confirm(),RED if i==end_row else CREAM,pos_row==i)

func menu_preset_label(index: int) -> String:
	if not game.pilot: return ["GIN + WATER","WHISKEY + WATER","ALL THREE DRINKS"][index]
	if index==game.menu_options().size()-1: return "ALL UNLOCKED"
	if index==0: return "STARTER DRINKS"
	if index==1: return game.MENU[game.new_drinks().back()].name.to_upper()+" + WATER"
	return "CUSTOM"

func draw_diary():
	panel(Rect2(96,80,768,408),WOOD)
	text(Vector2(120,112),"THE SHARED DIARY",AMBER,20)
	text(Vector2(120,135),"HEARD CLUES AND VERIFIED OUTCOMES / THE SHIFT CONTINUES",MUTED)
	var rows_diary=game.public_diary()
	if rows_diary.is_empty(): text(Vector2(120,175),"Greet a guest to begin your notes.",MUTED)
	var page_size=3
	var pages=maxi(1,ceili(float(rows_diary.size())/page_size))
	diary_page=clampi(diary_page,0,pages-1)
	for i in range(diary_page*page_size,mini(rows_diary.size(),(diary_page+1)*page_size)):
		var r=rows_diary[i]
		var y=170+(i%page_size)*91
		text(Vector2(120,y),r.name+" / FAMILIARITY %d" % r.familiarity,MINT)
		draw_wrapped(Vector2(120,y+19),r.clue,710,CREAM,10,2)
		var line=""
		for e in r.encounters: line+="DAY %d %s %s. " % [e.day,e.drink,e.outcome]
		draw_wrapped(Vector2(120,y+53),line if line!="" else "No completed encounters yet.",710,MUTED,10,2)
	button(Rect2(120,444,116,25),"< PREVIOUS",func():diary_page=maxi(0,diary_page-1),MUTED)
	text(Vector2(254,462),"%d / %d" % [diary_page+1,pages],MUTED)
	button(Rect2(348,444,116,25),"NEXT >",func():diary_page=mini(pages-1,diary_page+1),MUTED)
	button(Rect2(664,444,172,25),"J / CLOSE",func():diary=false,AMBER)

func draw_settlement():
	panel(Rect2(100,72,760,414),WOOD)
	text(Vector2(130,110),"THE WEEK IN REVIEW" if game.phase=="result" else "CLOSING THE BAR",AMBER,20)
	var receipt=game.receipts.back()
	text(Vector2(130,146),game.result if game.phase=="result" else "DAY %02d RECEIPT" % game.day,CREAM,20)
	var total=game.totals() if game.phase=="result" else receipt
	var labels=["SALES       $%d" % total.sales,"PURCHASES   $%d" % total.purchases,"RENT        $%d" % total.rent,"PROFIT      $%d" % total.profit]
	for i in range(4): text(Vector2(130,190+i*34),labels[i],CREAM,20 if i==3 else 10)
	text(Vector2(500,190),"SHARED CASH $%d" % game.cash,MINT,20)
	text(Vector2(500,228),"TODAY LOST %d / UNSERVED %d" % [receipt.lost,receipt.unserved],MUTED)
	text(Vector2(500,254),"DIRTY SEATS %d" % receipt.dirtySeats,MUTED)
	draw_wrapped(Vector2(500,285),"Unwashed cups stay dirty into tomorrow. A new evening does not reset your guests' history.",310,MUTED)
	button(Rect2(290,386,380,36),"BACK TO SETUP" if game.phase=="result" else "E / ENTER / NEXT DAY",reset_game if game.phase=="result" else func():do_command({"type":"next"}),AMBER)
	text(Vector2(130,458),"%d PAYMENTS / %d DAILY RECEIPTS" % [game.payments.size(),game.receipts.size()],MUTED)
