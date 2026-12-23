extends SceneTree
const Game=preload("res://scripts/game.gd")
const Geometry=preload("res://scripts/geometry.gd")
const Agent=preload("res://scripts/agent.gd")
const Router=preload("res://scripts/input_router.gd")
const Provider=preload("res://scripts/customer_provider.gd")
const Comparison=preload("res://scripts/comparison.gd")
const GuessDialogue=preload("res://tests/guess_dialogue.gd")
var failures: Array=[]
var checks=0

func check(condition: bool,label: String):
	checks+=1
	if not condition: failures.append(label); printerr("FAIL: ",label)

func _initialize():
	test_daily_unlocks()
	test_cocktail_menu()
	test_plan()
	test_input()
	test_shared_service()
	test_map()
	test_table_layout()
	test_cabinet()
	test_guess()
	test_order_mix()
	test_rejected_redirect()
	test_universal_glass()
	test_universal_seats()
	test_universal_closing()
	test_universal_agent()
	test_lift()
	test_lift_agent()
	test_week()
	# T20 live guess dialogue: offline fake/recorded replies only.
	GuessDialogue.new().run(check)
	print("GODOT NATIVE: %d checks / %d failures" % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func new_game(): return Game.new()
func new_agent(): return Agent.new()

func stocked(fixture_day: int=1):
	var g=Game.new(7,1)
	g.day=fixture_day
	g.menu=g.unlocked_drinks()
	finish_tutorial(g)
	for k in g.stock: g.stock[k]=20
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0); g.advance(3)
	return g

func finish_tutorial(g):
	for drink in g.new_drinks():
		g.command({"type":"tutorial-next"})

func test_daily_unlocks():
	var g=new_game()
	var lessons=[["water","gin"],["daiquiri"],["margarita"],["negroni"],["espresso-martini"],["old-fashioned"],["mojito"]]
	var unlocked=[]
	for i in range(lessons.size()):
		var today=lessons[i]
		unlocked.append_array(today)
		check(g.day==i+1 and g.phase=="tutorial" and g.tutorial_page==0 and g.new_drinks()==today and g.menu==unlocked,"day opens on its new recipes / day %d" % (i+1))
		g.advance(200)
		var denied=g.command({"type":"ready"},2)
		check(not denied.ok and g.ready.is_empty() and g.seconds==0 and g.queue.is_empty(),"tutorial blocks opening and leaves service clock idle / day %d" % g.day)
		if g.day==1:
			check(not g.command({"type":"tutorial-back"}).ok,"first card cannot be rewound")
			g.command({"type":"tutorial-next"})
			check(g.phase=="tutorial" and g.tutorial_page==1,"first card continues to the second recipe before planning")
			g.command({"type":"tutorial-back"})
			check(g.tutorial_page==0,"tutorial allows revisiting previous card")
		finish_tutorial(g)
		check(g.phase=="planning" and not g.command({"type":"tutorial-next"}).ok,"final card opens planning exactly once / day %d" % g.day)
		if i+1<lessons.size():
			var future_menu=["water",lessons[i+1][0]]
			check(g.command({"type":"menu","menu":future_menu}).get("reason")=="locked_drink" and g.menu==unlocked and g.revision==i,"planning rejects future drink without changing plan / day %d" % g.day)
		g.command({"type":"ready"},1); g.command({"type":"ready"},2)
		g.advance(3)
		check(not g.queue.is_empty() and g.queue.all(func(o):return o.drink in unlocked),"arrivals request unlocked drinks / day %d" % g.day)
		use(g,2,"pos")
		if i+1<lessons.size():
			var future_menu=["water",lessons[i+1][0]]
			check(g.command({"type":"pos-menu","menu":future_menu},2).get("reason")=="locked_drink" and g.menu==unlocked,"POS rejects future drink / day %d" % g.day)
			var original=g.queue[0].drink
			check(g.command({"type":"pos-menu","menu":["water","gin"]},2).ok and g.queue[0].drink==original,"POS accepts starter menu and preserves existing ticket / day %d" % g.day)
		g.command({"type":"end-shift"},2)
		if i+1<lessons.size(): g.command({"type":"next"})
	check(g.phase=="result" and g.day==7,"seven-day progression ends on the final result")

func use(g,id: int,target: String,action: String="interact",recipe: String="gin",extra: Dictionary={}):
	if target.begins_with("ing-") and target.trim_prefix("ing-") in g.map.BACK_BAR:
		cabinet_use(g,id,target.trim_prefix("ing-"),action,recipe,extra); return
	g.players[id-1].position=g.map.by_id(target).point
	var intent={"playerId":id,"action":action,"recipe":recipe}
	intent.merge(extra,true)
	g.resolve([intent])

func press(g,id: int,fields: Dictionary={},dt: float=0.0):
	# One simulation frame where only player id sends input (the partner sends neutral).
	var inputs=[Game.neutral(),Game.neutral()]
	inputs[id-1].merge(fields,true)
	g.step(inputs,dt)

func cabinet_move_to(g,id: int,cell: Array):
	# Single direction presses, each released, until the engine's cursor is on the cell.
	var p=g.players[id-1]
	var guard=0
	while p.cabinetOpen and p.cabinetCell!=cell and guard<12:
		var row=int(cell[0])-int(p.cabinetCell[0])
		var col=int(cell[1])-int(p.cabinetCell[1])
		press(g,id,{"move":Vector2(signf(col),0) if col!=0 else Vector2(0,signf(row))}); press(g,id)
		guard+=1

func cabinet_use(g,id: int,key: String,action: String="add",recipe: String="gin",extra: Dictionary={}):
	# T21 v5: a bottle comes from the liquor cabinet: E opens, directions choose, the action, then E closes.
	var p=g.players[id-1]
	p.position=g.map.by_id("cabinet").point
	if not p.cabinetOpen: g.resolve([{"playerId":id,"action":"interact"}])
	cabinet_move_to(g,id,g.map.cabinet_cell_of(key))
	var intent={"playerId":id,"action":action,"recipe":recipe}
	intent.merge(extra,true)
	g.resolve([intent])
	if p.cabinetOpen: g.resolve([{"playerId":id,"action":"interact"}])

func test_shared_service():
	# Rules every guest and teammate meets: one action wins a contest, a deadline beats a delivery, the
	# POS has one owner, a sale is paid once, and commands of removed modes are refused.
	var g=stocked()
	for p in g.players: p.position=g.map.by_id("glass").point
	g.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(g.held_by(1).get("kind","glass")!="shaker" and not g.held_by(1).is_empty() and g.held_by(2).get("id","")!=g.held_by(1).id,"same-frame glasses are never one shared cup")
	use(g,2,"sink")
	var c=g.held_by(1)
	for p in g.players: p.position=g.map.by_id("slot-1").point
	g.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(c.holder=="slot-1" and g.held_by(2).is_empty(),"same-frame place and take cannot chain")
	g.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(is_same(c.holder,1) and g.held_by(2).is_empty(),"same-frame take has one winner")
	use(g,1,"sink")
	var served=guess_order(1,"gin"); var sg=served[0]; var so=served[1]
	take(sg,so)
	var cup=mix(sg,so,1,"gin")
	use(sg,1,"seat-2")
	check(sg.payments.is_empty() and is_same(cup.holder,1),"wrong seat cannot receive a drink")
	use(sg,1,so.seatId); use(sg,1,so.seatId)
	check(sg.payments.size()==1 and so.status=="paid" and sg.payments[0].customerId==so.customerId and sg.payments[0].itemId==so.itemId,"correct recipient pays exactly once and the payment keeps guest and cup")
	check(sg.relationships[so.customerId].familiarity==1 and sg.relationships[so.customerId].encounters.size()==1,"a verified delivery is recorded once")
	sg.record_encounter(so)
	check(sg.relationships[so.customerId].encounters.size()==1,"recording the same visit again adds nothing")
	var diary=JSON.stringify(sg.public_diary())
	check(not diary.contains("trust") and not diary.contains("drinkAffinity") and not diary.contains("Customer #") and sg.public_diary()[0].name==sg.profiles[so.customerId].displayName,"the diary names the guest and keeps hidden preference and trust out")
	sg.advance(10)
	check(sg.seat_state(so.seatId).state=="Dirty","guest departure dirties the seat")
	use(sg,2,so.seatId); use(sg,2,"sink")
	check(cup.holder=="washed" and sg.seat_state(so.seatId).state=="Clean","washing reopens the seat")
	var late=guess_order(1,"gin"); var lg=late[0]; var lo=late[1]
	take(lg,lo); mix(lg,lo,1,"gin")
	lg.players[0].position=lg.map.by_id(lo.seatId).point
	lg.seconds=lo.admittedAt+lo.patienceBudget-0.05
	var input=Game.neutral(); input.interact=true
	lg.step([input,Game.neutral()],0.05)
	check(lo.status!="paid" and lg.payments.is_empty(),"the deadline wins over a same-frame delivery")
	var pos=stocked()
	use(pos,1,"pos")
	var target=pos.orders[0].targetDrink
	pos.command({"type":"pos-menu","menu":["gin"]},1)
	check(pos.orders[0].targetDrink==target,"a POS menu change keeps existing requests")
	check(not pos.command({"type":"end-shift"},2).ok,"a teammate cannot hijack the POS")
	var before=JSON.stringify([pos.queue,pos.stock,pos.cash])
	for command in [{"type":"recommend","orderId":pos.queue[0].id,"drink":"gin"},{"type":"no-such-command"}]:
		check(pos.command(command,1).get("reason","")=="invalid_action" and JSON.stringify([pos.queue,pos.stock,pos.cash])==before,"refused: the guess game has no '%s' command" % command.type)
	pos.command({"type":"end-shift"},1); pos.command({"type":"end-shift"},1)
	check(pos.receipts.size()==1 and pos.totals().rent==10,"early close settles and charges rent once")

func last_miss(g) -> String:
	for i in range(g.records.size()-1,-1,-1):
		if g.records[i].type=="interaction_missed": return g.records[i].reason
	return ""

func test_cocktail_menu():
	var catalog=Game.new()
	check(catalog.MENU.size()==8 and catalog.menu==["water","gin"],"eight recipes with two starters")
	for id in catalog.MENU:
		if id=="water": continue
		var entry=catalog.MENU[id]
		if id!="gin":
			check(entry.source.slug==id and entry.source.ingredients.size()>=3 and entry.source.method!="","IBA recipe and provenance retained / "+id)
		check(not catalog.allowed("theo",id) if catalog.profiles.theo.preferences.hardRestrictions.alcoholFree else true,"restriction guard / "+id)
		for customer in catalog.profiles:
			if catalog.profiles[customer].preferences.hardRestrictions.alcoholFree:
				check(not catalog.allowed(customer,id) and catalog.allowed(customer,"water"),"alcohol-free restriction / "+customer+" / "+id)
		var g=stocked(int(entry.unlockDay))
		var o=g.queue[0]
		# Fixture assigns an explicit request so every recipe is exercised independently of preference sampling.
		o.drink=id; g.update_recipe(o)
		o.targetDrink=id
		take(g,o,["taste:sweet"]); mix(g,o,1,id); use(g,1,o.seatId)
		check(g.payments.size()==1 and o.status=="paid" and g.payments[0].amount==entry.price,"full preparation and sale / "+id)
		check(g.find_item(o.itemId).consumed==entry.recipe,"stock consumption matches game recipe / "+id)
		check(g.records.any(func(e):return e.type=="interaction" and e.action=="shaken")==(entry.mixing=="shake"),"only shaken drinks use the shaker / "+id)
		for k in entry.recipe: check(g.stock[k]==20-(0 if g.free_ingredient(k) else entry.recipe[k]),"ingredient deducted once / "+id+" / "+k)

func test_plan():
	var g=new_game()
	finish_tutorial(g)
	check(g.profiles.size()==21,"all customer profiles bundled natively")
	g.command({"type":"ready"},1)
	var rev=g.revision
	g.command({"type":"draft","ingredient":"soda","quantity":4},2)
	check(g.ready.is_empty(),"plan edits revoke both confirmations")
	check(not g.command({"type":"ready","revision":rev},1).ok,"stale plan cannot open")
	check(not g.command({"type":"draft","ingredient":"gin","quantity":999},1).ok,"over-budget purchase rejected")
	check(g.draft.gin==0 and g.cash==100,"invalid purchase is atomic")
	g.advance(9999)
	check(g.seconds==0 and g.phase=="planning","planning has no clock")
	g.command({"type":"ready"},1); check(g.phase=="planning","one approval does not open")
	g.command({"type":"ready"},2)
	check(g.cash==96 and g.stock.soda==4 and g.phase=="service","two approvals buy once")
	g.command({"type":"ready"},2)
	check(g.cash==96 and g.ledger.size()==1,"repeated approval never repurchases")
	var policy=new_agent()
	for modes in [["agent","keyboard"],["keyboard","agent"]]:
		var mixed=new_game()
		finish_tutorial(mixed)
		mixed.command({"type":"draft","ingredient":"soda","quantity":2},1)
		for i in range(20): policy.planning(mixed,modes)
		check(mixed.phase=="planning" and mixed.ready==[modes.find("agent")+1] and mixed.draft.soda==2,"mixed agent respects human edits and only confirms itself")

func test_input():
	var g=stocked()
	var a=Game.neutral(); a.move=Vector2(1,0)
	var b=Game.neutral(); b.move=Vector2(-1,0)
	var p=g.players[0].position
	g.step([a,b],0.05)
	check(g.dual_seconds==0.05 and g.players[0].position.x>p.x,"simultaneous independent movement")
	var before=g.players[0].position
	a.move=Vector2(1,1); g.step([a,Game.neutral()],0.05)
	check(g.players[0].position.distance_to(before)<=8.00001,"diagonal speed normalized")
	g.clear_input("pause")
	check(g.players.all(func(player):return player.held and player.pickupHeld and player.choiceHeld),"pause suppresses held action edges")
	var r=Router.new()
	check(r.axis(0.2)==0 and r.axis(-0.1)==0 and is_equal_approx(r.axis(1),1),"gamepad deadzone")
	r.modes=["keyboard","gamepad"]; r.pad_id=-1
	check(r.sample(1).move==Vector2.ZERO and not r.sample(1).interact,"disconnected pad is neutral")
	var pad=r.pad_frame(Vector2(0.05,-0.1),Vector2.RIGHT,[JOY_BUTTON_A,JOY_BUTTON_RIGHT_SHOULDER])
	check(pad.move==Vector2.RIGHT and pad.interact and pad.choice==2 and not pad.pickup,"simulated standard pad keeps D-pad, action and shoulder choice separate")
	var keyboard=Game.neutral(); keyboard.move=Vector2.LEFT
	var simultaneous=stocked()
	simultaneous.step([keyboard,pad],0.05)
	check(simultaneous.dual_seconds>0,"keyboard and simulated gamepad run in same native tick")
	var edge=stocked()
	var o=edge.queue[0]
	edge.players[0].position=edge.map.by_id(o.seatId).point
	a=Game.neutral(); a.interact=true
	edge.step([a,Game.neutral()],0)
	var count=edge.players[0].count
	for i in range(5): edge.step([a,Game.neutral()],0)
	check(edge.players[0].count==count,"held interaction does not repeat")
	edge.step([Game.neutral(),Game.neutral()],0)
	edge.step([a,Game.neutral()],0)
	check(edge.players[0].count==count+1,"release allows next independent interaction")

