extends RefCounted
## T22 held-cup panels (design/HELD-CUP-PANEL-SPEC.md v2.4, approved in sections 7.7 and 7.8).
## Run from ui_smoke.gd with the real main scene; staging uses engine inputs (main.gd capture helpers).

const Game=preload("res://scripts/game.gd")
## Entrypoints and state helpers for the guess panel. Public-order sizing is covered separately.
const GUESS_PATH=["cup_rim_set","cup_body_count","cup_grow_capacity","guess_cup_segments","held_cup_view","cup_visible_groups","cup_icon_rects","cup_draw_layers","cup_draw_legend","cup_draw_rim","draw_held_cup","draw_held_cups"]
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
	await check_catalog_layout()
	check_guess_knowledge()
	check_order_independence()
	check_ice()
	check_rim_and_overflow()
	await check_icons()
	await check_labels()
	await check_palette()
	await check_visibility()
	check_agent()
	await check_read_only()
	# v2.1 (spec section 7.0 scope: CP-18 / V1-A shadow fix and the 7.6 tests listed there).
	await check_inside_rect()
	check_capture_pixels()
	await check_rim_marks()
	await check_tutorial_and_overtime()
	check_scan_strength()
	# v2.4 (spec 7.8, [C-1216-CUPd/e], R1-B, R2-A, R3-A): 7.6 items 7-9.
	await check_rectangle_geometry()
	await check_bare_names()
	await check_vessel_by_state()
	# QA T22 review fixes (Finding 2 pixels, gaps a and d).
	check_rectangle_pixels()
	await check_recommend_pour()
	await check_legend_group_limit()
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
	check(v.kind=="glass" and v.header=="" and str(o.customerNumber)!="" and v.ice=="empty" and v.label=="" and v.outline=="glass","CP-06 rev. a glass just taken: header 'P1' only (no guest number), empty ice segment")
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
	check(bv.kind=="glass" and bv.outline=="rejected" and bv.flag==" back" and not bv.flag.contains(str(bo.customerNumber)) and bv.label=="Gin & Tonic" and bv.filled==2,"CP-13 rev. handed-back glass: red outline, 'back' with no guest number, contents and label kept")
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
	check(view(0).segments==2 and view(0).filled==2 and view(0).label=="" and view(0).rim.is_empty(),"CP-08 Standard measurement fills both segments before the exact name is available")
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
	var half=recommend_glass("gin")
	app.capture_add(1,"gin")
	check(view(0).segments==2 and view(0).filled==1 and view(0).groups==[{"id":"gin","count":1}],"CP-08 Pilot recommend partial fill: gin only in a 2-segment glass (the mock)")
	var first_band: Rect2=app.cup_segment_rect(Vector2.ZERO,0,view(0).segments)
	var second_band: Rect2=app.cup_segment_rect(Vector2.ZERO,1,view(0).segments)
	check(first_band.size==Vector2(50,23.5) and second_band.position.y==28 and second_band.end.y==first_band.position.y and first_band.end.y==75,"CP-04a two fitted portions split the 50×47 body into adjacent 23.5 px bands")
	# Guess: grow 6, then the formed recipe's count.
	var gs=iced_guess_glass()
	check(view(0).mode=="grow" and view(0).segments==6 and view(0).filled==0,"CP-08 H7-C guess: an iced glass grows into 6 slots")
	app.capture_add(1,"gin")
	check(view(0).mode=="grow" and view(0).filled==1,"CP-08 H7-C guess: gin only stays in grow mode")
	app.capture_add(1,"tonic")
	check(gs[0].held_by(1).recipe=="gin" and view(0).mode=="fit" and view(0).segments==2 and view(0).filled==2 and view(0).label=="Gin & Tonic","CP-08 H7-C guess: once gin and tonic form Gin & Tonic the glass fits 2 segments")
	# Shaker grows in both orderings.
	stage("cup-shaker")
	var guess_shaker=view(1)
	var rec=stage("diary",true,"recommend")
	rec.day=2; rec.menu=rec.unlocked_drinks()
	app.capture_step(2,rec.SHAKER_HOME,"interact")
	check(guess_shaker.mode=="grow" and guess_shaker.segments==6 and guess_shaker.filled==3 and view(1).kind=="shaker" and view(1).mode=="grow" and view(1).segments==6,"CP-08 the shaker always grows (6 slots) in guess and recommend")

func check_catalog_layout():
	var g=iced_guess_glass()[0]
	var glass=g.held_by(1)
	var shaker=g.shaker_item()
	shaker.holder=2
	var base=view(0).segments
	g.MENU.mojito.recipe.rum+=2
	glass.consumed={"rum":3,"gin":1,"tonic":1,"lime":1,"mint":1,"sugar":1}
	var v=view(0)
	var icons=app.cup_icon_rects(v)
	var band: Rect2=app.cup_segment_rect(v.rect.position,0,v.segments)
	check(base==6 and v.mode=="grow" and v.segments==8 and view(1).segments==8 and is_equal_approx(band.size.y,5.875),"CP-08 a recipe-only change makes both guess and shaker grow into eight 5.875 px slots")
	check(v.filled==8 and not v.layoutLimit and icons.size()==6 and icons[0].id=="rum" and icons[0].count==3,"CP-04a eight portions across six ingredients make six legend rows")
	glass.consumed={"rum":1,"gin":1,"tonic":1,"lime":1,"mint":1,"sugar":1,"vodka":1,"soda":1}
	v=view(0)
	icons=app.cup_icon_rects(v)
	var lane=Rect2(v.rect.position+Vector2(59,28),Vector2(33,60))
	var fits=icons.size()==8
	for i in range(icons.size()):
		fits=fits and lane.encloses(icons[i].rect) and icons[i].rect.size==Vector2(7,7)
		for j in range(i+1,icons.size()):
			fits=fits and not icons[i].rect.intersects(icons[j].rect)
	check(fits and not v.layoutLimit,"CP-04a eight distinct ingredients fit the legend at seven-pixel pitch")
	g.MENU.mojito.recipe.rum+=4
	v=view(0)
	await smoke.redraw()
	var notice=app.held_cup_primitives.any(func(p): return p.player==0 and p.kind=="text" and p.detail=="Layout limit")
	check(v.segments==12 and v.filled==8 and v.layoutLimit and notice and primitives_inside(0).is_empty(),"CP-04a a 12-slot recipe retains true counts and visibly refuses to squeeze the layers")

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
		if body.contains("find_order("): found.append(name+": find_order")
		for hit in order_field_reads(body): found.append(name+": "+hit)
	check(found.is_empty(),"CP-12 source scan: the guess path reads none of the forbidden order fields or helpers %s" % str(found))
	var baseline_queue=g.queue.duplicate()
	g.queue.clear()
	check(comparable(view(0))==gin,"CP-12 guess view is identical with the order absent")
	g.queue.assign(baseline_queue)
	var engine_source=FileAccess.get_file_as_string("res://scripts/game.gd")
	var exact=function_source(engine_source,"held_cup_exact_recipe")
	check(exact!="" and not exact.contains("find_order(") and not exact.contains("orderId") and order_field_reads(exact).is_empty(),"CP-12 exact held-cup recipe has no order read")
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
	check(view(0).segments==1 and view(0).filled==1 and view(0).overflow==1 and view(0).label=="","CP-09 Standard: measuring Gin & Tonic on a water order fills its one segment, overflows by one and does not name the unfinished glass")

