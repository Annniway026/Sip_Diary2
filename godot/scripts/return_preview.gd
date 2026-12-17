extends RefCounted
## Offline demo only. Stage the second order before the player chooses what to do.
## All transfers, refusals, inventory and payment go through Game.resolve.
const PROMPT="P1    E   /   Offer the returned glass to the guest in front of you"
static func prepare(app):
	app.prepare_capture("cup-handed-back")
	var g=app.game
	for step in 100:
		if g.queue.size()>=2 and g.seconds>=g.queue[1].seatedAt: break
		g.advance(0.5)
	if g.queue.size()<2 or not g.held_by(1).get("rejected",false):
		app.message("No returned glass available")
		return
	var receiver=g.queue[1]
	receiver.targetDrink="gin"
	receiver.drink="gin"
	g.update_recipe(receiver)
	var station=g.map.by_id(receiver.seatId)
	for i in 2: app.capture_step(2,receiver.seatId,"interact")
	g.players[1].position=g.map.by_id("sink").point
	g.players[0].position=station.point
	app.phase_changed()
	app.last_records=g.records.size()
	app.flash.clear()
	app.departed_reply_notices.clear()
	app.message(PROMPT)
	app.feedback_until=Time.get_ticks_msec()/1000.0+10.0
