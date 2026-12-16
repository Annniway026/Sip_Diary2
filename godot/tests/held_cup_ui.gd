extends RefCounted
## T22 held-cup panels (design/HELD-CUP-PANEL-SPEC.md v2, decisions H1-A, H2, H3, H4, H5-A, H6-A, H7-C).
## Run from ui_smoke.gd with the real main scene; staging uses engine inputs (main.gd capture helpers).

const Game=preload("res://scripts/game.gd")
## Every function the guess-mode panel runs (CP-12 source scan), including the v2.1 drawing helpers.
const GUESS_PATH=["cup_rim_set","cup_body_count","cup_customer_number","guess_cup_segments","cup_label","fit_cup_label","held_cup_view","cup_segment_rect","cup_icon_rects","draw_cup_icon","draw_held_cups","draw_held_cup","cup_mark","cup_points_bounds","stylebox_bounds","cup_panel_style","cup_text","cup_ink_bounds","cup_rect","cup_line","cup_polyline"]
const ORDER_FIELDS=["drink","recipe","ingredients","targetDrink","targetRevealed","price","clues","matchQuality"]
var smoke
var app

func check(ok: bool,label: String): smoke.check(ok,"T22 "+label)

func run(tree) -> void:
	smoke=tree; app=tree.app
	app.comparison={}; app.comparison_error=false
	check_placement()
	await check_empty_hands()
	check_cup_kinds()
	check_segment_counts()
	check_guess_knowledge()
	check_order_independence()
	check_ice()
	check_rim_and_overflow()
	check_icons()
	check_labels()
	await check_visibility()
	check_agent()
	await check_read_only()
	# v2.1 (spec section 7.0 scope: CP-18 / V1-A shadow fix and the 7.6 tests listed there).
	await check_inside_rect()
	check_capture_pixels()
	await check_rim_marks()
	await check_tutorial_and_overtime()
	check_scan_strength()
	app.reset_game(); app.pilot=true; app.ordering="guess"

# --- staging -----------------------------------------------------------------------------

func stage(screen: String,pilot: bool=true,ordering: String="guess"):
	app.reset_game(); app.pilot=pilot; app.ordering=ordering
	app.prepare_capture(screen)
	app.diary=false
	return app.game

func iced_guess_glass(take_glass: bool=true,ice: bool=true):
	# Guess ordering: greet (staging), take the order with E, then an (iced) glass in P1's hands.
	var g=stage("diary")
	var o=g.queue[0]
	g.resolve([{"playerId":1,"action":"interact"}])
	if take_glass: app.capture_step(1,"glass","interact")
	if ice: app.capture_step(1,"ice","pickup")
	return [g,o]

func recommend_glass(drink: String):
	# Pilot recommend: the conversation is public, the order's drink is set by staging (as captures do).
	var g=stage("diary",true,"recommend")
	g.day=7; g.menu=g.unlocked_drinks()
	var o=g.queue[0]
	o.drink=drink; g.update_recipe(o); o.prepStep=1
	app.capture_step(1,"glass","interact"); app.capture_step(1,"ice","pickup")
	return [g,o]

func view(i: int=0) -> Dictionary: return app.held_cup_view(i)

func comparable(v: Dictionary) -> String:
	return JSON.stringify(v)

# --- 1. placement (CP-01, CP-03) -------------------------------------------------------------

func check_placement():
	check(app.CUP_PANELS[0]==Rect2(4,108,96,103) and app.CUP_PANELS[1]==Rect2(860,108,96,103),"CP-03 H1-A rects: P1 Rect2(4,108,96,103), P2 Rect2(860,108,96,103)")
	var g=stage("tables")
	var others=[["guest bar",Rect2(16,80,928,27)],["controls line",Rect2(16,46,460,17)],["agent status",Rect2(16,66,460,12)],["POS",Rect2(112,144,520,274)],["recipe book",Rect2(103,76,754,398)],["book tooltip",Rect2(805,45,143,24)],["hint bars",Rect2(0,494,960,46)],["header",Rect2(0,0,960,44)]]
	for m in app.guest_feedback(): others.append(["guest marker",m.rect])
	var cards=0
	for t in g.seats:
		for i in range(2):
			others.append(["card %s P%d" % [t.id,i+1],app.dialogue_rect(i,{"seatId":t.id})]); cards+=1
	var clear=true
	var hits=[]
	for panel in app.CUP_PANELS:
		for other in others:
			if panel.intersects(other[1]): clear=false; hits.append(other[0])
	check(cards==18 and clear,"CP-03 no panel intersects the guest bar, 18 dialogue cards, POS, book, tooltip, hint bars or header %s" % str(hits))
	check(app.CUP_PANELS[0].end.x<170 and app.CUP_PANELS[1].position.x>790,"CP-03 both panels lie in the side margins, outside the room (x 170-790)")
	# Distinguishing: the rejected v1 strip under the header would overlap the controls line.
	check(Rect2(16,46,228,31).intersects(Rect2(16,46,460,17)),"CP-03 refused alternative (H1-B strip) would cover the controls line")

