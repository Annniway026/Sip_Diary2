extends RefCounted
## Rules use original 1240x900 coordinates. Rendering alone uses half scale.
const FLOOR = Rect2(16, 116, 1208, 768)
const SPAWNS = [Vector2(280, 610), Vector2(900, 610)]
const STEPS = ["counter", "glass", "ice", "materials", "work", "work", "work", "counter"]
var stations: Array = []
var slots: Array = []
## Pilot ingredients (T21, design/INGREDIENT-LAYOUT-SPEC.md v5). Bottles live in the liquor cabinet, a
## 6x2 grid inside the existing `return` collider, opened with E (L-13..L-18). Fruit and pantry stand on the
## Prep table as walk-up spots (L-01..L-04), replacing the single Ingredients station. Order L-02 / L-14.
const BACK_BAR = ["tonic","gin","campari","vermouth","rum","soda","tequila","triple_sec","vodka","coffee_liqueur","whiskey","bitters"]
const PREP_TABLE = ["salt","lime","sugar","mint","lime_slice","orange","cherry","sugar_cube","plain_water","syrup","espresso","coffee_beans"]
const CABINET_RECT = Rect2(40,470,376,104)
const CABINET_COLS = 6
const CABINET_ROWS = 2
const PREP_RECT = Rect2(264,796,320,64)
## Prep table top surface (L-09): every prep icon rect lies inside it.
const PREP_TOP = Rect2(264,796,320,42)
var shelves: Array = []
var seats: Array = []
## Room-table chairs (L-12): furniture colliders only, with no stand point, interaction or seat state.
var chairs: Array = []
var colliders: Array = []
var pos: Dictionary
var graph = AStar2D.new()
var grid: Dictionary = {}
var paths: Dictionary = {}

func _init():
	stations = [fixture("glass", "GLASSES", 230, 655, Rect2(100,620,100,70)), fixture("ice", "ICE", 230,775,Rect2(100,740,100,70)), fixture("work", "WORKBENCH",530,742,Rect2(340,650,380,60)), fixture("materials", "INGREDIENTS",425,768,Rect2(320,800,210,60)), fixture("sink", "SINK",675,768,Rect2(600,800,150,60)), fixture("tap", "WATER",845,768,Rect2(810,800,70,60))]
	for i in range(5):
		slots.append(fixture("slot-%d" % (i+1), str(i+1),378+i*76,742,Rect2(340+i*76,650,76,60)))
	for i in range(4):
		var s = fixture(["seat-1","seat-2","seat-6","seat-7"][i], "BAR %d" % (i+1),676+i*104,606,Rect2(624+i*104,470,104,104))
		s.merge({"kind":"bar","customer":Vector2(676+i*104,445)})
		seats.append(s)
	for i in range(2):
		var s = fixture("seat-%d" % (8+i), "BAR %d" % (5+i),1006,626+i*104,Rect2(1040,574+i*104,104,104))
		s.merge({"kind":"bar","customer":Vector2(1177,626+i*104)})
		seats.append(s)
	pos = fixture("pos","POS",1006,834,Rect2(1040,782,104,104))
	for i in range(3):
		# L-11: tables 64 px lower so table guests clear the order bar; L-12: the guest sits on the left chair.
		var x = 200+i*420
		var s = fixture("seat-%d" % (3+i),"TABLE %d" % (i+1),x,336,Rect2(x-80,230,160,74))
		s.merge({"kind":"table","customer":Vector2(x-108,262)})
		seats.append(s)
		for side in [["left",x-128],["right",x+88]]:
			var chair = fixture("chair-%d-%s" % [3+i,side[0]],"",side[1]+20,267,Rect2(side[1],243,40,48))
			chair.merge({"kind":"chair","table":s.id,"side":side[0]})
			chairs.append(chair)
	colliders = [fixture("return","",0,0,Rect2(40,470,376,104)),pos] + slots + seats + chairs
	for s in stations:
		if s.id != "work": colliders.append(s)
	build_graph()