func test_map():
	var g=new_game()
	check(g.map.seats.size()==9 and g.map.slots.size()==5,"three tables plus six bar seats, five work slots")
	for fixture in g.map.colliders:
		check(not g.map.can_stand(fixture.rect.get_center()),"solid fixture "+fixture.id)
	check(g.map.clear(Vector2(520,620),Vector2(520,400)),"two-cell service passage remains open")
	for target in g.map.stations+g.map.slots+g.map.seats+[g.map.pos]:
		check(g.map.can_stand(target.point) and g.map.nearest(target.point)>=0,"reachable service approach "+target.id)
	var before=Vector2(300,620)
	check(g.map.move(before,Vector2(-200,0)).x>218,"long movement cannot tunnel through glass cabinet")

func reachable(map,a: Vector2,b: Vector2) -> bool:
	# A path exists on the walking graph between the nearest standable cells of a and b.
	var from=map.nearest(a)
	var to=map.nearest(b)
	return from>=0 and to>=0 and (from==to or map.graph.get_id_path(from,to).size()>0)

func tables_game():
	# Day 7 Pilot service where the engine seats all three guests at the room tables: the bar seats are
	# held only while the guests choose, then restored (same staging as the main.gd "tables" capture).
	var g=Game.new(7,1)
	g.day=7; g.menu=g.unlocked_drinks()
	finish_tutorial(g)
	for k in g.stock: g.stock[k]=20
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	held_bar_guests(g)
	return g

func held_bar_guests(g):
	var held=[]
	for t in g.seats:
		if t.kind=="bar" and t.state in ["Empty","Clean"]: held.append([t,t.state]); t.state="Held"
	g.advance(40)
	for pair in held: pair[0].state=pair[1]
	g.advance(4)

func test_table_layout():
	# T21, design/INGREDIENT-LAYOUT-SPEC.md v5: section 4 items 1-9c as amended by section 2c (prep table
	# walk-up spots, room tables and chairs). Cabinet items 10-18 are in test_cabinet().
	var g=Game.new(7,1)
	var map=g.map
	var prep=map.shelves.filter(func(s):return s.shelf=="prep")
	# 1/10 (L-01 as amended): 12 walk-up spots, all on one Prep table collider; no back-bar walk-up spots.
	check(map.shelves.size()==12 and prep.size()==12 and not map.shelves.any(func(s):return s.shelf in ["front","back"]),"L-01/2c Pilot has 12 walk-up spots, all on the prep table")
	check(map.by_id("prep").get("rect",Rect2())==Rect2(264,796,320,64) and map.colliders.filter(func(c):return c.id=="prep").size()==1,"L-01 one prep table collider Rect2(264,796,320,64)")
	check(not map.colliders.any(func(c):return c.id.begins_with("ing-")),"L-01 ingredient spots are not separate colliders")
	# 2 (L-02): prep order; the back order lives on as the cabinet reading order (checked in test_cabinet).
	var prep_order=["salt","lime","sugar","mint","lime_slice","orange","cherry","sugar_cube","plain_water","syrup","espresso","coffee_beans"]
	check(prep.map(func(s):return s.ingredient)==prep_order,"L-02 prep table order left to right")
	check(map.by_id("ing-coffee_beans").index==11 and map.by_id("ing-gin").is_empty(),"L-02 coffee beans is prep 11; gin has no walk-up spot")
	# L-03 prep coordinates.
	var coords=true
	for i in range(12):
		var px=268+26*i
		coords=coords and prep[i].rect==Rect2(px,796,26,64) and prep[i].icon==Rect2(px,800,26,32) and prep[i].point==Vector2(px+13,776)
	check(coords and prep[11].point==Vector2(567,776),"L-03 every prep hit rect, icon rect and stand point matches the spec")
	# 3 (L-04): each stand point can stand and picks its own spot, not a neighbour.
	for s in map.shelves:
		check(map.can_stand(s.point) and map.shelf_at(s.point).get("id","")==s.id,"L-04 stand point picks its own spot / "+s.id)
	check(map.shelf_at(Vector2(307,776)).get("id","")=="ing-lime","L-04 at (307,776) the lime is picked, not salt or sugar")
	var boundary=true
	for i in range(11):
		var mid=(prep[i].point.x+prep[i+1].point.x)/2.0
		boundary=boundary and map.shelf_at(Vector2(mid-2,776)).get("id","")==prep[i].id and map.shelf_at(Vector2(mid+2,776)).get("id","")==prep[i+1].id
	check(boundary,"L-04 no wrong-spot pick 2 px either side of each prep boundary")
	# 4 (L-05): stations keep priority at their own stand points.
	for id in ["glass","ice","work","sink","tap","cabinet"]:
		check(map.can_stand(map.by_id(id).point) and map.shelf_at(map.by_id(id).point).is_empty(),"L-05 no prep spot is picked at a station stand point / "+id)
	# Accepted: R at the Ice stand point adds ice, never salt (L-05).
	var iced=stocked(7)
	var io=iced.queue[0]
	io.drink="margarita"; iced.update_recipe(io); io.prepStep=1
	use(iced,1,"glass"); var salt=iced.stock.salt
	use(iced,1,"ice","add")
	check(iced.held_by(1).prepStep==3 and iced.stock.salt==salt and not iced.held_by(1).consumed.has("salt"),"L-05 R at the Ice stand point adds ice, not salt")
	# E and R pressed in the same frame at Ice: E has no use there and must not swallow R (L-05).
	for id in [1,2]:
		var both=stocked(7)
		var bo=both.queue[0]
		bo.prepStep=1
		use(both,id,"glass")
		var label=" / P%d" % id
		both.players[id-1].position=both.map.by_id("ice").point
		press(both,id,{"interact":true})
		check(both.held_by(id).prepStep==2,"L-05 refused: E alone at Ice adds no ice"+label)
		press(both,id); press(both,id,{"interact":true,"pickup":true})
		check(both.held_by(id).prepStep==3,"L-05 E and R in the same frame at Ice still add ice"+label)
		# Rejected: an iced glass takes no second ice, and holding both keys does not repeat.
		var ice_events=func(): return both.records.filter(func(e):return e.type=="interaction" and e.action=="iced").size()
		press(both,id,{"interact":true,"pickup":true}); press(both,id); press(both,id,{"interact":true,"pickup":true})
		check(both.held_by(id).prepStep==3 and ice_events.call()==1,"L-05 refused: E and R together never ice a glass twice"+label)
		# Elsewhere E keeps priority: at the cabinet both keys open it and add nothing.
		both.players[id-1].position=both.map.by_id("cabinet").point
		var both_stock=both.stock.duplicate()
		press(both,id); press(both,id,{"interact":true,"pickup":true})
		check(both.players[id-1].cabinetOpen and both.stock==both_stock and both.held_by(id).consumed.is_empty(),"L-13 E and R in the same frame at the cabinet only open it"+label)
	test_same_frame_add()
	# 7 (L-08): every stand point reachable from both spawns and from Ice.
	var targets=map.shelves.map(func(s):return s.point)
	for id in ["glass","ice","work","sink","tap","cabinet","seat-3","seat-4","seat-5"]: targets.append(map.by_id(id).point)
	targets.append(map.SPAWNS[1])
	var paths=true
	for start in [map.SPAWNS[0],map.SPAWNS[1],map.by_id("ice").point]:
		for t in targets: paths=paths and reachable(map,start,t)
	check(paths,"L-08 every prep, station, cabinet and table stand point is reachable from both spawns and Ice")
	check(map.can_stand(Vector2(240,780)) and map.can_stand(Vector2(450,728)) and map.can_stand(Vector2(450,778)),"L-08 Ice-prep gap and workbench-prep corridor stay standable")
	var clearance=true
	for p in (map.stations+map.slots).map(func(a):return a.point):
		clearance=clearance and map.distance(p,map.by_id("prep").rect)>=18
	check(clearance,"L-08 the prep table is at least 18 from every station and slot stand point")
	# 8 (L-09, prep part): icons lie inside the prep top.
	check(prep.all(func(s):return map.PREP_TOP.encloses(s.icon) and s.icon.end.y<=838 and map.by_id("prep").rect.encloses(s.rect)),"L-09 every prep icon is inside the prep table top")
	# 9b (L-11): room tables 64 px lower.
	for i in range(3):
		var x=200+i*420
		var t=map.by_id("seat-%d" % (3+i))
		check(t.rect==Rect2(x-80,230,160,74) and t.point==Vector2(x,336) and t.customer==Vector2(x-108,262),"L-11/L-12 table rect, stand point and guest point / "+t.id)
		check(map.customer_route(t)==[Vector2(1200,380),Vector2(1200,352),Vector2(x-108,352),Vector2(x-108,262)],"L-12 guest route / "+t.id)
		check(map.can_stand(t.point) and map.nearby_seat(t.point).get("id","")==t.id and not map.work_area(t.point),"L-11 table stand point can stand, picks its table and is outside the work area / "+t.id)
		var crosses=false
		var route=map.customer_route(t)
		for k in range(1,route.size()):
			for n in range(41):
				var q=route[k-1].lerp(route[k],n/40.0)
				for other in map.seats.filter(func(a):return a.kind=="table"): crosses=crosses or other.rect.has_point(q)
		check(not crosses,"L-12 guest route crosses no table / "+t.id)
		# Screen mapping (main.gd world()): y=56+p.y*0.5; the "#NN" tag reaches 32 px above the guest.
		check(56+t.customer.y*0.5-32>=112,"L-11 guest tag top at screen y>=112, clear of the order bar / "+t.id)
	check(map.seats.filter(func(a):return a.kind=="bar").all(func(a):return a.customer.y in [445.0,626.0,730.0]),"L-11 bar seats and their guests are unchanged")
	# 9c (L-12): two chair colliders per table; the guest sits on the left chair.
	check(map.chairs.size()==6,"L-12 six chairs")
	for i in range(3):
		var x=200+i*420
		var left=map.by_id("chair-%d-left" % (3+i))
		var right=map.by_id("chair-%d-right" % (3+i))
		check(left.get("rect",Rect2())==Rect2(x-128,243,40,48) and right.get("rect",Rect2())==Rect2(x+88,243,40,48),"L-12 left and right chair rects / table %d" % (i+1))
		check(left in map.colliders and right in map.colliders,"L-12 both chairs are colliders / table %d" % (i+1))
		var solid=true
		for c in [left,right]:
			for q in [c.rect.get_center(),c.rect.position+Vector2(2,2),c.rect.end-Vector2(2,2)]: solid=solid and not map.can_stand(q)
		check(solid,"L-12 refused: no one can stand inside a chair / table %d" % (i+1))
		check(left.rect.has_point(map.by_id("seat-%d" % (3+i)).customer) and not right.rect.has_point(map.by_id("seat-%d" % (3+i)).customer),"L-12 the guest point is on the left chair, the right stays empty / table %d" % (i+1))
		check(map.nearby_seat(left.point).is_empty() and map.shelf_at(left.point).is_empty() and not map.nearby_pos(left.point),"L-12 a chair has no interaction reach of its own / table %d" % (i+1))
	check(map.seats.size()==9 and map.seats.filter(func(a):return a.kind=="table").size()==3,"L-12 still one guest per table, nine seats")
	var room=tables_game()
	var seated=room.queue.filter(func(o):return o.seatId in ["seat-3","seat-4","seat-5"])
	check(seated.size()==3 and room.seats.filter(func(t):return t.kind=="table" and t.state=="Occupied").size()==3,"L-12 the engine seats three guests at the three tables")
	var at_chair=true
	for o in seated:
		at_chair=at_chair and room.map.route_position(o.customerRoute,1.0)==room.map.by_id(o.seatId).customer
	check(at_chair,"L-12 each table guest's walk ends on the left chair")
	# Rejected: E or R beside a chair does nothing to seats, orders, stock or money.
	var snapshot=[JSON.stringify(room.seats),JSON.stringify(room.queue),room.stock.duplicate(),room.ledger.size(),room.payments.size()]
	room.players[0].position=Vector2(52,267)
	check(room.map.can_stand(Vector2(52,267)),"L-12 a player can stand beside the left chair")
	room.resolve([{"playerId":1,"action":"interact"}]); room.resolve([{"playerId":1,"action":"add"}])
	check([JSON.stringify(room.seats),JSON.stringify(room.queue),room.stock,room.ledger.size(),room.payments.size()]==snapshot and not room.players[0].cabinetOpen,"L-12 refused: E or R beside a chair changes no seat, order, stock or ledger")
	var guest=room.find_order(room.seat_state("seat-3").orderId)
	var guest_before=JSON.stringify(guest)
	var records_before=room.records.size()
	use(room,1,"seat-3")
	check(JSON.stringify(guest)!=guest_before and room.records.slice(records_before).any(func(e):return e.get("orderId","")==guest.id and e.type!="interaction_missed"),"L-11 E at the table stand point still greets the table guest")

