extends "res://tests/run_tests.gd"
## Engine checks for the two earlier modes (scripts/legacy/). The shared helpers come from
## run_tests.gd; checks of rules both kinds of game share are repeated here on the earlier modes.
# Loaded at run time: Godot 4.5.2 sometimes crashes on exit when a script preloads legacy_game.gd while
# its parent script preloads the game.gd it extends.
var LegacyGame=load("res://scripts/legacy/legacy_game.gd")
const LegacyAgent=preload("res://scripts/legacy/legacy_agent.gd")
const Conversation=preload("res://scripts/legacy/conversation.gd")
const Parity=preload("res://tests/legacy/parity.gd")

func _initialize():
	Parity.new().run(check)
	test_daily_unlocks()
	test_cocktail_menu()
	test_individual_ingredients()
	test_shaker()
	test_plan()
	test_input()
	test_service()
	test_conflicts()
	test_water_and_dirty()
	test_conversation()
	test_provider()
	test_matched_comparison()
	test_matched_rejections()
	test_matched_boundary_order()
	test_agent_dialogue_impact()
	test_map()
	test_table_layout()
	test_cabinet()
	old_week(false)
	old_week(true)
	test_universal_scope()
	test_receipts_without_rows()
	print("GODOT LEGACY: %d checks / %d failures" % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func new_game(): return LegacyGame.new()
func new_agent(): return LegacyAgent.new()

func old_stocked(pilot: bool=false,fixture_day: int=1,guess: bool=false):
	if guess: return stocked(fixture_day)
	var g=LegacyGame.new(7,pilot,1)
	if pilot:
		g.day=fixture_day
		g.menu=g.unlocked_drinks()
		finish_tutorial(g)
	for k in g.stock: g.stock[k]=20
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0); g.advance(3)
	return g

func use(g,id: int,target: String,action: String="interact",recipe: String="gin",extra: Dictionary={}):
	if (not "pilot" in g or g.pilot) and target.begins_with("ing-") and target.trim_prefix("ing-") in g.map.BACK_BAR:
		cabinet_use(g,id,target.trim_prefix("ing-"),action,recipe,extra); return
	g.players[id-1].position=g.map.by_id(target).point
	var intent={"playerId":id,"action":action,"recipe":recipe}
	intent.merge(extra,true)
	g.resolve([intent])

func test_table_layout():
	# T21, design/INGREDIENT-LAYOUT-SPEC.md v5: section 4 items 1-9c as amended by section 2c (prep table
	# walk-up spots, room tables and chairs). Cabinet items 10-18 are in test_cabinet().
	var g=LegacyGame.new(7,true,1)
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
	var iced=old_stocked(true,7)
	var io=iced.queue[0]
	io.drink="margarita"; iced.update_recipe(io); io.prepStep=1
	use(iced,1,"glass"); var salt=iced.stock.salt
	use(iced,1,"ice","add")
	check(io.prepStep==3 and iced.stock.salt==salt and not iced.held_by(1).consumed.has("salt"),"L-05 R at the Ice stand point adds ice, not salt")
	# E and R pressed in the same frame at Ice: E has no use there and must not swallow R (L-05).
	for guess in [false,true]:
		for id in [1,2]:
			var both=old_stocked(true,7,guess)
			var bo=both.queue[0]
			bo.prepStep=1
			use(both,id,"glass")
			var label=" / P%d %s" % [id,"guess" if guess else "recommend"]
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
	# 9 (L-10): Standard unchanged.
	var standard=LegacyGame.new(7,false,1)
	check(not standard.map.by_id("materials").is_empty() and standard.map.shelves.is_empty() and standard.map.by_id("prep").is_empty() and not standard.map.colliders.any(func(c):return c.id=="prep"),"L-10 Standard keeps Ingredients, no shelves, no prep table")
	check(standard.map.stations.size()==6 and standard.map.by_id("cabinet").is_empty() and standard.map.cabinet_cells().is_empty(),"L-10 Standard keeps its six stations and has no cabinet")
	# 21 (L-10/L-11/L-12, v6): the room tables and chairs apply to every mode, Standard included.
	for i in range(3):
		var x=200+i*420
		var st=standard.map.by_id("seat-%d" % (3+i))
		check(st.rect==Rect2(x-80,230,160,74) and st.point==Vector2(x,336) and st.customer==Vector2(x-108,262) and standard.map.customer_route(st)==[Vector2(1200,380),Vector2(1200,352),Vector2(x-108,352),Vector2(x-108,262)],"L-11 Standard table rect, stand point, guest point and route / "+st.id)
		var sl=standard.map.by_id("chair-%d-left" % (3+i))
		var sr=standard.map.by_id("chair-%d-right" % (3+i))
		check(sl.get("rect",Rect2())==Rect2(x-128,243,40,48) and sr.get("rect",Rect2())==Rect2(x+88,243,40,48) and sl in standard.map.colliders and sr in standard.map.colliders and not standard.map.can_stand(sl.rect.get_center()),"L-12 Standard has both chair colliders / table %d" % (i+1))
		check(standard.map.can_stand(st.point) and standard.map.nearby_seat(st.point).get("id","")==st.id and reachable(standard.map,standard.map.SPAWNS[0],st.point),"L-11 Standard table stand point is standable, picks its table and is reachable / "+st.id)
	check(standard.map.chairs.size()==6,"L-12 Standard has six chairs")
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
	for guess in [false]:
		var g=old_stocked(true,7,guess)
		var o=g.queue[0]
		var p=g.players[0]
		var label=" / "+("guess" if guess else "recommend")
		for keys in [{"pass":true},{"choice":1}]:
			o.prepStep=1; use(g,1,"glass")
			p.position=g.map.by_id("ice").point
			press(g,1); press(g,1,keys.merged({"pickup":true}))
			check(g.held_by(1).prepStep==3,"L-05 %s and R in the same frame at Ice still add ice" % keys.keys()[0]+label)
			use(g,1,"sink"); press(g,1)
		# A built drink with a prep-table ingredient, so both ordering modes accept it in the glass.
		var item=""
		for drink in g.MENU:
			if g.MENU[drink].get("mixing","")=="shake": continue
			for k in g.MENU[drink].recipe:
				if item=="" and k in g.map.PREP_TABLE and k!="coffee_beans":
					o.drink=drink; g.update_recipe(o)
					if g.remaining_ingredients({"consumed":{}},o,3).has(k): item=k
			if item!="": break
		check(item!="","fixture: a built drink uses a prep-table ingredient"+label)
		for keys in [{"interact":true},{"pass":true},{"choice":1}]:
			o.prepStep=1; use(g,1,"glass"); use(g,1,"ice","add")
			p.position=g.map.by_id("ing-"+item).point
			var before=g.stock[item]
			press(g,1); press(g,1,keys)
			check(g.stock[item]==before and g.held_by(1).consumed.is_empty(),"prep table refused: %s alone adds nothing" % keys.keys()[0]+label)
			press(g,1); press(g,1,keys.merged({"pickup":true})); press(g,1,keys.merged({"pickup":true}))
			check(g.stock[item]==before-1 and g.held_by(1).consumed=={item:1},"prep table: %s and R in the same frame add one portion, held keys do not repeat" % keys.keys()[0]+label)
			use(g,1,"sink"); press(g,1)
		# Refused: beside the last prep spot the Sink is in reach too, so E still pours the glass out.
		o.prepStep=1; use(g,1,"glass"); use(g,1,"ice","add")
		p.position=g.map.by_id("ing-coffee_beans").point
		var beans=g.stock.coffee_beans
		press(g,1); press(g,1,{"interact":true,"pickup":true})
		check(g.held_by(1).is_empty() and o.prepStep==1 and g.stock.coffee_beans==beans,"prep table refused: E keeps emptying at the Sink's reach and R adds nothing"+label)
	# Q keeps shaking a held shaker beside an ingredient; E there has no use, so R adds.
	var s=old_stocked(true,7,true)
	use(s,1,s.SHAKER_HOME)
	s.players[0].position=s.map.by_id("ing-lime").point
	press(s,1); press(s,1,{"interact":true,"pickup":true})
	check(s.shaker_item().consumed=={"lime":1},"prep table: E and R in the same frame add to the held shaker")
	press(s,1); press(s,1,{"pass":true,"pickup":true})
	check(s.shaker_item().progress==1 and s.shaker_item().consumed=={"lime":1},"prep table refused: Q and R with the shaker still shake and add nothing")
	# Standard keeps E as the key that adds ice.
	var standard=old_stocked()
	var so=standard.queue[0]
	so.prepStep=1; use(standard,1,"glass")
	standard.players[0].position=standard.map.by_id("ice").point
	press(standard,1); press(standard,1,{"interact":true,"pickup":true})
	check(so.prepStep==3,"L-10 Standard: E and R in the same frame at Ice still add ice through E")