# --- 2. hands empty: nothing drawn (CP-01, CP-05) ---------------------------------------------

func check_empty_hands():
	var s=iced_guess_glass(false,false); var g=s[0]
	await smoke.redraw()
	check(view(0).is_empty() and view(1).is_empty() and app.held_cup_drawn.is_empty(),"CP-01 empty hands: no panel on either side")
	app.capture_step(1,"glass","interact")
	await smoke.redraw()
	check(app.held_cup_drawn.size()==1 and app.held_cup_drawn[0].player==0 and app.held_cup_drawn[0].rect==app.CUP_PANELS[0],"CP-01 P1 picks up a glass: only the left panel is drawn")
	app.capture_step(1,"ice","pickup")
	app.capture_step(1,"slot-3","interact")
	await smoke.redraw()
	check(g.held_by(1).is_empty() and app.held_cup_drawn.is_empty() and view(0).is_empty(),"CP-05 the glass put on slot 3: the left panel disappears (no workbench fallback)")
	app.capture_step(2,"slot-3","interact")
	await smoke.redraw()
	check(app.held_cup_drawn.size()==1 and app.held_cup_drawn[0].player==1 and app.held_cup_drawn[0].rect==app.CUP_PANELS[1] and view(0).is_empty(),"CP-01 P2 takes the same glass: it shows on the right, never the left")

# --- 3/4. cup kinds and headers (CP-02, CP-06, CP-13) ------------------------------------------

func check_cup_kinds():
	var s=iced_guess_glass(true,false); var g=s[0]; var o=s[1]
	var v=view(0)
	check(v.kind=="glass" and v.header=="#%02d" % o.customerNumber and v.ice=="empty" and v.label=="" and v.outline=="glass","CP-06 a glass just taken: 'P1 #NN', empty ice segment")
	var spare=stage("cup-table1-card")
	check(view(0).kind=="spare" and view(0).header=="Spare glass" and view(0).ice=="none" and view(0).segments==0,"CP-06 spare water glass: 'Spare glass', no ice, no segments")
	var both=stage("cup-both")
	check(view(1).kind=="water" and view(1).header=="Water" and view(1).mode=="water" and view(1).ice=="none" and view(1).label=="","CP-06 filled water glass: 'Water', whole body water, no ice or label")
	var sh=stage("cup-shaker")
	check(view(1).kind=="shaker" and view(1).header=="Shaker 3/8" and view(1).ice=="none" and view(1).mode=="grow" and view(1).label=="","CP-06 P2 shaker after 3 shakes: 'Shaker 3/8', no ice, grow, no label")
	for i in range(5): sh.resolve([{"playerId":2,"action":"pass"}])
	check(view(1).header=="Shaker shaken","CP-06 a fully shaken shaker: 'Shaker shaken'")
	var back=stage("cup-handed-back")
	var bo=back.queue[0]
	var bv=view(0)
	check(bv.kind=="glass" and bv.outline=="rejected" and bv.flag==" back #%02d" % bo.customerNumber and bv.label=="= Gin & Tonic" and bv.filled==2,"CP-13 handed-back glass: red outline, 'back #NN', contents and label kept")
	check(not bv.header.contains("try") and not JSON.stringify(bv).contains("Sparkling"),"CP-13 refused: no suggested guest and no target name")
	# Dirty cup: not a cup (H6-A).
	var d=iced_guess_glass(); var dg=d[0]
	var cup=dg.held_by(1)
	cup.dirty=true
	check(view(0).is_empty(),"CP-02 H6-A a dirty cup gets no panel")
	cup.dirty=false
	check(not view(0).is_empty(),"CP-02 distinguishing: the same item, not dirty, has a panel")

# --- 5. segment count per mode (CP-08) ---------------------------------------------------------

