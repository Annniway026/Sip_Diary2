extends SceneTree
var app
var errors=0
var checks=0
func _initialize(): run.call_deferred()
func check(yes,label):
	checks+=1
	if not yes:
		errors+=1
		printerr("FAIL ",label)
func act(id:int,command:String):
	app.game.resolve([{"playerId":id,"action":command}])

func walk_keys(keys:Array,pressed:bool,step:float):
	for code in keys:
		var event=InputEventKey.new()
		event.physical_keycode=code
		event.pressed=pressed
		Input.parse_input_event(event)
	await process_frame
	app._physics_process(step)

func check_directions(step:float):
	var g=app.game
	var fx=app.gestures
	var p=g.players[0]
	var other=g.players[1]
	p.position=g.map.SPAWNS[0]
	other.position=g.map.SPAWNS[1]
	await process_frame
	app.focused=true
	app._physics_process(step)
	check(fx.players[0].facing==Vector2.DOWN and fx.players[1].facing==Vector2.DOWN,"both start facing the room")
	for pair in [
		[[KEY_W,KEY_RIGHT],Vector2.UP,Vector2.RIGHT],
		[[KEY_A,KEY_DOWN],Vector2.LEFT,Vector2.DOWN],
		[[KEY_S,KEY_LEFT],Vector2.DOWN,Vector2.LEFT],
		[[KEY_D,KEY_UP],Vector2.RIGHT,Vector2.UP],
	]:
		var phases=[fx.players[0].phase,fx.players[1].phase]
		await walk_keys(pair[0],true,step)
		check(fx.players[0].facing==pair[1] and fx.players[1].facing==pair[2],
			"independent keyboard facings %s and %s (got %s and %s)"%
			[pair[1],pair[2],fx.players[0].facing,fx.players[1].facing])
		check(fx.players[0].phase!=phases[0] and fx.players[1].phase!=phases[1],"both walking cycles advance")
		await walk_keys(pair[0],false,step)
	check(fx.players[0].facing==Vector2.RIGHT and fx.players[1].facing==Vector2.UP,"idle retains facing")

	g.open_cabinet(p,Vector2.ZERO)
	var before=p.position
	var phase=fx.players[0].phase
	await walk_keys([KEY_A],true,step)
	check(p.position==before and fx.players[0].phase==phase and fx.players[0].facing==Vector2.RIGHT,
		"cabinet navigation does not turn or walk the player")
	await walk_keys([KEY_A],false,step)
	g.close_cabinet(p,"test")

	app.reduced_motion=true
	before=other.position
	phase=fx.players[1].phase
	await walk_keys([KEY_RIGHT],true,step)
	check(other.position.x>before.x and fx.players[1].facing==Vector2.RIGHT and fx.players[1].phase==phase
		and fx.players[1].pace==0.0,"reduced motion turns with no walking cycle")
	await walk_keys([KEY_RIGHT],false,step)
	app.reduced_motion=false

