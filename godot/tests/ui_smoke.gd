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

func run():
	app=Main.instantiate(); root.add_child(app)
	app.set_physics_process(false)
	await process_frame
	app.focused=true
	check(not app.started and app.font!=null,"native setup and bitmap font load")
	app.start_game(); tick()
	check(app.game.phase=="planning" and not app.router.blocked[0] and not app.router.blocked[1],"neutral controls unlock both streams")
	await key(KEY_S,true); await key(KEY_DOWN,true); tick()
	check(app.rows==[1,1],"two keyboard planning cursors move independently")
	await key(KEY_S,false); await key(KEY_DOWN,false); tick()
	await key(KEY_D,true); await key(KEY_RIGHT,true); tick()
	check(app.game.draft.gin==2,"both players can edit shared purchases")
	await key(KEY_D,false); await key(KEY_RIGHT,false); tick()
	app.quantity_edit={"ingredient":"tonic","text":"0","replace":true}
	await key(KEY_4,true); await key(KEY_4,false); await key(KEY_ENTER,true); await key(KEY_ENTER,false); tick()
	check(app.quantity_edit.is_empty() and app.game.draft.tonic==4,"typed quantity submits through authoritative budget checks")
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
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN); tick()
	await key(KEY_K,true)
	check(app.router.sample(1).choice==1 and app.router.sample(0).choice==0,"laptop P2 dialogue alias is isolated")
	await key(KEY_K,false)
	await key(KEY_SHIFT,true,KEY_LOCATION_LEFT)
	check(not app.router.sample(1).pickup,"left Shift never drives P2 pickup")
	await key(KEY_SHIFT,false,KEY_LOCATION_LEFT)
	await key(KEY_SHIFT,true,KEY_LOCATION_RIGHT)
	check(app.router.sample(1).pickup,"right Shift drives P2 pickup")
	await key(KEY_SHIFT,false,KEY_LOCATION_RIGHT)
	var recipe=app.router.recipes[1]
	await key(KEY_O,true); await key(KEY_O,false)
	check(app.router.recipes[1]!=recipe,"laptop P2 recipe alias works")
	app.game.players[0].position=app.game.map.pos.point
	app.game.resolve([{"playerId":1,"action":"interact"}])
	await key(KEY_ESCAPE,true); await key(KEY_ESCAPE,false)
	check(app.game.pos_owner==0 and not app.paused,"Esc closes POS before global pause")
	await key(KEY_J,true); await key(KEY_J,false)
	check(app.diary,"shared diary can open without pausing")
	var active_frame=app.game.frame; tick()
	check(app.game.frame>active_frame,"diary leaves simulation active")
	check(app.dialogue_text_pages("A ".repeat(160)).size()>1,"long dialogue can be read in pages")
	app.game.total_days=1
	app.game.resolve([{"playerId":1,"action":"interact"}])
	app.game.command({"type":"end-shift"},1)
	await key(KEY_ENTER,true); tick(); await key(KEY_ENTER,false)
	check(not app.started and app.game==null,"weekly result confirmation returns to native setup")
	app.queue_free(); await process_frame
	print("GODOT UI: %d checks / %d failures (synthetic input; physical devices pending)" % [checks,failures])
	quit(0 if failures==0 else 1)