func test_same_frame_add():
	# A key with no use at Ice or a prep spot must not swallow an R pressed in the same frame (L-05, prep walk-up R).
	var g=stocked(7)
	var o=g.queue[0]
	var p=g.players[0]
	for keys in [{"pass":true},{"choice":1}]:
		o.prepStep=1; use(g,1,"glass")
		p.position=g.map.by_id("ice").point
		press(g,1); press(g,1,keys.merged({"pickup":true}))
		check(g.held_by(1).prepStep==3,"L-05 %s and R in the same frame at Ice still add ice" % keys.keys()[0])
		use(g,1,"sink"); press(g,1)
	# A built drink with a prep-table ingredient.
	var item=""
	for drink in g.MENU:
		if g.MENU[drink].get("mixing","")=="shake": continue
		for k in g.MENU[drink].recipe:
			if item=="" and k in g.map.PREP_TABLE and k!="coffee_beans":
				item=k
		if item!="": break
	check(item!="","fixture: a built drink uses a prep-table ingredient")
	for keys in [{"interact":true},{"pass":true},{"choice":1}]:
		o.prepStep=1; use(g,1,"glass"); use(g,1,"ice","add")
		p.position=g.map.by_id("ing-"+item).point
		var before=g.stock[item]
		press(g,1); press(g,1,keys)
		check(g.stock[item]==before and g.held_by(1).consumed.is_empty(),"prep table refused: %s alone adds nothing" % keys.keys()[0])
		press(g,1); press(g,1,keys.merged({"pickup":true})); press(g,1,keys.merged({"pickup":true}))
		check(g.stock[item]==before-1 and g.held_by(1).consumed=={item:1},"prep table: %s and R in the same frame add one portion, held keys do not repeat" % keys.keys()[0])
		use(g,1,"sink"); press(g,1)
	# Refused: beside the last prep spot the Sink is in reach too, so E still pours the glass out.
	o.prepStep=1; use(g,1,"glass"); use(g,1,"ice","add")
	p.position=g.map.by_id("ing-coffee_beans").point
	var beans=g.stock.coffee_beans
	press(g,1); press(g,1,{"interact":true,"pickup":true})
	check(g.held_by(1).is_empty() and o.prepStep==1 and g.stock.coffee_beans==beans,"prep table refused: E keeps emptying at the Sink's reach and R adds nothing")
	# Q keeps shaking a held shaker beside an ingredient; E there has no use, so R adds.
	var s=stocked(7)
	use(s,1,s.SHAKER_HOME)
	s.players[0].position=s.map.by_id("ing-lime").point
	press(s,1); press(s,1,{"interact":true,"pickup":true})
	check(s.shaker_item().consumed=={"lime":1},"prep table: E and R in the same frame add to the held shaker")
	press(s,1); press(s,1,{"pass":true,"pickup":true})
	check(s.shaker_item().progress==1 and s.shaker_item().consumed=={"lime":1},"prep table refused: Q and R with the shaker still shake and add nothing")

func cabinet_events(g,type: String,id: int) -> Array:
	return g.records.filter(func(e):return e.type==type and e.get("playerId",0)==id)

func test_cabinet():
	# T21 v5 section 2c, section 4 items 10-18 (L-13..L-20 and the Agent rule).
	var g=Game.new(7,1)
	var map=g.map
	# 10: the cabinet is a Pilot station whose collider stays the `return` rect.
	var cab=map.by_id("cabinet")
	check(cab.get("rect",Rect2())==Rect2(40,470,376,104) and cab.get("point",Vector2())==Vector2(228,596) and cab in map.stations,"L-13 cabinet station on the return rect, Agent stand point (228,596)")
	check(map.colliders.filter(func(c):return c.rect==Rect2(40,470,376,104)).size()==1 and not map.colliders.any(func(c):return c.id=="cabinet"),"L-13 walking is unchanged: one collider, the existing return rect")
	# 12 (L-14): 6x2 grid, row-major in the L-02 back order, cells and icons inside the cabinet.
	var cells=map.cabinet_cells()
	var order=["tonic","gin","campari","vermouth","rum","soda","tequila","triple_sec","vodka","coffee_liqueur","whiskey","bitters"]
	check(cells.size()==12 and cells.map(func(c):return c.ingredient)==order,"L-14 twelve cells, read row by row in the back order, none empty")
	var grid_ok=true
	for r in range(2):
		for c in range(6):
			var cell=map.cabinet_cell([r,c])
			grid_ok=grid_ok and cell.rect==Rect2(48+60*c,476+48*r,60,46) and cell.icon==Rect2(63+60*c,482+48*r,30,34) and cab.rect.encloses(cell.rect) and cell.rect.encloses(cell.icon)
	check(grid_ok,"L-14 every cell rect and icon rect matches the spec and lies inside the cabinet")
	var day7=stocked(7)
	check(map.cabinet_cell([1,2]).ingredient=="vodka" and day7.map.cabinet_cell([1,2]).ingredient=="vodka","L-14 cell (1,2) is vodka on Day 1 and Day 7")
	check(map.cabinet_cell([5,9]).id=="cabinet-1-5" and map.cabinet_cell([-1,-3]).id=="cabinet-0-0","L-14 refused: an out-of-grid index is clamped into the grid")
	# 11 (L-13): open and close; priority versus Glasses and seats; room side refused.
	var o=day7.queue[0]
	o.drink="gin"; day7.update_recipe(o); o.prepStep=1
	var p=day7.players[0]
	check(map.cabinet_reach(Vector2(228,596)) and map.distance(Vector2(228,596),map.by_id("glass").rect)>36,"L-13 the cabinet wins at (228,596); Glasses are 36.9 away")
	p.position=Vector2(228,596)
	day7.resolve([{"playerId":1,"action":"interact"}])
	check(p.cabinetOpen and cabinet_events(day7,"cabinet_opened",1).size()==1 and day7.held_by(1).is_empty(),"L-13 E at (228,596) opens the cabinet and takes nothing")
	day7.resolve([{"playerId":1,"action":"interact"}])
	check(not p.cabinetOpen and cabinet_events(day7,"cabinet_closed",1).size()==1,"L-15 E closes the cabinet and records cabinet_closed")
	p.position=Vector2(97,596)
	day7.resolve([{"playerId":1,"action":"interact"}])
	check(p.cabinetOpen and day7.held_by(1).is_empty(),"L-13 distinguishing: on the stand line the cabinet (22) beats Glasses (24) for E")
	day7.resolve([{"playerId":1,"action":"interact"}])
	use(day7,1,"glass")
	check(not p.cabinetOpen and day7.held_by(1).get("prepStep",0)==2,"L-13 E at the Glasses stand point still takes a glass")
	var before=day7.records.size()
	p.position=Vector2(200,452)
	day7.resolve([{"playerId":1,"action":"interact"}])
	check(not p.cabinetOpen and day7.records.slice(before).any(func(e):return e.type=="interaction_missed") and not map.cabinet_reach(Vector2(200,452)),"L-13 refused: E on the room side (200,452) opens nothing and records a miss")
	var room_side=true
	for x in range(52,413,2): room_side=room_side and not map.cabinet_reach(Vector2(x,452)) and map.shelf_at(Vector2(x,452)).is_empty()
	check(room_side,"L-06/L-13 nothing is reached from the room side y=452, x=52..412")
	var seated=stocked(7)
	var guest=seated.queue[0]
	use(seated,1,guest.seatId)
	check(not seated.players[0].cabinetOpen and seated.records.any(func(e):return e.get("orderId","")==guest.id and e.type!="interaction_missed") and not map.cabinet_reach(map.by_id(guest.seatId).point),"L-13 E within reach of a seat greets the guest and opens no cabinet")
	# 13 (L-15): cursor, one cell per press, no repeat, no wrap, no walking; Q refused.
	var m=stocked(7)
	var mo=m.queue[0]
	mo.drink="margarita"; m.update_recipe(mo); mo.prepStep=1
	use(m,1,"glass"); use(m,1,"ice","add"); use(m,1,"slot-1"); use(m,1,m.SHAKER_HOME)
	var q=m.players[0]
	q.position=Vector2(228,596)
	m.resolve([{"playerId":1,"action":"interact"}])
	check(q.cabinetOpen and q.cabinetCell==[0,0],"L-15 the cursor starts at (0,0)")
	var spot=q.position
	press(m,1,{"move":Vector2.RIGHT},0.05)
	check(q.cabinetCell==[0,1],"L-15 Right moves the cursor to (0,1)")
	for i in range(40): press(m,1,{"move":Vector2.RIGHT},0.05)
	check(q.cabinetCell==[0,1] and q.position==spot,"L-15 refused: holding Right for 2 s moves one cell only, and the player does not walk")
	press(m,1,{},0.05); press(m,1,{"move":Vector2.DOWN},0.05); press(m,1,{},0.05)
	check(q.cabinetCell==[1,1],"L-15 Down moves the cursor to (1,1)")
	var shaker=m.shaker_item()
	var triple=m.stock.triple_sec
	m.resolve([{"playerId":1,"action":"pickup"}])
	check(shaker.consumed.get("triple_sec",0)==1 and m.stock.triple_sec==triple-1 and q.cabinetOpen,"L-15/L-16 R at (1,1) adds triple sec into the shaker; the cabinet stays open")
	var progress=shaker.progress
	m.resolve([{"playerId":1,"action":"pass"}])
	check(last_miss(m)=="cabinet_open" and shaker.progress==progress and q.cabinetOpen,"L-15 refused: Q while the cabinet is open records cabinet_open and does not shake")
	for i in range(8): press(m,1,{"move":Vector2.RIGHT}); press(m,1)
	check(q.cabinetCell==[1,5],"L-15 refused: Right at column 5 stays at column 5 (no wrap)")
	press(m,1,{"move":Vector2.DOWN}); press(m,1)
	check(q.cabinetCell==[1,5],"L-15 refused: Down at row 1 stays at row 1")
	for i in range(8): press(m,1,{"move":Vector2.LEFT}); press(m,1)
	press(m,1,{"move":Vector2.UP}); press(m,1); press(m,1,{"move":Vector2.UP}); press(m,1)
	check(q.cabinetCell==[0,0],"L-15 refused: Left at column 0 and Up at row 0 stay put")
	press(m,1,{"move":Vector2(0.9,0.4)}); press(m,1)
	check(q.cabinetCell==[0,1],"L-15 a diagonal moves along its larger axis")
	press(m,1,{"move":Vector2(0.6,0)}); press(m,1,{"move":Vector2(0.4,0)}); press(m,1,{"move":Vector2(0.6,0)})
	check(q.cabinetCell==[0,2],"L-15 a stick counts as released only below 0.3")
	press(m,1,{"move":Vector2(0.2,0)}); press(m,1,{"move":Vector2(0.6,0)}); press(m,1)
	press(m,1,{"move":Vector2(0.45,0)}); press(m,1)
	check(q.cabinetCell==[0,3],"L-15 a stick press needs more than 0.5; release below 0.3 allows the next press")
	check(q.position==spot,"L-15 the player's position never changed while the cabinet was open")
	var partner=m.players[1].position
	press(m,2,{"move":Vector2.LEFT},0.05)
	check(m.players[1].position!=partner,"L-15 the partner still walks while P1's cabinet is open")
	m.players[1].position=Vector2(340,596)
	m.resolve([{"playerId":2,"action":"interact"}])
	for i in range(3): press(m,2,{"move":Vector2.RIGHT}); press(m,2)
	press(m,2,{"move":Vector2.DOWN}); press(m,2)
	check(m.players[1].cabinetOpen and q.cabinetOpen and m.players[1].cabinetCell==[1,3] and q.cabinetCell==[0,3],"L-15 both cabinets can be open with independent cursors")
	m.resolve([{"playerId":1,"action":"interact"}])
	m.resolve([{"playerId":1,"action":"interact"}])
	check(q.cabinetOpen and q.cabinetCell==[0,3],"L-15 the last cell is remembered when reopened the same day")
	# 14 (L-16): R on a cell matches the old walk-up R.
	var t=stocked(7)
	var to=t.queue[0]
	to.drink="gin"; t.update_recipe(to); to.prepStep=1
	t.players[0].position=Vector2(228,596)
	var stock_before=t.stock.duplicate()
	t.resolve([{"playerId":1,"action":"interact"}]); t.resolve([{"playerId":1,"action":"pickup"}])
	check(t.stock==stock_before and last_miss(t)=="take_a_glass_at_glasses","L-16 refused: R with nothing in hand gives the existing miss and changes no stock")
	t.resolve([{"playerId":1,"action":"interact"}])
	use(t,1,"glass"); use(t,1,"ice","add")
	t.stock.gin=0
	use(t,1,"ing-gin","add")
	check(last_miss(t)=="out_of_stock_gin" and t.held_by(1).consumed.is_empty(),"L-16 refused: R on gin with gin stock 0 gives out_of_stock_gin")
	t.stock.gin=20
	use(t,1,"ing-gin","add")
	check(t.held_by(1).consumed.get("gin",0)==1 and t.stock.gin==19 and t.records.any(func(e):return e.type=="ingredient_added" and e.ingredient=="gin"),"L-16 R on gin with an iced Gin & Tonic glass adds gin and lowers stock by 1")
	# 16 (L-18): auto-close when service ends; the cursor resets on the next day.
	var e=stocked(7)
	e.total_days=7; e.day=6
	e.players[0].position=Vector2(228,596)
	e.resolve([{"playerId":1,"action":"interact"}])
	press(e,1,{"move":Vector2.RIGHT}); press(e,1)
	e.players[1].position=e.map.pos.point
	e.resolve([{"playerId":2,"action":"interact"}])
	e.command({"type":"end-shift"},2)
	check(not e.players[0].cabinetOpen and not e.players[1].cabinetOpen and cabinet_events(e,"cabinet_closed",1).back().reason=="service_ended","L-18 End Shift closes an open cabinet")
	e.command({"type":"next"})
	finish_tutorial(e)
	e.command({"type":"ready"},1); e.command({"type":"ready"},2)
	var here=e.players[0].position
	press(e,1,{"move":Vector2.DOWN},0.05)
	check(e.players[0].position!=here and e.players[0].cabinetCell==[0,0],"L-18 refused: the next day's service does not start frozen; the cursor resets to (0,0)")
	# 17 (L-19): every ingredient unlocked from Day 1; drinks still unlock by day.
	var d1=stocked(1)
	var all=map.BACK_BAR+map.PREP_TABLE
	all.sort()
	var unlocked=d1.unlocked_ingredients().duplicate()
	unlocked.sort()
	check(unlocked==all and d1.unlocked_drinks()==["water","gin"],"L-19 Day 1 unlocks all 24 ingredients; drinks still unlock by day")
	var mo1=d1.queue[0]
	mo1.drink="mojito"; d1.update_recipe(mo1); mo1.prepStep=1
	use(d1,1,"glass"); use(d1,1,"ice","add")
	d1.stock.mint=0
	use(d1,1,"ing-mint","add","mojito")
	check(last_miss(d1)=="out_of_stock_mint","L-19 Day 1 R at mint with stock 0 gives out_of_stock_mint, not a lock")
	d1.stock.mint=20
	use(d1,1,"ing-mint","add","mojito")
	check(d1.held_by(1).consumed.get("mint",0)==1 and d1.stock.mint==19,"L-19 Day 1 R at mint adds mint")
	check(not d1.records.any(func(r):return r.get("reason","")=="ingredient_not_unlocked_yet"),"L-19 refused: no ingredient_not_unlocked_yet in Pilot")
	# v6 strengthening 3: E at a prep spot gives press_R_to_add and changes nothing (design choice 3).
	var pe=stocked(7)
	var peo=pe.queue[0]
	peo.drink="mojito"; pe.update_recipe(peo); peo.prepStep=1
	use(pe,1,"glass"); use(pe,1,"ice","add")
	var pe_stock=pe.stock.duplicate()
	var pe_cup=JSON.stringify(pe.held_by(1))
	use(pe,1,"ing-lime","interact","mojito")
	check(last_miss(pe)=="press_R_to_add" and pe.stock==pe_stock and JSON.stringify(pe.held_by(1))==pe_cup and not pe.players[0].cabinetOpen,"prep table: E at a prep spot gives press_R_to_add and changes nothing")
	# Refused: where R would not add either, E never says to press it.
	pe.held_by(1).rejected=true
	use(pe,1,"ing-lime")
	check(last_miss(pe)=="pour_it_out_at_the_sink" and pe.stock==pe_stock,"prep table refused: E with a handed-back glass says to pour it out, not to press R")
	pe.held_by(1).rejected=false
	pe.players[0].position=Vector2(560,420)
	pe.resolve([{"playerId":1,"action":"interact"}])
	check(last_miss(pe)=="nothing_to_do_here","prep table refused: E away from every spot does not mention R")
	use(pe,1,"sink"); use(pe,1,"ing-lime")
	check(last_miss(pe)=="take_a_glass_at_glasses","prep table refused: E with empty hands asks for a glass first")
	use(pe,1,pe.SHAKER_HOME); use(pe,1,"ing-lime")
	check(last_miss(pe)=="press_R_to_add" and pe.shaker_item().consumed.is_empty() and pe.stock.lime==pe_stock.lime,"prep table: E with an unshaken shaker also gives press_R_to_add and adds nothing")
	pe.shaker_item().shaken=true
	use(pe,1,"ing-lime")
	check(last_miss(pe)=="put_the_shaker_on_the_workbench","prep table refused: E with a shaken shaker points to the workbench")
	# v6 strengthening 4: seats keep E priority over the cabinet. A synthetic map (test code only) places a
	# bar seat's reach on the cabinet stand point; cabinet_reach must then be false.
	var overlap=Geometry.new()
	overlap.use_shelves()
	var stand=overlap.by_id("cabinet").point
	check(overlap.cabinet_reach(stand),"L-13 synthetic map: the cabinet is in reach at its stand point before a seat is added")
	var fake=overlap.fixture("seat-test","BAR TEST",stand.x,stand.y,Rect2(stand.x-20,620,40,40))
	fake.merge({"kind":"bar","customer":stand+Vector2(0,60)})
	overlap.seats.append(fake)
	check(overlap.nearby_seat(stand).get("id","")=="seat-test" and overlap.nearby(stand,overlap.stations).get("id","")=="cabinet" and not overlap.cabinet_reach(stand),"L-13 distinguishing: where a seat and the cabinet are both in reach, the seat keeps E and the cabinet does not open")