func run():
	var args=OS.get_cmdline_user_args()
	var film=args.size()>0
	var stage=SubViewport.new()
	stage.size=Vector2i(1280,720)
	root.add_child(stage)
	stage.canvas_transform=Transform2D(Vector2(4,0),Vector2(0,4),Vector2(-1184,-1204))
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	app=preload("res://scenes/main.tscn").instantiate()
	app.bar_audio.music_enabled=false
	app.bar_audio.effects_enabled=false
	stage.add_child(app)
	app.set_physics_process(false)
	app.focused=true
	app.prepare_motion_preview()
	var g=app.game
	var fx=app.gestures
	var shaker=g.shaker_item()
	var second=g.held_by(2)
	var p=g.players[0]
	var other=g.players[1]
	print("Staged ",shaker," ",second)
	check(is_same(shaker.holder,1) and shaker.consumed.size()==3,"loaded shaker")
	check(second.get("recipe","")=="tap-water","second cup")
	check(g.map.can_stand(p.position) and g.map.can_stand(other.position),"positions")
	var step=1.0/30
	if film: DirAccess.make_dir_recursive_absolute(args[0])
	app.feedback=""
	if not film:
		await check_directions(step)
		app.prepare_motion_preview()
		g=app.game
		p=g.players[0]
		other=g.players[1]
		shaker=g.shaker_item()
		# Exercise discarded mixed ingredients and reject a repeated attempt.
		var home=p.position
		p.position=g.map.by_id("sink").point
		act(1,"interact")
		check(fx.players[0].action=="shaker_emptied" and fx.players[0].wet and shaker.consumed.is_empty(),"shaker waste")
		check(fx.players[0].target.distance_to(app.world(g.map.by_id("sink").rect.get_center()))<=23,"sink splash targets basin")
		var stamp=fx.players[0].age
		app.anim+=1
		act(1,"interact")
		check(fx.players[0].age==stamp,"empty shaker cannot splash")
		app.capture_add(1,"rum")
		app.capture_add(1,"lime")
		app.capture_add(1,"sugar")
		p.position=home
		app.paused=true
		var clock=app.anim
		app._physics_process(step)
		check(clock==app.anim,"pause stops clock")
		app.paused=false
		app.reduced_motion=true
		fx.reset()
		act(2,"interact")
		check(fx.players[1].action=="","reduced motion")
		app.reduced_motion=false
		app.prepare_motion_preview()
		g=app.game
		p=g.players[0]
		other=g.players[1]
		shaker=g.shaker_item()
		clock=app.anim
		var old_phase=fx.players[0].phase
		app._physics_process(step)
		check(fx.players[0].phase==old_phase and app.anim>clock,"no walking on idle")
	for frame in 171:
		var inputs=[g.neutral(),g.neutral()]
		if frame>=4 and frame<40: inputs[0].move=Vector2.RIGHT if frame<22 else Vector2.LEFT
		if frame>=10 and frame<58: inputs[1].move=Vector2.LEFT if frame<34 else Vector2.RIGHT
		if frame>=44 and frame<100 and (frame-44)%7==0: inputs[0]["pass"]=true
		if frame==110: inputs[0].interact=true
		if frame==73: inputs[1].interact=true
		if frame>=139 and frame<169:
			inputs[0].move=Vector2.RIGHT
			inputs[1].move=Vector2.LEFT
		var before=[p.position,other.position]
		app.anim+=step
		g.step(inputs,step)
		for i in 2: fx.travel(i,g.players[i].position-before[i],step)
		if frame==14: check(fx.players[0].pace>0.9 and fx.players[1].pace>0.9,"two walkers")
		if frame==44: check(shaker.progress==1 and fx.players[0].action=="shaking","Q shake")
		if frame==74: check(fx.players[1].target.distance_to(app.world(g.map.by_id("sink").rect.get_center()))<=23,"water targets basin")
		if frame==74: check(fx.players[1].action=="water_discarded" and fx.players[0].action=="shaking","simultaneous spill and shake")
		if frame==99: check(shaker.shaken and fx.players[0].action=="shaken","last stroke")
		if frame==111: check(fx.players[0].action=="poured" and shaker.consumed.is_empty(),"pouring")
		if film and (args.size()>1 or frame in [0,14,47,52,84,100,122,162]):
			app.queue_redraw()
			await RenderingServer.frame_post_draw
			var im=stage.get_texture().get_image()
			if im.save_jpg(args[0].path_join("%03d.jpg"%frame),0.97)!=OK: errors+=1
			if frame%30==0: print("frame ",frame)
	if not film:
		p.position=g.map.by_id("slot-3").point
		act(1,"interact")
		p.position=g.map.by_id("slot-2").point
		act(1,"interact")
		p.position=g.map.by_id("sink").point
		act(1,"interact")
		check(fx.players[0].action=="discarded" and fx.players[0].wet and g.held_by(1).is_empty(),"mix discarded")
		app.reset_game()
		app.start_game()
		check(fx.players[0].action=="" and fx.players[1].pace==0,"session reset")
	print("Service animation: ",checks," checks / ",errors," failures")
	app.queue_free()
	await process_frame
	quit(1 if errors else 0)