func test_cabinet():
	# T21 v5 section 2c, section 4 items 10-18 (L-13..L-20 and the Agent rule).
	var g=LegacyGame.new(7,true,1)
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
	var day7=old_stocked(true,7)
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
	check(not p.cabinetOpen and not day7.held_by(1).is_empty() and o.prepStep==2,"L-13 E at the Glasses stand point still takes a glass")
	var before=day7.records.size()
	p.position=Vector2(200,452)
	day7.resolve([{"playerId":1,"action":"interact"}])
	check(not p.cabinetOpen and day7.records.slice(before).any(func(e):return e.type=="interaction_missed") and not map.cabinet_reach(Vector2(200,452)),"L-13 refused: E on the room side (200,452) opens nothing and records a miss")
	var room_side=true
	for x in range(52,413,2): room_side=room_side and not map.cabinet_reach(Vector2(x,452)) and map.shelf_at(Vector2(x,452)).is_empty()
	check(room_side,"L-06/L-13 nothing is reached from the room side y=452, x=52..412")
	var seated=old_stocked(true,7)
	var guest=seated.queue[0]
	use(seated,1,guest.seatId)
	check(not seated.players[0].cabinetOpen and seated.records.any(func(e):return e.get("orderId","")==guest.id and e.type!="interaction_missed") and not map.cabinet_reach(map.by_id(guest.seatId).point),"L-13 E within reach of a seat greets the guest and opens no cabinet")
	# 13 (L-15): cursor, one cell per press, no repeat, no wrap, no walking; Q refused.
	var m=old_stocked(true,7)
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
	var t=old_stocked(true,7)
	var to=t.queue[0]
	to.drink="gin"; t.update_recipe(to); to.prepStep=1
	t.players[0].position=Vector2(228,596)
	var stock_before=t.stock.duplicate()
	t.resolve([{"playerId":1,"action":"interact"}]); t.resolve([{"playerId":1,"action":"pickup"}])
	check(t.stock==stock_before and last_miss(t)=="no_order_here","L-16 refused: R with nothing in hand gives the existing miss and changes no stock")
	t.resolve([{"playerId":1,"action":"interact"}])
	use(t,1,"glass"); use(t,1,"ice","add")
	t.stock.gin=0
	use(t,1,"ing-gin","add")
	check(last_miss(t)=="out_of_stock_gin" and t.held_by(1).consumed.is_empty(),"L-16 refused: R on gin with gin stock 0 gives out_of_stock_gin")
	t.stock.gin=20
	use(t,1,"ing-gin","add")
	check(t.held_by(1).consumed.get("gin",0)==1 and t.stock.gin==19 and t.records.any(func(e):return e.type=="ingredient_added" and e.ingredient=="gin"),"L-16 R on gin with an iced Gin & Tonic glass adds gin and lowers stock by 1")
	# 16 (L-18): auto-close when service ends; the cursor resets on the next day.
	var e=old_stocked(true,7)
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
	var d1=old_stocked(true,1)
	var all=map.BACK_BAR+map.PREP_TABLE
	all.sort()
	var unlocked=d1.unlocked_ingredients().duplicate()
	unlocked.sort()
	check(unlocked==all and d1.unlocked_drinks()==["water","gin"],"L-19 Day 1 unlocks all 24 ingredients; drinks still unlock by day")
	var standard=LegacyGame.new(7,false,1)
	check(standard.unlocked_ingredients().size()<24 and not "mint" in standard.unlocked_ingredients(),"L-10/L-19 Standard ingredient unlocks are unchanged")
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
	var pe=old_stocked(true,7)
	var peo=pe.queue[0]
	peo.drink="mojito"; pe.update_recipe(peo); peo.prepStep=1
	use(pe,1,"glass"); use(pe,1,"ice","add")
	var pe_stock=pe.stock.duplicate()
	var pe_cup=JSON.stringify(pe.held_by(1))
	use(pe,1,"ing-lime","interact","mojito")
	check(last_miss(pe)=="press_R_to_add" and pe.stock==pe_stock and JSON.stringify(pe.held_by(1))==pe_cup and peo.prepStep==3 and not pe.players[0].cabinetOpen,"prep table: E at a prep spot gives press_R_to_add and changes nothing")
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

func tables_game():
	# Day 7 Pilot service where the engine seats all three guests at the room tables: the bar seats are
	# held only while the guests choose, then restored (same staging as the main.gd "tables" capture).
	var g=LegacyGame.new(7,true,1)
	g.day=7; g.menu=g.unlocked_drinks()
	finish_tutorial(g)
	for k in g.stock: g.stock[k]=20
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	held_bar_guests(g)
	return g

func test_individual_ingredients():
	var g=old_stocked(true,7)
	var o=g.queue[0]
	o.drink="mojito"; g.update_recipe(o); o.prepStep=1
	use(g,1,"glass"); use(g,1,"ice")
	check(o.prepStep==2 and last_miss(g)=="press_R_to_add","ice needs the add key (R)")
	use(g,1,"ice","add")
	var before=g.stock.duplicate()
	use(g,1,"work","add","mojito")
	check(o.prepStep==3 and g.stock==before,"R away from any ingredient adds nothing")
	use(g,1,"ing-lime","add","mojito",{"ingredient":"rum"})
	check(g.stock.lime==19 and g.stock.rum==20,"the shelf spot decides the ingredient, not a selection")
	g.stock.lime=20; g.find_item(o.itemId).consumed.erase("lime"); o.consumed.erase("lime")
	use(g,1,"ing-rum","interact","mojito")
	check(g.stock==before and not g.players[0].cabinetOpen and g.records.back().type=="cabinet_closed","E at the open cabinet closes it and adds nothing (T21 L-15)")
	use(g,1,"ing-vodka","add","mojito")
	check(g.stock==before,"wrong ingredient rejected without stock loss")
	g.stock.rum=0
	use(g,1,"ing-rum","add","mojito")
	check(g.find_item(o.itemId).consumed.is_empty(),"out of stock ingredient leaves cup unchanged")
	g.stock.rum=20
	use(g,1,"ing-rum","add","mojito")
	check(o.prepStep==3 and g.stock.rum==19 and g.stock.lime==20,"one press consumes only one selected portion")
	use(g,1,"ing-rum","add","mojito")
	check(g.stock.rum==19,"duplicate ingredient cannot be added")
	g.players[1].position=g.players[0].position
	use(g,1,"ice","pass")
	check(is_same(g.find_item(o.itemId).holder,1) and last_miss(g)=="shaking_needs_the_shaker","Pilot has no pass action; Q only shakes")
	use(g,1,"slot-1"); use(g,2,"slot-1")
	check(g.held_by(2).consumed.rum==1 and g.handoffs==1,"partial ingredients follow a cup handed off through the workbench")
	while o.prepStep==3:
		var remaining=g.remaining_ingredients(g.find_item(o.itemId),o,3)
		use(g,2,"ing-"+remaining.keys()[0],"add","mojito")
	check(g.stock.mint==19 and o.prepStep==6,"base mint is separate from finishing mint; built drink skips shaker steps")
	check(g.records.any(func(e):return e.type=="interaction" and e.action=="built" and e.orderId==o.id),"built feedback after the last base ingredient")
	use(g,2,"ing-lime_slice","add","mojito")
	check(o.prepStep==6,"garnishing waits for every finishing material")
	use(g,2,"ing-mint","add","mojito")
	check(o.prepStep==7 and g.stock.mint==18 and o.status=="prepared","finishing mint consumes its own portion while holding the glass")