func agent_cabinet_ok(g) -> bool:
	# Agent rule (v6 strengthening 2): every bottle added in the week was added while that player's cabinet
	# was open, and the engine's recorded cursor path (cabinet_opened cell, then one-cell cabinet_cursor
	# steps) ends on the added bottle's cell. The Agent has no other way to move the cursor.
	var open={1:false,2:false}
	var cell={1:[0,0],2:[0,0]}
	var bottles=0
	var steps=0
	for r in g.records:
		if r.type=="cabinet_opened": open[r.playerId]=true; cell[r.playerId]=r.cell
		elif r.type=="cabinet_closed": open[r.playerId]=false
		elif r.type=="cabinet_cursor":
			var before=cell[r.playerId]
			if not open[r.playerId] or absi(int(r.cell[0])-int(before[0]))+absi(int(r.cell[1])-int(before[1]))!=1: return false
			cell[r.playerId]=r.cell; steps+=1
		elif r.type=="ingredient_added" and r.ingredient in g.map.BACK_BAR:
			bottles+=1
			if not open[r.playerId] or cell[r.playerId]!=g.map.cabinet_cell_of(r.ingredient): return false
	return bottles>0 and steps>0

func guess_order(day: int,target: String):
	var g=stocked(day)
	var o=g.queue[0]
	o.targetDrink=target; o.drink=target; g.update_recipe(o)
	return [g,o]

func take(g,o,clue_ids: Array=[]):
	# Greet, optionally replace the revealed clues with a known set, then take the order (E).
	use(g,1,o.seatId)
	if not clue_ids.is_empty():
		o.clues=[]
		for id in clue_ids:
			var parts=id.split(":")
			g.reveal_clue(o,{"type":parts[0],"value":parts[1],"id":id})
	use(g,1,o.seatId)

func mix(g,o,id: int,drink: String,shaken=null,skip: String=""):
	use(g,id,"glass"); use(g,id,"ice","add")
	var shake=g.MENU[drink].mixing=="shake" if shaken==null else shaken
	var base=g.stage_ingredients(drink,3)
	var garnish=g.stage_ingredients(drink,6)
	if shake:
		use(g,id,"slot-1"); use(g,id,g.shaker_item().holder)
		for k in base:
			for n in range(base[k]): use(g,id,"ing-"+k,"add")
		for i in range(g.SHAKES_REQUIRED): use(g,id,"ice","shake")
		use(g,id,"slot-1"); use(g,id,g.SHAKER_HOME); use(g,id,"slot-1")
	else:
		for k in base:
			for n in range(base[k]): use(g,id,"ing-"+k,"add")
	for k in garnish:
		if k==skip: continue
		for n in range(garnish[k]): use(g,id,"ing-"+k,"add")
	if not shake and drink!="water": use(g,id,"ice","shake")
	return g.held_by(id)

func test_guess():
	# Clues are true and reach one menu drink within the third ask, on every day's menu.
	var lessons=[["water","gin"],["daiquiri"],["margarita"],["negroni"],["espresso-martini"],["old-fashioned"],["mojito"]]
	var probe=Game.new(7,5)
	var medium={"type":"strength","value":"medium","id":"strength:medium"}
	check(medium in probe.clue_pool("margarita") and probe.clue_fits("espresso-martini",medium),"catalog supplies medium strength for both cocktails")
	check(not probe.clue_fits("daiquiri",medium) and not probe.clue_fits("water",medium),"a medium strength clue rules out light and alcohol-free drinks")
	check(probe.MENU.water.dialogueTags.strength=="alcohol-free" and "light" in probe.preference_tags("water"),"alcohol-free catalog strength preserves light-drink preference matching")
	var unlocked=[]
	var all_unique=true
	var all_true=true
	for today in lessons:
		unlocked.append_array(today)
		probe.menu=unlocked.duplicate()
		for target in probe.menu:
			for directness in [0,1,2]:
				var fake={"targetDrink":target,"clues":[]}
				probe.reveal_clue(fake,probe.next_clue(fake,directness==2))
				for ask in range(int(probe.rules.maxAsks)):
					if probe.has_named_drink(fake): break
					probe.reveal_clue(fake,probe.next_clue(fake,true,ask+1==int(probe.rules.maxAsks)))
				all_true=all_true and fake.clues.all(func(k): return probe.clue_fits(target,k))
				all_unique=all_unique and probe.clue_candidates(fake.clues)==[target]
	check(all_true,"every clue is true of the hidden target on every day's menu")
	check(all_unique,"opening plus three asks always leaves exactly the target")
	check(probe.rules.maxAsks==3 and probe.rules.askPatienceCost==10 and is_equal_approx(float(probe.rules.tipMaxRate),0.2),"ordering rules load from data/rules/ordering.json")
	# Conversation: E greets, R asks (max 3, -10 s each), E takes the order; partner cannot talk for the owner.
	var setup=guess_order(7,"margarita"); var g=setup[0]; var o=setup[1]
	use(g,1,o.seatId,"add")
	check(not o.has("talk") and last_miss(g)=="press_E_to_greet","R before greeting is refused")
	use(g,1,o.seatId)
	check(o.has("talk") and o.clues.size()==1 and o.prepStep==0 and not o.dialogue.text.contains("Margarita"),"E greets and the guest gives a keyword clue without naming the drink")
	use(g,2,o.seatId,"add")
	check(o.asks==0 and last_miss(g)=="conversation_owned_by_partner","the partner cannot ask for the owner")
	var budget=o.patienceBudget
	for i in range(3): use(g,1,o.seatId,"add")
	check(o.asks==3 and o.clues.size()==4 and is_equal_approx(o.patienceBudget,budget-30.0),"three asks reveal three more clues and cost 10 s each")
	check(o.clues.map(func(k): return k.type)==["flavor","strength","base","name"],"cocktail clues cover flavor, strength and base once each before naming the drink")
	check(g.clue_candidates(o.clues)==["margarita"],"after three asks only the target fits")
	use(g,1,o.seatId,"add")
	check(o.asks==3 and last_miss(g)=="drink_already_named_press_E","a further question after a name clue is refused")
	use(g,1,o.seatId)
	check(o.prepStep==1 and o.has("confirmedAt"),"E takes the order")
	check(g.records.filter(func(e): return e.type=="guess_turn").size()==5,"every greet, ask and accept is exported as a turn")
	var direct=guess_order(1,"gin"); var ng=direct[0]; var no=direct[1]
	ng.profiles[no.customerId].conversation.directness=3
	use(ng,1,no.seatId)
	check(ng.has_named_drink(no) and no.clues[0].value=="gin","a direct guest can name a cocktail in the opening line")
	var named_budget=no.patienceBudget
	use(ng,1,no.seatId,"add")
	check(no.asks==0 and no.clues.size()==1 and no.patienceBudget==named_budget and last_miss(ng)=="drink_already_named_press_E","a named drink blocks R before the ask cap without charging patience")
	use(ng,1,no.seatId)
	check(no.prepStep==1,"E still accepts the named drink")
	var soft=guess_order(1,"water"); var ag=soft[0]; var ao=soft[1]
	ag.profiles[ao.customerId].conversation.directness=3
	var mocktail=ag.MENU.water.duplicate(true)
	mocktail.dialogueTags.flavors=["mint"]
	ag.MENU["mint-test"]=mocktail
	ag.menu.append("mint-test")
	use(ag,1,ao.seatId)
	check(ao.clues[0].id=="restriction:alcohol-free" and ag.clue_candidates(ao.clues)==["water","mint-test"],"alcohol-free comes first even for a direct guest and matches multiple mocktails")
	use(ag,1,ao.seatId,"add")
	check(ao.clues[1].type=="flavor" and ag.clue_candidates(ao.clues)==["water"],"flavor follows the restriction and separates alcohol-free drinks")
	var ambiguous={"targetDrink":"margarita","clues":[]}
	probe.MENU["margarita-test"]=probe.MENU.margarita.duplicate(true)
	probe.menu.append("margarita-test")
	probe.reveal_clue(ambiguous,probe.next_clue(ambiguous,false))
	probe.reveal_clue(ambiguous,probe.next_clue(ambiguous,true))
	check(probe.next_clue(ambiguous,true,true).type=="name","last ask names the drink when the next category cannot leave one candidate")
	# The teammate never reads the hidden target.
	var hidden=guess_order(3,"margarita"); var hg=hidden[0]; var ho=hidden[1]
	take(hg,ho,["flavor:sour"])
	var policy=Agent.new(); var modes=["keyboard","agent"]
	var before=JSON.stringify(policy.input(hg,2,modes))
	ho.targetDrink="water"
	check(JSON.stringify(Agent.new().input(hg,2,modes))==before,"teammate decisions do not depend on the hidden target")
	# Free-form mixing: any unlocked ingredient goes in; nothing is refused as "wrong".
	var free=guess_order(1,"gin"); var fg=free[0]; var fo=free[1]
	take(fg,fo)
	use(fg,1,"glass"); use(fg,1,"ice","add")
	var soda=fg.stock.soda
	use(fg,1,"ing-soda","add"); use(fg,1,"ing-gin","add")
	check(fg.stock.soda==soda-1 and fg.held_by(1).consumed=={"soda":1,"gin":1} and fg.held_by(1).recipe=="","any ingredient is accepted; the mix matches no recipe")
	use(fg,1,"ice","shake")
	use(fg,1,fo.seatId)
	check(fg.payments.is_empty() and fg.held_by(1).rejected and fo.rejections==1,"an unknown mix is handed back")
	# Exact: price plus a tip proportional to remaining patience (20% cap).
	var exact=guess_order(1,"gin"); var eg=exact[0]; var eo=exact[1]
	take(eg,eo)
	mix(eg,eo,1,"gin")
	var expected=roundi(15*0.2*clampf(eg.patience(eo).seconds/110.0,0,1))
	use(eg,1,eo.seatId)
	check(eo.status=="paid" and eo.matchQuality=="exact" and eg.payments[0].amount==15 and eo.tip==expected and expected>0,"exact drink pays price plus patience-scaled tip")
	check(eg.ledger.filter(func(r): return r.type=="tip").size()==1 and eg.totals().tips==expected and eg.cash==100+eg.totals().profit,"tip is posted once and reconciles")
	eg.settle()
	check(eg.receipts.size()==1 and eg.receipts[0].tips==expected,"daily receipt includes tips")
	# Garnish errors reduce the tip but keep the drink.
	var dressed=guess_order(6,"old-fashioned"); var dg=dressed[0]; var dor=dressed[1]
	take(dg,dor)
	mix(dg,dor,1,"old-fashioned",null,"cherry")
	var garnish_tip=roundi(16*0.2*clampf(dg.patience(dor).seconds/110.0,0,1)*0.75)
	use(dg,1,dor.seatId)
	check(dor.matchQuality=="exact" and dor.garnishErrors==1 and dor.tip==garnish_tip,"a missing garnish lowers the tip without rejecting the drink")
	# Close: another menu drink that fits every clue the guest gave — price, no tip.
	var close=guess_order(3,"margarita"); var cg=close[0]; var co=close[1]
	take(cg,co,["flavor:sour"])
	mix(cg,co,1,"daiquiri")
	use(cg,1,co.seatId)
	check(co.status=="paid" and co.matchQuality=="close" and cg.payments[0].amount==15 and co.tip==0 and not co.targetRevealed and not co.dialogue.text.contains("Margarita"),"close drink pays its price without a tip and does not name the target (T20 LD-13)")
	# Wrong: contradicts a clue — handed back; pour it out at the sink before a redo; redo earns no tip.
	var wrong=guess_order(3,"margarita"); var wg=wrong[0]; var wo=wrong[1]
	take(wg,wo,["flavor:sour","base:tequila"])
	var bad=mix(wg,wo,1,"daiquiri")
	use(wg,1,wo.seatId)
	check(wg.payments.is_empty() and bad.rejected and wo.rejections==1 and wo.dialogue.text.contains("Tequila"),"wrong drink is handed back with the key clue repeated")
	use(wg,1,wo.seatId)
	check(wg.payments.is_empty() and last_miss(wg)=="already_handed_back_here","a rejected glass cannot be served again to the guest who handed it back (6a RB-01)")
	use(wg,1,"ing-lime","add")
	check(last_miss(wg)=="pour_it_out_at_the_sink","nothing can be added to a rejected glass")
	use(wg,1,"sink")
	check(bad.holder=="discarded" and wo.prepStep==1 and wg.held_by(1).is_empty(),"pouring it out leaves the order waiting for a drink")
	mix(wg,wo,1,"margarita"); use(wg,1,wo.seatId)
	check(wo.status=="paid" and wo.matchQuality=="exact" and wo.tip==0,"a redo after a wrong drink earns no tip")
	# Method matters: a built drink that was shaken is not that drink.
	var method=guess_order(1,"gin"); var mg=method[0]; var mo=method[1]
	take(mg,mo)
	var shaken_gin=mix(mg,mo,1,"gin",true)
	check(shaken_gin.shaken and shaken_gin.recipe=="","a shaken Gin & Tonic is not recognised")
	# Free shaker: no adding after shaking; pours into any iced order glass.
	var fs=guess_order(2,"daiquiri"); var sg=fs[0]; var so=fs[1]
	take(sg,so)
	use(sg,1,"glass"); use(sg,1,"ice","add"); use(sg,1,"slot-1"); use(sg,1,sg.SHAKER_HOME)
	use(sg,1,"ice","shake")
	check(sg.shaker_item().progress==0 and last_miss(sg)=="fill_the_shaker_first","an empty shaker cannot be shaken")
	for k in ["rum","lime","sugar"]: use(sg,1,"ing-"+k,"add")
	for i in range(sg.SHAKES_REQUIRED): use(sg,1,"ice","shake")
	use(sg,1,"ing-rum","add")
	check(last_miss(sg)=="pour_before_adding_more","nothing is added after shaking")
	use(sg,1,"slot-1")
	var poured=sg.items.filter(func(c): return is_same(c.holder,"slot-1"))[0]
	check(poured.shaken and poured.recipe=="daiquiri" and sg.shaker_item().consumed.is_empty() and poured.consumed=={"rum":1,"lime":1,"sugar":1},"pouring moves the shaken mix into the glass")
	# Patience: asks bring the deadline forward; leaving reveals the target.
	var timed=guess_order(7,"negroni"); var tg=timed[0]; var to=timed[1]
	use(tg,1,to.seatId)
	for i in range(3): use(tg,1,to.seatId,"add")
	tg.advance(to.admittedAt+80.0-tg.seconds+0.05)
	check(to.status=="departed" and not to.targetRevealed,"three asks shorten patience by 30 s; leaving no longer reveals the target (T20 LD-13)")

