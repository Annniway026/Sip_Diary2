extends SceneTree
func _initialize(): run.call_deferred()

func run():
	var app=preload("res://scenes/main.tscn").instantiate()
	app.bar_audio.music_enabled=false
	root.add_child(app)
	app.focused=true
	var idle=app.harbor.idle
	var errors=0
	if not (idle.POP<idle.THROW and idle.THROW<idle.CATCH and idle.CATCH<idle.RESEAT): errors+=1
	for t in [0.0,idle.POP,idle.RESEAT,4.98]:
		var hand=idle.left_pose(t)[2]
		if not idle.cap_pose(t,hand).is_equal_approx(hand): errors+=1
	var release=idle.left_pose(idle.THROW)[2]
	var intercept=idle.right_pose(idle.CATCH)[2]
	if (idle.cap_pose(idle.THROW,release)*idle.SPOUT).y>(release*idle.SPOUT).y-80: errors+=1
	if idle.lime_position(idle.THROW).distance_to(release*idle.SPOUT)>0.01: errors+=1
	if idle.lime_position(idle.CATCH).distance_to(intercept*idle.RIM)>0.01: errors+=1
	for instant in [0.29,0.69,1.17,3.43,4.33]:
		if idle.expressions.blink(instant,instant)<0.99 or idle.expressions.blink(instant+0.2,instant)>0.01: errors+=1
	for i in 150:
		var t=i/30.0
		var l=idle.left_pose(t)
		var r=idle.right_pose(t)
		var ll=idle.left_pose(fposmod(t+idle.LOOP,idle.LOOP))
		var rr=idle.right_pose(fposmod(t+idle.LOOP,idle.LOOP))
		for j in 3:
			if l[j].origin.distance_to(ll[j].origin)>0.002 or r[j].origin.distance_to(rr[j].origin)>0.002: errors+=1
		if (l[0]*idle.LEFT_FOOT).distance_to(Vector2(375,394))>0.001: errors+=1
		if (r[0]*idle.RIGHT_FEET).distance_to(Vector2(607,394))>0.001: errors+=1
	for pair in [[idle.left_pose(0),idle.left_pose(idle.LOOP)],[idle.right_pose(0),idle.right_pose(idle.LOOP)]]:
		for j in 3:
			if not pair[0][j].is_equal_approx(pair[1][j]): errors+=1
	var first=app.anim
	for i in 4: await physics_frame
	if app.anim<=first: errors+=1
	app.setup_change(5,1)
	var frozen=app.anim
	for i in 4: await physics_frame
	if app.anim!=frozen: errors+=1
	app.setup_change(5,1)
	for i in 4: await physics_frame
	if app.anim<=frozen: errors+=1
	app.bar_audio.music.stop()
	app.bar_audio.stop_effects()
	app.set_physics_process(false)
	await create_timer(0.15).timeout
	app.queue_free()
	await process_frame
	print("Lid, fruit, blink, loop, foot anchors, live playback, motion toggle: ",errors," failures")
	quit(int(errors!=0))
