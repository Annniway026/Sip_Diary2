extends RefCounted
## Shared visual language for the service key guide and each bartender's status.
const CREAM=Color("fff5dc")
const INK=Color("153a41")
const GOLD=Color("ffd977")
const TEAM=[Color("117066"),Color("ad423c")]
const TINT=[Color("99f5d8"),Color("ffbba6")]
var expanded=true
var shown=[{},{}] # what each player's bar last drew, for the UI tests

func toggle():
	expanded=not expanded

func guide(app):
	var bar=Rect2(10,225,145,27)
	if expanded:
		app.harbor.frame(app,Rect2(9,224,147,145),CREAM,Color("dfa969"),15)
	app.harbor.keycap(app,bar,Color("166e66") if bar.has_point(app.get_global_mouse_position()) else INK)
	app.harbor.glint(app,Vector2(25,238),4,GOLD)
	app.cap(Rect2(36,225,88,27),"Controls",13,CREAM,HORIZONTAL_ALIGNMENT_CENTER)
	app.cap(Rect2(123,225,24,27),"−" if expanded else "+",15,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	app.buttons.append({"rect":bar,"label":"Controls","action":toggle})
	if not expanded: return
	var pad=app.router.modes[1]=="gamepad"
	var names=app.legacy.CONTROL_NAMES if app.standard() else ["Add","Shake" if app.old_mode() else "Mix"]
	var rows=[["Move","WASD","Stick" if pad else "Arrows"],["Use","E","A" if pad else "Enter"],[names[0],"R","X" if pad else "R Shift"],[names[1],"Q","B" if pad else "/"]]
	for i in 2:
		var auto=app.router.modes[i]=="agent"
		app.chip(Rect2(61+44*i,256,41,16),"Auto" if auto else "P%d"%(i+1),TEAM[i],10)
		for j in rows.size():
			var y=274+16*j
			if i==0: app.cap(Rect2(19,y,42,15),rows[j][0],10,INK)
			app.cap(Rect2(60+44*i,y,43,15),"–" if auto else rows[j][i+1],10,TEAM[i],HORIZONTAL_ALIGNMENT_CENTER)
	var diary_button=Rect2(21,340,123,21)
	app.harbor.keycap(app,diary_button,TEAM[0] if diary_button.has_point(app.get_global_mouse_position()) else INK)
	app.toy(10,Vector2(40,350),20)
	app.cap(Rect2(53,340,80,21),"J   Diary",11,CREAM,HORIZONTAL_ALIGNMENT_CENTER)
	app.buttons.append({"rect":diary_button,"label":"J   Diary","action":func():app.diary=true; app.diary_page=0})

func context(app,i:int,here:String,hint:String):
	var game=app.game
	var player=game.players[i]
	var item=game.held_by(i+1)
	var keys=app.action_keys(i)
	var shake_key="Q" if i==0 else "B" if app.router.modes[i]=="gamepad" else "/"
	var r=Rect2(10+i*475,495,465,41)
	var at=r.position
	var focus=game.map.nearby(player.position,game.map.stations).get("id","")
	var shaker=item.get("kind","")=="shaker"
	var title=here.trim_prefix("P%d"%(i+1)).trim_prefix(" / ")
	var target=""
	if player.cabinetOpen: target=game.map.cabinet_cell(player.cabinetCell).ingredient
	else:
		var cell=game.map.shelf_at(player.position)
		if not cell.is_empty(): target=cell.ingredient
	var mix=shaker and not item.consumed.is_empty()
	var selected=game.map.nearby(player.position,game.map.slots)
	var tap=not game.practice_shift and game.map.nearby_pos(player.position)
	var cabinet=player.cabinetOpen or game.map.cabinet_reach(player.position)
	var show_meter=mix and not cabinet and not tap and focus!="sink" and target=="" and (not app.old_mode() or app.legacy.shaker_filled(game,item))
	if shaker:
		if not cabinet and target=="":
			title="Shaker"
			if item.consumed.is_empty() and not app.old_mode() and not tap:
				hint=app.fit_hint([keys[1]+"   Add an ingredient at the cabinet or prep table",keys[1]+"   Add an ingredient"],app.ordered_clues(i))
		if show_meter:
			title=keys[0]+("   Pour into an iced glass" if app.old_mode() else "   Pour into a glass") if item.shaken else shake_key+"   Shake"
			var parts=[]
			for k in item.consumed: parts.append("%s ×%d"%[game.ingredient_name(k),item.consumed[k]])
			hint="    ·    ".join(parts)
			if not app.old_mode(): hint=app.fit_hint([hint],app.ordered_clues(i))
	elif not item.is_empty() and not cabinet and target=="":
		title="Dirty glass" if item.get("dirty",false) else "Water" if item.get("recipe","")=="tap-water" else "Iced glass" if item.get("prepStep",0)>=3 else "Glass"
		if item.get("recipe","") in game.MENU: title=game.MENU[item.recipe].name
		elif not item.get("consumed",{}).is_empty() and item.get("recipe","")!="tap-water": title="Mixing glass"
		if not app.old_mode() and game.needs_lift(item): title=shake_key+"   Lift to mix"
	elif not app.standard() and not cabinet and not tap and target=="":
		title="Ready"
		var order=app.conversation_for_player(i)
		if not order.is_empty():
			title="Guest"
			hint="Read the guest’s request and choose a reply."
		elif focus=="work" and not selected.is_empty():
			title="Counter   "+selected.label
			hint="Place a glass or shaker here."
			for obj in game.items:
				if is_same(obj.holder,selected.id):
					hint=keys[0]+"   Pick up "+("the shaker" if obj.get("kind","")=="shaker" else "the glass")
		elif not app.old_mode() and app.ordered_clues(i)!="": pass
		elif focus=="glass": hint=keys[0]+"   Take a glass"
		elif focus=="ice": hint="Bring a glass here to add ice."
		elif focus=="sink": hint="Bring a glass or shaker here to empty it."
		else: hint="Walk to a guest to take an order."
	if not cabinet and not item.is_empty() and focus=="sink":
		title="Sink   /   "+title
		show_meter=false
		if shaker and item.consumed.is_empty(): hint="The shaker is empty."
	if tap and not player.cabinetOpen: title="Cash register"
	if item.get("rejected",false) and not cabinet and not tap and focus!="sink":
		title="Handed back"
		hint=app.fit_hint([keys[0]+"   Serve another guest, or empty it at the sink.","Serve another guest"],app.ordered_clues(i))
	if app.standard(): title=app.legacy.standard_title(app,i,title,item,tap)
	if title.is_empty(): title="Ready"
	if i==1 and not app.standard() and not player.cabinetOpen and not show_meter:
		hint=hint.replace("(E)","("+keys[0]+")").replace("(R)","("+keys[1]+")").replace(" Q "," "+shake_key+" ").replace(" E "," "+keys[0]+" ")
	if i==1 and not app.old_mode(): hint=hint.replace("(Q)","("+shake_key+")")
	shown[i]={"title":title,"hint":hint}
	var feedback=""
	for f in app.flash:
		if f.player==i+1: feedback=f.text
	var state=app.gestures.players[i]
	if not app.reduced_motion and app.anim-state.age<0.84 and state.action in app.gestures.POUR:
		feedback={"poured":"Poured","discarded":"Emptied","water_discarded":"Emptied","shaker_emptied":"Emptied","washed":"Clean"}[state.action]
	app.harbor.box(app,r,INK,CREAM,17,1,3)
	app.harbor.box(app,Rect2(at+Vector2(4,4),Vector2(79,33)),TEAM[i],Color.TRANSPARENT,14,0)
	app.cap(Rect2(at+Vector2(7,4),Vector2(36,33)),"P%d"%(i+1),15,CREAM,HORIZONTAL_ALIGNMENT_CENTER)
	var icon=at+Vector2(64,20)
	app.draw_circle(icon,15,CREAM,true,-1,true)
	if target!="": app.kit.ingredient(app,target,icon,25)
	elif shaker: app.toy(2,icon,29)
	elif item.get("recipe","") in app.kit.DRINKS: app.kit.drink(app,item.recipe,icon,26)
	elif not item.is_empty(): app.toy(0,icon,29)
	else: app.kit.fit(app,app.lounge.CAST,app.lounge.DOLLS[i],icon,25,29)
	app.cap(Rect2(at+Vector2(93,2),Vector2(236 if show_meter else 245 if feedback!="" else 357,18)),title,12,TINT[i])
	if show_meter:
		var start=at+Vector2(335,7)
		for j in game.SHAKES_REQUIRED:
			var c=TINT[0] if item.shaken else GOLD
			app.harbor.box(app,Rect2(start+Vector2(10*j,0),Vector2(8,7)),c if j<item.progress else Color("4e7472"),Color.TRANSPARENT,3,0)
		app.cap(Rect2(at+Vector2(415,2),Vector2(40,18)),"%d/%d"%[item.progress,game.SHAKES_REQUIRED],11,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	elif feedback!="":
		app.cap(Rect2(at+Vector2(336,2),Vector2(116,18)),feedback,10,GOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	if app.font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x<=359:
		app.text(at+Vector2(93,33),hint,CREAM,10)
	else: app.draw_wrapped(at+Vector2(93,25),hint,360,CREAM,9,2)
# Magnifies the same live cabinet cells used for keyboard and controller selection.
func cabinet(app):
	var game=app.game
	if not (game.players[0].cabinetOpen or game.players[1].cabinetOpen): return
	var card=Rect2(166,217,298,55)
	for view in app.floating_dialogues():
		if card.grow(8).intersects(view.rect): return
	app.harbor.frame(app,card,CREAM,Color("ddab6c"),11)
	for cell in game.map.cabinet_cells():
		var slot=Rect2(172+cell.col*48,221+cell.row*24,45,22)
		var qty=game.stock.get(cell.ingredient,0)
		var active=[]
		for i in 2:
			var p=game.players[i]
			if p.cabinetOpen and game.map.cabinet_cell(p.cabinetCell).ingredient==cell.ingredient:
				active.append(i)
		var fill=Color("f2dfb7") if active.is_empty() else TEAM[active[0]]
		app.harbor.box(app,slot,fill,Color("d9b37b") if active.is_empty() else INK,8,1)
		if active.size()==2:
			app.harbor.box(app,slot.grow(-2),Color.TRANSPARENT,TINT[1],7,2)
		app.kit.ingredient(app,cell.ingredient,slot.position+Vector2(13,11),21)
		var col=INK if qty>0 else TEAM[1]
		if not active.is_empty(): col=CREAM if qty>0 else GOLD
		app.cap(Rect2(slot.position+Vector2(24,0),Vector2(18,22)),str(qty),11,col,HORIZONTAL_ALIGNMENT_CENTER)