func check_segment_counts():
	# Standard: gin order 2, empty to full in one measuring press; water order 1.
	var g=stage("diary",false)
	var o=g.queue[0]
	o.drink="gin"; g.update_recipe(o); o.prepStep=1
	app.capture_step(1,"glass","interact",{"recipe":"gin"}); app.capture_step(1,"ice","interact",{"recipe":"gin"})
	check(view(0).mode=="fit" and view(0).segments==2 and view(0).filled==0 and view(0).ice=="filled","CP-08 Standard Gin & Tonic order: 2 empty segments before measuring")
	app.capture_step(1,"materials","interact",{"recipe":"gin"})
	check(view(0).segments==2 and view(0).filled==2 and view(0).label=="= Gin & Tonic" and view(0).rim.is_empty(),"CP-08 Standard: one press fills both segments and labels Gin & Tonic")
	var w=stage("diary",false)
	var wo=w.queue[0]
	wo.drink="water"; w.update_recipe(wo); wo.prepStep=1
	app.capture_step(1,"glass","interact",{"recipe":"water"}); app.capture_step(1,"ice","interact",{"recipe":"water"})
	check(view(0).segments==1,"CP-08 Standard Sparkling Water order: 1 segment")
	# Pilot recommend: every drink matches the spec table.
	var table={"water":1,"gin":2,"daiquiri":3,"margarita":3,"negroni":3,"espresso-martini":4,"old-fashioned":4,"mojito":6}
	var all_ok=true
	for drink in table:
		var r=recommend_glass(drink)
		all_ok=all_ok and app.cup_body_count(drink)==table[drink] and view(0).segments==table[drink] and view(0).mode=="fit"
	check(all_ok,"CP-08 Pilot recommend body counts match the table (1,2,3,3,3,4,4,6)")
	var maxc=0
	for drink in table: maxc=maxi(maxc,app.cup_body_count(drink))
	check(app.CUP_GROW_SLOTS==maxc,"CP-08 the grow constant C equals the largest catalog body count (6)")
	var half=recommend_glass("gin")
	app.capture_add(1,"gin")
	check(view(0).segments==2 and view(0).filled==1 and view(0).groups==[{"id":"gin","count":1}],"CP-08 Pilot recommend partial fill: gin only in a 2-segment glass (the mock)")
	# Guess: grow 6, then the formed recipe's count.
	var gs=iced_guess_glass()
	check(view(0).mode=="grow" and view(0).segments==6 and view(0).filled==0,"CP-08 H7-C guess: an iced glass grows into 6 slots")
	app.capture_add(1,"gin")
	check(view(0).mode=="grow" and view(0).filled==1,"CP-08 H7-C guess: gin only stays in grow mode")
	app.capture_add(1,"tonic")
	check(gs[0].held_by(1).recipe=="gin" and view(0).mode=="fit" and view(0).segments==2 and view(0).filled==2 and view(0).label=="= Gin & Tonic","CP-08 H7-C guess: once gin and tonic form Gin & Tonic the glass fits 2 segments")
	# Shaker grows in both orderings.
	stage("cup-shaker")
	var guess_shaker=view(1)
	var rec=stage("diary",true,"recommend")
	rec.day=2; rec.menu=rec.unlocked_drinks()
	app.capture_step(2,rec.SHAKER_HOME,"interact")
	check(guess_shaker.mode=="grow" and guess_shaker.segments==6 and guess_shaker.filled==3 and view(1).kind=="shaker" and view(1).mode=="grow" and view(1).segments==6,"CP-08 the shaker always grows (6 slots) in guess and recommend")

# --- 6. no target-derived count in guess mode (CP-08, CP-12) -------------------------------------

func check_guess_knowledge():
	var s=iced_guess_glass(); var g=s[0]; var o=s[1]
	o.targetDrink="mojito"; o.drink="mojito"; g.update_recipe(o)
	var mojito=comparable(view(0))
	var item=g.held_by(1)
	var leak_mojito=app.public_cup_segments(item)
	o.targetDrink="gin"; o.drink="gin"; g.update_recipe(o)
	var gin=comparable(view(0))
	var leak_gin=app.public_cup_segments(item)
	check(mojito==gin,"CP-12 guess: the same iced glass gives an identical view for target Mojito and target Gin & Tonic")
	check(leak_mojito==6 and leak_gin==2,"CP-12 distinguishing: an order-derived count would differ (6 vs 2), so the test would catch a leak")
	o.ingredients={"rum":5}; o.price=99; o.recipe="Something"; o.matchQuality="exact"; o.clues=[]
	check(comparable(view(0))==gin,"CP-12 guess: changing the order's ingredients, price, recipe, clues and match changes nothing")
	# Source scan of every function the guess path runs.
	var source=FileAccess.get_file_as_string("res://scripts/main.gd")
	var guess_path=GUESS_PATH
	var forbidden=["targetDrink","targetRevealed",".ingredients",".price","clues","matchQuality","remaining_ingredients","shaker_remaining","stage_ingredients","shaker_candidate","identify(","clue_fits","records",".drink","order.recipe"]
	var found=[]
	for name in guess_path:
		var body=function_source(source,name)
		if body=="": found.append(name+": missing"); continue
		for word in forbidden:
			if body.contains(word): found.append(name+": "+word)
		if name!="cup_customer_number" and body.contains("find_order("): found.append(name+": find_order")
		for hit in order_field_reads(body): found.append(name+": "+hit)
	check(found.is_empty(),"CP-12 source scan: the guess path reads none of the forbidden order fields or helpers %s" % str(found))
	check(function_source(source,"held_cup_view").contains("guess_cup_segments(item) if game.guessing() else public_cup_segments(item)"),"CP-12 the order's drink is read only through public_cup_segments, outside guess mode")
	check(function_source(source,"public_cup_segments").contains(".drink"),"CP-12 distinguishing: the scan does find .drink in the public (non-guess) helper")

