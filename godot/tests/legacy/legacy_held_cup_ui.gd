extends "res://tests/held_cup_ui.gd"
## Held-cup panel checks for the two earlier modes. Only the checks that involve them are repeated here,
## in full, so the comparison between modes stays visible.

func run(tree) -> void:
	smoke=tree; app=tree.app
	app.comparison={}; app.comparison_error=false
	check_cup_kinds()
	check_segment_counts()
	check_guess_knowledge()
	check_order_independence()
	check_ice()
	check_rim_and_overflow()
	await check_labels()
	await check_visibility()
	await check_inside_rect()
	await check_rim_marks()
	await check_rectangle_geometry()
	await check_bare_names()
	await check_vessel_by_state()
	check_rectangle_pixels()
	await check_recommend_pour()
	app.reset_game(); app.pilot=true; app.ordering="recommend"

func staged(screen: String,pilot: bool,ordering: String="guess"):
	app.reset_game(); app.pilot=pilot; app.ordering=ordering
	app.prepare_capture(screen)
	app.diary=false
	return app.game

func recommend_glass(drink: String):
	# Pilot recommend: the conversation is public, the order's drink is set by staging (as captures do).
	var g=staged("diary",true,"recommend")
	g.day=7; g.menu=g.unlocked_drinks()
	var o=g.queue[0]
	o.drink=drink; g.update_recipe(o); o.prepStep=1
	app.capture_step(1,"glass","interact"); app.capture_step(1,"ice","pickup")
	return [g,o]

func courtesy(id: int,filled: bool):
	# Pilot recommend keeps the separate courtesy glass (UG-20): R at Glasses, then E at Water.
	var g=staged("diary",true,"recommend")
	app.capture_step(id,"glass","pickup")
	if filled: app.capture_step(id,"tap","interact")
	return g

func standard_glass(drink: String,measure: bool):
	var g=staged("diary",false)
	var o=g.queue[0]
	o.drink=drink; g.update_recipe(o); o.prepStep=1
	app.capture_step(1,"glass","interact",{"recipe":drink}); app.capture_step(1,"ice","interact",{"recipe":drink})
	if measure: app.capture_step(1,"materials","interact",{"recipe":drink})
	return g

func standard_bench(drink: String,presses: int):
	# Standard, engine inputs: glass, ice, one Ingredients press, then `presses` workbench presses.
	var g=staged("diary",false)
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

func IngredientArt_has(key: String) -> bool:
	return preload("res://scripts/ingredient_art.gd").SPECS.has(key)

func check_cup_kinds():
	var s=iced_guess_glass(true,false); var g=s[0]; var o=s[1]
	var v=view(0)
	check(v.kind=="glass" and v.header=="" and str(o.customerNumber)!="" and v.ice=="empty" and v.label=="" and v.outline=="glass","CP-06 rev. a glass just taken: header 'P1' only (no guest number), empty ice segment")
	stage("cup-table1-card")
	check(view(0).kind=="glass" and view(0).header=="" and view(0).ice=="empty","UG-16 a glass taken before any order is the common empty glass, never 'Spare glass'")
	courtesy(1,false)
	check(view(0).kind=="spare" and view(0).header=="Spare glass" and view(0).ice=="none" and view(0).segments==0,"CP-06 spare water glass: 'Spare glass', no ice, no segments")
	var both=stage("cup-both")
	check(view(1).kind=="water" and view(1).header=="Water" and view(1).mode=="water" and view(1).ice=="empty" and view(1).label=="","UG-16 a water glass: 'Water', whole body water, empty ice band, no label")
	app.capture_step(2,"ice","pickup")
	check(view(1).kind=="water" and view(1).ice=="filled","UG-16 iced tap water fills the ice band")
	app.capture_step(2,"ing-lime","pickup")
	check(view(1).kind=="glass" and view(1).header=="" and view(1).groups.size()==2 and view(1).filled==2,"UG-16 refused: water with lime is shown as a mix, not as 'Water'")
	courtesy(2,true)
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

