extends SceneTree
var app
var errors=0
var count=0

func _initialize():
	run.call_deferred()

func expect(ok: bool,why: String):
	count+=1
	if not ok:
		errors+=1
		printerr("FAIL: ",why)

func settle():
	await process_frame
	await process_frame

func click(x,y):
	var event=InputEventMouseButton.new()
	event.position=Vector2(x,y)
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	app._input(event)
	await settle()

func run():
	app=preload("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.focused=true
	await settle()
	expect(root.content_scale_stretch==Window.CONTENT_SCALE_STRETCH_INTEGER,"preserve integer scaling")
	await click(400,220)
	expect(app.router.modes[0]=="agent","P1 figurine")
	await click(404,408)
	expect(app.router.modes[0]=="keyboard","P1 tag")
	await click(600,300)
	expect(app.router.modes[1]=="gamepad","P2 figurine")
	await click(600,411)
	expect(app.router.modes[1]=="agent","P2 tag")
	await click(600,411)
	await click(180,350)
	expect(app.setup_settings and app.setup_row==4,"book selects week")
	await click(400,220)
	expect(app.router.modes[0]=="keyboard","settings blocks background")
	await click(515,257)
	expect(app.days==6,"week left")
	await click(886,257)
	expect(app.days==7,"week right")
	await click(885,257)
	expect(app.days==1,"week wraps")
	await click(850,52)
	expect(not app.setup_settings,"done")
	await click(803,318)
	expect(app.setup_settings and app.setup_row==7,"radio opens settings")
	await click(686,297)
	expect(app.reduced_motion,"motion")
	await click(580,342)
	expect(not app.bar_audio.music_enabled,"music")
	await click(820,342)
	expect(not app.bar_audio.effects_enabled,"effects")
	var event=InputEventKey.new()
	event.physical_keycode=KEY_ESCAPE
	event.pressed=true
	app._input(event)
	await settle()
	expect(not app.setup_settings and app.days==1,"escape keeps setup")
	await click(481,466)
	expect(app.started and app.game.total_days==1 and app.game.phase=="tutorial","start pilot")
	expect(root.content_scale_mode==Window.CONTENT_SCALE_MODE_CANVAS_ITEMS and root.content_scale_size==Vector2i(960,540),"tutorial preserves the menu's native rendering and logical input coordinates")
	app.reset_game()
	await settle()
	expect(root.content_scale_mode==Window.CONTENT_SCALE_MODE_CANVAS_ITEMS and not app.setup_settings,"return to setup")
	await click(808,410)
	await click(754,213)
	await click(699,464)
	expect(app.started and not app.game.pilot and app.game.phase=="planning","settings starts standard")
	app.bar_audio.music.stop()
	app.bar_audio.stop_effects()
	await create_timer(0.15).timeout
	app.queue_free()
	await process_frame
	print("Harbor setup: ",count," checks, ",errors," failures")
	quit(1 if errors else 0)