func function_source(source: String,name: String) -> String:
	var start=source.find("\nfunc "+name+"(")
	if start<0: return ""
	var finish=source.find("\nfunc ",start+1)
	return source.substr(start,(finish if finish>=0 else source.length())-start)

# --- 7. layer fill and add-order independence (CP-07) -------------------------------------------

func group_colours(v: Dictionary) -> Array:
	var colours=v.groups.map(func(g): return g.id)
	colours.sort()
	return colours

func check_order_independence():
	var results={}
	for mode in ["guess","recommend"]:
		for first in ["gin","tonic"]:
			var g
			if mode=="guess": g=iced_guess_glass()[0]
			else: g=recommend_glass("gin")[0]
			app.capture_add(1,first); app.capture_add(1,"tonic" if first=="gin" else "gin")
			results[mode+first]=[view(0),String(g.held_by(1).recipe)]
	for mode in ["guess","recommend"]:
		var a=results[mode+"gin"]; var b=results[mode+"tonic"]
		check(a[0].segments==b[0].segments and a[0].filled==b[0].filled and a[0].label==b[0].label and group_colours(a[0])==group_colours(b[0]) and a[1]==b[1] and a[1]=="gin","CP-07 %s: gin-then-tonic and tonic-then-gin give the same segments, fill, label, colours and engine recipe" % mode)
		check(a[0].groups[0].id=="gin" and b[0].groups[0].id=="tonic","CP-07 %s: only the stacking order follows the add order" % mode)
	var v=results["guessgin"][0]
	check(not JSON.stringify(v).contains("order") and not v.has("numbers"),"CP-07 refused: no numbering or order marks in the view")
	var src=FileAccess.get_file_as_string("res://scripts/main.gd")
	var draw=function_source(src,"draw_held_cup")
	check(not draw.contains("str(index") and not draw.contains("%d\" % index") and not draw.contains("anim"),"CP-07/CP-17 the drawing numbers no segment and uses no animation clock")

# --- 8. ice ----------------------------------------------------------------------------------

func check_ice():
	var s=iced_guess_glass(true,false)
	check(view(0).ice=="empty","CP-07 ice segment empty at prepStep 2")
	app.capture_step(1,"ice","pickup")
	check(view(0).ice=="filled","CP-07 ice segment filled from prepStep 3")
	stage("cup-both")
	stage("cup-shaker")
	check(view(1).ice=="none","CP-07 no ice segment on the shaker")
	stage("cup-both")
	check(view(1).ice=="none" and view(1).kind=="water","CP-07 no ice segment on a water glass")

# --- 9. rim and overflow (CP-09) ------------------------------------------------------------------

func check_rim_and_overflow():
	var r=recommend_glass("negroni"); var g=r[0]
	var cup=g.held_by(1)
	# The finished Negroni's counts, as the engine records them after the build and finishing steps.
	cup.consumed={"gin":1,"campari":1,"vermouth":1,"orange":1}
	check(view(0).segments==3 and view(0).filled==3 and view(0).rim==["orange"] and view(0).overflow==0,"CP-09 Negroni: 3 full segments and orange on the rim, never a body segment")
	var s=iced_guess_glass()
	s[0].stock.soda=10  # staging drafts 3 of each; this case needs 8 portions
	for n in range(8): app.capture_add(1,"soda")
	check(view(0).mode=="grow" and view(0).filled==6 and view(0).overflow==2 and view(0).groups==[{"id":"soda","count":8}],"CP-09 guess: 8 body portions -> 6 full slots and +2")
	var w=stage("diary",false)
	var wo=w.queue[0]
	wo.drink="water"; w.update_recipe(wo); wo.prepStep=1
	for target in ["glass","ice","materials"]: app.capture_step(1,target,"interact",{"recipe":"gin"})
	check(view(0).segments==1 and view(0).filled==1 and view(0).overflow==1 and view(0).label=="= Gin & Tonic","CP-09 Standard: Gin & Tonic measured for a water order -> 1 segment full and +1")

# --- 10. icons (CP-10) ----------------------------------------------------------------------------

func check_icons():
	var s=iced_guess_glass()
	for k in ["gin","soda","tonic"]: app.capture_add(1,k)
	var v=view(0)
	var icons=app.cup_icon_rects(v)
	var disjoint=true
	for a in range(icons.size()):
		for b in range(a+1,icons.size()): disjoint=disjoint and not icons[a].rect.intersects(icons[b].rect)
	var inside=icons.all(func(i): return v.rect.encloses(i.rect) and i.rect.size==Vector2(9,9))
	check(v.mode=="grow" and icons.size()==3 and icons.map(func(i): return i.id)==["gin","soda","tonic"] and disjoint and inside,"CP-10 one 9x9 icon per group; 9 px groups tile without overlapping")
	var f=iced_guess_glass()
	app.capture_add(1,"mint"); app.capture_add(1,"mint")
	var mv=view(0)
	check(mv.groups==[{"id":"mint","count":2}] and app.cup_icon_rects(mv).size()==1 and app.cup_icon_rects(mv)[0].count==2,"CP-10 a 2-portion group has one icon and a x2 count")

