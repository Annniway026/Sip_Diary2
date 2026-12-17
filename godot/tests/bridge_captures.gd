extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var dir=OS.get_cmdline_user_args()[0]
	var small="--small" in OS.get_cmdline_user_args()
	if small:
		root.size=Vector2i(960,540)
		dir=ProjectSettings.globalize_path("res://test-output/t22")
	DirAccess.make_dir_recursive_absolute(dir)
	var app=preload("res://scenes/main.tscn").instantiate()
	app.bar_audio.music_enabled=false
	app.bar_audio.effects_enabled=false
	root.add_child(app)
	app.set_physics_process(false)
	app.smoke_capture="tour"
	for screen in (["cup-table1-card","cup-table1-empty"] if small else ["cup-both","cup-handed-back","actions","cup-book","cup-guess-formed","tables","setup","cup-table1-card"]):
		if app.started: app.reset_game()
		app.focused=true
		if screen=="actions":
			app.prepare_motion_preview()
			for i in 5: app.game.resolve([{"playerId":1,"action":"pass"}])
			app.anim+=0.08
		else: app.prepare_capture(screen)
		app.sync_room()
		app.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var im=root.get_texture().get_image()
		print(screen," ",im.get_size()," ",im.save_png(dir.path_join("cap-"+screen+".png")))
		if screen=="cup-table1-card": print("Card ",app.dialogue_rect(0,{"seatId":app.tables_first_seat()}))
	app.queue_free()
	await process_frame
	quit()