func check_segment_counts():
	# Standard: gin order 2, empty to full in one measuring press; water order 1.
	var g=staged("diary",false)
	var o=g.queue[0]
	o.drink="gin"; g.update_recipe(o); o.prepStep=1
	app.capture_step(1,"glass","interact",{"recipe":"gin"}); app.capture_step(1,"ice","interact",{"recipe":"gin"})
	check(view(0).mode=="fit" and view(0).segments==2 and view(0).filled==0 and view(0).ice=="filled","CP-08 Standard Gin & Tonic order: 2 empty segments before measuring")
	app.capture_step(1,"materials","interact",{"recipe":"gin"})
	check(view(0).segments==2 and view(0).filled==2 and view(0).label=="" and view(0).rim.is_empty(),"CP-08 Standard measurement fills both segments before the exact name is available")
	var w=staged("diary",false)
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
	app.capture_add(1,"tonic"); app.game.resolve([{"playerId":1,"action":"pass"}])
	check(gs[0].held_by(1).recipe=="gin" and view(0).mode=="fit" and view(0).segments==2 and view(0).filled==2 and view(0).label=="Gin & Tonic","CP-08 H7-C guess: once gin and tonic form Gin & Tonic the glass fits 2 segments")
	# Shaker grows in both orderings.
	stage("cup-shaker")
	var guess_shaker=view(1)
	var rec=staged("diary",true,"recommend")
	rec.day=2; rec.menu=rec.unlocked_drinks()
	app.capture_step(2,rec.SHAKER_HOME,"interact")
	check(guess_shaker.mode=="grow" and guess_shaker.segments==6 and guess_shaker.filled==3 and view(1).kind=="shaker" and view(1).mode=="grow" and view(1).segments==6,"CP-08 the shaker always grows (6 slots) in guess and recommend")

func check_guess_knowledge():
	var s=iced_guess_glass(); var g=s[0]; var o=s[1]
	o.targetDrink="mojito"; o.drink="mojito"; g.update_recipe(o)
	var mojito=comparable(view(0))
	# A guess glass names no order (UG-05); this copy is what a tied glass would leak.
	check(g.held_by(1).orderId=="","UG-05 the held glass carries no order id")
	var item=g.held_by(1).merged({"orderId":o.id},true)
	var leak_mojito=app.legacy.public_cup_segments(app,item)
	o.targetDrink="gin"; o.drink="gin"; g.update_recipe(o)
	var gin=comparable(view(0))
	var leak_gin=app.legacy.public_cup_segments(app,item)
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
	check(function_source(FileAccess.get_file_as_string("res://scripts/legacy/legacy_ui.gd"),"public_cup_segments").contains(".drink"),"CP-12 distinguishing: the scan does find .drink in the public (non-guess) helper")

func check_order_independence():
	var results={}
	for mode in ["guess","recommend"]:
		for first in ["gin","tonic"]:
			var g
			if mode=="guess": g=iced_guess_glass()[0]
			else: g=recommend_glass("gin")[0]
			app.capture_add(1,first); app.capture_add(1,"tonic" if first=="gin" else "gin")
			if mode=="guess": app.game.resolve([{"playerId":1,"action":"pass"}])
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

func check_ice():
	var s=iced_guess_glass(true,false)
	check(view(0).ice=="empty","CP-07 ice segment empty at prepStep 2")
	app.capture_step(1,"ice","pickup")
	check(view(0).ice=="filled","CP-07 ice segment filled from prepStep 3")
	stage("cup-both")
	stage("cup-shaker")
	check(view(1).ice=="none","CP-07 no ice segment on the shaker")
	courtesy(2,true)
	check(view(1).ice=="none" and view(1).kind=="water","CP-07 no ice segment on a water glass")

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
	var w=staged("diary",false)
	var wo=w.queue[0]
	wo.drink="water"; w.update_recipe(wo); wo.prepStep=1
	for target in ["glass","ice","materials"]: app.capture_step(1,target,"interact",{"recipe":"gin"})
	check(view(0).segments==1 and view(0).filled==1 and view(0).overflow==1 and view(0).label=="","CP-09 Standard: measuring Gin & Tonic on a water order fills its one segment, overflows by one and does not name the unfinished glass")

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
	staged("cup-standard-finished",false)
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
		var g=iced_guess_glass()[0] if pilot else staged("cup-standard",false)
		var glass=g.held_by(1)
		var foot_lane=Rect2(app.CUP_PANELS[0].position+Vector2(5,89),Vector2(86,13))
		for drink in g.MENU:
			var entry=g.MENU[drink]
			glass.consumed=entry.recipe.duplicate()
			glass.prepStep=7
			if pilot: glass.liftedKinds=g.main_kinds(glass.consumed)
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

func check_visibility():
	staged("cup-standard",false)
	await smoke.redraw()
	check(app.held_cup_drawn.size()==1 and not app.game.pilot,"CP-14 Standard service: the panel is drawn")
	staged("cup-recommend-half",true,"recommend")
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

func check_inside_rect():
	var cases=[["cup-recommend-half",true,"recommend",0],["cup-standard",false,"guess",0],["cup-guess-half",true,"guess",0],["cup-guess-formed",true,"guess",0],["cup-shaker",true,"guess",1],["cup-both",true,"guess",1],["cup-handed-back",true,"guess",0],["cup-table1-card",true,"guess",0]]
	var bad=[]
	var counted=0
	for c in cases:
		staged(c[0],c[1],c[2])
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