func use_shelves():
	stations = stations.filter(func(s): return s.id != "materials")
	# L-13: the cabinet joins the Pilot stations for the reach test only; its collider stays `return`.
	stations.append(fixture("cabinet","",228,596,CABINET_RECT))
	shelves.clear()
	for i in range(PREP_TABLE.size()):
		var x = 268+i*26
		var prep = fixture("ing-"+PREP_TABLE[i], "", x+13, 776, Rect2(x,796,26,64))
		prep.merge({"ingredient":PREP_TABLE[i],"shelf":"prep","index":i,"icon":Rect2(x,800,26,32)})
		shelves.append(prep)
	# The prep spots share one Prep table collider (L-01).
	colliders = colliders.filter(func(c): return c.id != "materials") + [fixture("prep","",0,0,PREP_RECT)]
	graph.clear(); grid.clear(); paths.clear()
	build_graph()

func cabinet_cell(cell: Array) -> Dictionary:
	# L-14: cell [row, col], clamped to the 6x2 grid, read row by row in the L-02 back order.
	if shelves.is_empty() or cell.size()!=2: return {}
	var r = clampi(int(cell[0]),0,CABINET_ROWS-1)
	var c = clampi(int(cell[1]),0,CABINET_COLS-1)
	var key = BACK_BAR[r*CABINET_COLS+c]
	return {"id":"cabinet-%d-%d" % [r,c],"ingredient":key,"shelf":"cabinet","row":r,"col":c,"rect":Rect2(48+60*c,476+48*r,60,46),"icon":Rect2(63+60*c,482+48*r,30,34)}

func cabinet_cells() -> Array:
	var cells = []
	if shelves.is_empty(): return cells
	for r in range(CABINET_ROWS):
		for c in range(CABINET_COLS): cells.append(cabinet_cell([r,c]))
	return cells

func cabinet_cell_of(ingredient: String) -> Array:
	var i = BACK_BAR.find(ingredient)
	return [] if i<0 or shelves.is_empty() else [floori(i/float(CABINET_COLS)),i%CABINET_COLS]

func cabinet_reach(p: Vector2) -> bool:
	# L-13: work side only, no seat in reach, and the cabinet is the nearest station within reach 42.
	return not shelves.is_empty() and work_area(p) and nearby_seat(p).is_empty() and nearby(p,stations).get("id","")=="cabinet"

func shelf_at(p: Vector2) -> Dictionary:
	# Nearest ingredient spot, unless a station is closer (Ice, Glasses keep working).
	var cell = nearby(p, shelves)
	if cell.is_empty(): return {}
	var station = nearby(p, stations)
	if not station.is_empty() and distance(p, station.rect) < distance(p, cell.rect): return {}
	return cell

func fixture(id: String, label: String, x: float, y: float, rect: Rect2) -> Dictionary:
	return {"id":id,"label":label,"point":Vector2(x,y),"rect":rect}

func distance(p: Vector2, r: Rect2) -> float:
	return p.distance_to(p.clamp(r.position,r.end))

func can_stand(p: Vector2) -> bool:
	if p.x < 34 or p.x > 1206 or p.y < 134 or p.y > 866: return false
	for c in colliders:
		if distance(p,c.rect)+0.00000001 < 18: return false
	return true

func move(p: Vector2, delta: Vector2) -> Vector2:
	var count = maxi(1,ceili(maxf(absf(delta.x),absf(delta.y))/4.0))
	for i in range(count):
		var x = clampf(p.x+delta.x/count,34,1206)
		if can_stand(Vector2(x,p.y)): p.x=x
		var y = clampf(p.y+delta.y/count,134,866)
		if can_stand(Vector2(p.x,y)): p.y=y
	return p

