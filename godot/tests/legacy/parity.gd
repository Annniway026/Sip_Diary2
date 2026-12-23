extends RefCounted
const Game=preload("res://scripts/legacy/legacy_game.gd")

func run(check: Callable):
	var fixture=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/web-service.json"))
	var g=Game.new(7,false,int(fixture.seed))
	var n=0
	for row in fixture.steps:
		n+=1
		var c=row.command
		if c.kind in ["week","pos"]: g.command(c.action,int(c.playerId))
		elif c.kind=="advance": g.advance(c.dt); g.finish_tick()
		elif c.kind=="use":
			g.players[int(c.playerId)-1].position=g.map.by_id(c.target).point
			g.resolve([{"playerId":int(c.playerId),"action":c.get("action","interact"),"recipe":c.get("recipe","gin")}])
		var actual=snapshot(g)
		var differences=[]
		compare(row.expected,actual,"",differences)
		check.call(differences.is_empty(),"Web parity snapshot %d / %s %s" % [n,c.kind,", ".join(differences)])

func snapshot(g) -> Dictionary:
	var os=[]; var cs=[]; var ts=[]; var ps=[]
	for o in g.orders: os.append({"id":o.id,"customerId":o.customerId,"drink":o.drink,"status":o.status,"prepStep":o.prepStep,"owner":o.owner,"itemId":o.itemId,"consumed":o.consumed,"discarded":o.discarded})
	for c in g.items: cs.append({"id":c.id,"orderId":c.orderId,"customerId":c.customerId,"holder":c.holder,"recipe":c.recipe,"prepStep":c.prepStep,"consumed":c.consumed})
	for t in g.seats: ts.append({"id":t.id,"state":t.state,"orderId":t.orderId,"customerId":t.customerId,"cupId":t.cupId,"dirtyCupIds":t.dirtyCupIds})
	for p in g.payments: ps.append({"orderId":p.orderId,"customerId":p.customerId,"itemId":p.itemId,"recipe":p.recipe,"amount":p.amount,"playerId":p.playerId})
	return {"phase":g.phase,"day":g.day,"cash":g.cash,"stock":g.stock,"menu":g.menu,"ready":g.ready,"orders":os,"items":cs,"seats":ts,"ledger":g.ledger,"payments":ps}

func compare(expected,actual,path: String,diffs: Array):
	if diffs.size()>8: return
	if expected is Dictionary and actual is Dictionary:
		if expected.size()!=actual.size(): diffs.append(path+" keys"); return
		for key in expected:
			if not actual.has(key): diffs.append(path+"."+key+" missing")
			else: compare(expected[key],actual[key],path+"."+key,diffs)
	elif expected is Array and actual is Array:
		if expected.size()!=actual.size(): diffs.append(path+" length %d != %d" % [expected.size(),actual.size()]); return
		for i in range(expected.size()): compare(expected[i],actual[i],path+"[%d]" % i,diffs)
	elif (expected is int or expected is float) and (actual is int or actual is float):
		if absf(float(expected)-float(actual))>0.0000001: diffs.append(path+" numeric")
	elif not is_same(expected,actual): diffs.append(path+" %s != %s" % [str(expected),str(actual)])