# --- 10. icons (CP-10) ----------------------------------------------------------------------------

func check_icons():
	iced_guess_glass()
	var keys=["gin","soda","tonic","lime","mint","sugar"]
	for k in keys: app.capture_add(1,k)
	var v=view(0)
	var icons=app.cup_icon_rects(v)
	var disjoint=true
	for a in range(icons.size()):
		for b in range(a+1,icons.size()): disjoint=disjoint and not icons[a].rect.intersects(icons[b].rect)
	var inside=icons.all(func(i): return v.rect.encloses(i.rect) and i.rect.size==Vector2(10,10) and i.rect.position.y>=v.rect.position.y+28 and i.rect.end.y<=v.rect.position.y+88)
	check(v.mode=="grow" and icons.size()==6 and icons.map(func(i): return i.id)==keys and disjoint and inside,"CP-10 one 10x10 icon per group even with all six slots filled")
	await smoke.redraw()
	var swatches_match=icons.size()==keys.size()
	for icon in icons:
		var swatch=Rect2(Vector2(v.rect.position.x+59,icon.rect.position.y+2),Vector2(4,6))
		var colour=app.art.ingredient_colour(icon.id,app.MUTED)
		var chip=app.held_cup_primitives.any(func(p): return p.player==0 and p.kind=="swatch" and p.rect==swatch and p.colour==colour)
		swatches_match=swatches_match and chip and swatch.end.x<icon.rect.position.x
	check(swatches_match,"CP-10 every ingredient icon has an adjacent swatch in its segment colour")
	iced_guess_glass()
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
	check(view(0).kind=="glass" and view(0).header.ends_with(" shaken") and view(0).label=="Daiquiri","CP-11b a shaken rum/lime/sugar glass: 'Daiquiri' (bare name)")
	check(view(0).profile=="coupe","CP-04a exact Daiquiri uses the confirmed coupe shape")
	var built=recommend_glass("negroni")[0]
	var cup=built.held_by(1)
	cup.recipe="negroni"
	cup.prepStep=6
	cup.consumed={"gin":1,"campari":1,"vermouth":1}
	check(view(0).label=="" and view(0).profile=="rectangle","CP-11 legacy Negroni ID without orange cannot name the glass; v2.4 CP-21 it stays the rectangle")
	cup.consumed.cherry=1
	check(view(0).label=="","CP-11 wrong garnish cannot name the glass")
	cup.consumed.erase("cherry")
	# Engine staging: the last finishing portion (the orange) moves a recommend glass to prepStep 7.
	cup.consumed.orange=1; cup.prepStep=7
	check(view(0).label=="Negroni","CP-11b full exact Negroni including orange earns its bare name")
	cup.consumed.cherry=1
	check(view(0).label=="","CP-11 surplus garnish suppresses the exact name")
	cup.consumed.erase("cherry")
	var public_order=built.queue[0]
	public_order.drink="water"
	built.update_recipe(public_order)
	check(view(0).label=="Negroni" and view(0).segments==1,"CP-11 actual name is independent of the public order while v2 recommend capacity still fits that order")
	var rec=recommend_glass("daiquiri")[0]
	var rec_glass=rec.held_by(1)
	# prepStep 7: what the engine's pour gives a Daiquiri (no finishing stage; set_step 6 -> 7).
	rec_glass.recipe="daiquiri"; rec_glass.prepStep=7
	rec_glass.consumed=rec.MENU.daiquiri.recipe.duplicate()
	check(view(0).label=="","CP-11 Pilot recommend exact counts and old ID without shaker transfer are unnamed")
	rec_glass.heldCupShakePoured=true
	check(view(0).label=="Daiquiri","CP-11 Pilot recommend item-local shaker transfer evidence enables the exact name")
	stage("cup-standard-finished",false)
	check(view(0).label=="Gin & Tonic" and view(0).profile=="balloon","CP-11 the completed Standard engine steps produce the exact drink and profile")
	# Engine-legal partial Standard glass (QA T22 Finding 1 / gap b): two of three bench presses.
	var partial=standard_bench("gin",2)
	var partial_glass=partial[0].held_by(1)
	check(int(partial_glass.prepStep)==6 and String(partial_glass.recipe)=="gin" and not partial_glass.consumed.has("garnish") and view(0).label=="","CP-11 a Standard Gin & Tonic at prepStep 6 (two bench presses, engine inputs) is unnamed")
	await check_standard_water_steps()
	await check_footer_widths()