func clear(a: Vector2,b: Vector2) -> bool:
	var n = maxi(1,ceili(a.distance_to(b)/4.0))
	for i in range(n+1):
		if not can_stand(a.lerp(b,float(i)/n)): return false
	return true

func work_area(p: Vector2) -> bool:
	return p.x >= 40 and p.x <= 1040 and p.y >= 490 and p.y <= 880

func nearby(p: Vector2, things: Array, reach: float = 42) -> Dictionary:
	var best: Dictionary = {}
	var score = INF
	for a in things:
		var d = distance(p,a.rect)
		var rank = d*10000+p.distance_to(a.point)
		if d <= reach and rank < score:
			best=a; score=rank
	return best

func nearby_seat(p: Vector2) -> Dictionary:
	for t in seats:
		if p.distance_to(t.point) <= (24 if t.kind=="bar" else 32) and work_area(p)==(t.kind=="bar"): return t
	return {}

func nearby_pos(p: Vector2) -> bool:
	# Use the terminal's cabinet as the reach target, like other fixtures.
	# Keep the adjacent bar seat's interaction when the two reaches overlap.
	return distance(p,pos.rect)<=42 and nearby_seat(p).is_empty()

func by_id(id: String) -> Dictionary:
	for a in stations+slots+seats+[pos]+shelves+chairs:
		if a.id==id: return a
	for c in colliders:
		if c.id==id: return c
	return {}

func build_graph():
	for row in range(37):
		for col in range(59):
			var p = Vector2(34+col*20,134+row*20)
			if can_stand(p):
				var id = graph.get_point_count()
				graph.add_point(id,p); grid[Vector2i(col,row)]=id
	for cell in grid:
		var id = grid[cell]
		for d in [Vector2i(1,0),Vector2i(0,1),Vector2i(1,1),Vector2i(1,-1)]:
			if grid.has(cell+d) and clear(graph.get_point_position(id),graph.get_point_position(grid[cell+d])): graph.connect_points(id,grid[cell+d])

func nearest(p: Vector2) -> int:
	var cell = Vector2i(roundi((p.x-34)/20),roundi((p.y-134)/20))
	var best = -1
	var score = INF
	for dx in range(-2,3):
		for dy in range(-2,3):
			var c = cell+Vector2i(dx,dy)
			if not grid.has(c): continue
			var q = graph.get_point_position(grid[c])
			if p.distance_squared_to(q)<score and clear(p,q): best=grid[c]; score=p.distance_squared_to(q)
	return best

func waypoint(p: Vector2,target: Vector2) -> Vector2:
	if clear(p,target): return target
	var start=nearest(p)
	var goal=nearest(target)
	if start<0 or goal<0: return p
	var key = Vector2i(start,goal)
	if not paths.has(key):
		if paths.size()>4096: paths.clear()
		paths[key]=graph.get_point_path(start,goal)
	var route = paths[key]
	for i in range(mini(12,route.size()-1),-1,-1):
		if p.distance_to(route[i])>1 and clear(p,route[i]): return route[i]
	return p

func customer_route(t: Dictionary) -> Array:
	if t.kind=="bar" and t.point.x==1006: return [Vector2(1200,380),Vector2(1190,380),Vector2(1190,t.customer.y),t.customer]
	# L-12: cross the room 48 px below the tables, then walk straight up into the left chair.
	if t.kind=="table": return [Vector2(1200,380),Vector2(1200,352),Vector2(t.customer.x,352),t.customer]
	return [Vector2(1200,380),Vector2(t.customer.x,380),t.customer]

func route_position(route: Array, progress: float) -> Vector2:
	var length = 0.0
	for i in range(1,route.size()): length+=route[i-1].distance_to(route[i])
	var remaining=clampf(progress,0,1)*length
	for i in range(1,route.size()):
		var segment=route[i-1].distance_to(route[i])
		if remaining<=segment: return route[i-1].lerp(route[i],remaining/maxf(segment,0.001))
		remaining-=segment
	return route.back()