# --- GUEST-ORDER-MIX-SPEC: alcohol-free orders are rare (GO-01 to GO-08) ---

func order_shares(g,id: String,menu: Array,draws: int=4000) -> Dictionary:
	g.menu=menu.duplicate()
	var counts={}
	for i in range(draws):
		var d=g.pick_target(id)
		counts[d]=counts.get(d,0)+1
	for d in counts: counts[d]=float(counts[d])/draws
	return counts

func test_order_mix():
	var g=Game.new(7,20261223)
	var catalog=JSON.parse_string(FileAccess.get_file_as_string("res://data/rules/ordering.json"))
	check(is_equal_approx(float(catalog.alcoholFreeOrderChance),0.05) and g.rules.alcoholFreeOrderChance==catalog.alcoholFreeOrderChance,"GO-01 the 5% chance loads from data/rules/ordering.json")
	# GO-01: the same 5% for every guest, day and menu, including the narrowed ones.
	var rare=true
	for today in range(1,8):
		g.day=today
		for menu in [g.unlocked_drinks(),["water","gin"],["water",g.unlocked_drinks().back()]]:
			if menu==["water","water"]: continue
			for id in ["nico","theo","ava"]:
				var share=order_shares(g,id,menu,1500).get("water",0.0)
				if absf(share-0.05)>0.02: rare=false; printerr("GO-01 day ",today," ",id," ",menu," water ",share)
	check(rare,"GO-01 every guest orders water about 5% of the time on full and narrowed menus")
	# GO-02: taste still chooses among the alcoholic drinks.
	var ava=order_shares(g,"ava",["water","gin","daiquiri"])
	check(absf(ava.daiquiri-0.7125)<0.03 and absf(ava.gin-0.2375)<0.03,"GO-02 Ava keeps her 3 to 1 taste for Daiquiri over Gin & Tonic")
	check(not order_shares(g,"theo",["water","gin","daiquiri"]).has("gin"),"GO-02 Theo never orders a disliked drink while another alcoholic drink is on the menu")
	# GO-03: only disliked alcoholic drinks on the menu.
	for only in [["water","gin"],["water","negroni"]]:
		check(order_shares(g,"theo",only).get(only[1],0.0)>0.9,"GO-03 Theo orders %s when it is the only alcoholic drink" % only[1])
	var even=order_shares(g,"theo",["water","gin","negroni"])
	check(absf(even.gin-0.475)<0.03 and absf(even.negroni-0.475)<0.03,"GO-03 several disliked drinks share the chance evenly")
	# The value is live: 0 and 1 are the limits.
	g.rules.alcoholFreeOrderChance=0.0
	check(["nico","theo","ava"].all(func(id): return not order_shares(g,id,["water","gin"],500).has("water")),"GO-01 at chance 0 no unrestricted guest orders water")
	# GO-04: the hard restriction wins, also at chance 0.
	g.day=7
	var restricted=g.profiles.keys().filter(func(id): return g.profiles[id].preferences.hardRestrictions.alcoholFree)
	check(not restricted.is_empty() and restricted.all(func(id): return order_shares(g,id,g.unlocked_drinks(),200)=={"water":1.0} and order_shares(g,id,["water","gin"],200)=={"water":1.0}),"GO-04 alcohol-free guests only ever order alcohol-free drinks")
	check(order_shares(g,"nico",["water"],50)=={"water":1.0},"GO-04 a menu with no alcoholic drink gives water, as in the practice shift")
	g.rules.alcoholFreeOrderChance=1.0
	check(order_shares(g,"theo",["water","gin"],200)=={"water":1.0},"GO-01 at chance 1 everyone orders water")
	# GO-07: one draw per choice, and the same seed gives the same orders.
	var one=Game.new(7,77); var two=Game.new(7,77)
	var single=true
	var same=true
	for menu in [["water"],["water","gin"],["water","gin","daiquiri","margarita","negroni"]]:
		for id in ["nico","theo","ava","cleo"]:
			one.menu=menu.duplicate(); two.menu=menu.duplicate()
			var reference=Game.new(1,1); reference.random_state=one.random_state; reference.random_value()
			same=same and one.pick_target(id)==two.pick_target(id)
			single=single and one.random_state==reference.random_state
	var weeks=[]
	for run in range(2):
		var week=Game.new(7,77)
		for today in range(1,8):
			week.day=today; week.menu=week.unlocked_drinks(); week.next_arrival=0
			for arrival in range(3): week.admit()
		weeks.append(week.orders.map(func(o): return o.targetDrink))
	check(weeks[0].size()==21 and weeks[0]==weeks[1],"GO-07 the same seed gives the same 21 hidden targets")
	var practice=true
	for seed_number in range(1,21):
		var shift=Game.new(1,seed_number); shift.start_practice()
		practice=practice and shift.queue[0].targetDrink=="water"
	check(practice,"GO-04 the practice shift always asks for water")
	check(single and same,"GO-07 each choice uses exactly one seeded draw and replays identically")
	# GO-05: exact is never disliked; a close delivery of a disliked drink still is.
	for case in [["gin","exact","neutral",1],["daiquiri","close","disliked",0]]:
		var setup=guess_order(2,case[0]); var tg=setup[0]; var o=setup[1]
		o.customerId="theo"; o.regularId="theo"
		take(tg,o,["strength:light"])
		mix(tg,o,1,"gin")
		use(tg,1,o.seatId)
		check(o.status=="paid" and o.matchQuality==case[1] and o.feedback==case[2] and tg.relationships.theo.trust==case[3],"GO-05 a %s Gin & Tonic for Theo is %s with trust %d" % [case[1],case[2],case[3]])
	# GO-06: water is rare, not disliked.
	var wet=guess_order(1,"water"); var wg=wet[0]; var wo=wet[1]
	take(wg,wo); mix(wg,wo,1,"water"); use(wg,1,wo.seatId)
	check(wo.matchQuality=="exact" and wo.feedback=="liked" and wg.relationships[wo.customerId].trust==2,"GO-06 a guest who gets the water they ordered still likes it")
	# Rejected action: water cannot be removed from the menu to force the other orders.
	var plan=Game.new(7,1); plan.day=2; plan.start_day(); finish_tutorial(plan)
	var kept=[plan.menu.duplicate(),plan.revision,plan.random_state]
	var refused=plan.command({"type":"menu","menu":["gin","daiquiri"]})
	check(not refused.ok and refused.reason=="invalid_menu" and kept==[plan.menu,plan.revision,plan.random_state],"a menu without water is refused and changes nothing")

# --- DRINK-DISCOVERY-SPEC 6a: a handed-back glass can go to another guest (RB-01 to RB-06) ---

func redirect_setup(day: int,a_target: String,glass_drink: String,b_target: String,b_clues: Array,take_b: bool=true,skip: String=""):
	# A (player 1) is handed back `glass_drink`; B's order is then taken by player 2.
	var g=stocked(day)
	while g.queue.size()<2 or g.seconds<g.queue[1].seatedAt: g.advance(0.5)
	var a=g.queue[0]; var b=g.queue[1]
	a.targetDrink=a_target; a.drink=a_target; g.update_recipe(a)
	b.targetDrink=b_target; b.drink=b_target; g.update_recipe(b)
	take(g,a,["flavor:sour","base:tequila"])
	var glass=mix(g,a,1,glass_drink,null,skip)
	use(g,1,a.seatId)
	if take_b:
		use(g,2,b.seatId)
		b.clues=[]
		for id in b_clues:
			var parts=id.split(":")
			g.reveal_clue(b,{"type":parts[0],"value":parts[1],"id":id})
		use(g,2,b.seatId)
	return [g,a,b,glass]