func shaker_ready(day: int,drink: String):
	var g=old_stocked(true,day)
	var o=g.queue[0]
	o.drink=drink; g.update_recipe(o); o.prepStep=1
	use(g,1,"glass"); use(g,1,"ice","add")
	return [g,o]

func test_shaker():
	var early=old_stocked(true,1)
	var eo=early.queue[0]
	eo.drink="gin"; early.update_recipe(eo); eo.prepStep=1
	use(early,1,"glass"); use(early,1,"ice","add")
	use(early,1,"ing-rum","add","gin")
	check(early.stock.rum==20 and last_miss(early)=="wrong_or_already_added_ingredient" and not early.records.any(func(e):return e.get("reason","")=="ingredient_not_unlocked_yet"),"Day 1 rum is unlocked (T21 L-19); a wrong ingredient is still refused without stock loss")
	check(early.map.by_id("materials").is_empty() and early.map.shelves.size()==12 and early.map.cabinet_cells().size()==12 and not early.map.by_id("cabinet").is_empty(),"Pilot replaces the Ingredients station with 12 prep spots and the 12-cell cabinet")
	var standard=LegacyGame.new(7,false,1)
	check(not standard.map.by_id("materials").is_empty() and standard.map.shelves.is_empty(),"Standard keeps its Ingredients station")
	check(standard.shaker_item().is_empty(),"Standard flow has no shaker")
	var setup=shaker_ready(2,"daiquiri"); var g=setup[0]; var o=setup[1]
	var s=g.shaker_item()
	check(s.holder==g.SHAKER_HOME and g.items.filter(func(c):return c.get("kind","")=="shaker").size()==1,"one shared shaker starts on the workbench")
	var glass=g.find_item(o.itemId)
	var before=g.stock.duplicate()
	use(g,1,"ing-rum","add","daiquiri")
	check(g.stock==before and glass.consumed.is_empty() and last_miss(g)=="shaken_drink_goes_in_the_shaker","shaken-drink ingredients cannot go into the glass")
	use(g,1,"slot-1")
	check(glass.holder=="slot-1","E places the glass on the workbench")
	use(g,1,"ice","shake")
	check(last_miss(g)=="shaking_needs_the_shaker","Q without the shaker is refused")
	use(g,1,g.SHAKER_HOME)
	check(is_same(s.holder,1),"E picks up the shaker")
	use(g,1,"glass")
	check(is_same(s.holder,1) and last_miss(g)=="put_the_shaker_on_the_workbench","the shaker cannot take a glass")
	use(g,1,"ice","shake")
	check(s.progress==0 and last_miss(g)=="fill_the_shaker_first","an empty shaker cannot be shaken")
	use(g,1,"ing-vodka","add","daiquiri")
	check(g.stock==before and s.orderId=="","wrong ingredient is refused and does not claim the shaker")
	var required=g.stage_ingredients("daiquiri",3)
	while o.prepStep==3:
		use(g,1,"ing-"+g.shaker_remaining(o,s).keys()[0],"add","daiquiri")
	check(o.prepStep==4 and s.orderId==o.id and s.consumed==required and glass.consumed.is_empty(),"R fills the shaker one ingredient at a time")
	use(g,1,"slot-1")
	check(glass.recipe=="" and last_miss(g)=="shake_first_with_Q","pouring before shaking is refused")
	for i in range(g.SHAKES_REQUIRED-1): use(g,1,"ice","shake")
	check(s.progress==g.SHAKES_REQUIRED-1 and not s.shaken and o.prepStep==4,"each Q press fills the shake bar")
	use(g,1,"ice","shake")
	check(s.shaken and o.prepStep==5,"the last press finishes shaking")
	use(g,1,"ice","shake")
	check(s.progress==g.SHAKES_REQUIRED and last_miss(g)=="already_shaken_pour_with_E","extra presses do nothing")
	use(g,1,"slot-1")
	check(glass.recipe=="daiquiri" and glass.consumed==required and s.consumed.is_empty() and s.orderId=="","E pours into the order's glass and empties the shaker")
	check(o.prepStep==(6 if not g.stage_ingredients("daiquiri",6).is_empty() else 7),"pouring continues to finishing")
	use(g,1,"slot-2")
	check(s.holder=="slot-2","E puts the shaker down on a free slot")
	use(g,1,"slot-1")
	while o.prepStep==6:
		use(g,1,"ing-"+g.remaining_ingredients(glass,o,6).keys()[0],"add","daiquiri")
	use(g,1,o.seatId)
	check(o.status=="paid" and g.payments.size()==1 and o.consumed==g.MENU["daiquiri"].recipe,"shaken drink pays once with exact stock use")
	# A built drink never uses the shaker.
	var built=shaker_ready(2,"gin"); var bg=built[0]; var bo=built[1]
	use(bg,1,"slot-1"); use(bg,1,bg.SHAKER_HOME)
	var gin_before=bg.stock.gin
	use(bg,1,"ing-gin","add","gin")
	check(bg.stock.gin==gin_before and bg.shaker_item().orderId=="" and last_miss(bg)=="no_shaken_drink_with_an_iced_glass","built-drink ingredients cannot go into the shaker")
	# Two players reach for the shaker in the same frame.
	var race=shaker_ready(2,"daiquiri"); var rg=race[0]
	use(rg,1,"slot-1")
	for p in rg.players: p.position=rg.map.by_id(rg.SHAKER_HOME).point
	rg.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(is_same(rg.shaker_item().holder,1) and rg.held_by(2).is_empty(),"same-frame shaker grab has one winner")
	# Emptying a partly filled shaker at the sink records waste and lets the order refill.
	var sink=shaker_ready(2,"daiquiri"); var sg=sink[0]; var so=sink[1]
	use(sg,1,"slot-1"); use(sg,1,sg.SHAKER_HOME)
	use(sg,1,"ing-rum","add","daiquiri")
	use(sg,1,"sink")
	check(sg.shaker_item().consumed.is_empty() and sg.shaker_item().orderId=="" and so.prepStep==3 and so.discarded.get("rum",0)==1,"sink empties the shaker and records the waste")
	# A shaker left with a lost order must be emptied before reuse.
	var lost=shaker_ready(2,"daiquiri"); var lg=lost[0]; var lo=lost[1]
	use(lg,1,"slot-1"); use(lg,1,lg.SHAKER_HOME)
	use(lg,1,"ing-rum","add","daiquiri")
	lg.depart(lo,"patience",lg.seconds)
	use(lg,1,"ing-lime","add","daiquiri")
	check(last_miss(lg)=="empty_the_old_shaker_at_the_sink" and lg.shaker_item().consumed.size()==1,"stale shaker contents block new ingredients")
	use(lg,1,"sink")
	check(lg.shaker_item().orderId=="" and lo.discarded.is_empty(),"lost-order waste is not counted twice")
	# Any held item can be put on the workbench and picked up again.
	var bench=old_stocked(true,1)
	use(bench,2,"glass","add")
	var spare=bench.held_by(2)
	check(spare.get("kind","")=="courtesy","R at Glasses gives a spare water glass")
	use(bench,2,"slot-3")
	check(is_same(spare.holder,"slot-3"),"E puts a spare glass on the workbench")
	use(bench,1,"slot-3")
	check(is_same(spare.holder,1),"E picks a spare glass up from the workbench")
	use(bench,1,"tap"); use(bench,1,"slot-3")
	check(is_same(spare.holder,"slot-3") and spare.recipe=="tap-water","a filled water glass can wait on the workbench")
	use(bench,2,"glass","add")
	var second=bench.held_by(2)
	use(bench,2,"slot-3")
	check(is_same(spare.holder,"slot-3") and is_same(second.holder,2) and last_miss(bench)=="slot_occupied","an occupied slot is refused")
	use(bench,2,"sink")
	var dirty={"id":"dirty-test","holder":"slot-4","dirty":true,"recipe":"gin","prepStep":8,"consumed":{},"orderId":""}
	bench.items.append(dirty)
	use(bench,1,"slot-4")
	check(is_same(dirty.holder,1),"E picks a dirty cup up from the workbench")
	use(bench,1,"slot-4")
	check(is_same(dirty.holder,"slot-4"),"E puts a dirty cup down on the workbench")
	use(bench,1,"slot-4"); use(bench,1,"sink")
	check(is_same(dirty.holder,"washed") and not dirty.dirty,"a dirty cup from the workbench is washed at the sink")
	# A new day starts with a clean shaker.
	var nd=shaker_ready(2,"daiquiri"); var ng=nd[0]
	use(ng,1,"slot-1"); use(ng,1,ng.SHAKER_HOME)
	use(ng,1,"ing-rum","add","daiquiri")
	use(ng,1,"pos"); ng.command({"type":"end-shift"},1); ng.command({"type":"end-shift"},1); ng.command({"type":"next"})
	check(ng.shaker_item().consumed.is_empty() and ng.shaker_item().orderId=="","next day resets the shaker contents")