func check_footer_widths():
	var widths=[]
	var all_fit=true
	for pilot in [true,false]:
		var g=iced_guess_glass()[0] if pilot else stage("cup-standard",false)
		var glass=g.held_by(1)
		var foot_lane=Rect2(app.CUP_PANELS[0].position+Vector2(5,89),Vector2(86,13))
		for drink in g.MENU:
			var entry=g.MENU[drink]
			glass.consumed=entry.recipe.duplicate()
			glass.prepStep=7
			glass.shaken=entry.get("mixing","")=="shake"
			await smoke.redraw()
			var v=view(0)
			var shown=String(v.labelShown)
			var size: int=v.labelSize
			var width=app.harbor.bold.get_string_size(shown,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
			var ink=app.held_cup_primitives.filter(func(p): return p.player==0 and p.kind=="text" and p.detail==shown)
			widths.append("%s %.1f@%d" % [shown,width,size])
			all_fit=all_fit and v.recipe==drink and not shown.is_empty() and width<=86 and ink.size()==1 and foot_lane.encloses(ink[0].rect)
	print("T22 MENU FOOTER WIDTHS ",", ".join(widths))
	check(widths.size()==11 and all_fit,"CP-11 all eleven actual bold captions fit the 86 px footer and stay within its painted lane")

func cie_lab(colour: Color) -> Vector3:
	var rgb=colour.srgb_to_linear()
	var xyz=Vector3(
		0.4124564*rgb.r+0.3575761*rgb.g+0.1804375*rgb.b,
		0.2126729*rgb.r+0.7151522*rgb.g+0.0721750*rgb.b,
		0.0193339*rgb.r+0.1191920*rgb.g+0.9503041*rgb.b
	)/Vector3(0.95047,1.0,1.08883)
	var f=Vector3(cie_curve(xyz.x),cie_curve(xyz.y),cie_curve(xyz.z))
	return Vector3(116.0*f.y-16.0,500.0*(f.x-f.y),200.0*(f.y-f.z))

func cie_curve(t: float) -> float:
	return pow(t,1.0/3.0) if t>216.0/24389.0 else (24389.0/27.0*t+16.0)/116.0

func check_palette():
	var pigments: Dictionary=app.art.PIGMENTS
	var keys=pigments.keys()
	var well=cie_lab(Color("f5e5c1"))
	var min_pair=INF
	var min_well=INF
	var pairs=0
	for i in range(keys.size()):
		var a=cie_lab(pigments[keys[i]])
		min_well=minf(min_well,a.distance_to(well))
		for j in range(i+1,keys.size()):
			min_pair=minf(min_pair,a.distance_to(cie_lab(pigments[keys[j]])))
			pairs+=1
	var vodka_ice=cie_lab(pigments.vodka).distance_to(cie_lab(pigments.ice))
	var rum_whiskey=cie_lab(pigments.rum).distance_to(cie_lab(pigments.whiskey))
	check(keys.size()==20 and pairs==190 and min_pair>=18.0 and min_well>=15.0,"CP-19 190 CIE76 pairs and 20 well comparisons pass (min %.2f and %.2f)" % [min_pair,min_well])
	check(vodka_ice>=18.0 and rum_whiskey>=18.0,"CP-19 formerly near pairs vodka/ice %.2f and rum/whiskey %.2f pass" % [vodka_ice,rum_whiskey])
	var old_vodka_ice=cie_lab(Color("f5f5f0")).distance_to(cie_lab(Color("c4ecfa")))
	var old_rum_whiskey=cie_lab(Color("c2703a")).distance_to(cie_lab(Color("8a4b1a")))
	check(old_vodka_ice<18.0 and old_rum_whiskey<18.0,"CP-19 rejected old pigment pairs would fail the same metric (%.2f and %.2f)" % [old_vodka_ice,old_rum_whiskey])
	stage("cup-guess-formed")
	await smoke.redraw()
	var layers=app.held_cup_primitives.filter(func(p): return p.player==0 and p.kind=="band")
	var facets=app.held_cup_primitives.filter(func(p): return p.player==0 and p.kind=="facet")
	var ice_lane=Rect2(app.CUP_PANELS[0].position+Vector2(6,75),Vector2(50,10))
	check(layers.size()==2 and layers[0].detail=="gin" and layers[0].colour==pigments.gin and layers[1].detail=="tonic" and layers[1].colour==pigments.tonic,"CP-19 actual gin and tonic band draws use different approved pigment cores")
	check(facets.size()>=3 and facets.all(func(p): return ice_lane.encloses(p.rect)),"CP-19 facets paint in the ice lane at the bottom only")
	check_palette_pixels(pigments)
	iced_guess_glass(true,false)
	await smoke.redraw()
	var ghosts=app.held_cup_primitives.filter(func(p): return p.player==0 and (p.kind in ["band","facet","icon"] or (p.kind=="ice" and p.colour==pigments.ice)))
	check(ghosts.is_empty(),"CP-19 empty uniced glass paints no pigment, facet or ingredient icon")

func check_palette_pixels(pigments: Dictionary):
	var path="res://test-output/t22/cap-cup-guess-formed.png"
	if not FileAccess.file_exists(path):
		print("T22 PIGMENT PIXELS SKIPPED: freshly rendered cup-guess-formed capture missing")
		return
	var png=Image.load_from_file(ProjectSettings.globalize_path(path))
	var origin: Vector2=app.CUP_PANELS[0].position
	var drawn=pigments.gin==png.get_pixelv(Vector2i(origin+Vector2(31,65))) and pigments.tonic==png.get_pixelv(Vector2i(origin+Vector2(31,40)))
	var icons=app.cup_icon_rects(view(0))
	var chips=icons.size()==2
	for icon in icons:
		var centre=Vector2i(origin.x+61,icon.rect.get_center().y)
		chips=chips and pigments[icon.id]==png.get_pixelv(centre)
	check(drawn and chips,"CP-19 rendered PNG keeps the approved opaque center pigments in both bands and their matching chips")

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
	app.capture_add(1,"tonic")
	check(view(0).recipe=="gin","CP-17 read-only fixture includes a confirmed recipe")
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
	var style=app.cup_panel_style()
	var margins=[SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM].map(func(side): return style.get_expand_margin(side))
	check(style.shadow_size==0 and style.shadow_offset==Vector2.ZERO and margins==[0.0,0.0,0.0,0.0] and style.bg_color==app.harbor.TEAL and style.border_width_top==1 and style.anti_aliasing,"CP-18: Menu teal cover fits the panel without shadow or expansion")
	stage("cup-both")
	await smoke.redraw()
	for player in range(2):
		var paper=app.held_cup_primitives.any(func(p): return p.player==player and p.kind=="box" and p.colour==app.harbor.MILK)
		var badge=app.held_cup_primitives.any(func(p): return p.player==player and p.kind=="text" and p.detail=="P%d" % (player+1))
		check(paper and badge,"P%d held-cup card paints the Menu cream inset and player mark" % (player+1))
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
	var rim=Rect2(app.CUP_PANELS[0].position+Vector2(8,19),Vector2(31,9))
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
	for r in range(marks.size()): slots=slots and marks[r].rect==Rect2(o2+Vector2(8+r*11,19),Vector2(9,9))
	check(view(0).rim.size()==5 and marks.size()==3 and slots and plus.size()==1 and Rect2(o2+Vector2(42,18),Vector2(23,10)).encloses(plus[0].rect),"CP-20 five rim portions paint 3 marks and a separate muted +2 in the rim lane")
	# Body overflow: 8 soda -> red "+2" at the same implemented position.
	var f=iced_guess_glass()
	f[0].stock.soda=10
	for n in range(8): app.capture_add(1,"soda")
	await smoke.redraw()
	var over=app.held_cup_primitives.filter(func(p): return p.kind=="text" and p.detail=="+2")
	check(view(0).overflow==2 and over.size()==1 and over[0].colour==app.CORAL and Rect2(o2+Vector2(67,18),Vector2(25,10)).encloses(over[0].rect),"CP-20 body overflow +2 sits in its separate coral chip above the legend")
	var shaker_game=stage("cup-shaker")
	var shaker=shaker_game.held_by(2)
	shaker.consumed={"soda":8,"salt":1,"lime_slice":1,"orange":1,"cherry":1,"coffee_beans":1}
	await smoke.redraw()
	var origin: Vector2=app.CUP_PANELS[1].position
	var drawn=app.held_cup_primitives.filter(func(p): return p.player==1)
	var cap=drawn.filter(func(p): return p.kind=="cap")
	var garnish=drawn.filter(func(p): return p.kind=="icon" and p.detail in shaker_game.garnish_ingredients)
	var bands=drawn.filter(func(p): return p.kind=="band")
	var rim_count=drawn.filter(func(p): return p.kind=="text" and p.detail=="+3")
	var body_count=drawn.filter(func(p): return p.kind=="text" and p.detail=="+2")
	var rim_lane=Rect2(origin+Vector2(50,18),Vector2(16,10))
	var body_lane=Rect2(origin+Vector2(67,18),Vector2(25,10))
	var clear_marks=garnish.size()==2 and cap.size()==1
	if clear_marks:
		for i in range(garnish.size()):
			clear_marks=clear_marks and garnish[i].rect==Rect2(origin+Vector2(31+i*10,19),Vector2(9,9)) and not garnish[i].rect.intersects(cap[0].rect)
	var tapered=bands.size()==6
	for band in bands:
		var y=band.rect.position.y-origin.y
		var left=8.0 if y<=33.0 else lerpf(8.0,12.0,(y-33.0)/33.0) if y<=66.0 else lerpf(12.0,14.0,(y-66.0)/9.0)
		tapered=tapered and band.rect.position.x>=origin.x+left-0.05 and band.rect.end.x<=origin.x+62-left+0.05
	check(clear_marks and cap[0].rect==Rect2(origin+Vector2(9,18),Vector2(20,10)) and tapered,"CP-20 V3-A paints two garnish marks clear of its 20 px cap and six tapered liquid bands")
	check(rim_count.size()==1 and body_count.size()==1 and rim_lane.encloses(rim_count[0].rect) and body_lane.encloses(body_count[0].rect),"CP-20 V3-A paints separate +3 rim and +2 body counters in their own lanes")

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

# --- v2.4 item 7: CP-04b rectangle geometry (spec 7.8, [C-1216-CUPd/e], R2-A) --------------------

func standard_glass(drink: String,measure: bool):
	var g=stage("diary",false)
	var o=g.queue[0]
	o.drink=drink; g.update_recipe(o); o.prepStep=1
	app.capture_step(1,"glass","interact",{"recipe":drink}); app.capture_step(1,"ice","interact",{"recipe":drink})
	if measure: app.capture_step(1,"materials","interact",{"recipe":drink})
	return g

func vessel_primitives(player: int) -> Array:
	# What a player's panel paints in and around the vessel: not the frame, inset and well boxes
	# (54 px or wider), not the plate (y < 18) and not the legend lane (x >= 58, panel-local).
	var origin: Vector2=app.CUP_PANELS[player].position
	return app.held_cup_primitives.filter(func(p): return p.player==player and p.rect.size.x<54.0 and p.rect.position.x<origin.x+58.0 and p.rect.position.y>=origin.y+18.0)

func footer_primitives(player: int) -> Array:
	var origin: Vector2=app.CUP_PANELS[player].position
	return app.held_cup_primitives.filter(func(p): return p.player==player and p.rect.position.y>=origin.y+88.0)

func rectangle_issues(player: int,bottom: float,courtesy: bool) -> Array:
	# Spec 7.6 item 7, checked on the drawn primitives of the last frame (call after a redraw).
	var v=view(player)
	var origin: Vector2=app.CUP_PANELS[player].position
	var issues=[]
	if v.profile!="rectangle": issues.append("profile "+String(v.profile))
	# Straight vertical sides on every half-pixel row from the mouth to the bottom edge. "x 10-52" is
	# whole pixel columns (QA T22 Finding 2), so the outer pixel boundary is x 10 to x 53.
	var y=28.0
	while y<=bottom:
		var e: Vector2=app.art.vessel_edges(origin,String(v.profile),y)
		if absf(e.x-(origin.x+10.0))>0.5 or absf(e.y-(origin.x+53.0))>0.5:
			issues.append("edges %.1f-%.1f at y %.1f" % [e.x-origin.x,e.y-origin.x,y]); break
		y+=0.5
	var mine=vessel_primitives(player)
	var edge_colour=app.CORAL if v.outline=="rejected" else app.CUP_GLASS_EDGE
	var outlines=mine.filter(func(p): return p.kind=="polyline" and p.colour==edge_colour and p.rect.size.y>40.0)
	# The 1 px perimeter paints pixel columns 10 and 52 and rows 28 and bottom-1 (bounds x 10-53, y 28-bottom).
	var expected=Rect2(origin+Vector2(10.0,28.0),Vector2(43.0,bottom-28.0))
	if outlines.size()!=1 or not outlines[0].rect.is_equal_approx(expected):
		issues.append("outline "+(str(Rect2(outlines[0].rect.position-origin,outlines[0].rect.size)) if outlines.size()==1 else "count %d" % outlines.size()))
	for p in mine:
		var local=Rect2(p.rect.position-origin,p.rect.size)
		# Fill pixel columns 11-51 are the coordinate span x 11 to x 52.
		if p.kind in ["polygon","band","ice","facet"] and (local.position.x<11.0-0.001 or local.end.x>52.0+0.001):
			issues.append("%s %s fill x %.2f-%.2f" % [p.kind,p.detail,local.position.x,local.end.x])
		# Lines record their endpoints grown by half the 1 px width; the painted extent is the endpoints.
		if p.kind=="line" and local.position.y>=27.5 and (local.position.x+0.5<11.0-0.001 or local.end.x-0.5>52.0+0.001):
			issues.append("line x %.2f-%.2f at y %.1f" % [local.position.x+0.5,local.end.x-0.5,local.position.y+0.5])
		# Outline ink in pixel column 9 or less, or 53 or more.
		if p.kind=="polyline" and (local.position.x<10.0-0.001 or local.end.x>53.0+0.001):
			issues.append("outline ink x %.1f-%.1f" % [local.position.x,local.end.x])
		if local.end.y>86.0+0.001: issues.append("%s paints at y %.1f" % [p.kind,local.end.y])
	if courtesy and mine.any(func(p): return p.kind=="ice"): issues.append("ice band on a courtesy glass")
	return issues

func check_rectangle_geometry():
	var cases=[]
	standard_glass("gin",false)
	await smoke.redraw()
	cases.append(["Standard iced empty",rectangle_issues(0,85.0,false),view(0).ice=="filled"])
	standard_glass("gin",true)
	await smoke.redraw()
	var std_bands=vessel_primitives(0).filter(func(p): return p.kind=="band")
	var two_bands=std_bands.size()==2 and std_bands.all(func(p): return is_equal_approx(p.rect.size.y,23.5) and is_equal_approx(p.rect.position.x-app.CUP_PANELS[0].position.x,11.0) and is_equal_approx(p.rect.end.x-app.CUP_PANELS[0].position.x,52.0))
	cases.append(["Standard measured (2 of 2)",rectangle_issues(0,85.0,false),view(0).filled==2 and two_bands])
	recommend_glass("gin")
	await smoke.redraw()
	cases.append(["recommend iced empty",rectangle_issues(0,85.0,false),view(0).segments==2])
	app.capture_add(1,"gin")
	await smoke.redraw()
	cases.append(["recommend gin only",rectangle_issues(0,85.0,false),view(0).filled==1])
	iced_guess_glass()
	await smoke.redraw()
	var facets=vessel_primitives(0).filter(func(p): return p.kind=="facet")
	var cube_lane=Rect2(app.CUP_PANELS[0].position+Vector2(11.5,75),Vector2(40,10))
	cases.append(["guess iced empty",rectangle_issues(0,85.0,false),facets.size()==3 and facets.all(func(p): return cube_lane.encloses(p.rect))])
	app.capture_add(1,"gin")
	await smoke.redraw()
	cases.append(["guess gin only",rectangle_issues(0,85.0,false),view(0).mode=="grow"])
	iced_guess_glass(true,false)
	await smoke.redraw()
	cases.append(["guess prepStep 2",rectangle_issues(0,85.0,false),view(0).ice=="empty" and vessel_primitives(0).filter(func(p): return p.kind=="facet").is_empty()])
	stage("cup-table1-card")
	await smoke.redraw()
	cases.append(["spare courtesy",rectangle_issues(0,75.0,true),view(0).kind=="spare"])
	stage("cup-both")
	await smoke.redraw()
	var water=vessel_primitives(1).filter(func(p): return p.kind=="polygon" and p.colour==app.art.PIGMENTS.plain_water)
	var water_ok=water.size()==1 and water[0].rect.is_equal_approx(Rect2(app.CUP_PANELS[1].position+Vector2(11,28),Vector2(41,47)))
	cases.append(["filled courtesy",rectangle_issues(1,75.0,true),view(1).kind=="water" and water_ok])
	for c in cases:
		check(c[1].is_empty() and c[2],"v2.4 item 7 CP-04b %s: rectangle x 10-52, straight sides, fills in x 11-51, nothing at y 86-88 %s" % [c[0],str(c[1])])
	# Rejected forms, run through the same checker on real engine states.
	stage("cup-guess-formed")
	await smoke.redraw()
	var balloon=rectangle_issues(0,85.0,false)
	check(view(0).profile=="balloon" and balloon.any(func(t): return t.begins_with("edges")) and balloon.any(func(t): return t.contains("paints at y")),"v2.4 item 7 rejected: the checker refuses a tapered stemmed vessel (exact balloon) for its taper and its y 86-88 foot %s" % str(balloon.slice(0,3)))
	var negroni=iced_guess_glass()[0]
	var cup=negroni.held_by(1)
	cup.consumed=negroni.MENU.negroni.recipe.duplicate()
	await smoke.redraw()
	var rocks=rectangle_issues(0,85.0,false)
	var rocks85: Vector2=app.art.vessel_edges(Vector2.ZERO,"rocks",85.0)
	var rocks28: Vector2=app.art.vessel_edges(Vector2.ZERO,"rocks",28.0)
	check(view(0).profile=="rocks" and rocks.any(func(t): return t.begins_with("edges")) and rocks85==Vector2(12,50) and rocks28==Vector2(7,55),"v2.4 item 7 rejected: the v2.3 rocks extents (7-55 at y 28, 12-50 at y 85) fail the rectangle check")
	iced_guess_glass()
	await smoke.redraw()
	check(rectangle_issues(0,85.0,true).has("ice band on a courtesy glass"),"v2.4 item 7 rejected (R2-A): the checker would catch an ice band if a courtesy glass painted one")

# --- v2.4 item 8: CP-11b bare name -----------------------------------------------------------------

func check_bare_names():
	var report=[]
	var bare=true
	var failures=[]
	var whiskey={}
	for pilot in [true,false]:
		var g=iced_guess_glass()[0] if pilot else stage("cup-standard",false)
		var glass=g.held_by(1)
		var lane=Rect2(app.CUP_PANELS[0].position+Vector2(5,89),Vector2(86,13))
		for drink in g.MENU:
			var entry=g.MENU[drink]
			glass.consumed=entry.recipe.duplicate()
			glass.prepStep=7
			glass.shaken=entry.get("mixing","")=="shake"
			await smoke.redraw()
			var v=view(0)
			var name=String(entry.name)
			var w10: float=app.cup_text_width(name,10)
			var w9: float=app.cup_text_width(name,9)
			var size=10 if w10<=86.0 else 9
			var shown=name if (w10<=86.0 or w9<=86.0) else app.cup_ellipsize(name,86.0,9)
			var ink=footer_primitives(0).filter(func(p): return p.kind=="text")
			report.append("%s %.2f@10 %.2f@9 drawn@%d" % [name,w10,w9,int(v.labelSize)])
			var ok=v.recipe==drink and v.label==name and v.labelShown==shown and int(v.labelSize)==size
			ok=ok and not String(v.labelShown).begins_with("=") and not String(v.labelShown).contains("= ")
			ok=ok and (w9>86.0 or not String(v.labelShown).ends_with("…"))
			ok=ok and ink.size()==1 and ink[0].detail==shown and lane.encloses(ink[0].rect)
			if not ok: failures.append(name)
			bare=bare and ok
			if drink=="whiskey" and not pilot: whiskey={"px":int(v.labelSize),"shown":v.labelShown,"w10":w10}
	print("T22 BARE NAME WIDTHS ",", ".join(report))
	check(report.size()==11 and bare,"v2.4 item 8 CP-11b all 8 Pilot and 3 Standard footers are exactly MENU[id].name, fitted 10 px / 9 px / ellipsis on max(advance, ink), inside x 5-91 %s" % str(failures))
	check(not whiskey.is_empty() and whiskey.shown=="Whiskey Highball" and whiskey.px==9 and whiskey.w10>86.0,"v2.4 item 8 'Whiskey Highball' (%.2f px at 10) drops to 9 px with no ellipsis" % float(whiskey.get("w10",0.0)))
	# Rejected forms.
	var source=FileAccess.get_file_as_string("res://scripts/main.gd")
	var naming=function_source(source,"held_cup_view")+function_source(source,"fit_cup_label")
	check(not naming.contains("\"= \"") and not naming.contains("\"=\"") and not naming.contains("trim_prefix"),"v2.4 item 8 rejected: no '= ' prefix and no v2.3 prefix-drop path in held_cup_view or fit_cup_label")
	var long=app.fit_cup_label("Whiskey Highball Grande Reserve")
	var fits=app.fit_cup_label("Whiskey Highball")
	check(long.px==9 and String(long.text).ends_with("…") and app.cup_text_width(long.text,9)<=86.0 and fits.text=="Whiskey Highball" and fits.px==9,"v2.4 item 8 the ellipsis appears only for a name too wide at 9 px, never for one that fits at 9")
	var ng=iced_guess_glass()[0]
	var base=ng.held_by(1)
	base.recipe="negroni"; base.consumed={"gin":1,"campari":1,"vermouth":1}
	await smoke.redraw()
	check(view(0).label=="" and view(0).labelShown=="" and footer_primitives(0).is_empty(),"v2.4 item 8 rejected: the same Negroni contents without the orange paint no footer")
	stage("cup-handed-back")
	await smoke.redraw()
	var back=view(0)
	var back_ink=footer_primitives(0).filter(func(p): return p.kind=="text")
	check(back.outline=="rejected" and back.label=="Gin & Tonic" and back.labelShown=="Gin & Tonic" and back_ink.size()==1 and back_ink[0].detail=="Gin & Tonic","v2.4 item 8 a handed-back exact glass paints the same bare name")

# --- v2.4 item 9: CP-21 vessel by state (R1-B, R2-A, R3-A) ----------------------------------------

func check_vessel_by_state():
	# Distinguishing case: guess, iced glass with gin only, then tonic.
	iced_guess_glass()
	app.capture_add(1,"gin")
	await smoke.redraw()
	var half=view(0)
	check(half.profile=="rectangle" and half.recipe=="" and half.label=="" and half.mode=="grow" and half.filled==1 and footer_primitives(0).is_empty(),"v2.4 item 9 CP-21 guess gin only: rectangle, 1 of C filled, no footer")
	app.capture_add(1,"tonic")
	await smoke.redraw()
	var formed=view(0)
	check(formed.profile=="balloon" and formed.label=="Gin & Tonic" and footer_primitives(0).size()==2,"v2.4 item 9 CP-21 adding tonic: the balloon and the 'Gin & Tonic' footer appear together")
	# Empty glass at prepStep 2 (guess and Standard).
	iced_guess_glass(true,false)
	var empty_guess=view(0)
	var sg=stage("diary",false)
	var so=sg.queue[0]
	so.drink="gin"; sg.update_recipe(so); so.prepStep=1
	app.capture_step(1,"glass","interact",{"recipe":"gin"})
	var empty_std=view(0)
	check(empty_guess.profile=="rectangle" and empty_guess.ice=="empty" and empty_guess.mode=="grow" and empty_std.profile=="rectangle" and empty_std.ice=="empty" and empty_std.mode=="fit" and empty_std.segments==2 and empty_std.label=="","v2.4 item 9 CP-21 empty glass at prepStep 2: rectangle with an empty ice band (guess grows, Standard fits the order)")
	# Partial Standard (engine inputs): rectangle at prepStep 6 (two bench presses, no leaf yet) although
	# item.recipe says gin; the third press (prepStep 7) adds the leaf and gives the balloon and name.
	var bench=standard_bench("gin",2)
	var measured=bench[0].held_by(1)
	var step6=view(0)
	var step6_state=[int(measured.prepStep),String(measured.recipe)]
	standard_press(1)
	var finished=view(0)
	check(step6_state==[6,"gin"] and step6.profile=="rectangle" and step6.label=="" and step6.filled==2 and int(measured.prepStep)==7 and measured.consumed.get("garnish",0)==1 and finished.profile=="balloon" and finished.label=="Gin & Tonic","v2.4 item 9 CP-21 Standard Gin & Tonic: rectangle at prepStep 6 even though item.recipe says gin; balloon and name at prepStep 7")
	# Pilot recommend partial: the public order sets capacity, never the shape.
	var rec=recommend_glass("gin"); var rg=rec[0]; var ro=rec[1]
	app.capture_add(1,"gin")
	var rec_gin=view(0)
	ro.drink="mojito"; rg.update_recipe(ro)
	var rec_mojito=view(0)
	check(rec_gin.profile=="rectangle" and rec_gin.segments==2 and rec_gin.filled==1 and rec_gin.label=="" and rec_mojito.profile=="rectangle" and rec_mojito.label=="" and rec_mojito.segments==6,"v2.4 item 9 CP-21 recommend gin only: rectangle on a Gin & Tonic or a Mojito order; only the capacity follows the order (2 vs 6)")
	check(app.CUP_RECIPE_PROFILES.get("gin","")=="balloon" and app.CUP_RECIPE_PROFILES.get("mojito","")=="highball","v2.4 item 9 rejected: an order-derived shape would differ (balloon vs highball), so the rectangle checks above would catch it")
	# Pilot recommend exact Daiquiri is invariant to the order.
	# Gap f: staged through the engine's shaker pour, so prepStep and the pour flag are the engine's.
	var rd=recommend_shaken("daiquiri"); var rdg=rd[0]; var rdo=rd[1]
	var dq=rdg.held_by(1)
	var dq_a=view(0)
	rdo.drink="water"; rdg.update_recipe(rdo)
	var dq_b=view(0)
	check(int(dq.prepStep)==7 and dq_a.profile=="coupe" and dq_a.label=="Daiquiri" and dq_b.profile==dq_a.profile and dq_b.label==dq_a.label and dq_b.segments!=dq_a.segments,"v2.4 item 9 CP-21 recommend exact Daiquiri: coupe and 'Daiquiri' on either order (capacity 3 vs 1 follows the order)")
	# Standard exact glass is invariant to the order.
	var sf=stage("cup-standard-finished",false)
	var sf_glass=sf.held_by(1)
	var sf_a=view(0)
	var sf_order=sf.find_order(String(sf_glass.orderId))
	sf_order.drink="water"; sf.update_recipe(sf_order)
	var sf_b=view(0)
	check(sf_a.profile=="balloon" and sf_b.profile=="balloon" and sf_a.label==sf_b.label and sf_b.label=="Gin & Tonic","v2.4 item 9 CP-21 Standard exact Gin & Tonic: same balloon and name when only the order changes")
	# Guess: identical views (profile, label and capacity) when only the target changes.
	var guess_same=true
	for contents in [["gin"],["gin","tonic"],["soda","soda"]]:
		var gs=iced_guess_glass(); var go=gs[1]
		for k in contents: app.capture_add(1,k)
		go.targetDrink="mojito"; go.drink="mojito"; gs[0].update_recipe(go)
		var a=comparable(view(0))
		go.targetDrink="negroni"; go.drink="negroni"; gs[0].update_recipe(go)
		guess_same=guess_same and a==comparable(view(0))
	check(guess_same,"v2.4 item 9 CP-21 guess: gin only, exact Gin & Tonic and soda x2 give identical views (profile, label, capacity) for target Mojito and target Negroni")
	# Guess Negroni base without the orange (legacy item.recipe): rectangle with 3 fitted segments.
	var nb=iced_guess_glass()[0]
	var ncup=nb.held_by(1)
	ncup.recipe="negroni"; ncup.consumed={"gin":1,"campari":1,"vermouth":1}
	var no_orange=view(0)
	ncup.consumed.orange=1
	var exact_negroni=view(0)
	check(no_orange.profile=="rectangle" and no_orange.mode=="fit" and no_orange.segments==3 and no_orange.label=="" and exact_negroni.profile=="rocks" and exact_negroni.label=="Negroni","v2.4 item 9 CP-21 guess Negroni base: rectangle with 3 fitted segments and no footer; with the orange, rocks and 'Negroni'")
	# Overflow.
	var ov=iced_guess_glass()
	ov[0].stock.soda=10
	for n in range(8): app.capture_add(1,"soda")
	var over=view(0)
	check(over.profile=="rectangle" and over.filled==6 and over.overflow==2 and over.label=="","v2.4 item 9 CP-21 guess 8 body portions: rectangle, 6 full, +2, no footer")
	# Handed-back glasses: incomplete keeps the rectangle, complete keeps its confirmed vessel; both coral.
	var hp=stage("cup-handed-back-partial")
	await smoke.redraw()
	var partial=view(0)
	var coral_rect=rectangle_issues(0,85.0,false)
	check(bool(hp.held_by(1).get("rejected",false)) and partial.outline=="rejected" and partial.flag==" back" and partial.profile=="rectangle" and partial.filled==1 and partial.label=="" and footer_primitives(0).is_empty() and coral_rect.is_empty(),"v2.4 item 9 CP-21 incomplete handed-back glass: coral rectangle, contents kept, 'back', no footer %s" % str(coral_rect))
	stage("cup-handed-back")
	await smoke.redraw()
	var complete=view(0)
	var coral_outline=vessel_primitives(0).any(func(p): return p.kind=="polyline" and p.colour==app.CORAL and p.rect.size.y>40.0)
	check(complete.outline=="rejected" and complete.profile=="balloon" and complete.label=="Gin & Tonic" and coral_outline,"v2.4 item 9 CP-21 complete handed-back glass: coral balloon and the bare name")
	# Courtesy glasses (R2-A).
	stage("cup-table1-card")
	var spare=view(0)
	stage("cup-both")
	var water=view(1)
	check(spare.profile=="rectangle" and water.profile=="rectangle" and spare.ice=="none" and water.ice=="none" and spare.label=="" and water.label=="" and spare.segments==0 and water.segments==0,"v2.4 item 9 CP-21 (R2-A) spare and filled courtesy glasses: rectangle, no ice band, no segments, no footer")
	check(spare.profile!="highball" and water.profile!="highball","v2.4 item 9 rejected: no courtesy glass is drawn as a highball")
	# Shaker (R3-A).
	stage("cup-shaker")
	await smoke.redraw()
	var shaker=view(1)
	var origin: Vector2=app.CUP_PANELS[1].position
	var cap=app.held_cup_primitives.filter(func(p): return p.player==1 and p.kind=="cap")
	var top: Vector2=app.art.vessel_edges(origin,"shaker",28.0)
	check(shaker.profile=="shaker" and shaker.label=="" and cap.size()==1 and cap[0].rect==Rect2(origin+Vector2(9,18),Vector2(20,10)) and top==Vector2(origin.x+7,origin.x+55),"v2.4 item 9 CP-21 (R3-A) the shaker keeps its tapered profile (7-55 at y 28) and V3-A cap, no footer")
	check(shaker.profile!="rectangle" and not rectangle_issues(1,75.0,false).is_empty(),"v2.4 item 9 rejected: the shaker is not the rectangle")

# --- QA T22 review fixes: engine staging helpers -----------------------------------------------------

func standard_bench(drink: String,presses: int):
	# Standard, engine inputs: glass, ice, one Ingredients press, then `presses` workbench presses.
	var g=stage("diary",false)
	var o=g.queue[0]
	o.drink=drink; g.update_recipe(o); o.prepStep=1
	for target in ["glass","ice","materials"]: app.capture_step(1,target,"interact",{"recipe":drink})
	standard_press(presses)
	return [g,o]

func standard_press(presses: int):
	# Put the held glass on slot 1, press E there `presses` times, pick it up again (cup-standard-finished).
	app.capture_step(1,"slot-1","pickup")
	for i in range(presses): app.capture_step(1,"slot-1","interact")
	app.capture_step(1,"slot-1","pickup")

func recommend_shaken(drink: String):
	# Pilot recommend, engine inputs only: glass on the bench, fill and shake the shaker, pour, then
	# put the shaker home and pick the glass up. Returns [game, order, flag before the pour].
	var s=recommend_glass(drink); var g=s[0]; var o=s[1]
	var glass=g.held_by(1)
	app.capture_step(1,"slot-1","interact")
	app.capture_step(1,g.SHAKER_HOME,"interact")
	var shaker=g.shaker_item()
	var guard=0
	while int(o.prepStep)==3 and guard<8:
		app.capture_add(1,String(g.shaker_remaining(o,shaker).keys()[0])); guard+=1
	for i in range(g.SHAKES_REQUIRED): g.resolve([{"playerId":1,"action":"pass"}])
	var before=bool(glass.get("heldCupShakePoured",false))
	app.capture_step(1,"slot-1","interact")
	app.capture_step(1,g.SHAKER_HOME,"interact")
	app.capture_step(1,"slot-1","interact")
	return [g,o,before]

# --- Finding 1: Standard exact fact needs completed bench prep (spec 7.5a, CP-11b, CP-21) ------------

func check_standard_water_steps():
	var s=standard_bench("water",2); var g=s[0]; var o=s[1]
	var glass=g.held_by(1)
	await smoke.redraw()
	var v6=view(0)
	var state6=[int(glass.prepStep),glass.consumed.duplicate(),String(glass.recipe)]
	var issues6=rectangle_issues(0,85.0,false)
	var foot6=footer_primitives(0).is_empty()
	check(state6==[6,{"soda":1},"water"] and g.held_cup_exact_recipe(glass)=="" and v6.recipe=="" and v6.label=="" and v6.profile=="rectangle" and foot6 and issues6.is_empty(),"Finding 1 Standard Sparkling Water at prepStep 6 (two bench presses, engine inputs; counts already equal the recipe): no exact fact, no name, the rectangle %s" % str(issues6))
	# Rejected action at the same state: the engine refuses to serve it, and the panel still names nothing.
	if String(o.get("seatId",""))!="": app.capture_step(1,o.seatId,"interact")
	check(String(o.get("seatId",""))!="" and o.status=="preparing" and is_same(glass.holder,1) and int(glass.prepStep)==6 and view(0).label=="","Finding 1 rejected: serving the step-6 Sparkling Water is refused (order still preparing) and the glass stays unnamed")
	standard_press(1)
	await smoke.redraw()
	var v7=view(0)
	var ink=footer_primitives(0).filter(func(p): return p.kind=="text")
	check(int(glass.prepStep)==7 and g.held_cup_exact_recipe(glass)=="water" and v7.label=="Sparkling Water" and v7.profile=="highball" and ink.size()==1 and ink[0].detail=="Sparkling Water","Finding 1 distinguishing: the third bench press (prepStep 7) gives 'Sparkling Water' and the highball")

# --- Gap a: the engine's recommend pour sets heldCupShakePoured ------------------------------------------

func check_recommend_pour():
	var r=recommend_shaken("daiquiri"); var g=r[0]; var o=r[1]
	var glass=g.held_by(1)
	var v=view(0)
	check(not r[2] and glass.get("heldCupShakePoured",false)==true and int(glass.prepStep)==7 and int(o.prepStep)==7 and glass.consumed==g.MENU.daiquiri.recipe and v.label=="Daiquiri" and v.profile=="coupe","gap a: a real recommend shaker pour (engine inputs) sets heldCupShakePoured on the glass (absent before the pour) and the Daiquiri is named at the engine's prepStep 7")
	glass.erase("heldCupShakePoured")
	var unflagged=view(0)
	glass.heldCupShakePoured=true
	check(unflagged.label=="" and unflagged.profile=="rectangle" and view(0).label=="Daiquiri","gap a distinguishing: the same engine glass without the pour flag is unnamed, so the name depends on the engine's flag")
	# Pilot recommend with a finishing stage: Margarita is poured at prepStep 6 (salt still missing).
	var m=recommend_shaken("margarita"); var mg=m[0]; var mo=m[1]
	var mglass=mg.held_by(1)
	var at6=[int(mglass.prepStep),bool(mglass.get("heldCupShakePoured",false)),view(0).label,view(0).profile]
	var guard=0
	while int(mo.prepStep)==6 and guard<4:
		app.capture_add(1,String(mg.remaining_ingredients(mglass,mo,6).keys()[0])); guard+=1
	check(at6==[6,true,"","rectangle"] and int(mglass.prepStep)==7 and mglass.consumed==mg.MENU.margarita.recipe and view(0).label=="Margarita" and view(0).profile=="coupe","gap a recommend Margarita: unnamed rectangle after the pour (prepStep 6, salt missing); the engine's finishing step (prepStep 7) names it")

# --- Gap d: the 7 px legend icon limit (CP-04a, main.gd layoutLimit) ------------------------------------

func check_legend_group_limit():
	var g=iced_guess_glass()[0]
	var glass=g.held_by(1)
	g.MENU.mojito.recipe.rum+=3
	var eight={"rum":1,"gin":1,"tonic":1,"lime":1,"mint":1,"sugar":1,"vodka":1,"soda":1}
	glass.consumed=eight.duplicate()
	var under=view(0)
	var under_icons=app.cup_icon_rects(under)
	await smoke.redraw()
	var under_notice=app.held_cup_primitives.any(func(p): return p.player==0 and p.kind=="text" and p.detail=="Layout limit")
	check(under.segments==9 and app.cup_visible_groups(under).size()==8 and not under.layoutLimit and under_icons.size()==8 and not under_notice,"gap d: 8 visible legend groups in 9 slots (just under the 7 px icon limit) draw 8 icons and no 'Layout limit'")
	var nine=eight.duplicate(); nine.tequila=1
	glass.consumed=nine
	var over=view(0)
	await smoke.redraw()
	var notice=app.held_cup_primitives.any(func(p): return p.player==0 and p.kind=="text" and p.detail=="Layout limit")
	var icons=app.held_cup_primitives.filter(func(p): return p.player==0 and p.kind=="icon")
	check(over.segments==9 and over.segments<=app.CUP_BODY.size.y/4.0 and app.cup_visible_groups(over).size()==9 and over.layoutLimit and notice and app.cup_icon_rects(over).is_empty() and icons.is_empty() and primitives_inside(0).is_empty(),"gap d: 9 visible legend groups (more than 60/7) raise 'Layout limit' with no icons, while the 9 slots alone are within the segment limit")

# --- Finding 2: item 7 on capture pixels ---------------------------------------------------------------

func rectangle_pixel_issues(img: Image,origin: Vector2i,bottom: int,edge: Color) -> Array:
	# Spec 7.6 item 7 / CP-04b on rendered pixels (panel-local columns and rows), `bottom` = 85 or 75:
	# outline ink in columns 10 and 52 on every row 28..bottom-1 and across rows 28 and bottom-1;
	# no outline-coloured pixel in columns 6-9 or 53-56, or on row 27 or rows bottom..88 (so the
	# bottom corners leave the well's corner arcs at row 85 untouched);
	# the fill reaches columns 11 and 51 alike (no well gap on either side).
	var issues=[]
	var ink=edge.to_html(false)
	var well=app.CUP_WELL.to_html(false)
	var at=func(x: int,y: int) -> String: return img.get_pixel(origin.x+x,origin.y+y).to_html(false)
	var last=bottom-1
	for y in range(28,last+1):
		if at.call(10,y)!=ink or at.call(52,y)!=ink: issues.append("side row %d: x10=%s x52=%s" % [y,at.call(10,y),at.call(52,y)]); break
	for x in range(10,53):
		if at.call(x,28)!=ink or at.call(x,last)!=ink: issues.append("top/bottom col %d: y28=%s y%d=%s" % [x,at.call(x,28),last,at.call(x,last)]); break
	for y in range(26,89):
		for x in [6,7,8,9,53,54,55,56]:
			if at.call(x,y)==ink: issues.append("outline ink at x %d y %d" % [x,y])
	for y in [27]+range(bottom,89):
		for x in range(10,53):
			if at.call(x,y)==ink: issues.append("outline ink at row %d x %d" % [y,x]); break
	var rows=range(78,83) if bottom==85 else range(30,33)
	for y in rows:
		var l=at.call(11,y); var r=at.call(51,y)
		if l!=r or l==well or l==ink: issues.append("fill row %d: x11=%s x51=%s" % [y,l,r])
	return issues

func check_rectangle_pixels():
	var dir="res://test-output/t22/"
	var cases=[["cap-cup-recommend-half.png",0,85,app.CUP_GLASS_EDGE],["cap-cup-standard.png",0,85,app.CUP_GLASS_EDGE],["cap-cup-guess-half.png",0,85,app.CUP_GLASS_EDGE],["cap-cup-handed-back-partial.png",0,85,app.CORAL],["cap-cup-both.png",0,85,app.CUP_GLASS_EDGE],["cap-cup-both.png",1,75,app.CUP_GLASS_EDGE],["cap-cup-table1-card.png",0,75,app.CUP_GLASS_EDGE]]
	for c in cases:
		if not FileAccess.file_exists(dir+c[0]):
			print("T22 RECTANGLE PIXEL CHECK SKIPPED: %s missing (regenerate the cup captures)" % c[0])
			return
	var first: Image
	for c in cases:
		var img=Image.load_from_file(ProjectSettings.globalize_path(dir+c[0]))
		if first==null: first=img
		var origin=Vector2i(app.CUP_PANELS[c[1]].position)
		var issues=rectangle_pixel_issues(img,origin,c[2],c[3]) if img.get_size()==Vector2i(960,540) else ["size %s" % str(img.get_size())]
		check(issues.is_empty(),"Finding 2 item 7 pixels %s P%d: outline ink exactly in columns 10 and 52 (rows 28-%d), none at x <= 9 or x >= 53 or below, fill in columns 11-51 %s" % [c[0],c[1]+1,c[2]-1,str(issues.slice(0,4))])
	# Rejected: the v2.4 raster QA decoded (outline in column 9 / 51 and row 27), rebuilt by moving the
	# recommend-half vessel one pixel up and left. The same checker must refuse it.
	var old=first.duplicate()
	var o=Vector2i(app.CUP_PANELS[0].position)
	old.blit_rect(first,Rect2i(o+Vector2i(10,28),Vector2i(43,57)),o+Vector2i(9,27))
	var refused=rectangle_pixel_issues(old,o,85,app.CUP_GLASS_EDGE)
	check(refused.any(func(t): return t.begins_with("outline ink at x 9")) and refused.any(func(t): return t.begins_with("side row")),"Finding 2 item 7 rejected: an outline painted in column 9 (and 51) fails the pixel check %s" % str(refused.slice(0,3)))
