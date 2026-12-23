extends RefCounted

var saved_modes: Array=[]

func complete(game) -> bool:
	return not game.payments.is_empty()

func practice_glass(game) -> Dictionary:
	# UG-17: the glass in a hand (P1 first), otherwise one on the workbench.
	for player in game.players:
		var held: Dictionary=game.held_by(player.id)
		if not held.is_empty() and game.loose_glass(held): return held
	for item in game.items:
		if game.loose_glass(item): return item
	return {}

func lesson(game) -> Array:
	var order: Dictionary=game.orders[0]
	var cup=practice_glass(game)
	if (cup.is_empty() or cup.prepStep<3 and cup.consumed.is_empty()) and game.players.any(func(player): return player.cabinetOpen):
		return ["Close the cabinet","Press Use to close the cabinet and move around the bar.","cabinet"]
	if order.prepStep==0:
		if not order.has("talk"):
			return ["Greet the guest","Walk to the marked seat. Press Use to greet the guest.",order.seatId]
		return ["Take the order","Read the guest's clue. Add asks for another clue. Press Use for Got it.",order.seatId]
	if cup.is_empty():
		return ["Get a glass","Go to Glasses and press Use to take an empty glass.","glass"]
	if cup.holder is String:
		return ["Pick up the glass","Press Use at the marked slot to pick up the glass.",cup.holder]
	var holder: Dictionary=game.players[int(cup.holder)-1]
	if cup.rejected or not cup.consumed.keys() in [[],["soda"]] or cup.consumed.get("soda",0)>1:
		if holder.cabinetOpen:
			return ["Close the cabinet","Press Use to close it. You can empty the glass at the Sink.","cabinet"]
		if cup.recipe=="tap-water":
			return ["Empty the glass","This is tap water. Press Use at the Sink to pour it out. Sparkling Water uses Soda Water.","sink"]
		return ["Empty the glass","Press Use at the Sink to pour it out, then try a fresh glass.","sink"]
	if cup.consumed.is_empty():
		if cup.prepStep<3: return ["Add ice","Carry the glass to Ice and press Add.","ice"]
		if holder.cabinetOpen:
			return ["Add Soda Water","Tap a direction to move one bottle at a time. Select Soda Water and press Add once.","cabinet"]
		return ["Find Soda Water","Stand below the cabinet and press Use to open it.","cabinet"]
	if holder.cabinetOpen:
		return ["Close the cabinet","Press Use to close the cabinet before walking back to the guest.","cabinet"]
	if cup.prepStep<3: return ["Add ice","Carry the glass to Ice and press Add.","ice"]
	return ["Serve the drink","Take the Sparkling Water back to the same guest and press Use.",order.seatId]

func draw_header(app):
	app.chip(Rect2(12,10,250,34),"Practice shift   /   Untimed",app.INK,15)
	app.button(Rect2(686,10,135,30),"F2  Skip tutorial",app.start_game)
	app.button(Rect2(826,10,78,30),"Pause",app.toggle_pause)

func draw_hint(app):
	var step=lesson(app.game)
	var fixture: Dictionary=app.game.map.by_id(step[2])
	var point: Vector2=app.world(fixture.point)+Vector2(158,0)
	app.draw_arc(point,15,0,TAU,28,app.AMBER,2.5,true)
	app.draw_arc(point,19,0,TAU,28,app.JADE,1.5,true)
	app.harbor.frame(app,Rect2(8,246,148,211),app.RECIPE_PAPER,app.WOOD,16)
	app.cap(Rect2(18,256,127,24),step[0],15)
	app.draw_wrapped(Vector2(18,293),step[1],126,app.INK,12,6)
	app.cap(Rect2(18,389,127,16),"Move / Use / Add",10,app.MUTED)
	for i in 2:
		var mode: String=app.router.modes[i]
		if mode=="agent": continue
		var keys: Array=app.action_keys(i)
		var move="WASD" if i==0 else "Stick" if mode=="gamepad" else "Arrows"
		app.cap(Rect2(18,406+i*18,127,19),"P%d  %s / %s / %s" % [i+1,move,keys[0],keys[1]],10,app.JADE)

func draw_complete(app):
	app.buttons.clear()
	app.veil()
	app.harbor.frame(app,Rect2(256,139,448,263),app.RECIPE_PAPER)
	app.kit.drink(app,"water",Vector2(480,199),91)
	app.cap(Rect2(284,251,392,41),"First order served!",27,app.INK,HORIZONTAL_ALIGNMENT_CENTER)
	app.cap(Rect2(284,297,392,25),"You're ready to plan your first real shift.",15,app.MUTED,HORIZONTAL_ALIGNMENT_CENTER)
	app.button(Rect2(293,345,151,35),"Back to setup",app.reset_game)
	app.button(Rect2(457,345,209,35),"Open the doors",app.start_game,app.MINT)