func test_rejected_redirect():
	# Accepted, exact (UG-10, RB-02): B's target is the handed-back Daiquiri.
	var r=redirect_setup(3,"margarita","daiquiri","daiquiri",["flavor:sour"]); var g=r[0]; var a=r[1]; var b=r[2]; var glass=r[3]
	check(glass.rejected and a.rejections==1 and b.prepStep==1 and g.payments.is_empty(),"UG-10 fixture: A handed the Daiquiri back; B's order is taken")
	check(glass.orderId=="" and a.itemId=="" and a.consumed.is_empty() and b.consumed.is_empty(),"UG-05 a refused glass belongs to no order and no order records its contents")
	var contents=glass.consumed.duplicate()
	var price=int(g.MENU.daiquiri.price)
	var expected=roundi(price*0.2*clampf(g.patience(b).seconds/float(g.rules.basePatience),0,1))
	use(g,1,b.seatId)
	check(b.status=="paid" and b.matchQuality=="exact" and b.servedDrink=="daiquiri" and b.tip==expected and expected>0,"UG-10 exact: B pays the price and that order's normal tip")
	check(g.payments.size()==1 and g.payments[0].orderId==b.id and g.payments[0].customerId==b.customerId and g.payments[0].itemId==glass.id and g.payments[0].amount==price and g.payments[0].redirectedFrom==a.id,"RB-05 one payment, under the receiving order")
	var sales=g.ledger.filter(func(row): return row.type=="sale")
	var tips=g.ledger.filter(func(row): return row.type=="tip")
	check(sales.size()==1 and sales[0].reference==b.id and tips.size()==1 and tips[0].reference=="tip-"+b.id and not g.ledger.any(func(row): return row.reference in [a.id,"tip-"+a.id]),"RB-05 one sale and one tip, under B; nothing under A")
	check(not g.post("sale",price,b.id) and g.ledger.filter(func(row): return row.type=="sale").size()==1,"RB-05 the duplicate guard refuses a second sale for the same order")
	check(glass.orderId==b.id and glass.customerId==b.customerId and glass.holder=="customer" and not glass.rejected and glass.redirectedFrom==a.id and b.itemId==glass.id,"UG-05 the accepted glass now belongs to B")
	check(a.consumed.is_empty() and b.consumed==contents and a.discarded.is_empty() and b.discarded.is_empty() and g.discards.is_empty(),"UG-13 contents are recorded once, on B")
	check(a.prepStep==1 and a.rejections==1 and a in g.queue,"UG-10 A still waits for a drink and keeps its rejection")
	check(not b.targetRevealed and not a.targetRevealed and not b.dialogue.text.contains("Daiquiri") and not a.dialogue.text.contains("Margarita"),"LD-13 still holds: no target is revealed during service")
	check(g.records.filter(func(e): return e.type=="rejected_glass_redirected" and e.fromOrderId==a.id and e.toOrderId==b.id).size()==1,"RB-05 the redirect is recorded once")
	g.depart(a,"patience",g.seconds)
	g.settle()
	var receipt=g.receipts.back()
	check(a.status=="lost" and receipt.waste.is_empty(),"UG-13 no waste is recorded for either order after a paid redirect")
	var rows={}
	for row in receipt.guests: rows[row.orderId]=row
	check(rows[a.id].handedBack==1 and rows[a.id].result=="lost" and rows[a.id].servedText=="Handed back ×1, then —" and rows[a.id].tipText=="No tip — no sale","RB-05 A's summary row: handed back once, nothing served")
	check(rows[b.id].result=="exact" and rows[b.id].servedText=="Daiquiri" and rows[b.id].handedBack==0 and rows[b.id].tip==expected and rows[b.id].tipText.begins_with("$%d (patience" % expected),"RB-05 B's summary row shows the redirected sale normally")
	# Pouring the same glass out records waste under no order.
	var poured=redirect_setup(3,"margarita","daiquiri","daiquiri",["flavor:sour"]); var pg=poured[0]; var pa=poured[1]
	use(pg,1,"sink")
	check(poured[3].holder=="discarded" and pa.discarded.is_empty() and pg.discards.size()==1 and pg.discards[0].orderId=="" and pg.discards[0].waste==poured[3].consumed and pg.payments.is_empty(),"UG-13 pouring a handed-back glass out records its waste once")
	# Accepted, close: B's clues fit a Daiquiri but B wants a Margarita.
	var c=redirect_setup(3,"margarita","daiquiri","margarita",["flavor:sour"]); var cg=c[0]; var cb=c[2]
	use(cg,1,cb.seatId)
	check(cb.status=="paid" and cb.matchQuality=="close" and cb.tip==0 and cg.payments.size()==1 and cg.payments[0].orderId==cb.id and cg.payments[0].amount==int(cg.MENU.daiquiri.price) and cg.ledger.filter(func(row): return row.type=="tip").is_empty(),"RB-02 close redirect: paid at the served price, no tip")
	# Garnish errors count on the receiving order (exact, tip reduced).
	var gr=redirect_setup(6,"margarita","old-fashioned","old-fashioned",["flavor:oak"],true,"cherry"); var gg=gr[0]; var gb=gr[2]
	var fraction=clampf(gg.patience(gb).seconds/float(gg.rules.basePatience),0,1)
	use(gg,1,gb.seatId)
	check(gb.matchQuality=="exact" and gb.garnishErrors==1 and gb.tip==roundi(int(gg.MENU["old-fashioned"].price)*0.2*fraction*0.75),"RB-02 garnish errors still lower the receiving guest's tip")
	# Wrong: handed back again, counted on B; both guests have now refused it.
	var w=redirect_setup(3,"margarita","daiquiri","margarita",["base:tequila"]); var wg=w[0]; var wa=w[1]; var wb=w[2]; var wglass=w[3]
	use(wg,1,wb.seatId)
	check(wg.payments.is_empty() and wb.rejections==1 and wb.status!="paid" and wglass.rejected and wglass.handedBackBy==[wa.id,wb.id] and wa.rejections==1,"RB-02 wrong redirect: handed back again, a rejection on B, the glass stays rejected")
	for o in [wb,wa]:
		use(wg,1,o.seatId)
		check(last_miss(wg)=="already_handed_back_here" and wb.rejections==1 and wa.rejections==1,"UG-10 refused: a guest who handed the glass back is not served it again")
	use(wg,1,"ing-lime","add")
	check(last_miss(wg)=="pour_it_out_at_the_sink","UG-10 refused: nothing can be added to a handed-back glass")
	use(wg,1,"sink")
	check(wglass.holder=="discarded" and wg.discards.back().waste==wglass.consumed,"UG-10 pouring out still works after a refused redirect")
	# Accepted: a partner already mixing for B no longer blocks the redirect (RB-04 has no case left).
	var has=redirect_setup(3,"margarita","daiquiri","daiquiri",["flavor:sour"]); var hg=has[0]; var hb=has[2]
	use(hg,2,"glass")
	use(hg,1,hb.seatId)
	check(hb.status=="paid" and hg.payments.size()==1 and hg.held_by(2).get("orderId","-")=="","UG-05 B takes the handed-back glass although player 2 also holds one")
	# A guest whose order is not taken is greeted, never served.
	var untaken=redirect_setup(3,"margarita","daiquiri","daiquiri",[],false); var ug=untaken[0]; var ub=untaken[2]
	use(ug,1,ub.seatId)
	check(ub.has("talk") and ub.prepStep==0 and ug.payments.is_empty() and ub.rejections==0 and is_same(untaken[3].holder,1) and untaken[3].rejected,"UG-06 E with a handed-back glass greets a guest who has not ordered")
	# A fresh glass is judged by any guest who has ordered.
	var fresh=redirect_setup(3,"margarita","daiquiri","daiquiri",["flavor:sour"]); var fg=fresh[0]; var fa=fresh[1]; var fb=fresh[2]
	use(fg,1,"sink")
	mix(fg,fa,1,"daiquiri")
	use(fg,1,fb.seatId)
	check(fb.status=="paid" and fb.matchQuality=="exact" and not fg.payments[0].has("redirectedFrom"),"UG-05 a fresh glass may go to any guest who has ordered")

# --- design/UNIVERSAL-GLASS-SPEC.md: one kind of glass in guess ordering ---------------------

func two_guests(day: int=7):
	# Two seated guests who have not been greeted.
	var g=stocked(day)
	while g.queue.size()<2 or g.seconds<g.queue[1].seatedAt: g.advance(0.5)
	return g

func fill(g,id: int,portions: Dictionary):
	for k in portions:
		for n in range(portions[k]): use(g,id,"ing-"+k,"add")

func state(g) -> String:
	return JSON.stringify([g.items,g.orders,g.stock,g.cash,g.payments,g.discards,g.seats])

func test_universal_glass():
	# UG-01/UG-02, the creator's report: before any order, a glass takes ice, tap water, a prep item and a bottle.
	for id in [1,2]:
		for key in ["interact","add"]:
			var g=stocked(7)
			use(g,id,"glass",key)
			var cup=g.held_by(id)
			check(g.queue[0].prepStep==0 and not cup.is_empty() and cup.orderId=="" and cup.get("kind","")=="","UG-01 P%d %s at Glasses before any order gives the common glass" % [id,key])
			var stock=g.stock.duplicate()
			use(g,id,"ice","add"); use(g,id,"tap",key); use(g,id,"ing-lime","add"); use(g,id,"ing-gin","add")
			check(cup.prepStep==3 and cup.consumed=={"plain_water":1,"lime":1,"gin":1},"UG-02 P%d adds ice, tap water, lime and gin before any order" % id)
			stock.lime-=1; stock.gin-=1
			check(g.stock==stock,"UG-03 each portion uses stock once; tap water uses none")
	# After an order is taken the glass is the same and still tied to nobody.
	var s=guess_order(1,"gin"); var g=s[0]; var o=s[1]
	take(g,o)
	use(g,2,"glass")
	check(g.held_by(2).orderId=="" and o.itemId=="" and o.prepStep==1,"UG-01 a glass taken while an order waits is tied to no order")
	var before=state(g)
	use(g,2,"glass")
	check(last_miss(g)=="hands_full" and state(g)==before,"UG-01 refused: a second glass with full hands")
	# Ice last: the drink is named, and can be served, only once it is iced.
	use(g,2,"ing-gin","add"); use(g,2,"ing-tonic","add"); use(g,2,"ice","shake")
	check(g.held_by(2).recipe=="" and g.held_cup_exact_recipe(g.held_by(2))=="","UG-02 gin and tonic without ice is not a finished drink")
	before=state(g)
	use(g,2,o.seatId)
	check(last_miss(g)=="add_ice_first" and state(g)==before,"UG-08 refused: serving without ice costs nothing")
	use(g,2,"ice","add")
	check(g.held_by(2).recipe=="gin" and g.held_cup_exact_recipe(g.held_by(2))=="gin","UG-02 ice added last completes the Gin & Tonic")
	before=state(g)
	use(g,2,"ice","add")
	check(last_miss(g)=="already_iced" and state(g)==before,"UG-02 refused: a second ice")
	g.stock.lime=0; before=state(g)
	use(g,2,"ing-lime","add")
	check(last_miss(g)=="out_of_stock_lime" and state(g)==before,"UG-02 refused: an ingredient with stock 0")
	use(g,2,o.seatId)
	check(o.status=="paid" and o.matchQuality=="exact" and o.itemId==g.payments[0].itemId and o.consumed=={"gin":1,"tonic":1},"UG-05 the guest's acceptance ties the glass to the order")
	# Every recipe is recognised with ice first and with ice last.
	for drink in Game.new(7,1).MENU:
		for first in [true,false]:
			var rg=stocked(7)
			var shake=rg.MENU[drink].mixing=="shake"
			use(rg,1,"glass")
			if first: use(rg,1,"ice","add")
			if shake:
				use(rg,1,"slot-1"); use(rg,1,rg.SHAKER_HOME)
				fill(rg,1,rg.stage_ingredients(drink,3))
				for i in range(rg.SHAKES_REQUIRED): use(rg,1,"ice","shake")
				use(rg,1,"slot-1"); use(rg,1,rg.SHAKER_HOME); use(rg,1,"slot-1")
			else: fill(rg,1,rg.stage_ingredients(drink,3))
			fill(rg,1,rg.stage_ingredients(drink,6))
			if not shake and drink!="water": use(rg,1,"ice","shake")
			if not first:
				check(rg.held_by(1).recipe=="","UG-02 not finished without ice / "+drink)
				use(rg,1,"ice","add")
			check(rg.held_by(1).recipe==drink and rg.held_cup_exact_recipe(rg.held_by(1))==drink,"UG-02 recognised with ice %s / %s" % ["first" if first else "last",drink])
	# UG-03: plain water is tap water: never bought, free at the jug too, enough for an Old Fashioned.
	var p=Game.new(7,1); p.day=6; p.menu=p.unlocked_drinks(); p.phase="planning"
	check(not "plain_water" in p.planning_ingredients() and "bitters" in p.planning_ingredients() and p.ingredient_name("plain_water")=="Tap water","UG-03 planning does not sell tap water")
	var refused=p.command({"type":"draft","ingredient":"plain_water","quantity":1})
	check(not refused.ok and refused.reason=="tap_water_is_free" and p.draft.plain_water==0 and p.cost()==0,"UG-03 refused: buying tap water")
	var w=stocked(6); w.stock.plain_water=0
	use(w,1,"glass"); use(w,1,"ice","add")
	for k in w.MENU["old-fashioned"].recipe:
		if k!="plain_water": fill(w,1,{k:w.MENU["old-fashioned"].recipe[k]})
	check(w.held_by(1).recipe!="old-fashioned","UG-03 distinguishing: an Old Fashioned still needs its water")
	use(w,1,"tap"); use(w,1,"tap","shake")
	check(w.held_by(1).recipe=="old-fashioned" and w.stock.plain_water==0,"UG-03 tap water completes an Old Fashioned with none bought")
	use(w,2,"glass"); use(w,2,"ing-plain_water","add")
	check(w.held_by(2).recipe=="tap-water" and w.stock.plain_water==0,"UG-03 the prep-table jug is the same free water")
	use(w,2,"ice","add")
	check(w.held_by(2).recipe=="tap-water","UG-04 iced tap water is still a water glass")
	use(w,2,"ing-lime","add")
	check(w.held_by(2).recipe=="","UG-04 refused: water with lime is a mix")
	# UG-13: bought portions are waste, free water is not.
	use(w,2,"sink")
	check(w.discards.back().waste=={"lime":1} and w.discards.back().orderId=="" and w.held_by(2).is_empty(),"UG-13 pouring out records bought portions only")
	# UG-11: a shaken pour needs no order and no ice; an unshaken one is refused.
	var sh=stocked(2)
	use(sh,1,"glass"); use(sh,1,"slot-1"); use(sh,1,sh.SHAKER_HOME)
	fill(sh,1,{"rum":1,"lime":1,"sugar":1})
	before=state(sh)
	use(sh,1,"slot-1")
	check(last_miss(sh)=="shake_first_with_Q" and state(sh)==before,"UG-11 refused: pouring before shaking")
	for i in range(sh.SHAKES_REQUIRED): use(sh,1,"ice","shake")
	use(sh,1,"slot-1")
	check(sh.shaker_item().consumed.is_empty() and sh.queue[0].prepStep==0,"UG-11 the shaker pours before anyone has ordered")
	# UG-12: a partner takes the glass from the bench and finishes it.
	var handoffs=sh.handoffs
	use(sh,2,"slot-1"); use(sh,2,"ice","add")
	check(sh.held_by(2).recipe=="daiquiri" and sh.handoffs==handoffs+1,"UG-12 the partner finishes the drink; one hand-off")
	use(sh,1,"slot-2"); before=state(sh)
	use(sh,2,"slot-2")
	check(last_miss(sh)=="slot_occupied" and state(sh)==before,"UG-12 refused: an occupied slot")
	# Same frame: both reach for one benched glass, one gets it.
	var race=stocked(1)
	use(race,1,"glass"); use(race,1,"slot-1")
	for player in race.players: player.position=race.map.by_id("slot-1").point
	race.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(not race.held_by(1).is_empty() and race.held_by(2).is_empty() and last_miss(race)=="cup_transferred_this_frame","UG-12 one benched glass goes to one player")