func check_rim_marks():
	# Standard Gin & Tonic built through engine inputs, then the finishing step's counts as the engine
	# records them (game.gd index 6 adds MENU.gin.recipe.garnish), as check_rim_and_overflow does for Negroni.
	var g=staged("diary",false)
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
	stage("cup-both")
	await smoke.redraw()
	cases.append(["guess water",rectangle_issues(1,85.0,false),view(1).kind=="water" and vessel_primitives(1).any(func(p): return p.kind=="polygon" and p.colour==app.art.PIGMENTS.plain_water)])
	courtesy(1,false)
	await smoke.redraw()
	cases.append(["spare courtesy",rectangle_issues(0,75.0,true),view(0).kind=="spare"])
	courtesy(2,true)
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
	cup.consumed=negroni.MENU.negroni.recipe.duplicate(); cup.liftedKinds=3
	await smoke.redraw()
	var rocks=rectangle_issues(0,85.0,false)
	var rocks85: Vector2=app.art.vessel_edges(Vector2.ZERO,"rocks",85.0)
	var rocks28: Vector2=app.art.vessel_edges(Vector2.ZERO,"rocks",28.0)
	check(view(0).profile=="rocks" and rocks.any(func(t): return t.begins_with("edges")) and rocks85==Vector2(12,50) and rocks28==Vector2(7,55),"v2.4 item 7 rejected: the v2.3 rocks extents (7-55 at y 28, 12-50 at y 85) fail the rectangle check")
	iced_guess_glass()
	await smoke.redraw()
	check(rectangle_issues(0,85.0,true).has("ice band on a courtesy glass"),"v2.4 item 7 rejected (R2-A): the checker would catch an ice band if a courtesy glass painted one")

func check_bare_names():
	var report=[]
	var bare=true
	var failures=[]
	var whiskey={}
	for pilot in [true,false]:
		var g=iced_guess_glass()[0] if pilot else staged("cup-standard",false)
		var glass=g.held_by(1)
		var lane=Rect2(app.CUP_PANELS[0].position+Vector2(5,89),Vector2(86,13))
		for drink in g.MENU:
			var entry=g.MENU[drink]
			glass.consumed=entry.recipe.duplicate()
			glass.prepStep=7
			if pilot: glass.liftedKinds=g.main_kinds(glass.consumed)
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
	base.recipe="negroni"; base.consumed={"gin":1,"campari":1,"vermouth":1}; base.liftedKinds=3
	await smoke.redraw()
	check(view(0).label=="" and view(0).labelShown=="" and footer_primitives(0).is_empty(),"v2.4 item 8 rejected: the same Negroni contents without the orange paint no footer")
	stage("cup-handed-back")
	await smoke.redraw()
	var back=view(0)
	var back_ink=footer_primitives(0).filter(func(p): return p.kind=="text")
	check(back.outline=="rejected" and back.label=="Gin & Tonic" and back.labelShown=="Gin & Tonic" and back_ink.size()==1 and back_ink[0].detail=="Gin & Tonic","v2.4 item 8 a handed-back exact glass paints the same bare name")

func check_vessel_by_state():
	# Distinguishing case: guess, iced glass with gin only, then tonic.
	iced_guess_glass()
	app.capture_add(1,"gin")
	await smoke.redraw()
	var half=view(0)
	check(half.profile=="rectangle" and half.recipe=="" and half.label=="" and half.mode=="grow" and half.filled==1 and footer_primitives(0).is_empty(),"v2.4 item 9 CP-21 guess gin only: rectangle, 1 of C filled, no footer")
	app.capture_add(1,"tonic"); app.game.resolve([{"playerId":1,"action":"pass"}])
	await smoke.redraw()
	var formed=view(0)
	check(formed.profile=="balloon" and formed.label=="Gin & Tonic" and footer_primitives(0).size()==2,"v2.4 item 9 CP-21 adding tonic: the balloon and the 'Gin & Tonic' footer appear together")
	# Empty glass at prepStep 2 (guess and Standard).
	iced_guess_glass(true,false)
	var empty_guess=view(0)
	var sg=staged("diary",false)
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
	var sf=staged("cup-standard-finished",false)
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
		if "tonic" in contents: app.game.resolve([{"playerId":1,"action":"pass"}])
		go.targetDrink="mojito"; go.drink="mojito"; gs[0].update_recipe(go)
		var a=comparable(view(0))
		go.targetDrink="negroni"; go.drink="negroni"; gs[0].update_recipe(go)
		guess_same=guess_same and a==comparable(view(0))
	check(guess_same,"v2.4 item 9 CP-21 guess: gin only, exact Gin & Tonic and soda x2 give identical views (profile, label, capacity) for target Mojito and target Negroni")
	# Guess Negroni base without the orange (legacy item.recipe): rectangle with 3 fitted segments.
	var nb=iced_guess_glass()[0]
	var ncup=nb.held_by(1)
	ncup.recipe="negroni"; ncup.consumed={"gin":1,"campari":1,"vermouth":1}; ncup.liftedKinds=3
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
	courtesy(1,false)
	var spare=view(0)
	courtesy(2,true)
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

func stage(screen: String):
	return staged(screen,true)