# --- 11. label (CP-11) ----------------------------------------------------------------------------

func check_labels():
	var g=stage("diary")
	g.day=2; g.menu=g.unlocked_drinks()
	var o=g.queue[0]
	g.resolve([{"playerId":1,"action":"interact"}])
	app.capture_step(1,"glass","interact"); app.capture_step(1,"ice","pickup")
	for k in ["rum","lime","sugar"]: app.capture_add(1,k)
	check(g.held_by(1).consumed.size()==3 and view(0).label=="","CP-11 refused: an unshaken rum/lime/sugar glass has no label")
	# Shaken Daiquiri: the same contents through the shaker, poured into the glass.
	var s=stage("diary")
	s.day=2; s.menu=s.unlocked_drinks()
	s.resolve([{"playerId":1,"action":"interact"}])
	app.capture_step(1,"glass","interact"); app.capture_step(1,"ice","pickup"); app.capture_step(1,"slot-1","interact")
	app.capture_step(1,s.SHAKER_HOME,"interact")
	for k in ["rum","lime","sugar"]: app.capture_add(1,k)
	check(view(0).kind=="shaker" and view(0).label=="","CP-11 no label on the shaker")
	for i in range(s.SHAKES_REQUIRED): s.resolve([{"playerId":1,"action":"pass"}])
	app.capture_step(1,"slot-1","interact"); app.capture_step(1,s.SHAKER_HOME,"interact"); app.capture_step(1,"slot-1","interact")
	check(view(0).kind=="glass" and view(0).header.ends_with(" shaken") and view(0).label=="= Daiquiri","CP-11 a shaken rum/lime/sugar glass: '= Daiquiri'")
	var widths=[]
	var all_fit=true
	for pilot in [true,false]:
		var probe=Game.new(7,pilot,1)
		for d in probe.MENU:
			var label="= "+String(probe.MENU[d].name)
			var w=app.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
			var shown=app.fit_cup_label(label)
			var shown_w=app.font.get_string_size(shown,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
			all_fit=all_fit and shown_w<=app.CUP_LABEL_WIDTH and (shown==label if w<=app.CUP_LABEL_WIDTH else not shown.begins_with("= "))
			widths.append("%s %d" % [label,roundi(w)])
	print("T22 LABEL WIDTHS ",", ".join(widths))
	check(all_fit,"CP-11 every catalog label fits 88 px (drop '= ', then truncate) "+", ".join(widths))
	var em=app.fit_cup_label("= Espresso Martini")
	check(app.font.get_string_size(em,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x<=88 and em.contains("Espresso"),"CP-11 '= Espresso Martini' fits: "+em)

# --- 12. visibility (CP-14) -----------------------------------------------------------------------

func check_visibility():
	stage("cup-standard",false)
	await smoke.redraw()
	check(app.held_cup_drawn.size()==1 and not app.game.pilot,"CP-14 Standard service: the panel is drawn")
	stage("cup-recommend-half",true,"recommend")
	await smoke.redraw()
	check(app.held_cup_drawn.size()==1,"CP-14 Pilot service: the panel is drawn")
	app.diary=true
	await smoke.redraw()
	check(app.held_cup_drawn.is_empty(),"CP-14 Diary open: no panel")
	app.diary=false
	app.turn_recipe_page(0)
	await smoke.redraw()
	check(app.recipe_book_page>=0 and app.held_cup_drawn.size()==1,"CP-14 H5-A recipe book open: the panel is still drawn")
	var src=FileAccess.get_file_as_string("res://scripts/main.gd")
	var draw=function_source(src,"_draw")
	var book=draw.find("draw_recipe_book()")
	var cups=draw.find("draw_held_cups()")
	var pause=draw.find("if paused or not focused")
	check(book>=0 and cups>book and pause>cups,"CP-14 draw order: book dim layer, then panels (H5-A), then the pause overlay on top")
	app.close_recipe_book()
	stage("planning")
	await smoke.redraw()
	check(app.game.phase=="planning" and app.held_cup_drawn.is_empty(),"CP-14 planning: no panel")
	stage("cup-guess-formed")
	app.game.settle()
	await smoke.redraw()
	check(app.game.phase in ["settlement","result"] and app.held_cup_drawn.is_empty(),"CP-14 settlement: no panel even if a glass was still held")

# --- 13. agent (CP-16) ----------------------------------------------------------------------------

func check_agent():
	stage("cup-shaker")
	var modes=app.router.modes.duplicate()
	app.router.modes=[modes[0],"agent"]
	check(view(1).kind=="shaker" and view(1).header=="Shaker 3/8","CP-16 an Agent P2 carrying the shaker gets the same right panel")
	app.router.modes=modes

# --- 14. read-only (CP-17) ------------------------------------------------------------------------

func check_read_only():
	var g=stage("cup-both")
	var before=JSON.stringify([g.items,g.stock,g.cash,g.orders,g.ledger,g.players.map(func(p): return [p.position,p.get("count",0)])])
	var records=g.records.size()
	var seconds=g.seconds
	await smoke.redraw()
	var buttons=app.buttons.size()
	for i in range(100): app.held_cup_view(0); app.held_cup_view(1)
	for i in range(3): await smoke.redraw()
	check(JSON.stringify([g.items,g.stock,g.cash,g.orders,g.ledger,g.players.map(func(p): return [p.position,p.get("count",0)])])==before and g.records.size()==records and g.seconds==seconds,"CP-17 100 view builds and redraws leave items, stock, cash, orders, ledger and records unchanged")
	check(app.buttons.size()==buttons,"CP-17 the panels add no buttons")
	var motion=[comparable(view(0)),comparable(view(1))]
	app.reduced_motion=not app.reduced_motion
	check([comparable(view(0)),comparable(view(1))]==motion,"CP-17 identical views with Reduced motion on and off")
	app.reduced_motion=not app.reduced_motion

# --- v2.1 item 9: stronger CP-12 scan (order variables, any accessor) ---------------------------

func order_field_reads(body: String) -> Array:
	# Any read of an order field through .field, .get("field" or ["field"] on a variable other than
	# `item` (the held item, whose recipe and consumed are allowed). MENU entries ("](.recipe") never match.
	var hits=[]
	var pattern=RegEx.new()
	pattern.compile("([A-Za-z_][A-Za-z_0-9]*)\\s*(?:\\.get\\(\\s*\"|\\[\\s*\"|\\.)(" + "|".join(ORDER_FIELDS) + ")\\b")
	for m in pattern.search_all(body):
		var variable=m.get_string(1)
		if variable in ["item","view","game","self","IngredientArt"]: continue
		hits.append(m.get_string(0))
	return hits

func check_scan_strength():
	var flagged=['order.get("drink","")','o["recipe"]','order.get("ingredients",{})','o.get("targetDrink")','found["drink"]','order.drink','o.recipe']
	var all_flagged=flagged.all(func(line): return not order_field_reads("\t"+line+"\n").is_empty())
	check(all_flagged,"v2.1 item 9 the CP-12 scan rejects get(\"drink\", [\"drink\"], get(\"recipe\", [\"recipe\"], get(\"ingredients\", [\"ingredients\"], get(\"targetDrink\" and dotted reads on order variables")
	var allowed=['item.get("recipe","")','item.recipe','item["recipe"]','game.MENU[formed].recipe','game.MENU[drink].recipe[k]']
	check(allowed.all(func(line): return order_field_reads("\t"+line+"\n").is_empty()),"v2.1 item 9 the scan still allows item.recipe and catalog MENU[...].recipe")
	var source=FileAccess.get_file_as_string("res://scripts/main.gd")
	check(not order_field_reads(function_source(source,"public_cup_segments")).is_empty(),"v2.1 item 9 distinguishing: the strengthened scan flags the public (non-guess) helper's order.drink")

# --- v2.1 item 1: every primitive inside the panel rect, including StyleBox expansion (CP-18) ----

func primitives_inside(player: int) -> Array:
	var outside=[]
	var rect: Rect2=app.CUP_PANELS[player]
	for p in app.held_cup_primitives:
		if p.player==player and not rect.encloses(p.rect): outside.append("%s %s %s" % [p.kind,p.detail,str(p.rect)])
	return outside

func check_inside_rect():
	var cases=[["cup-recommend-half",true,"recommend",0],["cup-standard",false,"guess",0],["cup-guess-half",true,"guess",0],["cup-guess-formed",true,"guess",0],["cup-shaker",true,"guess",1],["cup-both",true,"guess",1],["cup-handed-back",true,"guess",0],["cup-table1-card",true,"guess",0]]
	var bad=[]
	var counted=0
	for c in cases:
		stage(c[0],c[1],c[2])
		await smoke.redraw()
		var mine=app.held_cup_primitives.filter(func(p): return p.player==c[3])
		counted+=mine.size()
		for o in primitives_inside(c[3]): bad.append(c[0]+": "+o)
	# Overflow and extra rim marks too (8 soda; 5 rim portions).
	var s=iced_guess_glass()
	s[0].stock.soda=10
	for n in range(8): app.capture_add(1,"soda")
	for k in ["salt","lime_slice","orange","cherry","coffee_beans"]: app.capture_add(1,k)
	await smoke.redraw()
	for o in primitives_inside(0): bad.append("overflow+rim: "+o)
	var texts=app.held_cup_primitives.filter(func(p): return p.kind=="text").map(func(p): return "%s %s" % [p.detail,str(p.rect)])
	print("T22 INK BOUNDS (last frame) ",", ".join(texts))
	check(counted>100 and bad.is_empty(),"v2.1 item 1 CP-18 every recorded primitive (%d) lies inside its panel rect %s" % [counted,str(bad.slice(0,4))])
	var panels=app.held_cup_primitives.filter(func(p): return p.kind=="panel")
	check(panels.size()==1 and panels[0].rect==app.CUP_PANELS[0],"v2.1 item 1 the panel box (with any StyleBox expansion) is exactly Rect2(4,108,96,103)")
	var style=app.cup_panel_style(app.MINT)
	var margins=[SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM].map(func(side): return style.get_expand_margin(side))
	check(style.shadow_size==0 and style.shadow_offset==Vector2.ZERO and margins==[0.0,0.0,0.0,0.0] and style.bg_color==app.PANEL and style.border_color==app.MINT and style.border_width_top==1 and style.corner_radius_top_left==4 and style.anti_aliasing,"v2.1 item 1 V1-A style: PANEL fill, 1 px player-colour border, radius 4, anti-aliasing, shadow_size 0, no offset or expand margins")
	# Distinguishing: the v2 style (the shared shadowed panel) would paint outside the rect.
	var shadowed=app.art.panel_style(app.PANEL,app.MINT,4)
	check(not app.CUP_PANELS[0].encloses(app.stylebox_bounds(shadowed,app.CUP_PANELS[0])),"v2.1 item 1 distinguishing: restoring the 2 px shadow puts the panel's paint outside its rect")
	# No other panel changes: the shared rounded panel (POS, Diary, cards, notices) keeps its shadow.
	var source=FileAccess.get_file_as_string("res://scripts/main.gd")
	var shared=app.art.panel_style(app.PANEL,app.RAISED)
	check(shared.shadow_size==2 and shared.shadow_offset==Vector2(0,2) and function_source(source,"panel").contains("art.rounded(self,rect,PANEL,edge)"),"v2.1 item 1 other panels keep their shadow: panel() still uses art.rounded, whose style has shadow_size 2")

# --- v2.1 item 2: pixel check at the Table 1 card (CP-18), on fresh captures ----------------------

func check_capture_pixels():
	# The captures need a rendering window, so they are made outside this headless run (see the
	# handoff). If they are missing the check is reported as skipped, never as passed.
	var with_glass="res://test-output/t22/cap-cup-table1-card.png"
	var empty="res://test-output/t22/cap-cup-table1-empty.png"
	if not FileAccess.file_exists(with_glass) or not FileAccess.file_exists(empty):
		print("T22 PIXEL CHECK SKIPPED: captures missing (run the cup-table1-card and cup-table1-empty capture screens)")
		return
	var a=Image.load_from_file(ProjectSettings.globalize_path(with_glass))
	var b=Image.load_from_file(ProjectSettings.globalize_path(empty))
	check(a.get_size()==Vector2i(960,540) and b.get_size()==Vector2i(960,540),"v2.1 item 2 both captures are 960x540")
	# Spec 7.0 item 2 compares row y 213 at x 70-100 with x 200-230. x 70-72 is the card's own
	# anti-aliased rounded corner (5d7b77, 6ba998, 72bea8 with or without the panel), so the flat-border
	# comparison starts at x 73, and x 70-100 is compared with the empty-handed frame instead.
	var border=true
	for i in range(3,31): border=border and a.get_pixel(70+i,213)==a.get_pixel(200+i,213)
	var corner=true
	for x in range(70,101): corner=corner and a.get_pixel(x,213)==b.get_pixel(x,213)
	check(border and corner,"v2.1 item 2 the Table 1 card's top border row y 213: x 73-100 equals x 203-230, and x 70-100 equals the empty-handed frame (no shadow tint)")
	var rows=true
	for y in [211,212]:
		for x in range(2,103): rows=rows and a.get_pixel(x,y)==b.get_pixel(x,y)
	var cols=true
	for x in [2,3]:
		for y in range(106,214): cols=cols and a.get_pixel(x,y)==b.get_pixel(x,y)
	check(rows and cols,"v2.1 item 2 rows y 211-212 (x 2-102) and columns x 2-3 (y 106-213) equal the empty-handed frame")
	var inside_differs=false
	for x in range(4,100): inside_differs=inside_differs or a.get_pixel(x,150)!=b.get_pixel(x,150)
	check(inside_differs,"v2.1 item 2 distinguishing: inside the panel rect the two frames do differ (the panel is drawn)")
	print("T22 PIXEL CHECK y213 x80=",a.get_pixel(80,213).to_html(false)," x200=",a.get_pixel(200,213).to_html(false))

# --- v2.1 item 7 (v2 positions only): Standard leaf, 5 rim portions, overflow mark ----------------

func check_rim_marks():
	# Standard Gin & Tonic built through engine inputs, then the finishing step's counts as the engine
	# records them (game.gd index 6 adds MENU.gin.recipe.garnish), as check_rim_and_overflow does for Negroni.
	var g=stage("diary",false)
	var o=g.queue[0]
	o.drink="gin"; g.update_recipe(o); o.prepStep=1
	for target in ["glass","ice","materials"]: app.capture_step(1,target,"interact",{"recipe":"gin"})
	var held=g.held_by(1)
	held.consumed["garnish"]=1
	await smoke.redraw()
	var rim=Rect2(app.CUP_PANELS[0].position+app.CUP_RIM.position,app.CUP_RIM.size)
	var leaves=app.held_cup_primitives.filter(func(p): return p.kind=="leaf" and p.detail=="garnish")
	var bottles=app.held_cup_primitives.filter(func(p): return p.kind=="icon" and p.detail=="garnish")
	check(int(held.get("consumed",{}).get("garnish",0))==1 and view(0).rim==["garnish"] and view(0).filled==2,"v2.1 item 7 Standard finished Gin & Tonic: garnish is a rim portion, not a segment")
	check(leaves.size()==1 and rim.grow(1).encloses(leaves[0].rect) and bottles.is_empty(),"v2.1 item 7 the Standard garnish is the leaf on the rim, not the default grey bottle icon")
	check(not IngredientArt_has("garnish"),"v2.1 item 7 distinguishing: 'garnish' has no shelf icon, so the default bottle would be drawn without the leaf rule")
	# Five rim portions (Pilot garnish set) -> three marks and a muted "+2" at the implemented position.
	var s=iced_guess_glass()
	for k in ["salt","lime_slice","orange","cherry","coffee_beans"]: app.capture_add(1,k)
	await smoke.redraw()
	var o2=app.CUP_PANELS[0].position
	var marks=app.held_cup_primitives.filter(func(p): return p.kind=="icon" and p.detail in s[0].garnish_ingredients)
	var plus=app.held_cup_primitives.filter(func(p): return p.kind=="text" and p.detail=="+2")
	var slots=true
	for r in range(marks.size()): slots=slots and marks[r].rect.get_center()==o2+app.CUP_RIM.position+Vector2(r*10+4,4)
	check(view(0).rim.size()==5 and marks.size()==3 and slots and plus.size()==1 and plus[0].colour==app.MUTED and plus[0].at==Vector2(o2.x+42,o2.y+21),"v2.1 item 7 five rim portions: 3 rim marks and a muted '+2' drawn at panel (42,21) (v2 position, unchanged)")
	# Body overflow: 8 soda -> red "+2" at the same implemented position.
	var f=iced_guess_glass()
	f[0].stock.soda=10
	for n in range(8): app.capture_add(1,"soda")
	await smoke.redraw()
	var over=app.held_cup_primitives.filter(func(p): return p.kind=="text" and p.detail=="+2")
	check(view(0).overflow==2 and over.size()==1 and over[0].colour==app.RED and over[0].at==Vector2(o2.x+42,o2.y+21),"v2.1 item 7 body overflow: a red '+2' at panel x 42, baseline y 21 (implemented position, unchanged)")

func IngredientArt_has(key: String) -> bool:
	return preload("res://scripts/ingredient_art.gd").SPECS.has(key)

# --- v2.1 item 8: tutorial and overtime (CP-14) ---------------------------------------------------

func check_tutorial_and_overtime():
	app.reset_game(); app.pilot=true; app.ordering="guess"
	app.start_game()
	var g=app.game
	check(g.phase=="tutorial","v2.1 item 8 fixture: a Pilot game starts in the tutorial")
	# Even with an item somehow in P1's hands, the tutorial draws no panel (game.active() is false).
	g.items.append({"id":"probe-glass","kind":"courtesy","holder":1,"orderId":"","prepStep":2,"consumed":{},"recipe":""})
	check(not app.held_cup_view(0).is_empty(),"v2.1 item 8 distinguishing: the view itself exists for the held item")
	await smoke.redraw()
	check(app.held_cup_drawn.is_empty(),"v2.1 item 8 no panel is drawn during the Pilot tutorial")
	g.items.pop_back()
	# Overtime: P1 holds an order glass when the shift closes (patience raised so the guest stays past 120 s).
	var s=iced_guess_glass()
	g=s[0]
	s[1].patienceBudget=1000
	g.advance(maxf(0.0,120.5-g.seconds))
	await smoke.redraw()
	check(g.phase=="overtime" and view(0).kind=="glass" and app.held_cup_drawn.size()==1,"v2.1 item 8 a panel is drawn in overtime while a cup is held")