func test_universal_seats():
	# UG-06: a guest who has not ordered is greeted, whatever is held. E is then "Got it".
	var holds={
		"nothing":func(_g): pass,
		"empty":func(g): use(g,1,"glass"),
		"ice":func(g): use(g,1,"glass"); use(g,1,"ice","add"),
		"water":func(g): use(g,1,"glass"); use(g,1,"tap"),
		"mix":func(g): use(g,1,"glass"); use(g,1,"ing-lime","add"),
		"drink":func(g): use(g,1,"glass"); use(g,1,"ice","add"); fill(g,1,{"soda":1}),
		"shaker":func(g): use(g,1,g.SHAKER_HOME),
		"dirty":func(g): use(g,1,"glass"); g.held_by(1).dirty=true}
	for kind in holds:
		var g=stocked(7)
		var o=g.queue[0]
		holds[kind].call(g)
		var held=JSON.stringify(g.held_by(1))
		# Even at the patience that water would help, the order comes first.
		g.seconds=o.admittedAt+90
		use(g,1,o.seatId,"add")
		check(last_miss(g)=="press_E_to_greet" and not o.has("talk"),"UG-07 refused: R before the greeting / "+kind)
		use(g,1,o.seatId)
		check(o.has("talk") and o.clues.size()==1 and o.waterPatienceBonus==0 and JSON.stringify(g.held_by(1))==held,"UG-06 E greets and the held item is untouched / "+kind)
		var asks=o.asks
		use(g,1,o.seatId,"add")
		check(o.asks==asks+1 or last_miss(g)=="drink_already_named_press_E","UG-07 R asks for another clue / "+kind)
		var before=state(g)
		use(g,2,o.seatId)
		check(last_miss(g)=="conversation_owned_by_partner" and state(g)==before,"UG-06 refused: the partner cannot take over the conversation / "+kind)
		use(g,1,o.seatId)
		check(o.prepStep==1 and o.waterPatienceBonus==0 and o.rejections==0 and g.payments.is_empty() and JSON.stringify(g.held_by(1))==held,"UG-06 E takes the order and keeps the held item / "+kind)
		before=state(g)
		use(g,1,o.seatId)
		var after={"nothing":"no_dirty_cup","empty":"nothing_in_the_glass","ice":"nothing_in_the_glass","mix":"add_ice_first","shaker":"put_the_shaker_on_the_workbench","dirty":"wash_at_sink"}
		if after.has(kind): check(last_miss(g)==after[kind] and state(g)==before,"UG-08 refused without penalty after ordering: "+after[kind]+" / "+kind)
		elif kind=="water": check(o.watersServed==1 and o.waterPatienceBonus==20 and o.prepStep==1 and o.rejections==0 and g.payments.is_empty(),"UG-09 the next E gives the water; it is never judged as a drink")
		else: check(o.status=="paid" or o.rejections==1,"UG-05 the next E serves the drink")
	# UG-09: water only at 50% patience or less, once per visit.
	var s=guess_order(1,"gin"); var g=s[0]; var o=s[1]
	take(g,o)
	use(g,1,"glass"); use(g,1,"tap")
	var limit=o.patienceBudget*sqrt(0.5)
	g.seconds=o.admittedAt+limit-0.5
	var before=state(g)
	use(g,1,o.seatId)
	check(last_miss(g)=="patience_not_low" and state(g)==before,"UG-09 refused: water just above 50% patience")
	g.seconds=o.admittedAt+limit+0.5
	use(g,1,o.seatId)
	check(o.waterPatienceBonus==20 and g.held_by(1).is_empty() and o.courtesyCupIds.size()==1 and o.itemId=="","UG-09 water just below 50% adds 20 s")
	use(g,1,"glass"); use(g,1,"tap"); before=state(g)
	use(g,1,o.seatId)
	check(last_miss(g)=="water_already_served" and state(g)==before,"UG-09 refused: a second water")
	# The water cup must be washed after the guest leaves, as before.
	g.depart(o,"patience",g.seconds)
	check(g.seat_state(o.seatId).state=="Dirty" and not g.held_by(1).is_empty(),"UG-09 the water cup is dirty afterwards; UG-05 a glass in hand stays when the guest leaves")
	use(g,1,o.seatId)
	check(last_miss(g)=="hands_full","UG-06 refused: collecting a dirty cup with a glass in hand")
	use(g,1,"sink"); use(g,1,o.seatId); use(g,1,"sink")
	check(g.seat_state(o.seatId).state=="Clean","UG-09 washing the water cup cleans the seat")
	# UG-05: two orders and two finished drinks, served crosswise in one frame.
	var t=two_guests(3)
	var a=t.queue[0]; var b=t.queue[1]
	for pair in [[a,"gin"],[b,"water"]]: pair[0].targetDrink=pair[1]; pair[0].drink=pair[1]; t.update_recipe(pair[0])
	# Both drinks are made before either order is taken.
	use(t,1,"glass"); fill(t,1,{"soda":1}); use(t,1,"ice","add")
	use(t,2,"glass"); fill(t,2,{"gin":1,"tonic":1}); use(t,2,"ice","add"); use(t,2,"ice","shake")
	take(t,a); take(t,b)
	t.players[0].position=t.map.by_id(b.seatId).point; t.players[1].position=t.map.by_id(a.seatId).point
	t.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(a.matchQuality=="exact" and b.matchQuality=="exact" and t.payments.size()==2 and a.tip>0 and b.tip>0,"UG-05/UG-14 drinks made before the orders go to whichever guest wants them")
	# One guest, two glasses, one frame: only the first delivery counts.
	var d=guess_order(1,"gin"); var dg=d[0]; var dor=d[1]
	take(dg,dor)
	for id in [1,2]: use(dg,id,"glass"); fill(dg,id,{"gin":1,"tonic":1}); use(dg,id,"ice","add"); use(dg,id,"ice","shake")
	for player in dg.players: player.position=dg.map.by_id(dor.seatId).point
	dg.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(dg.payments.size()==1 and dg.held_by(1).is_empty() and dg.held_by(2).recipe=="gin" and last_miss(dg)=="customer_unavailable","UG-05 refused: a second delivery to the same guest in one frame")
	# A refused glass of water does not block the partner's drink in the same frame.
	var f=guess_order(1,"gin"); var fg=f[0]; var fo=f[1]
	take(fg,fo)
	use(fg,1,"glass"); use(fg,1,"tap")
	use(fg,2,"glass"); fill(fg,2,{"gin":1,"tonic":1}); use(fg,2,"ice","add"); use(fg,2,"ice","shake")
	for player in fg.players: player.position=fg.map.by_id(fo.seatId).point
	fg.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(fo.status=="paid" and fo.waterPatienceBonus==0 and fg.held_by(1).recipe=="tap-water","UG-09 refused water leaves the guest free for the partner's drink")
	# Serving the wrong guest costs that guest's tip (creator decision 3).
	var x=two_guests(1)
	var xa=x.queue[0]; var xb=x.queue[1]
	for pair in [[xa,"gin"],[xb,"water"]]: pair[0].targetDrink=pair[1]; pair[0].drink=pair[1]; x.update_recipe(pair[0])
	take(x,xa,["base:gin"]); take(x,xb,["restriction:alcohol-free"])
	use(x,1,"glass"); fill(x,1,{"gin":1,"tonic":1}); use(x,1,"ice","add"); use(x,1,"ice","shake"); use(x,1,xb.seatId)
	check(xb.rejections==1 and x.payments.is_empty() and x.held_by(1).rejected,"UG-05 the wrong guest hands the drink back")
	use(x,1,xa.seatId)
	check(xa.matchQuality=="exact" and xa.tip>0,"UG-10 the right guest still pays and tips")
	use(x,1,"glass"); fill(x,1,{"soda":1}); use(x,1,"ice","add"); use(x,1,xb.seatId)
	check(xb.matchQuality=="exact" and xb.tip==0,"UG-05 the guest who got the wrong drink leaves no tip")
	# An empty seat takes nothing.
	use(x,1,"glass"); before=state(x)
	var empty=x.seats.filter(func(seat): return seat.state=="Empty")[0]
	use(x,1,empty.id)
	check(last_miss(x)=="serve_at_the_guests_seat" and state(x)==before,"UG-06 refused: a glass at an empty seat")

func closing_game():
	# Day 1, past closing time, with P1's Gin & Tonic, P2's empty glass and lime in the benched shaker.
	var g=stocked(1)
	use(g,1,g.SHAKER_HOME); fill(g,1,{"lime":1}); use(g,1,g.SHAKER_HOME)
	use(g,1,"glass"); fill(g,1,{"gin":1,"tonic":1,"plain_water":1}); use(g,1,"slot-1")
	use(g,2,"glass")
	return g

func test_universal_closing():
	# UG-14: the bar stays open until the players clear every glass; the contents are waste.
	var g=closing_game()
	for i in range(4): g.advance(50); g.finish_tick()
	check(g.seconds==150 and g.phase=="overtime" and g.queue.is_empty() and g.closing_blocked() and g.receipts.is_empty() and g.ledger.filter(func(r): return r.type=="rent").is_empty(),"UG-14 refused: the day does not settle over leftover glasses")
	check(g.leftovers().size()==3,"UG-14 two glasses and the filled shaker keep the bar open")
	# A minute of real frames changes nothing by itself.
	for i in range(1200): g.step([Game.neutral(),Game.neutral()],0.05)
	check(g.phase=="overtime" and g.queue.is_empty() and g.next_arrival==3,"UG-14 no guest arrives and nothing settles while the bar waits")
	use(g,2,"sink"); g.finish_tick()
	check(g.phase=="overtime" and g.discards.is_empty(),"UG-14 an empty glass is no waste, and the other items still block closing")
	use(g,1,"slot-1"); use(g,1,"sink"); g.finish_tick()
	check(g.phase=="overtime","UG-14 the filled shaker still blocks closing")
	use(g,1,g.SHAKER_HOME); use(g,1,"sink"); g.finish_tick()
	check(g.phase=="settlement" and g.receipts.size()==1 and g.receipts[0].waste=={"gin":1,"tonic":1,"lime":1},"UG-14 the day settles once all is cleared; bought contents are waste, tap water is not")
	check(g.stock.gin==19 and g.stock.tonic==19 and g.stock.lime==19,"UG-13 stock left plus waste equals stock bought")
	g.command({"type":"next"})
	check(g.day==2 and g.held_by(1).get("kind","")=="shaker" and g.held_by(1).consumed.is_empty() and not g.items.any(func(c): return g.loose_glass(c)),"UG-14 no glass is carried into the next day")
	# C-1222-D6: a dirty cup blocks closing wherever it is, until it is washed.
	for where in ["seat","hand","bench"]:
		var s=guess_order(1,"gin"); var dg=s[0]; var guest=s[1]
		take(dg,guest); mix(dg,guest,1,"gin"); use(dg,1,guest.seatId)
		check(guest.status=="paid","UG-14 fixture: the guest is served / %s" % where)
		dg.players[1].position=dg.map.pos.point
		dg.resolve([{"playerId":2,"action":"interact"}])
		var drinking=dg.command({"type":"end-shift"},2)
		check(not drinking.ok and drinking.reason=="guests_still_have_glasses" and dg.phase=="service","UG-14 refused: End Shift while a guest is drinking / %s" % where)
		dg.advance(11)
		if where!="seat": use(dg,1,guest.seatId)
		if where=="bench": use(dg,1,"slot-1")
		var kept=state(dg)
		var early=dg.command({"type":"end-shift"},2)
		check(not early.ok and early.reason=="clear_glasses_first" and state(dg)==kept,"UG-14 refused: End Shift with a dirty cup / %s" % where)
		for i in range(4): dg.advance(50); dg.finish_tick()
		check(dg.phase=="overtime" and dg.closing_blocked() and dg.receipts.is_empty(),"UG-14 refused: settling with a dirty cup / %s" % where)
		if where!="hand": use(dg,1,guest.seatId if where=="seat" else "slot-1")
		use(dg,1,"sink"); dg.finish_tick()
		check(dg.phase=="settlement" and dg.receipts[0].dirtySeats==0 and dg.receipts[0].waste.is_empty(),"UG-14 the day settles once the dirty cup is washed / %s" % where)
	# A guest who was given water keeps End Shift refused, and the water cup must be washed too.
	var wet=guess_order(1,"gin"); var wg=wet[0]; var wo=wet[1]
	take(wg,wo)
	use(wg,1,"glass"); use(wg,1,"tap")
	while wg.patience(wo).fraction>0.5: wg.advance(1)
	use(wg,1,wo.seatId)
	check(wo.watersServed==1,"UG-14 fixture: water is given")
	wg.players[1].position=wg.map.pos.point
	wg.resolve([{"playerId":2,"action":"interact"}])
	check(wg.command({"type":"end-shift"},2).reason=="guests_still_have_glasses" and wo in wg.queue,"UG-14 refused: End Shift while a guest has a glass of water")
	for i in range(4): wg.advance(50); wg.finish_tick()
	check(wg.phase=="overtime" and wg.leftovers().size()==1,"UG-14 the water cup of a guest who left blocks closing")
	use(wg,1,wo.seatId); use(wg,1,"sink"); wg.finish_tick()
	check(wg.phase=="settlement","UG-14 washing the water cup closes the day")
	# Distinguishing: nothing left over settles exactly as before.
	var plain=stocked(1)
	for i in range(4): plain.advance(50); plain.finish_tick()
	check(plain.phase=="settlement","UG-14 an empty bar settles at once")
	# End Shift is refused, with no guest sent away, until the glasses are cleared.
	var e=stocked(1)
	use(e,1,"glass"); fill(e,1,{"gin":1}); use(e,1,"slot-1")
	e.players[1].position=e.map.pos.point
	e.resolve([{"playerId":2,"action":"interact"}])
	var before=state(e)
	var refused=e.command({"type":"end-shift"},2)
	check(not refused.ok and refused.reason=="clear_glasses_first" and e.phase=="service" and state(e)==before,"UG-14 refused: End Shift with a glass on the workbench")
	use(e,1,"slot-1"); use(e,1,"sink")
	check(e.command({"type":"end-shift"},2).ok and e.phase=="settlement" and e.receipts[0].waste=={"gin":1},"UG-14 End Shift works once the glass is poured out")