func test_cocktail_menu():
	var catalog=LegacyGame.new()
	check(catalog.MENU.size()==8 and catalog.menu==["water","gin"],"eight pilot recipes with two starters")
	for id in catalog.MENU:
		if id=="water": continue
		var entry=catalog.MENU[id]
		if id!="gin":
			check(entry.source.slug==id and entry.source.ingredients.size()>=3 and entry.source.method!="","IBA recipe and provenance retained / "+id)
		check(not catalog.allowed("theo",id) if catalog.profiles.theo.preferences.hardRestrictions.alcoholFree else true,"restriction guard / "+id)
		for customer in catalog.profiles:
			if catalog.profiles[customer].preferences.hardRestrictions.alcoholFree:
				check(not catalog.allowed(customer,id) and catalog.allowed(customer,"water"),"alcohol-free restriction / "+customer+" / "+id)
		var g=old_stocked(true,int(entry.unlockDay))
		var o=g.queue[0]
		# Fixture assigns an explicit request so every recipe is exercised independently of preference sampling.
		o.drink=id; g.update_recipe(o)
		use(g,1,o.seatId)
		use(g,1,o.seatId,"choose",id,{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
		use(g,1,o.seatId,"choose",id,{"choice":2,"choiceOrderId":o.id,"choiceRevision":1})
		use(g,1,o.seatId)
		prepare(g,o,1,id); use(g,1,o.seatId)
		check(g.payments.size()==1 and o.status=="paid" and g.payments[0].amount==entry.price,"full preparation and sale / "+id)
		check(o.consumed==entry.recipe,"stock consumption matches game recipe / "+id)
		# T18: stirred drinks are built for now; only shaken drinks use the shaker.
		var mixing_action="shaken" if entry.mixing=="shake" else "built"
		check(g.records.any(func(e):return e.type=="interaction" and e.action==mixing_action),"mix feedback matches the recipe card / "+id)
		check(Conversation.memory(g,o).text.contains(entry.name),"verified memory supports pilot drink / "+id)
		for k in entry.recipe: check(g.stock[k]==20-entry.recipe[k],"ingredient deducted once / "+id+" / "+k)

func test_input():
	var g=old_stocked()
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
	var simultaneous=old_stocked()
	simultaneous.step([keyboard,pad],0.05)
	check(simultaneous.dual_seconds>0,"keyboard and simulated gamepad run in same native tick")
	var edge=old_stocked()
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

func test_service():
	var g=old_stocked()
	var o=confirm(g)
	check(o.prepStep==1 and o.has("confirmedAt"),"greet listen confirm sequence")
	prepare(g,o,1,o.drink)
	var c=g.find_item(o.itemId)
	check(o.prepStep==7 and c.holder==1,"eight-step preparation uses five-slot workbench")
	check(g.payments.is_empty(),"preparation alone does not pay")
	use(g,1,"seat-2")
	check(g.payments.is_empty() and c.holder==1,"wrong seat cannot deliver")
	g.players[1].position=g.players[0].position
	g.resolve([{"playerId":1,"action":"pass"}])
	check(c.holder==2 and o.owner==2,"passing updates unique ownership")
	use(g,2,o.seatId); use(g,2,o.seatId)
	check(g.payments.size()==1 and c.holder=="customer" and o.status=="paid","correct recipient pays exactly once")
	check(g.payments[0].customerId==o.customerId and g.payments[0].itemId==o.itemId,"payment retains cup/customer/order identity")
	check(g.relationships[o.customerId].familiarity==1,"verified delivery increases familiarity")
	g.advance(10)
	check(g.seat_state(o.seatId).state=="Dirty","guest departure dirties seat")
	use(g,2,o.seatId)
	check(g.seat_state(o.seatId).state=="Dirty","collection alone does not clean seat")
	use(g,2,"sink")
	check(c.holder=="washed" and g.seat_state(o.seatId).state=="Clean","washing reopens seat")
	var bad=old_stocked(); var bo=confirm(bad)
	prepare(bad,bo,1,"whiskey" if bo.drink!="whiskey" else "water")
	use(bad,1,bo.seatId)
	check(bad.payments.is_empty(),"wrong recipe never completes an order")
	use(bad,1,"sink")
	check(bo.prepStep==1 and not bo.discarded.is_empty(),"discard keeps consumed waste and resets glass step")

func test_conflicts():
	var g=old_stocked()
	var o=confirm(g)
	for p in g.players: p.position=g.map.by_id("glass").point
	g.resolve([{"playerId":1,"action":"interact"},{"playerId":2,"action":"interact"}])
	check(g.items.size()==1 and g.items[0].holder==1,"same-frame glass contention creates one cup")
	var c=g.items[0]
	for p in g.players: p.position=g.map.by_id("slot-1").point
	g.resolve([{"playerId":1,"action":"pickup"},{"playerId":2,"action":"pickup"}])
	check(c.holder=="slot-1","same-frame place/pickup cannot chain")
	g.resolve([{"playerId":1,"action":"pickup"},{"playerId":2,"action":"pickup"}])
	check(c.holder==1,"same-frame pickup has one winner")
	g.players[1].position=g.players[0].position
	g.resolve([{"playerId":1,"action":"pass"},{"playerId":2,"action":"pass"}])
	check(c.holder==2 and g.handoffs==1,"same-frame pass cannot ping-pong")
	var expires=old_stocked(); var eo=confirm(expires)
	prepare(expires,eo,1,eo.drink)
	expires.players[0].position=expires.map.by_id(eo.seatId).point
	expires.seconds=eo.admittedAt+eo.patienceBudget-0.05
	var input=Game.neutral(); input.interact=true
	expires.step([input,Game.neutral()],0.05)
	check(eo.status=="lost" and expires.payments.is_empty(),"deadline wins over same-frame delivery")
	var pos=old_stocked()
	use(pos,1,"pos")
	var old_drink=pos.orders[0].drink
	pos.command({"type":"pos-menu","menu":["whiskey","water"]},1)
	check(pos.orders[0].drink==old_drink,"POS menu change preserves existing requests")
	check(not pos.command({"type":"end-shift"},2).ok,"teammate cannot hijack POS")
	pos.command({"type":"end-shift"},1); pos.command({"type":"end-shift"},1)
	check(pos.receipts.size()==1 and pos.totals().rent==10,"early close settles and charges rent once")

func test_water_and_dirty():
	var g=old_stocked()
	var o=confirm(g)
	use(g,2,"glass","pickup"); use(g,2,"tap")
	var water=g.held_by(2)
	use(g,2,o.seatId)
	check(water.holder==2 and not o.has("watersServed"),"early courtesy water rejected")
	g.advance(76)
	var before=g.stock.duplicate()
	use(g,2,o.seatId)
	check(o.waterPatienceBonus==20 and water.holder=="guest-water","low-patience water restores twenty seconds")
	check(before==g.stock and g.payments.is_empty() and g.relationships[o.customerId].familiarity==0,"water changes no stock, money, familiarity")
	prepare(g,o,1,o.drink); use(g,1,o.seatId); g.advance(10)
	var t=g.seat_state(o.seatId)
	check(t.state=="Dirty" and t.dirtyCupIds.size()==2,"both guest cups need cleaning")
	var drink_cup=g.find_item(t.cupId)
	check(g.dirty_cup_at_seat(t)==drink_cup,"table displays the first dirty cup before pickup")
	use(g,1,o.seatId)
	check(g.held_by(1)==drink_cup and g.dirty_cup_at_seat(t)==water,"table still displays the remaining dirty cup after first pickup")
	use(g,1,"sink")
	check(t.state=="Dirty","first of two washes does not reopen seat")
	use(g,1,o.seatId)
	check(g.held_by(1)==water and t.state=="Dirty" and g.dirty_cup_at_seat(t).is_empty(),"table displays no cup after final pickup while the seat still needs cleaning")
	use(g,2,o.seatId)
	check(g.records.back().type=="interaction_missed" and last_miss(g)=="no_dirty_cup" and g.held_by(2).is_empty() and g.held_by(1)==water,"partner cannot collect a cup from the vacated table")
	use(g,1,"sink")
	check(t.state=="Clean","all guest cups washed reopens seat")
	var dirty=old_stocked(); var d=confirm(dirty); prepare(dirty,d,1,d.drink); use(dirty,1,d.seatId)
	use(dirty,2,"pos"); dirty.command({"type":"end-shift"},2); dirty.command({"type":"next"},1)
	check(dirty.seat_state(d.seatId).state=="Dirty","dirty seats persist into following day")

func test_conversation():
	var g=old_stocked(true)
	var o=g.queue[0]
	use(g,1,o.seatId)
	check(o.conversation.owner==1 and Conversation.choices(g,o).size()==2,"pilot starts with owner and two choices")
	use(g,2,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
	check(o.conversation.turns==0,"partner cannot take over conversation")
	use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":9})
	check(o.conversation.turns==0,"stale dialogue revision rejected")
	use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
	check(o.conversation.phase=="discuss" and o.conversation.asked,"asking reveals preference")
	use(g,1,o.seatId,"choose","gin",{"choice":2,"choiceOrderId":o.id,"choiceRevision":1})
	check(o.conversation.phase=="ready" and o.prepStep==0,"respect choice still needs explicit confirmation")
	use(g,1,o.seatId); prepare(g,o,1,o.drink); use(g,1,o.seatId)
	check(g.payments.size()==1 and o.has("feedback"),"pilot feedback comes from actual delivery")
	var r=g.relationships[o.customerId]
	var count=r.encounters.size(); g.record_encounter(o)
	check(r.encounters.size()==count,"encounter recording is idempotent")
	var mem=Conversation.memory(g,o)
	check(mem.id==o.id+"-outcome" and mem.text.contains("On day 1"),"memory cites a verified same-customer outcome")
	var diary=JSON.stringify(g.public_diary())
	check(not diary.contains("trust") and not diary.contains("drinkAffinity"),"public diary excludes hidden preference and trust")
	# Creator decision, December 16, 2026: the diary names guests, never "Customer #NN".
	var named=g.public_diary()
	check(not named.is_empty() and named.all(func(row): return row.name==g.profiles[g.relationships.keys().filter(func(k): return g.relationships[k].discovered)[named.find(row)]].displayName) and not diary.contains("Customer #"),"diary rows show each guest's name, with no number")

func test_provider():
	var g=old_stocked(true)
	g.customer_mode="agent"
	var o=g.queue[0]
	use(g,1,o.seatId)
	use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
	check(g.records.any(func(e):return e.type=="customer_agent_fallback" and e.reason=="provider-not-configured"),"native agent mode works without credentials")
	var p=old_stocked(true)
	p.customer_mode="agent"; p.provider_available=true
	var clock=[0]
	p.now_ms=func():return clock[0]
	var po=p.queue[0]
	use(p,1,po.seatId); use(p,1,po.seatId,"choose","gin",{"choice":1,"choiceOrderId":po.id,"choiceRevision":0})
	check(po.customerReplyPending and p.pending.size()==1,"one outstanding reply per encounter")
	var request=p.pending[po.id].request
	var reply={"request_id":request.request_id,"customer_id":request.customer_id,"encounter_id":request.encounter_id,"state_version":request.state_version,"response_id":"explain_preference","referenced_event_ids":[],"dialogue":"I enjoy a crisp flavor tonight."}
	check(p.validate_reply(reply,request),"bounded native provider accepts current legal reaction")
	var invalid=reply.duplicate(true); invalid.dialogue="Yesterday you served me a free drink."
	check(not p.validate_reply(invalid,request),"unsupported history and promises rejected")
	var before=p.patience(po).seconds
	p.advance(1)
	check(is_equal_approx(p.patience(po).seconds,before),"pending reply freezes only that customer's patience")
	p.receive_reply(po.id,{"reply":reply})
	check(po.conversation.turns==0,"network completion alone does not commit while paused")
	p.advance(0)
	check(po.conversation.turns==1 and not po.customerReplyPending,"resume commits once")
	use(p,1,po.seatId,"choose","gin",{"choice":2,"choiceOrderId":po.id,"choiceRevision":1})
	clock[0]=3001; p.advance(0)
	check(po.conversation.phase=="ready" and p.records.any(func(e):return e.type=="customer_agent_fallback" and e.reason=="deadline"),"three-second deadline uses authored continuation")
	var turns=po.conversation.turns
	p.receive_reply(po.id,{"reply":reply}); p.advance(0)
	check(po.conversation.turns==turns,"late success never replaces fallback")
	var exported=JSON.stringify(p.export_session(["keyboard","keyboard"]))
	check(not exported.contains("SIPDIARY_API_KEY") and not exported.contains("Bearer"),"session does not expose credentials")
	var extra=reply.duplicate(true); extra.extra="unsupported"
	check(not p.validate_reply(extra,request),"provider extra fields rejected")
	extra=reply.duplicate(true); extra.referenced_event_ids=["other-customer-outcome"]
	check(not p.validate_reply(extra,request),"foreign customer memory rejected")
	var provider=Provider.new()
	check(provider.valid_count(10,160) and not provider.valid_count(1.5,160) and not provider.valid_count(-1,160) and not provider.valid_count(161,160),"native usage limits reject fractional, negative and over-cap accounting")
	var envelope={"id":"mock-envelope","model":"mock-resolved","usage":{"prompt_tokens":88,"completion_tokens":10},"choices":[{"finish_reason":"stop","message":{"content":"{}"}}]}
	var observed={"requestedModel":"mock-requested"}
	provider.read_response(request,JSON.stringify(envelope),observed,2.0,4.0,0.005)
	check(observed.reason=="invalid-usage-or-output" and not observed.has("reply") and observed.resolvedModel=="mock-resolved" and observed.providerResponseId=="mock-envelope" and observed.usage.inputTokens==88 and is_equal_approx(observed.usage.costUsd,0.000216),"adapter retains reported use and estimated cost when response content is invalid")
	provider.free()
	p.request_reply(po,"arrival",{"text":"A water, please.","responseId":"first_request","eventIds":[]},{})
	check(p.records.any(func(e):return e.type=="customer_agent_fallback" and e.reason=="call-cap"),"visit cap survives mode changes within encounter")

func matched_game(condition: String,available: bool=true):
	var g=old_stocked(true)
	g.comparison=Comparison.parse({"scenarioSeed":1,"delayScheduleSeed":2001,"delaySamplesMs":[1200,1600,2000],"pairId":"pair-01","conditionOrder":1})
	g.customer_mode=condition
	g.provider_available=available
	g.advance(15)
	return g

func ask_first_guest(g):
	var o=g.queue[0]
	use(g,1,o.seatId)
	use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
	return o

func comparison_reply(request: Dictionary,line: String="I enjoy a crisp flavor tonight.") -> Dictionary:
	return {"reply":{"request_id":request.request_id,"customer_id":request.customer_id,"encounter_id":request.encounter_id,"state_version":request.state_version,"response_id":"explain_preference","referenced_event_ids":[],"dialogue":line},"providerResponseId":"mock-response","requestedModel":"mock-model","resolvedModel":"mock-model-version","usage":{"inputTokens":100,"outputTokens":30,"costUsd":0.0001,"costBasis":"estimated-from-reported-tokens"}}

func test_matched_comparison():
	var authored=matched_game("authored")
	var agent=matched_game("agent")
	var unavailable=matched_game("agent",false)
	var clock=[0]
	agent.now_ms=func(): return clock[0]
	agent.provider_configuration={"model":"mock-model","inputUsdPerMillion":0.2,"outputUsdPerMillion":1.2,"reasoningEffort":"none"}
	var ao=ask_first_guest(authored)
	var go=ask_first_guest(agent)
	var uo=ask_first_guest(unavailable)
	var schedule=authored.pending[ao.id]
	var delay=float(schedule.delayMs)/1000.0
	check(schedule.scheduleKey==[1,1,"conversation",1] and schedule.delayMs in authored.comparison.delaySamplesMs,"comparison delay is selected from supplied samples by stable slot")
	check(schedule.delayMs==agent.pending[go.id].delayMs and schedule.delayMs==unavailable.pending[uo.id].delayMs and unavailable.attempts==0 and authored.attempts==0,"both conditions and unavailable provider use the same schedule without extra requests")
	var request=agent.pending[go.id].request
	check(agent.export_session([]).pendingReplies[0].requestedModel=="mock-model","configured model is known while a provider request is pending")
	clock[0]=120
	agent.receive_reply(go.id,comparison_reply(request),request.request_id)
	var pending_export=agent.export_session([]).pendingReplies
	check(pending_export.size()==1 and pending_export[0].latencyMs==120 and pending_export[0].usage.outputTokens==30,"partial exports include observed usage while the reply is still buffered")
	var patient=agent.patience(go).seconds
	var other=agent.patience(agent.queue[1]).seconds
	for g in [authored,agent,unavailable]: g.advance(delay-0.05)
	check(ao.conversation.turns==0 and go.conversation.turns==0 and uo.conversation.turns==0,"authored and early generated replies remain buffered")
	use(agent,1,go.seatId,"choose","gin",{"choice":2,"choiceOrderId":go.id,"choiceRevision":0})
	check(agent.records.any(func(e): return e.type=="interaction_missed" and e.reason=="customer_reply_pending") and go.conversation.turns==0 and agent.attempts==1,"pending duplicate choice cannot create a second request or advance the conversation")
	check(is_equal_approx(agent.patience(go).seconds,patient) and is_equal_approx(agent.patience(agent.queue[1]).seconds,other-delay+0.05),"early reply still exempts only the waiting guest while shift and other guest advance")
	clock[0]=roundi(delay*1000)
	for g in [authored,agent,unavailable]: g.advance(0.05)
	check(ao.conversation.turns==1 and go.conversation.turns==1 and uo.conversation.turns==1 and not ao.customerReplyPending and not go.customerReplyPending and not uo.customerReplyPending,"all conditions publish once at the same simulated opportunity")
	var scripted_event=authored.records.filter(func(e): return e.type=="customer_scripted_reply")[0]
	var agent_event=agent.records.filter(func(e): return e.type=="customer_agent_reply")[0]
	var unavailable_event=unavailable.records.filter(func(e): return e.type=="customer_agent_fallback")[0]
	check(scripted_event.displayedAtShiftMs==agent_event.displayedAtShiftMs and agent_event.displayedAtShiftMs==unavailable_event.displayedAtShiftMs and agent_event.patienceExemptMs==schedule.delayMs and scripted_event.patienceExemptMs==schedule.delayMs and unavailable_event.patienceExemptMs==schedule.delayMs,"display and exemption timing agree in all conditions")
	check(agent_event.latencyMs==120 and agent_event.pendingMs==schedule.delayMs and agent_event.usage.inputTokens==100 and agent_event.usage.outputTokens==30 and agent_event.usage.costBasis=="estimated-from-reported-tokens" and agent_event.providerResponseId=="mock-response" and agent_event.resolvedModel=="mock-model-version","usage keeps actual observed callback timing separate from scheduled display")
	check(agent_event.promptHash==JSON.stringify(Provider.messages(request)).sha256_text() and agent_event.phase=="service" and agent_event.validation=="accepted","request event joins the exact prompt digest, request phase, and outcome")
	var exported=agent.export_session(["keyboard","keyboard"])
	var other_build=LegacyGame.new().export_session([])
	check(exported.buildHash.length()==64 and exported.buildHashBasis=="native-source-manifest-v1" and other_build.buildHash==exported.buildHash and other_build.configurationHash!=exported.configurationHash,"source build identity is reproducible independently of configuration")
	check(exported.runConfiguration.customerProvider==agent.provider_configuration,"agent export records model, normalized rates and reasoning settings")
	check(exported.schemaVersion==22 and exported.build==Game.BUILD and exported.promptHash==Provider.prompt_template_hash() and exported.configurationHash.length()==64,"export identifies schema, build, and reproducibility hashes")
	check(exported.comparison.scenarioSeed==1 and exported.comparison.delayScheduleSeed==2001 and exported.comparison.delaySamplesMs==[1200,1600,2000] and exported.comparison.pairId=="pair-01" and exported.comparison.conditionOrder==1 and exported.comparison.condition=="agent" and exported.comparison.responseDelayMode=="matched","export identifies the comparison inputs and condition")
	check(LegacyGame.new().export_session([]).comparison.responseDelayMode=="natural" and Comparison.parse({"scenarioSeed":1,"delayScheduleSeed":1,"delaySamplesMs":[3001]}).is_empty(),"ordinary play uses natural delay and invalid comparison data is rejected")

func test_matched_rejections():
	var agent=matched_game("agent")
	var clock=[0]
	agent.now_ms=func(): return clock[0]
	var o=ask_first_guest(agent)
	var task=agent.pending[o.id]
	clock[0]=task.delayMs
	agent.advance(float(task.delayMs)/1000.0)
	var misses=agent.records.filter(func(e): return e.type=="customer_agent_fallback")
	check(misses.size()==1 and misses[0].matchedDelayMiss and misses[0].latencyMs==null and misses[0].usage.is_empty(),"missed display falls back with unknown usage and latency")
	clock[0]+=20
	agent.advance(0.1)
	agent.receive_reply(o.id,comparison_reply(task.request),task.request.request_id)
	agent.receive_reply(o.id,comparison_reply(task.request),task.request.request_id)
	agent.advance(0.1)
	var late=agent.records.filter(func(e): return e.type=="customer_agent_late_result")
	check(late.size()==1 and late[0].validation=="discarded" and late[0].usage.outputTokens==30 and late[0].requestId==misses[0].requestId and late[0].pendingMs==misses[0].pendingMs and o.conversation.turns==1,"late usage retained once and generated answer cannot replace fallback")
	var rejected=matched_game("agent")
	var r=ask_first_guest(rejected)
	task=rejected.pending[r.id]
	rejected.receive_reply(r.id,comparison_reply(task.request,"Yesterday you served me a free drink."),task.request.request_id)
	rejected.advance(float(task.delayMs)/1000.0)
	var invalid=rejected.records.filter(func(e): return e.type=="customer_agent_fallback")
	check(invalid.size()==1 and invalid[0].reason=="unsupported-dialogue" and invalid[0].validation=="rejected" and not invalid[0].matchedDelayMiss and invalid[0].usage.outputTokens==30,"invalid early content is refused without losing observed usage")
	var closing=matched_game("authored")
	closing.seconds=119.8
	var c=ask_first_guest(closing)
	closing.advance(0.2)
	check(c.status=="departed" and c.conversation.turns==0 and not c.customerReplyPending and closing.pending.is_empty() and closing.phase=="overtime","closing cancels an unfinished scheduled reply without applying it")

func test_matched_boundary_order():
	for exact in [false,true]:
		var closing=matched_game("authored")
		closing.comparison.delaySamplesMs=[5]
		closing.advance((119.995 if exact else 119.99)-closing.seconds)
		var waiting=ask_first_guest(closing)
		check(waiting.customerId=="theo" and waiting.customerReplyPending,"closing case reaches a live unconfirmed guest through normal interactions")
		closing.step([],1.0/60.0)
		var displayed=closing.records.filter(func(e): return e.type=="customer_scripted_reply")
		if exact:
			check(displayed.is_empty() and waiting.conversation.turns==0 and waiting.departureReason=="closing","shift closing takes precedence over a display scheduled at the exact boundary")
		else:
			check(displayed.size()==1 and displayed[0].displayedAtShiftMs==119995 and waiting.conversation.turns==1 and closing.records.any(func(e): return e.type=="shift_closed"),"reply scheduled before closing displays in a frame that crosses closing")

	for exact in [false,true]:
		var service=matched_game("authored")
		service.comparison.delaySamplesMs=[5]
		var another=service.queue[1]
		another.patienceBudget=0.005 if exact else 0.012
		ask_first_guest(service)
		service.step([],1.0/60.0)
		var types=service.records.map(func(event): return event.type)
		var reply=types.find("customer_scripted_reply")
		var expiry=types.find("customer_departed")
		check(reply>=0 and expiry>=0 and (expiry<reply if exact else reply<expiry),"personal expiry wins a tie and follows a strictly earlier same-frame reply")

func inject_decision(g,o: Dictionary,decision: String,line: String):
	var req=g.pending[o.id].request
	g.receive_reply(o.id,{"reply":{"request_id":req.request_id,"customer_id":req.customer_id,"encounter_id":req.encounter_id,"state_version":req.state_version,"response_id":decision,"referenced_event_ids":req.eventIds.duplicate(),"dialogue":line}},req.request_id)
	g.advance(0)

func test_agent_dialogue_impact():
	var provider=Provider.new()
	var outcomes={}
	for decision in ["accept","hesitate","decline"]:
		var g=old_stocked(true)
		g.customer_mode="agent"; g.provider_available=true
		var o=g.queue[0]
		o.customerId="theo"
		use(g,1,o.seatId)
		use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":0})
		inject_decision(g,o,"explain_preference","I want a light flavor. Can you explain the ingredients?")
		var original=o.drink
		var choice=Conversation.choices(g,o)[0]
		use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":1})
		var req=g.pending[o.id].request
		var context=req.context.conversation
		check(req.decisions==["accept","hesitate","decline"],"live cautious guest retains meaningful decision / "+decision)
		check(context.transcript.size()==1 and context.transcript[0].customer.contains("light flavor") and context.preferences==g.profiles.theo.preferences.flavorTags,"model receives dialogue and actual tastes / "+decision)
		check(provider.input_within_cap(provider.messages(req)),"richer dialogue fits reserved input / "+decision)
		var lines={"accept":"The light flavor sounds right. I will try your suggestion.","hesitate":"Does the citrus overpower the other flavors?","decline":"That flavor does not appeal to me. My original choice, please."}
		inject_decision(g,o,decision,lines[decision])
		check(o.dialogue.text==lines[decision] and o.conversation.decision==decision,"generated response reaches visible dialogue / "+decision)
		check(o.drink==(choice.drink if decision=="accept" else original),"model decision controls actual order / "+decision)
		outcomes[decision]=o.conversation.phase
		if decision=="hesitate":
			use(g,1,o.seatId,"choose","gin",{"choice":1,"choiceOrderId":o.id,"choiceRevision":2})
			var final_request=g.pending[o.id].request
			check(final_request.decisions==["accept","decline"],"last model turn must resolve rather than loop")
			check(final_request.context.conversation.transcript.size()==2 and provider.input_within_cap(provider.messages(final_request)),"final turn includes both exchanges within input cap")
			final_request.context.conversation.verifiedHistory=[{"day":1,"drink":"Espresso Martini","outcome":"served","feedback":"disliked"},{"day":2,"drink":"Old Fashioned","outcome":"served","feedback":"liked"}]
			check(provider.input_within_cap(provider.messages(final_request)),"full transcript plus service memory fits reserved input")
		else:
			use(g,1,o.seatId)
			check(o.prepStep==1 and o.drink==(choice.drink if decision=="accept" else original),"confirmed ticket preserves model-selected order / "+decision)
		check(g.records.any(func(e):return e.type=="customer_agent_reply" and e.get("decision")==decision and e.has("authoredDecision")),"export records actual and authored decision / "+decision)
	check(outcomes.accept=="ready" and outcomes.decline=="ready" and outcomes.hesitate=="hesitant","same player action produces different playable model branches")
	var g=old_stocked(true)
	var o=g.queue[0]
	use(g,1,o.seatId)
	var choice={"id":"suggest","drink":"water","text":"Try water."}
	g.profiles[o.customerId].preferences.hardRestrictions.alcoholFree=true
	for drink in g.menu:
		if drink=="water": continue
		choice.drink=drink
		check(Conversation.turn(g,o,choice).decisions==["decline"],"model cannot override alcohol restriction / "+drink)
	var own={"day":1,"drink":"water","outcome":"served","feedback":"liked"}
	g.relationships[o.customerId].encounters.append(own)
	var t=Conversation.turn(g,o,{"id":"ask","text":"What matters tonight?"})
	var context=Conversation.agent_context(g,o,t)
	check(context.verifiedHistory.size()==1 and context.verifiedHistory[0].feedback=="liked","own verified service outcome reaches model context")
	check(not JSON.stringify(context).contains("trustBefore"),"model context excludes unrelated internal ledger fields")
	provider.free()

func test_universal_scope():
	# UG-20: Pilot recommend and Standard keep the courtesy glass and the end-of-day behaviour.
	for pilot in [true,false]:
		var g=old_stocked(pilot,1)
		use(g,1,"glass")
		var cup=g.held_by(1)
		check(cup.kind=="courtesy","UG-20 a glass before any order is still a water glass / pilot=%s" % pilot)
		use(g,1,"ice","add" if pilot else "interact")
		check(last_miss(g)=="fill_at_water_tap" and cup.prepStep==2,"UG-20 refused: ice in that glass / pilot=%s" % pilot)
		check(g.leftovers().is_empty() and g.ingredient_name("lime")!="Tap water" and not g.free_ingredient("plain_water"),"UG-20 no closing check and no free water / pilot=%s" % pilot)
		for i in range(4): g.advance(50); g.finish_tick()
		check(g.phase=="settlement","UG-20 the day settles with a glass in hand / pilot=%s" % pilot)
		var d=old_stocked(pilot,1); var guest=d.queue[0]
		if pilot: guest.prepStep=1
		else: confirm(d)
		prepare(d,guest,1,guest.drink); use(d,1,guest.seatId)
		check(guest.status=="paid","UG-20 fixture: a guest is served / pilot=%s" % pilot)
		for i in range(4): d.advance(50); d.finish_tick()
		check(d.phase=="settlement" and d.receipts[0].dirtySeats==1,"UG-20 the day settles over a dirty seat / pilot=%s" % pilot)

func confirm(g,id: int=1):
	var o=g.queue[0]
	for i in range(3): use(g,id,o.seatId)
	return o

func prepare_pilot(g,o,id: int=1):
	# T18 keys: E take/place/pour/serve ("interact"), R add at the ingredient's shelf spot, Q shake.
	use(g,id,"glass"); use(g,id,"ice","add")
	if g.MENU[o.drink].mixing=="shake":
		use(g,id,"slot-1")
		use(g,id,g.shaker_item().holder)
		while o.prepStep==3:
			use(g,id,"ing-"+g.shaker_remaining(o,g.shaker_item()).keys()[0],"add",o.drink)
		for i in range(g.SHAKES_REQUIRED): use(g,id,"ice","shake")
		use(g,id,"slot-1")
		use(g,id,g.SHAKER_HOME)
		use(g,id,"slot-1")
	else:
		while o.prepStep==3:
			use(g,id,"ing-"+g.remaining_ingredients(g.find_item(o.itemId),o,3).keys()[0],"add",o.drink)
	while o.prepStep==6:
		use(g,id,"ing-"+g.remaining_ingredients(g.find_item(o.itemId),o,6).keys()[0],"add",o.drink)

func prepare(g,o,id: int=1,recipe: String="gin"):
	if g.pilot: prepare_pilot(g,o,id); return
	use(g,id,"glass"); use(g,id,"ice")
	if g.pilot:
		while o.prepStep==3:
			var remaining=g.remaining_ingredients(g.find_item(o.itemId),o,3)
			use(g,id,"materials","interact",recipe,{"ingredient":remaining.keys()[0]})
	else: use(g,id,"materials","interact",recipe)
	use(g,id,"slot-1","pickup")
	use(g,id,"slot-1"); use(g,id,"slot-1")
	if g.pilot:
		var remaining=g.remaining_ingredients(g.find_item(o.itemId),o,6)
		if remaining.is_empty(): use(g,id,"slot-1")
		while o.prepStep==6:
			remaining=g.remaining_ingredients(g.find_item(o.itemId),o,6)
			use(g,id,"slot-1","interact",recipe,{"ingredient":remaining.keys()[0]})
	else: use(g,id,"slot-1")
	use(g,id,"slot-1","pickup")

func old_week(pilot: bool):
	var g=LegacyGame.new(7,pilot,1)
	var policy=LegacyAgent.new()
	var modes=["agent","agent"]
	var ticks=0
	while g.phase!="result" and ticks<30000:
		if ticks%3==0: policy.planning(g,modes)
		g.step([policy.input(g,1,modes),policy.input(g,2,modes)],0.05)
		ticks+=1
	check(g.phase=="result" and g.day==7,"native seven-day completion / pilot="+str(pilot))
	check(g.orders.size()==21 and g.receipts.size()==7,"21 visits and seven receipts / pilot="+str(pilot))
	check(g.payments.size()==21,"all visits served via real agent movement/actions / pilot="+str(pilot))
	check(g.seats.all(func(t):return t.state in ["Empty","Clean"]),"seven-day cleanup complete / pilot="+str(pilot))
	check(g.cash==100+g.totals().profit and g.totals().rent==70,"seven-day ledger reconciles / pilot="+str(pilot))
	check(g.ledger.filter(func(r):return r.type=="sale").size()==g.payments.size(),"no duplicate sale entries / pilot="+str(pilot))
	if pilot:
		check(agent_cabinet_ok(g),"T21 Agent adds every bottle through an opened cabinet / guess="+"false")
		check(not g.records.any(func(r):return r.get("reason","")=="ingredient_not_unlocked_yet"),"T21 L-19 no ingredient_not_unlocked_yet in the Pilot week / guess="+"false")
	print("WEEK pilot=",pilot," ticks=",ticks," payments=",g.payments.size()," cash=",g.cash," result=",g.result)
	DirAccess.make_dir_recursive_absolute("res://test-output")
	var f=FileAccess.open("res://test-output/week-%s.json" % ("pilot" if pilot else "standard"),FileAccess.WRITE)
	f.store_string(JSON.stringify(g.export_session(modes),"  "))

func test_receipts_without_rows():
	# Standard and recommendation ordering have no rows and no hidden target.
	var rec=LegacyGame.new(1,true,1)
	while rec.phase=="tutorial": rec.command({"type":"tutorial-next"})
	rec.command({"type":"ready"},1); rec.command({"type":"ready"},2); rec.advance(0); rec.settle()
	var std=LegacyGame.new(1,false,1)
	std.command({"type":"ready"},1); std.command({"type":"ready"},2); std.advance(0); std.settle()
	check(not rec.receipts.back().has("guests") and not std.receipts.back().has("guests"),"T20 LD-14 Standard and recommendation receipts have no summary rows")
	check(not old_stocked().queue[0].has("targetDrink") and not old_stocked(true).queue[0].has("targetDrink"),"Standard and recommendation keep their own ordering")
