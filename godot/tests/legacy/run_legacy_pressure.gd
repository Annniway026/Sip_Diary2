extends "res://tests/legacy/run_legacy_tests.gd"
## pressure_review.gd for Standard, the mode it was first written against.

func _initialize():
	for offset in [-0.001,0.0,0.001]:
		var g=old_stocked(); var o=confirm(g)
		prepare(g,o,1,o.drink)
		var stock_before=g.stock.duplicate(true)
		g.players[0].position=g.map.by_id(o.seatId).point
		g.seconds=o.admittedAt+o.patienceBudget-0.05+offset
		var input=Game.neutral(); input.interact=true
		g.step([input,Game.neutral()],0.05)
		var paid=offset<0
		check(o.status==("paid" if paid else "lost"),"deadline outcome offset %s" % offset)
		check(g.payments.size()==(1 if paid else 0),"only pre-deadline delivery pays %s" % offset)
		var outcomes=g.records.filter(func(e):return e.type=="relationship_outcome" and e.orderId==o.id).size()
		check(outcomes==1,"one relationship outcome %s" % offset)
		var ledger_before=g.ledger.duplicate(true)
		g.step([Game.neutral(),Game.neutral()],0)
		g.step([input,Game.neutral()],0)
		check(g.ledger==ledger_before,"repeat delivery cannot post money %s" % offset)
		check(g.stock==stock_before,"repeat/late delivery cannot consume stock %s" % offset)
		check(g.records.filter(func(e):return e.type=="relationship_outcome" and e.orderId==o.id).size()==1,"repeat cannot duplicate outcome %s" % offset)
		g.advance(150); g.finish_tick(); g.settle(); g.settle()
		check(g.receipts.size()==1 and g.totals().rent==10,"one receipt and rent %s" % offset)
	print("LEGACY PRESSURE: %d checks / %d failures" % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