func test_universal_agent():
	# UG-18: the teammate leaves a human's glasses and orders alone.
	var s=guess_order(1,"gin"); var g=s[0]; var o=s[1]
	take(g,o)
	use(g,1,"glass"); use(g,1,"ice","add"); use(g,1,"slot-1")
	var policy=Agent.new(); var modes=["keyboard","agent"]
	for i in range(200):
		if i%20==0: g.seconds=o.admittedAt+5
		g.resolve([]); g.step([Game.neutral(),policy.input(g,2,modes)],0.05)
	var benched=g.items.filter(func(c): return is_same(c.holder,"slot-1"))
	check(benched.size()==1 and benched[0].consumed.is_empty() and g.items.filter(func(c): return g.loose_glass(c)).size()==1,"UG-18 the Agent neither touches the human's benched glass nor starts another for that order")
	# A second game reuses the same ids; the Agent's memory of the first game must not claim a human's glass.
	var again=stocked(1)
	use(again,1,"glass"); use(again,1,"ing-gin","add"); use(again,1,"slot-1")
	var kept=again.items.filter(func(c): return is_same(c.holder,"slot-1"))[0]
	policy.glass_for[kept.id]="order-99"; policy.shaker_for[2]="order-99"
	for i in range(200): again.step([Game.neutral(),policy.input(again,2,modes)],0.05)
	check(is_same(kept.holder,"slot-1") and again.discards.is_empty() and not policy.glass_for.has(kept.id),"UG-18 a new game clears the Agent's glass memory")
	# It makes no drink before an order, and never reads the target.
	var idle=stocked(1)
	idle.queue[0].talk={"owner":1}
	for i in range(100): idle.step([Game.neutral(),policy.input(idle,2,modes)],0.05)
	check(not idle.items.any(func(c): return idle.loose_glass(c)),"UG-18 refused: the Agent takes no glass before an order")
	# At closing it empties what a human left on the workbench.
	var c=closing_game()
	use(c,2,"sink")
	for i in range(4): c.advance(50); c.finish_tick()
	check(c.closing_blocked(),"UG-18 fixture: a benched glass and the filled shaker keep the bar open")
	var ticks=0
	while c.phase=="overtime" and ticks<2000:
		c.step([Game.neutral(),policy.input(c,2,modes)],0.05); ticks+=1
	check(c.phase=="settlement" and c.receipts[0].waste=={"gin":1,"tonic":1,"lime":1},"UG-18 the Agent clears the bench so the bar can close")
	# It also washes the dirty cups that keep the bar open, on a seat and on the workbench.
	for where in ["seat","bench"]:
		var served=guess_order(1,"gin"); var dg=served[0]; var guest=served[1]
		take(dg,guest); mix(dg,guest,1,"gin"); use(dg,1,guest.seatId); dg.advance(11)
		if where=="bench": use(dg,1,guest.seatId); use(dg,1,"slot-1")
		for i in range(4): dg.advance(50); dg.finish_tick()
		check(dg.closing_blocked(),"UG-18 fixture: a dirty cup keeps the bar open / %s" % where)
		ticks=0
		while dg.phase=="overtime" and ticks<2000:
			dg.step([Game.neutral(),policy.input(dg,2,modes)],0.05); ticks+=1
		check(dg.phase=="settlement","UG-18 the Agent washes the last dirty cup / %s" % where)

# --- design/LIFT-MIX-SPEC.md: a built mix of two or more main ingredients needs one lift ------------

func lifts(g,id: int) -> int:
	return g.records.filter(func(e): return e.type=="interaction" and e.action=="lifted" and e.playerId==id).size()

func refused_lift(g,id: int,at: String,reason: String,label: String):
	var before=state(g)
	use(g,id,at,"shake")
	check(last_miss(g)==reason and state(g)==before,"LM-03 refused: "+label)

func test_lift():
	# LM-01: only different main ingredients count.
	var catalog=Game.new(7,1)
	var kinds={"water":1,"gin":2,"daiquiri":3,"margarita":3,"negroni":3,"espresso-martini":4,"old-fashioned":3,"mojito":5}
	check(kinds.keys().all(func(k): return catalog.main_kinds(catalog.MENU[k].recipe)==kinds[k]),"LM-01 main ingredients of all eight drinks: 1,2,3,3,3,4,3,5")
	check(catalog.MENU.keys().filter(func(k): return catalog.lifted_recipe(k))==catalog.MENU.keys().filter(func(k): return k in ["gin","negroni","old-fashioned","mojito"]),"LM-10 four drinks need a lift; Sparkling Water and the shaken drinks do not")
	for row in [[{"gin":1,"tonic":1},true],[{"rum":1,"lime":1},true],[{"gin":2},false],[{"soda":1,"orange":1,"cherry":1,"plain_water":2},false],[{"plain_water":1},false],[{},false]]:
		check(catalog.needs_lift({"consumed":row[0]})==row[1],"LM-01 %s lift: %s" % ["needs a" if row[1] else "needs no",str(row[0])])
	# LM-03/LM-06: serving first is refused at no cost; one press at the seat fixes it, for either player.
	for id in [1,2]:
		var s=guess_order(1,"gin"); var g=s[0]; var o=s[1]
		take(g,o)
		use(g,id,"glass"); use(g,id,"ice","add"); fill(g,id,{"gin":1,"tonic":1})
		var cup=g.held_by(id)
		check(cup.recipe=="" and g.held_cup_exact_recipe(cup)=="","LM-07 no name before the lift / P%d" % id)
		var before=state(g)
		use(g,id,o.seatId)
		check(last_miss(g)=="lift_first" and state(g)==before,"LM-06 refused: an unlifted exact drink, at no cost / P%d" % id)
		var stock=g.stock.duplicate()
		use(g,id,o.seatId,"shake")
		check(lifts(g,id)==1 and cup.recipe=="gin" and g.held_cup_exact_recipe(cup)=="gin" and g.stock==stock and o.rejections==0 and g.payments.is_empty(),"LM-03 one press at the seat lifts and names the drink, and serves nothing / P%d" % id)
		refused_lift(g,id,o.seatId,"already_mixed","a second lift / P%d" % id)
		use(g,id,o.seatId)
		check(o.matchQuality=="exact" and o.tip>0,"LM-06 the lifted drink earns the full result / P%d" % id)
	# A wrong mix gets the same refusal, so the message says nothing about the guess.
	var w=guess_order(1,"water"); var wg=w[0]; var wo=w[1]
	take(wg,wo,["restriction:alcohol-free"])
	use(wg,1,"glass"); fill(wg,1,{"gin":1,"tonic":1})
	use(wg,1,wo.seatId)
	check(last_miss(wg)=="add_ice_first","LM-06 ice is asked for before the lift")
	use(wg,1,"ice","add"); use(wg,1,wo.seatId)
	check(last_miss(wg)=="lift_first" and wo.rejections==0 and not wg.held_by(1).rejected,"LM-06 refused: an unlifted wrong mix is not judged")
	use(wg,1,"sink","shake"); use(wg,1,wo.seatId)
	check(wo.rejections==1 and wg.held_by(1).rejected,"LM-06 once lifted, a wrong mix is handed back as usual")
	refused_lift(wg,1,"ice","pour_it_out_at_the_sink","a handed-back glass")
	# LM-03 refusals where there is nothing to lift.
	var n=stocked(7)
	refused_lift(n,1,"ice","shaking_needs_the_shaker","empty hands")
	use(n,1,"glass"); refused_lift(n,1,"ice","shaking_needs_the_shaker","an empty glass")
	use(n,1,"ice","add"); refused_lift(n,1,"ice","shaking_needs_the_shaker","a glass with only ice")
	use(n,1,"tap"); refused_lift(n,1,"ice","shaking_needs_the_shaker","tap water")
	use(n,1,"ing-lime","add"); refused_lift(n,1,"ice","shaking_needs_the_shaker","one main ingredient")
	use(n,1,"ing-mint","add"); n.held_by(1).dirty=true
	refused_lift(n,1,"ice","shaking_needs_the_shaker","a dirty cup"); n.held_by(1).dirty=false
	# An open cabinet keeps the key refused; holding the key lifts once.
	n.players[0].position=n.map.by_id("cabinet").point
	press(n,1,{"interact":true}); press(n,1)
	check(n.players[0].cabinetOpen,"LM-03 fixture: the cabinet is open")
	press(n,1,{"pass":true}); press(n,1)
	check(last_miss(n)=="cabinet_open" and lifts(n,1)==0,"LM-03 refused: a lift with the cabinet open")
	press(n,1,{"interact":true}); press(n,1)
	var misses=n.records.filter(func(e): return e.type=="interaction_missed").size()
	for i in range(5): press(n,1,{"pass":true})
	check(lifts(n,1)==1 and n.records.filter(func(e): return e.type=="interaction_missed").size()==misses,"LM-03 holding the key gives one lift")
	# At Ice in one frame R wins, as before; the next press lifts.
	var both=stocked(1)
	use(both,1,"glass"); fill(both,1,{"gin":1,"tonic":1})
	both.players[0].position=both.map.by_id("ice").point
	press(both,1); press(both,1,{"pickup":true,"pass":true}); press(both,1)
	check(both.held_by(1).prepStep==3 and lifts(both,1)==0,"LM-03 R and the lift key in one frame: ice goes in, no lift")
	press(both,1,{"pass":true}); press(both,1)
	check(lifts(both,1)==1,"LM-03 the next press lifts")
	fill(both,1,{"lime":1})
	both.players[0].position=both.map.pos.point
	press(both,1,{"interact":true}); press(both,1)
	var held=state(both)
	press(both,1,{"pass":true}); press(both,1)
	check(both.pos_owner==1 and last_miss(both)=="pos_panel_open" and state(both)==held,"LM-03 refused: a lift with the player's own POS panel open")
	# Q at a guest who has not ordered neither greets nor asks.
	press(n,1); use(n,1,n.queue[0].seatId,"shake")
	check(not n.queue[0].has("talk"),"LM-03 refused: the lift key does not greet a guest")
	# LM-04: a new main ingredient undoes the lift; ice, water, garnish and repeats do not.
	var m=guess_order(7,"mojito"); var mg=m[0]; var mo=m[1]
	take(mg,mo)
	use(mg,1,"glass"); fill(mg,1,{"rum":1,"lime":1,"mint":1}); use(mg,1,"ice","shake")
	var mix_cup=mg.held_by(1)
	check(not mg.needs_lift(mix_cup),"LM-04 the lift works before ice")
	fill(mg,1,{"sugar":1}); use(mg,1,"ice","add")
	check(mg.needs_lift(mix_cup),"LM-04 a new main ingredient needs another lift")
	use(mg,1,mo.seatId)
	check(last_miss(mg)=="lift_first" and mo.rejections==0,"LM-04 refused: serving after adding a new main ingredient")
	fill(mg,1,{"soda":1}); use(mg,1,"ice","shake"); fill(mg,1,{"mint":1,"lime_slice":1})
	check(lifts(mg,1)==2 and not mg.needs_lift(mix_cup) and mix_cup.recipe=="mojito","LM-04 the finishing mint and lime slice keep the lift")
	use(mg,1,"tap")
	check(not mg.needs_lift(mix_cup) and mix_cup.recipe=="","LM-04 tap water keeps the lift, though the drink is no longer a Mojito")
	# LM-05: the lift stays with the glass when the partner takes it; a benched glass is not lifted.
	var h=guess_order(4,"negroni"); var hg=h[0]; var ho=h[1]
	take(hg,ho)
	use(hg,1,"glass"); use(hg,1,"ice","add"); fill(hg,1,{"gin":1,"campari":1,"vermouth":1,"orange":1}); use(hg,1,"slot-1")
	refused_lift(hg,1,"slot-1","shaking_needs_the_shaker","a glass on the workbench")
	use(hg,1,"slot-1"); use(hg,1,"slot-1","shake"); use(hg,1,"slot-1"); use(hg,2,"slot-1"); use(hg,2,ho.seatId)
	check(ho.matchQuality=="exact" and lifts(hg,2)==0,"LM-05 the partner serves a glass that player 1 lifted")
	# LM-02: a shaken pour needs no lift, whatever is added after it.
	var sh=guess_order(2,"daiquiri"); var sg=sh[0]; var so=sh[1]
	take(sg,so); mix(sg,so,1,"daiquiri")
	refused_lift(sg,1,"ice","already_mixed","a shaken drink")
	fill(sg,1,{"gin":1})
	check(not sg.needs_lift(sg.held_by(1)),"LM-02 a shaken glass with another ingredient still needs no lift")

func test_lift_agent():
	# LM-09: the teammate lifts once, after the last portion, and only its own built drinks.
	for row in [["gin",1,["base:gin"],1],["water",1,["restriction:alcohol-free"],0],["negroni",4,["base:gin","flavor:bitter"],1],["daiquiri",2,["base:rum"],0]]:
		var s=guess_order(row[1],row[0]); var g=s[0]; var o=s[1]
		take(g,o,row[2]); o.talk={"owner":2}
		g.queue=[o]; g.next_arrival=99; g.players[0].position=g.map.SPAWNS[0]
		var policy=Agent.new(); var early=false
		for i in range(1600):
			if o.status=="paid": break
			g.step([Game.neutral(),policy.input(g,2,["keyboard","agent"])],0.05)
			early=early or last_miss(g)=="lift_first"
		check(o.servedDrink==row[0] and lifts(g,2)==row[3] and not early,"LM-09 the Agent serves %s with %d lift(s)" % [row[0],row[3]])
	# Its decision reads no hidden target.
	var q=guess_order(1,"gin"); var qg=q[0]; var qo=q[1]
	take(qg,qo,["base:gin"])
	use(qg,2,"glass"); use(qg,2,"ice","add"); fill(qg,2,{"gin":1,"tonic":1})
	var planner=Agent.new(); planner.remembered_session=qg.session_id; planner.glass_for[qg.held_by(2).id]=qo.id
	var answer=planner.input(qg,2,["keyboard","agent"])
	qo.targetDrink="water"
	check(answer["pass"] and JSON.stringify(planner.input(qg,2,["keyboard","agent"]))==JSON.stringify(answer),"LM-09 the Agent presses the lift key whatever the target is")

func test_week():
	var g=Game.new(7,1)
	var policy=Agent.new()
	var modes=["agent","agent"]
	var ticks=0
	while g.phase!="result" and ticks<30000:
		if ticks%3==0: policy.planning(g,modes)
		g.step([policy.input(g,1,modes),policy.input(g,2,modes)],0.05)
		ticks+=1
	check(g.phase=="result" and g.day==7,"native seven-day completion")
	check(g.orders.size()==21 and g.receipts.size()==7,"21 visits and seven receipts")
	check(g.payments.size()==21,"all visits served via real agent movement/actions")
	check(g.seats.all(func(t):return t.state in ["Empty","Clean"]),"seven-day cleanup complete")
	check(g.cash==100+g.totals().profit and g.totals().rent==70,"seven-day ledger reconciles")
	check(g.ledger.filter(func(r):return r.type=="sale").size()==g.payments.size(),"no duplicate sale entries")
	check(agent_cabinet_ok(g),"T21 Agent adds every bottle through an opened cabinet")
	check(not g.records.any(func(r):return r.get("reason","")=="ingredient_not_unlocked_yet"),"T21 L-19 no ingredient_not_unlocked_yet in the Pilot week")
	print("WEEK guess ticks=",ticks," payments=",g.payments.size()," cash=",g.cash," result=",g.result)
	DirAccess.make_dir_recursive_absolute("res://test-output")
	var f=FileAccess.open("res://test-output/week-guess.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(g.export_session(modes),"  "))
