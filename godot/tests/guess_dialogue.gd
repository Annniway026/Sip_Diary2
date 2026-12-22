extends RefCounted
## T20 offline checks for live guess-the-drink dialogue (design/LLM-DIALOGUE-SPEC.md v2, section 3).
## Fake or recorded replies only: no network, no credentials, no provider HTTP call.
const Game=preload("res://scripts/game.gd")
const Agent=preload("res://scripts/agent.gd")
const Provider=preload("res://scripts/customer_provider.gd")
var check: Callable
var sample_request: Dictionary={}
var sample_accepted: Dictionary={}
var sample_rejected: Dictionary={}

const BODY_CLUE_KEYS=["request_id","kind","guest","pastExperience","turn","asksSoFar","options","revealedKeywords"]
const BODY_REACTION_KEYS=["request_id","kind","guest","pastExperience","outcome","moment","revealedKeywords"]
const GUEST_KEYS=["displayName","description","tone","verbosity","style","traits","voice"]
const PAST_KEYS=["visits","familiarity","trust","recent"]
const RECENT_KEYS=["daysAgo","outcome","match","wait"]
const OPTION_KEYS=["clueId","type","keyword"]
## v3 guess prompt hash, as recorded in the creator's December 15 smoke export (LD-16 test 16).
const V3_PROMPT_HASH="251626da6a21fefa48b87016c7843e3e7ea089e38dc3212783ea12ea4d38623a"

func run(checker: Callable):
	check=checker
	test_legal_and_illegal_clue()
	test_banned_classes()
	test_fallback_reasons()
	test_provider_caps()
	test_name_clues_never_dispatch()
	test_pending_rules()
	test_reactions()
	test_past_experience()
	test_request_bodies_over_agent_week()
	test_scripted_and_no_key_weeks()
	test_agent_waits_while_speaking()
	test_agent_week_with_delayed_replies()
	test_target_hidden_until_settlement()
	test_summary_rows()
	test_option_shuffle()
	test_voice_and_quality_flags()
	test_reaction_moment()
	test_prompt_hash()
	test_input_bound()
	test_drink_name_variants()
	test_base_synonyms()
	print("T20 SAMPLE REQUEST BODY ",JSON.stringify(sample_request))
	print("T20 SAMPLE ACCEPTED ",JSON.stringify(sample_accepted))
	print("T20 SAMPLE REJECTED ",JSON.stringify(sample_rejected))

# --- helpers -----------------------------------------------------------------

func setup(day: int,target: String,directness: int=-1,agent: bool=true) -> Array:
	var g=Game.new(7,true,1)
	g.ordering="guess"
	g.day=day
	g.menu=g.unlocked_drinks()
	for drink in g.new_drinks(): g.command({"type":"tutorial-next"})
	for k in g.stock: g.stock[k]=20
	g.command({"type":"ready"},1); g.command({"type":"ready"},2)
	g.advance(0); g.advance(3)
	var o=g.queue[0]
	o.targetDrink=target; o.drink=target; g.update_recipe(o)
	if directness>=0: g.profiles[o.customerId].conversation.directness=directness
	var clock=[0]
	g.now_ms=func(): return clock[0]
	if agent:
		g.customer_mode="agent"; g.provider_available=true
		g.provider_configuration={"model":"fake-model","inputUsdPerMillion":0.2,"outputUsdPerMillion":1.2,"reasoningEffort":"none"}
	return [g,o,clock]

func use(g,id: int,target: String,action: String="interact"):
	g.players[id-1].position=g.map.by_id(target).point
	g.resolve([{"playerId":id,"action":action}])

func last_miss(g) -> String:
	for i in range(g.records.size()-1,-1,-1):
		if g.records[i].type=="interaction_missed": return g.records[i].reason
	return ""

func traces(g) -> Array:
	return g.records.filter(func(e): return e.type=="guess_dialogue")

func last_trace(g) -> Dictionary:
	var all=traces(g)
	return all.back() if not all.is_empty() else {}

func reply_to(g,o,fields: Dictionary,with_id: bool=true):
	var task=g.pending[o.id]
	var reply={}
	if with_id: reply.request_id=task.request.request_id
	reply.merge(fields,true)
	g.receive_reply(o.id,{"reply":reply,"latencyMs":40,"requestedModel":"fake-model","usage":{"inputTokens":300,"outputTokens":25,"costUsd":0.00009,"costBasis":"estimated-from-reported-tokens"}},task.request.request_id)
	g.advance(0)

func mix(g,o,drink: String):
	# Free-form mixing for delivery: a glass, ice and the recipe's portions (shaken drinks use the shaker).
	use(g,1,"glass"); use(g,1,"ice","add")
	var base=g.stage_ingredients(drink,3)
	var garnish=g.stage_ingredients(drink,6)
	if g.MENU[drink].mixing=="shake":
		use(g,1,"slot-1"); use(g,1,g.shaker_item().holder)
		for k in base:
			for n in range(base[k]): add(g,k)
		for i in range(g.SHAKES_REQUIRED): use(g,1,"ice","shake")
		use(g,1,"slot-1"); use(g,1,g.SHAKER_HOME); use(g,1,"slot-1")
	else:
		for k in base:
			for n in range(base[k]): add(g,k)
	for k in garnish:
		for n in range(garnish[k]): add(g,k)

func add(g,k: String):
	if k in g.map.BACK_BAR:
		var p=g.players[0]
		var cell=g.map.cabinet_cell_of(k)
		p.position=g.map.by_id("cabinet").point
		if not p.cabinetOpen: g.resolve([{"playerId":1,"action":"interact"}])
		var guard=0
		while p.cabinetOpen and p.cabinetCell!=cell and guard<12:
			var row=int(cell[0])-int(p.cabinetCell[0])
			var col=int(cell[1])-int(p.cabinetCell[1])
			g.step([Game.neutral().merged({"move":Vector2(signf(col),0) if col!=0 else Vector2(0,signf(row))},true),Game.neutral()],0)
			g.step([Game.neutral(),Game.neutral()],0); guard+=1
		g.resolve([{"playerId":1,"action":"pickup"}])
		if p.cabinetOpen: g.resolve([{"playerId":1,"action":"interact"}])
		return
	use(g,1,"ing-"+k,"add")

# --- 1. legal and illegal clueId (LD-03, LD-04 rule 2) -------------------------------

func test_legal_and_illegal_clue():
	# Margarita on Day 3 with a less direct guest: citrus and sour tie (both leave two candidates).
	var s=setup(3,"margarita",1); var g=s[0]; var o=s[1]
	use(g,1,o.seatId)
	var task=g.pending.get(o.id,{})
	check.call(not task.is_empty() and o.customerReplyPending and o.clues.is_empty(),"T20 LD-01 Agent greet dispatches one clue request and waits")
	if task.is_empty(): return
	var ids=task.request.body.options.map(func(k): return k.clueId)
	var sorted_ids=ids.duplicate(); sorted_ids.sort()
	check.call(sorted_ids==["flavor:citrus","flavor:sour"] and task.context.options.map(func(k): return k.id)==["flavor:citrus","flavor:sour"],"T20 LD-03 options are exactly the seeded tie set (engine keeps clue_pool order; LD-15 shows them shuffled)")
	check.call(task.request.body.options.all(func(k): return k.keys()==OPTION_KEYS),"T20 LD-16 each option carries clueId, type and keyword, and no template")
	var seeded=task.context.seed.id
	var other="flavor:sour" if seeded=="flavor:citrus" else "flavor:citrus"
	var line="Something sour would really hit the spot tonight." if other=="flavor:sour" else "Something citrusy would really hit the spot tonight."
	sample_request=task.request.body.duplicate(true)
	reply_to(g,o,{"clueId":other,"line":line})
	sample_accepted={"reply":{"request_id":task.request.request_id,"clueId":other,"line":line},"result":"accepted"}
	check.call(o.clues.size()==1 and o.clues[0].id==other and o.clues[0].id!=seeded and o.clues[0].source=="model" and o.clues[0].text==line and o.dialogue.text==line,"T20 LD-04 a legal model clueId that differs from the seeded pick is revealed with its line")
	check.call(o.clues[0].keyword==g.clue_keyword(o.clues[0]) and not o.customerReplyPending,"T20 LD-07 the chip keyword comes from clue_keyword, not the model text")
	var t=last_trace(g)
	check.call(t.get("optionIndex")==ids.find(other) and t.get("templateEcho")==false and t.get("repeatLine")==false,"T20 LD-15/16 accepted turn records optionIndex in the shown order and both quality flags")
	check.call(t.get("source")=="model" and t.get("reason")==null and t.get("turnKind")=="greet" and t.get("options")==ids and t.get("clueId")==other and t.get("seededClueId")==seeded and t.get("promptHash") is String and t.get("latencyMs")==40 and t.get("usage",{}).get("outputTokens")==25,"T20 LD-09 accepted turn records turnKind, options, clueId, source, latency, usage and promptHash")
	# Rejected: an id that was not offered (a later category, or not offered at all) falls back to the seeded pick.
	for illegal in ["base:rum","strength:medium","flavor:agave"]:
		var r=setup(3,"margarita",1); var rg=r[0]; var ro=r[1]
		use(rg,1,ro.seatId)
		var seed=rg.pending[ro.id].context.seed
		reply_to(rg,ro,{"clueId":illegal,"line":"Something sour would really hit the spot tonight."})
		check.call(ro.clues.size()==1 and ro.clues[0].id==seed.id and ro.clues[0].source=="template" and ro.clues[0].text==rg.clue_text(seed) and last_trace(rg).get("reason")=="illegal-clue","T20 LD-04 refused clueId %s falls back to the seeded template clue" % illegal)

# --- 2. every banned class (LD-04) -------------------------------------------------------

func test_banned_classes():
	var long_line="Something sour "+"please ".repeat(16)
	var cases=[
		["drink name",{"clueId":"flavor:sour","line":"A sour one, maybe a Daiquiri?"},"banned-content"],
		["drink name, two words",{"clueId":"flavor:sour","line":"Something sour, like an old fashioned."},"banned-content"],
		["other-class word",{"clueId":"flavor:sour","line":"Something sour and strong."},"banned-content"],
		["base spirit word",{"clueId":"flavor:sour","line":"Something sour with tequila."},"banned-content"],
		["alcohol word",{"clueId":"flavor:sour","line":"Something sour without alcohol."},"banned-content"],
		["second flavor",{"clueId":"flavor:sour","line":"Something sour and citrusy."},"banned-content"],
		["missing keyword",{"clueId":"flavor:sour","line":"Something tart and bright."},"banned-content"],
		["digit",{"clueId":"flavor:sour","line":"Something sour, 2 of them."},"banned-content"],
		["price word",{"clueId":"flavor:sour","line":"Something sour, it's free, right?"},"banned-content"],
		["promise word",{"clueId":"flavor:sour","line":"Something sour, promise me."},"banned-content"],
		["memory word",{"clueId":"flavor:sour","line":"Something sour, like last time."},"banned-content"],
		["over-length",{"clueId":"flavor:sour","line":long_line},"banned-content"],
		["multi-line",{"clueId":"flavor:sour","line":"Something sour.\nPlease."},"banned-content"],
		["empty line",{"clueId":"flavor:sour","line":"   "},"banned-content"],
		["line not a string",{"clueId":"flavor:sour","line":7},"invalid-json"],
		["extra key",{"clueId":"flavor:sour","line":"Something sour, please.","mood":"happy"},"invalid-json"],
		["missing clueId",{"line":"Something sour, please."},"invalid-json"],
		["wrong request_id",{"request_id":"someone-else","clueId":"flavor:sour","line":"Something sour, please."},"stale"],
	]
	check.call(long_line.strip_edges().length()>120,"T20 fixture over-length line exceeds 120 characters")
	for case in cases:
		var s=setup(3,"margarita",1); var g=s[0]; var o=s[1]
		use(g,1,o.seatId)
		var seed=g.pending[o.id].context.seed
		reply_to(g,o,case[1])
		var t=last_trace(g)
		check.call(o.clues.size()==1 and o.clues[0].id==seed.id and o.clues[0].source=="template" and o.dialogue.text==g.clue_text(seed) and t.get("reason")==case[2] and t.get("source")=="template","T20 LD-04 %s is refused as %s with the template line" % [case[0],case[2]])
		if case[0]=="second flavor": sample_rejected={"reply":case[1].merged({"request_id":"<request_id>"}),"reason":t.get("reason")}
	# Distinguishing accepted lines for the same options (a strength or memory-free line in the right class).
	for good in ["Something sour, please, it's been a long day.","Let's be careful tonight: something sour.","SOUR! Definitely sour."]:
		var s=setup(3,"margarita",1); var g=s[0]; var o=s[1]
		use(g,1,o.seatId)
		reply_to(g,o,{"clueId":"flavor:sour","line":good})
		check.call(o.clues[0].id=="flavor:sour" and o.clues[0].source=="model","T20 LD-04 accepts an in-class line: "+good)
	# Strength and restriction classes.
	var st=setup(3,"margarita",2); var sg=st[0]; var so=st[1]
	use(sg,1,so.seatId); reply_to(sg,so,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
	use(sg,1,so.seatId,"add")
	check.call(sg.pending[so.id].request.body.options.map(func(k): return k.clueId)==["strength:medium"] and sg.pending[so.id].request.body.revealedKeywords==["agave"],"T20 LD-03 the ask offers the next category and lists revealed keywords")
	reply_to(sg,so,{"clueId":"strength:medium","line":"Not too strong, not too light."})
	check.call(so.clues[1].source=="model","T20 LD-04 a strength clue may use any strength word")
	var st2=setup(3,"margarita",2); var sg2=st2[0]; var so2=st2[1]
	use(sg2,1,so2.seatId); reply_to(sg2,so2,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
	use(sg2,1,so2.seatId,"add")
	reply_to(sg2,so2,{"clueId":"strength:medium","line":"Medium, and sour too."})
	check.call(so2.clues[1].source=="template" and last_trace(sg2).get("reason")=="banned-content","T20 LD-04 a strength line with a flavor word is refused")
	var af=setup(1,"water",1); var ag=af[0]; var ao=af[1]
	use(ag,1,ao.seatId)
	check.call(ag.pending[ao.id].request.body.options.map(func(k): return k.clueId)==["restriction:alcohol-free"],"T20 LD-03 an alcohol-free target offers the restriction first")
	reply_to(ag,ao,{"clueId":"restriction:alcohol-free","line":"Nothing alcoholic for me, thanks."})
	check.call(ao.clues[0].source=="model","T20 LD-04 a restriction line containing alcohol is accepted")
	var af2=setup(1,"water",1); var ag2=af2[0]; var ao2=af2[1]
	use(ag2,1,ao2.seatId)
	reply_to(ag2,ao2,{"clueId":"restriction:alcohol-free","line":"Just something easy for me."})
	check.call(ao2.clues[0].source=="template" and last_trace(ag2).get("reason")=="banned-content","T20 LD-04 a restriction line without alcohol is refused")
	# Base clue: the keyword may be the ingredient id or its display name.
	var b=setup(3,"margarita",2); var bg=b[0]; var bo=b[1]
	use(bg,1,bo.seatId); reply_to(bg,bo,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
	use(bg,1,bo.seatId,"add"); reply_to(bg,bo,{"clueId":"strength:medium","line":"A medium one."})
	use(bg,1,bo.seatId,"add")
	reply_to(bg,bo,{"clueId":"base:tequila","line":"Tequila, if you would."})
	check.call(bo.clues[2].id=="base:tequila" and bo.clues[2].source=="model","T20 LD-04 a base clue line naming its spirit is accepted")

# --- 3. timeout, caps, missing key and provider failures (LD-05, LD-08) -------------------

func test_fallback_reasons():
	# Timeout after 3 s of wall time: template, and a late reply cannot replace it.
	var s=setup(3,"margarita",1); var g=s[0]; var o=s[1]; var clock=s[2]
	use(g,1,o.seatId)
	var task=g.pending[o.id]
	var seed=task.context.seed
	clock[0]=2999; g.advance(0)
	check.call(o.customerReplyPending and o.clues.is_empty(),"T20 LD-05 no fallback before the 3 s deadline")
	clock[0]=3000; g.advance(0)
	check.call(not o.customerReplyPending and o.clues[0].id==seed.id and o.clues[0].source=="template" and last_trace(g).get("reason")=="timeout","T20 LD-05 timeout reveals the seeded clue with its template")
	g.receive_reply(o.id,{"reply":{"request_id":task.request.request_id,"clueId":seed.id,"line":"Something sour, please."}},task.request.request_id)
	g.advance(0)
	check.call(o.clues.size()==1 and o.clues[0].source=="template" and g.records.any(func(e): return e.type=="customer_agent_late_result" and e.requestId==task.request.request_id),"T20 LD-05 a late reply is logged and never replaces the template")
	check.call(g.attempts==1,"T20 LD-05 no retry after a timeout")
	# Missing configuration: no request at all.
	var m=setup(3,"margarita",1); var mg=m[0]; var mo=m[1]
	mg.provider_available=false
	var sent=[]
	mg.customer_request.connect(func(r): sent.append(r))
	use(mg,1,mo.seatId)
	check.call(sent.is_empty() and mg.pending.is_empty() and mo.clues.size()==1 and mo.clues[0].source=="template" and last_trace(mg).get("reason")=="missing-config","T20 LD-05 missing key: no request, template clue")
	# Per-visit cap 5 and the 84-attempt cap; the rejected case is one below each cap.
	for pair in [[4,0,true],[5,0,false],[0,83,true],[0,84,false]]:
		var c=setup(3,"margarita",1); var cg=c[0]; var co=c[1]
		cg.guess_call_counts[co.id]=pair[0]; cg.attempts=pair[1]
		use(cg,1,co.seatId)
		var dispatched=cg.pending.has(co.id)
		check.call(dispatched==pair[2] and (dispatched or (co.clues[0].source=="template" and last_trace(cg).get("reason")=="call-cap")),"T20 LD-08 visit calls %d / attempts %d -> %s" % [pair[0],pair[1],"request" if pair[2] else "call-cap template"])
	# Provider failure reasons map onto LD-05 names and fall back.
	for pair in [["deadline","timeout"],["http-500","network-error"],["network-error","network-error"],["request-start-failed","network-error"],["invalid-usage-or-output","invalid-json"],["missing-api-key","missing-config"],["reservation-cap","reservation-cap"],["call-cap","call-cap"],["input-cap","input-cap"]]:
		var f=setup(3,"margarita",1); var fg=f[0]; var fo=f[1]
		use(fg,1,fo.seatId)
		var ft=fg.pending[fo.id]
		fg.receive_reply(fo.id,{"reason":pair[0]},ft.request.request_id); fg.advance(0)
		check.call(fo.clues[0].id==ft.context.seed.id and fo.clues[0].source=="template" and last_trace(fg).get("reason")==pair[1],"T20 LD-05 provider %s falls back as %s" % pair)

func test_provider_caps():
	# The adapter's own caps, without any network: preflight runs before the HTTP request.
	var provider=Provider.new()
	var settings={"model":"fake-model","inputUsdPerMillion":0.2,"outputUsdPerMillion":1.2,"reasoningEffort":"none"}
	var s=setup(3,"margarita",1); var g=s[0]; var o=s[1]
	var captured=[]
	g.customer_request.connect(func(r): captured.append(r))
	use(g,1,o.seatId)
	var request=captured[0]
	check.call(provider.preflight(request,settings)=="","T20 LD-08 a fresh adapter admits a guess request")
	provider.attempts=83
	check.call(provider.preflight(request,settings)=="","T20 LD-08 the 84th attempt is still admitted")
	provider.attempts=84
	check.call(provider.preflight(request,settings)=="call-cap","T20 LD-08 the 85th attempt is refused as call-cap")
	var recommend={"request_id":"r","customer_id":"nico","encounter_id":"order-1","decisions":["keep"],"expressions":{"keep":"Fine."},"context":{"kind":"arrival"}}
	check.call(provider.preflight(recommend,settings)=="reservation-cap","T20 the recommendation flow keeps its original cap reason")
	provider.attempts=0; provider.reserved=0.25
	check.call(provider.preflight(request,settings)=="reservation-cap","T20 LD-08 the $0.25 reservation cap refuses a guess request")
	provider.reserved=0.25-0.0007
	check.call(provider.preflight(request,settings)=="","T20 LD-08 a request that fits the remaining reservation is admitted")
	provider.reserved=0.0
	var huge=request.duplicate(true)
	huge.body.guest.description="x".repeat(2400)
	check.call(provider.preflight(huge,settings)=="input-cap","T20 LD-08 an oversize prompt is refused as input-cap")
	check.call(provider.input_within_cap(Provider.messages(request)),"T20 LD-08 a normal guess prompt fits the 2,400 input cap")
	# Through the engine: the adapter's refusal reaches the order as a template clue.
	for case in [["call-cap",func(p): p.attempts=84],["reservation-cap",func(p): p.reserved=0.25],["input-cap",func(p): pass]]:
		var c=setup(3,"margarita",1); var cg=c[0]; var co=c[1]
		var adapter=Provider.new()
		case[1].call(adapter)
		if case[0]=="input-cap": cg.profiles[co.customerId].description="x".repeat(2400)
		adapter.completed.connect(func(request_id,order_id,result): cg.receive_reply(order_id,result,request_id))
		cg.customer_request.connect(func(r):
			var why=adapter.preflight(r,settings)
			if why!="": adapter.finish(r,{"reason":why}))
		use(cg,1,co.seatId); cg.advance(0)
		check.call(co.clues.size()==1 and co.clues[0].source=="template" and last_trace(cg).get("reason")==case[0] and adapter.attempts==int(case[0]=="call-cap")*84,"T20 LD-05 adapter %s reaches the engine as a template fallback" % case[0])
		adapter.free()
	# The adapter parses guess JSON without the recommendation schema; the engine validates it.
	var envelope={"id":"fake-envelope","model":"fake-resolved","usage":{"prompt_tokens":330,"completion_tokens":28},"choices":[{"finish_reason":"stop","message":{"content":JSON.stringify({"request_id":request.request_id,"clueId":"flavor:sour","line":"Something sour, please."})}}]}
	var answer={"requestedModel":"fake-model"}
	provider.read_response(request,JSON.stringify(envelope),answer,0.2,1.2,0.0)
	check.call(not answer.has("reason") and answer.reply.clueId=="flavor:sour" and answer.usage.inputTokens==330 and answer.resolvedModel=="fake-resolved","T20 adapter returns the parsed guess reply with usage")
	# Valid JSON that is not an object (non-JSON text would also make Godot log a parse error).
	envelope.choices[0].message.content=JSON.stringify(["Something sour, please."])
	answer={"requestedModel":"fake-model"}
	provider.read_response(request,JSON.stringify(envelope),answer,0.2,1.2,0.0)
	check.call(answer.reason=="invalid-usage-or-output" and not answer.has("reply"),"T20 adapter refuses content that is not a JSON object")
	var messages=Provider.messages(request)
	check.call(messages.size()==2 and messages[0].content==Provider.guess_instruction() and messages[1].content==JSON.stringify(request.body),"T20 LD-10 the prompt is the guess instruction plus exactly the LD-02 body")
	check.call(Provider.guess_instruction().contains("Never mention past visits") and Provider.guess_prompt_hash().length()==64,"T20 LD-10/LD-11 prompt carries the past-experience line and a hash")
	provider.free()

# --- 5. name clues never dispatch (LD-01) --------------------------------------------------

func test_name_clues_never_dispatch():
	var s=setup(1,"gin",3); var g=s[0]; var o=s[1]
	var sent=[]
	g.customer_request.connect(func(r): sent.append(r))
	use(g,1,o.seatId)
	check.call(sent.is_empty() and g.pending.is_empty() and o.clues[0].type=="name" and o.clues[0].source=="template" and last_trace(g).get("reason")=="name-clue","T20 LD-01 a directness-3 opening name clue never dispatches")
	# Last-ask name fallback: a duplicate recipe keeps two candidates until the end.
	var l=setup(3,"margarita",2); var lg=l[0]; var lo=l[1]
	lg.MENU["margarita-test"]=lg.MENU.margarita.duplicate(true); lg.menu.append("margarita-test")
	var sent2=[]
	lg.customer_request.connect(func(r): sent2.append(r))
	use(lg,1,lo.seatId); reply_to(lg,lo,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
	use(lg,1,lo.seatId,"add"); reply_to(lg,lo,{"clueId":"strength:medium","line":"A medium one."})
	use(lg,1,lo.seatId,"add"); reply_to(lg,lo,{"clueId":"base:tequila","line":"Tequila, please."})
	check.call(sent2.size()==3,"T20 LD-01 non-name greet and asks dispatch (rejected case for name clues)")
	use(lg,1,lo.seatId,"add")
	check.call(sent2.size()==3 and lg.pending.is_empty() and lo.clues.back().type=="name" and lo.clues.back().source=="template" and last_trace(lg).get("reason")=="name-clue","T20 LD-01 the last-ask name fallback never dispatches")
	check.call(not sent2.any(func(r): return JSON.stringify(r.body).to_lower().contains("margarita")),"T20 LD-02 no request names the drink even when the engine later does")

# --- 6. pending rules (LD-06) ----------------------------------------------------------------

func test_pending_rules():
	var s=setup(3,"margarita",2); var g=s[0]; var o=s[1]
	use(g,1,o.seatId); reply_to(g,o,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
	use(g,1,o.seatId,"add")
	check.call(o.customerReplyPending and o.dialogue.text=="…","T20 LD-06 the guest shows a pending bubble")
	var budget=o.patienceBudget
	var left=g.patience(o).seconds
	var other=g.queue[1] if g.queue.size()>1 else {}
	var other_left=g.patience(other).seconds if not other.is_empty() else 0.0
	g.advance(2.0)
	check.call(is_equal_approx(g.patience(o).seconds,left) and (other.is_empty() or g.patience(other).seconds<other_left),"T20 LD-06 only the speaking guest's patience is paused")
	var asks=o.asks
	var requests=g.attempts
	use(g,1,o.seatId,"add")
	check.call(last_miss(g)=="guest_is_speaking" and o.asks==asks and o.patienceBudget==budget and g.attempts==requests and o.customerReplyPending,"T20 LD-06 R while pending is refused: asks, patience and requests unchanged")
	use(g,2,o.seatId)
	check.call(last_miss(g)=="conversation_owned_by_partner" and o.customerReplyPending and o.prepStep==0,"T20 LD-06 the partner cannot interrupt the owner's guest")
	var task=g.pending[o.id]
	var seed=task.context.seed
	use(g,1,o.seatId)
	check.call(o.prepStep==1 and o.has("confirmedAt") and not o.customerReplyPending and g.pending.is_empty(),"T20 LD-06 E while pending takes the order")
	check.call(is_equal_approx(o.patienceBudget,budget-float(g.rules.askPatienceCost)),"T20 LD-06 the interruption costs exactly askPatienceCost")
	check.call(o.clues.back().id==seed.id and o.clues.back().source=="template" and last_trace(g).get("reason")=="stale" and last_trace(g).get("interrupted")==true,"T20 LD-05/06 the interrupted reply is stale and the seeded clue is revealed")
	check.call(g.records.any(func(e): return e.type=="guess_turn" and e.action=="accept" and e.get("interrupted",false)),"T20 LD-06 the accept event records interrupted:true")
	var clues=o.clues.size()
	g.receive_reply(o.id,{"reply":{"request_id":task.request.request_id,"clueId":seed.id,"line":"A medium one."}},task.request.request_id); g.advance(0)
	check.call(o.clues.size()==clues and g.records.any(func(e): return e.type=="customer_agent_late_result"),"T20 LD-06 the discarded reply never lands after the interruption")
	# Rejected case: E without a pending reply costs nothing extra.
	var n=setup(3,"margarita",2); var ng=n[0]; var no=n[1]
	use(ng,1,no.seatId); reply_to(ng,no,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
	var free_budget=no.patienceBudget
	use(ng,1,no.seatId)
	check.call(no.prepStep==1 and no.patienceBudget==free_budget and not ng.records.any(func(e): return e.get("interrupted",false)),"T20 LD-06 taking an order with no pending reply costs no patience")

# --- reactions (LD-01 reaction turn, LD-04 rule 6, LD-06) -----------------------------------

func test_reactions():
	var s=setup(3,"margarita",2); var g=s[0]; var o=s[1]; var clock=s[2]
	use(g,1,o.seatId); reply_to(g,o,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
	use(g,1,o.seatId)
	mix(g,o,"margarita")
	use(g,1,o.seatId)
	check.call(o.status=="paid" and g.payments.size()==1 and o.tip>0 and g.ledger.any(func(r): return r.type=="tip"),"T20 LD-06 payment and tip settle at delivery while the reaction is pending")
	var rid=g.reaction_tasks.keys()[0] if not g.reaction_tasks.is_empty() else ""
	check.call(rid!="" and g.reaction_tasks[rid].request.body.outcome=="exact" and g.reaction_tasks[rid].request.body.keys()==BODY_REACTION_KEYS and o.dialogue.text=="That's exactly it!","T20 LD-02 the reaction request carries the engine outcome; the template shows meanwhile")
	if rid=="": return
	g.receive_reply(o.id,{"reply":{"request_id":rid,"line":"Perfect, that agave hits the spot."}},rid); g.advance(0)
	check.call(o.dialogue.text=="Perfect, that agave hits the spot." and o.dialogue.source=="model" and last_trace(g).get("turnKind")=="reaction" and last_trace(g).get("source")=="model","T20 LD-04 a reaction using only revealed keywords is shown")
	# Refused reactions: an unrevealed fact word, a drink name, a clueId key; and a timeout.
	for case in [["Lovely and sour.","banned-content"],["A perfect Margarita.","banned-content"],["Perfect, that agave hits the spot.|clue","invalid-json"],["","timeout"]]:
		var r=setup(3,"margarita",2); var rg=r[0]; var ro=r[1]; var rclock=r[2]
		use(rg,1,ro.seatId); reply_to(rg,ro,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
		use(rg,1,ro.seatId); mix(rg,ro,"margarita"); use(rg,1,ro.seatId)
		var id=rg.reaction_tasks.keys()[0]
		if case[1]=="timeout": rclock[0]=3000
		else:
			var reply={"request_id":id,"line":case[0].split("|")[0]}
			if case[0].ends_with("|clue"): reply.clueId="flavor:agave"
			rg.receive_reply(ro.id,{"reply":reply},id)
		rg.advance(0)
		check.call(ro.dialogue.text=="That's exactly it!" and ro.dialogue.source=="template" and last_trace(rg).get("reason")==case[1] and rg.payments.size()==1,"T20 LD-05 reaction %s keeps the template" % case[1])
	# A wrong delivery reaction is voiced too and never blocks the hand-back.
	var w=setup(3,"margarita",2); var wg=w[0]; var wo=w[1]
	use(wg,1,wo.seatId); reply_to(wg,wo,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
	use(wg,1,wo.seatId); mix(wg,wo,"daiquiri"); use(wg,1,wo.seatId)
	var wid=wg.reaction_tasks.keys()[0] if not wg.reaction_tasks.is_empty() else ""
	check.call(wo.rejections==1 and wid!="" and wg.reaction_tasks[wid].request.body.outcome=="wrong","T20 LD-01 a wrong delivery asks for a reaction after the engine hands the glass back")

# --- 9. pastExperience (LD-11) ----------------------------------------------------------------

func test_past_experience():
	var s=setup(3,"margarita",2); var g=s[0]; var o=s[1]
	check.call(g.past_experience(o)=={"visits":0,"familiarity":0,"trust":1,"recent":[]},"T20 LD-11 a first visit sends the empty form")
	use(g,1,o.seatId)
	check.call(g.pending[o.id].request.body.pastExperience=={"visits":0,"familiarity":0,"trust":1,"recent":[]},"T20 LD-11 the first-visit form is in the request")
	check.call(g.pending[o.id].request.body.guest.keys()==GUEST_KEYS and g.pending[o.id].request.body.guest.traits==g.profiles[o.customerId].conversation and g.pending[o.id].request.body.guest.voice==g.profiles[o.customerId].interaction.voice,"T20 LD-02/16 the request carries the guest personality and voice")
	# A regular with recorded history: verified fields only, oldest first, capped by maxEncounters.
	# Directness 1 (+1 at familiarity >= 2) keeps the opening a dispatched flavor clue.
	var h=setup(4,"negroni",1); var hg=h[0]; var ho=h[1]
	var r=hg.relationships[ho.customerId]
	r.encounters=[
		{"id":"o-a","orderId":"order-a","day":1,"drink":"gin","outcome":"served","waitSeconds":20.0,"matchQuality":"exact","rejections":0,"tip":3,"feedback":"liked","targetDrink":"gin","servedDrink":"gin","trustBefore":1,"trustAfter":2,"familiarityBefore":0,"familiarityAfter":1},
		{"id":"o-b","orderId":"order-b","day":2,"drink":"daiquiri","outcome":"served","waitSeconds":40.0,"matchQuality":"exact","rejections":1,"tip":0,"feedback":"neutral","targetDrink":"daiquiri","servedDrink":"daiquiri","trustBefore":2,"trustAfter":2,"familiarityBefore":1,"familiarityAfter":2},
		{"id":"o-c","orderId":"order-c","day":3,"drink":"margarita","outcome":"unserved","waitSeconds":70.0,"matchQuality":"","rejections":0,"tip":0,"feedback":"","targetDrink":"margarita","servedDrink":"","trustBefore":2,"trustAfter":2,"familiarityBefore":2,"familiarityAfter":2},
		{"id":"o-d","orderId":"order-d","day":3,"drink":"margarita","outcome":"served","waitSeconds":69.9,"matchQuality":"close","rejections":0,"tip":0,"feedback":"liked","targetDrink":"margarita","servedDrink":"daiquiri","trustBefore":2,"trustAfter":3,"familiarityBefore":2,"familiarityAfter":3}]
	r.summary.visits=6; r.familiarity=3; r.trust=3
	var past=hg.past_experience(ho)
	var expected=[{"daysAgo":2,"outcome":"served","match":"wrong","wait":"ok"},{"daysAgo":1,"outcome":"unserved","match":"none","wait":"long"},{"daysAgo":1,"outcome":"served","match":"close","wait":"ok"}]
	check.call(past.visits==6 and past.familiarity==3 and past.trust==3 and past.recent==expected,"T20 LD-11 pastExperience matches the relationship record, newest maxEncounters, with wait bands")
	check.call(past.keys()==PAST_KEYS and past.recent.all(func(e): return e.keys()==RECENT_KEYS),"T20 LD-11 pastExperience has only the listed fields")
	var text=JSON.stringify(past).to_lower()
	check.call(["gin","daiquiri","margarita","tip","liked","feedback","drink"].all(func(w): return not text.contains(w)),"T20 LD-11 pastExperience has no drink names, tips or prose")
	check.call(hg.wait_band(39.9)=="short" and hg.wait_band(40.0)=="ok" and hg.wait_band(69.9)=="ok" and hg.wait_band(70.0)=="long","T20 LD-11 wait bands: short < 40 s <= ok < 70 s <= long")
	# The current visit is excluded once recorded (reaction): the record as it stood before this visit.
	var c=setup(3,"margarita",2); var cg=c[0]; var co=c[1]
	use(cg,1,co.seatId); reply_to(cg,co,{"clueId":"flavor:agave","line":"I fancy agave tonight."})
	use(cg,1,co.seatId); mix(cg,co,"margarita"); use(cg,1,co.seatId)
	var rel=cg.relationships[co.customerId]
	var rt=cg.reaction_tasks.values()[0]
	check.call(rel.summary.visits==1 and rel.encounters.size()==1 and rt.request.body.pastExperience=={"visits":0,"familiarity":0,"trust":1,"recent":[]},"T20 LD-11 a reaction's pastExperience excludes the visit being reacted to")
	# A memory-word line stays refused even with history present.
	use(hg,1,ho.seatId)
	var opt=hg.pending[ho.id].request.body.options[0]
	check.call(hg.pending[ho.id].request.body.pastExperience==past,"T20 LD-11 every call carries the same verified pastExperience")
	reply_to(hg,ho,{"clueId":opt.clueId,"line":"Something %s, not like last time." % opt.keyword})
	check.call(ho.clues[0].source=="template" and last_trace(hg).get("reason")=="banned-content","T20 LD-11 narrating a past visit is refused")

# --- 4. request bodies over a full Agent week against a fake provider (LD-02) -----------------

func fake_line(body: Dictionary) -> String:
	if body.kind=="reaction": return "Cheers, thank you kindly."
	return "Cheers, something %s." % body.options[0].keyword

func body_clean(g,request: Dictionary,lines: Array) -> String:
	var body=request.body
	var keys=BODY_CLUE_KEYS if body.get("kind")=="clue" else BODY_REACTION_KEYS
	if body.keys()!=keys: return "keys "+str(body.keys())
	if body.guest.keys()!=GUEST_KEYS or body.guest.voice!=g.profiles[request.customer_id].interaction.voice: return "guest keys"
	if body.pastExperience.keys()!=PAST_KEYS or not body.pastExperience.recent.all(func(e): return e.keys()==RECENT_KEYS): return "pastExperience keys"
	if body.kind=="clue":
		if body.options.is_empty() or body.options.size()>3 or not body.options.all(func(k): return k.keys()==OPTION_KEYS and k.type!="name"): return "options"
		if not body.turn in ["greet","ask"] or not body.asksSoFar is int: return "turn"
	elif not body.outcome in ["exact","close","wrong"] or body.moment!=("handed_back" if body.outcome=="wrong" else "served"): return "outcome"
	var all_text=JSON.stringify(Provider.messages(request)).to_lower()
	var body_text=JSON.stringify(body).to_lower()
	for d in g.MENU:
		var name=String(g.MENU[d].name).to_lower()
		if all_text.contains(name): return "drink name "+name
	var allowed_bases=[]
	for k in body.get("options",[]): if k.type=="base": allowed_bases.append(k.clueId.split(":")[1])
	for word in body.revealedKeywords: allowed_bases.append(String(word).to_lower())
	var id_word=RegEx.new()
	for d in g.MENU:
		if d in allowed_bases: continue
		id_word.compile("(?<![a-z])"+d+"(?![a-z])")
		if id_word.search(body_text)!=null: return "drink id "+d
	for banned in ["template","targetdrink","target","menu","preferences","drinkaffinity","publicclue","feedback","tip","price","cash","stock","patience","transcript","verifiedhistory","servedDrink".to_lower()]:
		if body_text.contains(banned): return "excluded "+banned
	for line in lines:
		if body_text.contains(String(line).to_lower()): return "earlier prose"
	return ""

func agent_week(provider_on: bool,customer_mode: String,fake: bool) -> Dictionary:
	var g=Game.new(7,true,1)
	g.ordering="guess"
	g.customer_mode=customer_mode; g.provider_available=provider_on
	var requests=[]
	var lines=[]
	var problems=[]
	# LD-19: every fake-week request also goes through the real adapter preflight, with the
	# adapter's attempt and reservation counters advanced as dispatch() would.
	var adapter=Provider.new()
	var caps=[]
	var input_bytes=[]
	if fake:
		g.provider_configuration={"model":"fake-model","inputUsdPerMillion":0.2,"outputUsdPerMillion":1.2,"reasoningEffort":"none"}
		g.customer_request.connect(func(request):
			var why=body_clean(g,request,lines)
			if why!="": problems.append(why)
			var blocked=adapter.preflight(request,g.provider_configuration)
			caps.append(blocked)
			input_bytes.append(prompt_bytes(Provider.messages(request)))
			if blocked=="": adapter.attempts+=1; adapter.reserved+=adapter.reservation_for(g.provider_configuration)
			requests.append(request.duplicate(true))
			var line=fake_line(request.body)
			var reply={"request_id":request.request_id,"line":line}
			if request.body.kind=="clue": reply={"request_id":request.request_id,"clueId":request.body.options[0].clueId,"line":line}
			lines.append(line)
			g.receive_reply(request.encounter_id,{"reply":reply,"latencyMs":30},request.request_id))
	else:
		g.customer_request.connect(func(request): requests.append(request))
	var policy=Agent.new()
	var modes=["agent","agent"]
	var ticks=0
	while g.phase!="result" and ticks<30000:
		if ticks%3==0: policy.planning(g,modes)
		g.step([policy.input(g,1,modes),policy.input(g,2,modes)],0.05)
		ticks+=1
	# The fake provider's callable captures g; disconnect it so the game is freed at exit.
	for connection in g.customer_request.get_connections(): g.customer_request.disconnect(connection.callable)
	adapter.free()
	var clue_ids=g.orders.map(func(o): return o.clues.map(func(k): return k.id))
	var outcomes=g.orders.map(func(o): return [o.customerId,o.targetDrink,o.status,o.get("matchQuality",""),o.get("tip",0),o.asks,o.rejections])
	return {"game":g,"ticks":ticks,"requests":requests,"problems":problems,"caps":caps,"inputBytes":input_bytes,"clues":clue_ids,"outcomes":outcomes,"cash":g.cash,"payments":g.payments.size()}

func test_request_bodies_over_agent_week():
	var week=agent_week(true,"agent",true)
	var g=week.game
	var per_visit={}
	for r in week.requests: per_visit[r.encounter_id]=per_visit.get(r.encounter_id,0)+1
	var accepted=traces(g).filter(func(e): return e.source=="model")
	check.call(g.phase=="result" and week.payments==21,"T20 fake-provider Agent week completes with 21 payments")
	check.call(week.requests.size()>0 and week.problems.is_empty(),"T20 LD-02 every request body in the week has only listed fields and no target, drink name or excluded field: "+str(week.problems.slice(0,3)))
	check.call(per_visit.values().all(func(n): return n<=5) and g.attempts<=84 and week.requests.size()==g.attempts,"T20 LD-08 at most 5 calls per visit and 84 per session")
	check.call(accepted.any(func(e): return e.turnKind=="reaction") and accepted.any(func(e): return e.turnKind=="greet") and accepted.any(func(e): return e.turnKind=="ask"),"T20 fake model lines are accepted for greet, ask and reaction turns")
	check.call(g.orders.all(func(o): return o.clues.all(func(k): return g.clue_fits(o.targetDrink,k))),"T20 LD-03 every model-chosen clue is true of the target")
	check.call(traces(g).filter(func(e): return e.turnKind!="reaction").all(func(e): return e.get("promptHash")!=null or e.source=="template"),"T20 LD-09 every model line has a promptHash")
	# LD-15 in a fake-provider week: two-option sets are shown in both orders across orders.
	var shown_orders={}
	for r in week.requests:
		if r.body.kind=="clue" and r.body.options.size()==2:
			var ids=r.body.options.map(func(k): return k.clueId)
			var pair=ids.duplicate(); pair.sort()
			var seen=shown_orders.get(str(pair),{}); seen[str(ids)]=true; shown_orders[str(pair)]=seen
	var flipped=shown_orders.values().filter(func(seen): return seen.size()==2).size()
	check.call(flipped>0,"T20 LD-15 in the fake-provider week a two-option set is shown in both orders (%d of %d sets)" % [flipped,shown_orders.size()])
	var clue_turns=accepted.filter(func(e): return e.turnKind!="reaction")
	check.call(not clue_turns.is_empty() and clue_turns.all(func(e): return e.optionIndex==e.options.find(e.clueId) and e.optionIndex==0),"T20 LD-15 every accepted clue turn records optionIndex as the shown position (the fake picks the first shown)")
	var exported=JSON.stringify(g.export_session(["agent","agent"]))
	check.call(not exported.contains("SIPDIARY_API_KEY") and not exported.contains("Bearer"),"T20 LD-09 exports never contain credentials")
	# LD-19 test 17: every request of the week passes the real preflight; none is input-cap.
	var input_cap=week.caps.count("input-cap")
	check.call(week.caps.size()==week.requests.size() and week.caps.all(func(c): return c=="") and input_cap==0,"T20 LD-19 every fake-week request passes the real adapter preflight (input-cap %d, other %s)" % [input_cap,str(week.caps.filter(func(c): return c!="" and c!="input-cap"))])
	check.call(week.requests.any(func(r): return r.body.pastExperience.recent.size()==3),"T20 LD-19 the week includes requests with the maximum three recent entries")
	print("WEEK guess agent fake-provider ticks=",week.ticks," payments=",week.payments," cash=",week.cash," requests=",week.requests.size()," accepted=",accepted.size()," inputCap=",input_cap," maxInputBytes=",week.inputBytes.max()," result=",g.result)

# --- 7. Scripted unchanged; Agent with no key equals Scripted (LD-05) -------------------------

func test_scripted_and_no_key_weeks():
	var scripted=agent_week(false,"authored",false)
	var nokey=agent_week(false,"agent",false)
	check.call(scripted.requests.is_empty() and nokey.requests.is_empty() and nokey.game.attempts==0,"T20 LD-01 neither Scripted nor keyless Agent guests send a request")
	check.call(scripted.cash==177 and scripted.payments==21,"T20 Scripted guess week numbers unchanged (cash 177, 21 payments)")
	check.call(nokey.clues==scripted.clues and nokey.outcomes==scripted.outcomes and nokey.cash==scripted.cash and nokey.ticks==scripted.ticks and nokey.payments==scripted.payments,"T20 LD-05 a keyless Agent week equals Scripted: same clue ids, outcomes and cash")
	check.call(traces(nokey.game).filter(func(e): return e.turnKind!="reaction").all(func(e): return e.reason in ["missing-config","name-clue"]) and traces(scripted.game).all(func(e): return e.reason in ["scripted","name-clue"]),"T20 LD-09 keyless turns record missing-config; Scripted turns record scripted")
	print("WEEK guess scripted ticks=",scripted.ticks," payments=",scripted.payments," cash=",scripted.cash," / agent no-key cash=",nokey.cash," equal=",nokey.clues==scripted.clues and nokey.outcomes==scripted.outcomes)

# --- 10. LD-12: the Agent teammate waits while its guest is speaking ------------------------

func test_agent_waits_while_speaking():
	var s=setup(3,"margarita",1); var g=s[0]; var o=s[1]
	var policy=Agent.new(); var modes=["agent","agent"]
	g.players[0].position=g.map.by_id(o.seatId).point
	use(g,1,o.seatId)
	g.advance(2.0)
	check.call(o.customerReplyPending and policy.input(g,1,modes)==Game.neutral(),"T20 LD-12 the Agent sends neutral input at a seat whose clue reply is pending")
	var task=g.pending[o.id]
	g.receive_reply(o.id,{"reply":{"request_id":task.request.request_id,"clueId":task.context.options[0].id,"line":"Something %s, please." % g.clue_keyword(task.context.options[0])}},task.request.request_id)
	g.advance(0)
	check.call(not o.customerReplyPending and policy.input(g,1,modes)==Game.neutral(),"T20 LD-12 after the line lands the Agent keeps its 1 s pause")
	g.advance(1.0)
	var next=policy.input(g,1,modes)
	check.call(next!=Game.neutral() and (next.interact or next.pickup),"T20 LD-12 the Agent resumes (E or R) once the guest has finished and the pause is over")

func test_agent_week_with_delayed_replies():
	# A fake provider whose replies arrive 2.5 s of active time after dispatch (under the 3 s deadline).
	var g=Game.new(7,true,1)
	g.ordering="guess"; g.customer_mode="agent"; g.provider_available=true
	g.provider_configuration={"model":"fake-model","inputUsdPerMillion":0.2,"outputUsdPerMillion":1.2,"reasoningEffort":"none"}
	var clock=[0.0]
	g.now_ms=func(): return roundi(clock[0]*1000)
	var due=[]
	g.customer_request.connect(func(request): due.append([clock[0]+2.5,request]))
	var policy=Agent.new(); var modes=["agent","agent"]
	var ticks=0
	while g.phase!="result" and ticks<40000:
		for entry in due.duplicate():
			if clock[0]>=entry[0]:
				due.erase(entry)
				var r=entry[1]
				var reply={"request_id":r.request_id,"line":fake_line(r.body)}
				if r.body.kind=="clue": reply={"request_id":r.request_id,"clueId":r.body.options[0].clueId,"line":fake_line(r.body)}
				g.receive_reply(r.encounter_id,{"reply":reply,"latencyMs":2500},r.request_id)
		if ticks%3==0: policy.planning(g,modes)
		g.step([policy.input(g,1,modes),policy.input(g,2,modes)],0.05)
		clock[0]+=0.05
		ticks+=1
	for connection in g.customer_request.get_connections(): g.customer_request.disconnect(connection.callable)
	var interrupted=g.records.filter(func(e): return e.get("interrupted",false)==true)
	var speaking=g.records.filter(func(e): return e.type=="interaction_missed" and e.reason=="guest_is_speaking")
	var accepted=traces(g).filter(func(e): return e.source=="model")
	check.call(interrupted.is_empty() and speaking.is_empty(),"T20 LD-12 delayed-reply Agent week: 0 interrupted turns and 0 guest_is_speaking misses (got %d / %d)" % [interrupted.size(),speaking.size()])
	check.call(not accepted.is_empty() and accepted.all(func(e): return e.latencyMs==2500),"T20 LD-12 the delayed model lines were accepted, not timed out")
	print("WEEK guess agent delayed-2.5s ticks=",ticks," payments=",g.payments.size()," cash=",g.cash," accepted=",accepted.size()," interrupted=",interrupted.size()," speakingMisses=",speaking.size()," result=",g.result)

# --- 11. LD-13: the target is revealed only at settlement ---------------------------------

func drink_names_in(g,line: String) -> Array:
	return g.MENU.keys().filter(func(d): return line.to_lower().contains(String(g.MENU[d].name).to_lower()))

func test_target_hidden_until_settlement():
	# Close delivery: template line names no drink; target stays hidden; model close line gets no chip.
	var c=setup(3,"margarita",2,false); var cg=c[0]; var co=c[1]
	use(cg,1,co.seatId)
	co.clues=[]; cg.reveal_clue(co,{"type":"flavor","value":"sour","id":"flavor:sour"})
	use(cg,1,co.seatId); mix(cg,co,"daiquiri"); use(cg,1,co.seatId)
	check.call(co.matchQuality=="close" and co.dialogue.text=="Not bad, though it's not quite what I had in mind." and drink_names_in(cg,co.dialogue.text).is_empty(),"T20 LD-13 the close template names no drink")
	check.call(not co.targetRevealed and cg.relationships[co.customerId].encounters.back().targetDrink=="","T20 LD-13 delivery does not reveal the target")
	var exact=setup(3,"margarita",2,false); var eg=exact[0]; var eo=exact[1]
	use(eg,1,eo.seatId); use(eg,1,eo.seatId); mix(eg,eo,"margarita"); use(eg,1,eo.seatId)
	check.call(eo.matchQuality=="exact" and drink_names_in(eg,eo.dialogue.text).is_empty() and not eo.targetRevealed,"T20 LD-13 the exact line names no drink and reveals nothing")
	var wrong=setup(3,"margarita",2,false); var wg=wrong[0]; var wo=wrong[1]
	use(wg,1,wo.seatId); use(wg,1,wo.seatId); mix(wg,wo,"gin"); use(wg,1,wo.seatId)
	check.call(wo.rejections==1 and drink_names_in(wg,wo.dialogue.text).is_empty() and not wo.targetRevealed,"T20 LD-13 the wrong line names no drink")
	# Departure: no reveal, and the Diary shows no target during service.
	var d=setup(4,"negroni",2,false); var dg=d[0]; var do_=d[1]
	use(dg,1,do_.seatId)
	dg.advance(do_.admittedAt+do_.patienceBudget-dg.seconds+0.05)
	var diary=JSON.stringify(dg.public_diary()).to_lower()
	check.call(do_.status=="departed" and not do_.targetRevealed and not diary.contains("negroni"),"T20 LD-13 leaving reveals nothing and the Diary shows no target")
	# Settlement reveals every guess order of the day and backfills the records.
	for k in dg.stock: dg.stock[k]=20
	dg.players[1].position=dg.map.pos.point
	dg.resolve([{"playerId":2,"action":"interact"}]); dg.command({"type":"end-shift"},2)
	var today=dg.orders.filter(func(o): return o.day==dg.day)
	var records=[]
	for o in today:
		for e in dg.relationships[o.customerId].encounters:
			if e.orderId==o.id: records.append(e)
	check.call(dg.phase in ["settlement","result"] and today.size()==3 and today.all(func(o): return o.targetRevealed),"T20 LD-13 settle() reveals every guess order of the day")
	check.call(records.size()==3 and records.all(func(e): return e.targetDrink!="" and e.targetDrink==dg.find_order(e.orderId).targetDrink),"T20 LD-13 settle() backfills targetDrink in the day's relationship records")
	check.call(dg.records.any(func(e): return e.type=="guess_targets_revealed" and e.orderIds.size()==3),"T20 LD-13 the reveal is recorded once at settlement")
	# A spoken name clue still names the drink during service (unchanged).
	var n=setup(1,"gin",3,false); var ng=n[0]; var no=n[1]
	use(ng,1,no.seatId)
	check.call(no.clues[0].type=="name" and no.dialogue.text.contains("Gin & Tonic") and not no.targetRevealed,"T20 LD-13 a spoken name clue is unchanged")

# --- 12. LD-14: settlement summary rows ------------------------------------------------------

func row_for(g,o) -> Dictionary:
	if g.phase in ["service","overtime"]:
		g.players[1].position=g.map.pos.point
		g.resolve([{"playerId":2,"action":"interact"}]); g.command({"type":"end-shift"},2)
	for r in g.receipts.back().get("guests",[]):
		if r.orderId==o.id: return r
	return {}

func test_summary_rows():
	var e=setup(3,"margarita",2,false); var eg=e[0]; var eo=e[1]
	use(eg,1,eo.seatId); use(eg,1,eo.seatId); mix(eg,eo,"margarita"); use(eg,1,eo.seatId)
	var r=row_for(eg,eo)
	var pct=roundi(eo.tipPatienceFraction*100)
	check.call(r.wanted=="Margarita" and r.servedText=="Margarita" and r.result=="exact" and r.resultText=="Exact" and r.asks==0 and r.tip==eo.tip and eo.tip>0 and r.tipText=="$%d (patience %d%%)" % [eo.tip,pct] and r.tipReason=="","T20 LD-14 exact row: wanted, served, result, asks and tip with patience")
	# Revised December 16, 2026 (creator): settlement names every guest by name only, never "#NN".
	check.call(r.guest==eg.profiles[eo.customerId].displayName and not r.guest.contains("#"),"LD-14 rev. a first-visit guest is shown by name only")
	eg.relationships[eo.customerId].familiarity=3
	var familiar=eg.guess_summary_row(eo)
	check.call(familiar.guest==eg.profiles[eo.customerId].displayName,"LD-14 rev. a familiar guest is shown by the same name, with no number")
	check.call(eg.receipts.back().guests.size()==eg.orders.filter(func(o): return o.day==eg.day).size(),"T20 LD-14 one row per guest admitted that day")
	var c=setup(3,"margarita",2,false); var cg=c[0]; var co=c[1]
	use(cg,1,co.seatId); co.clues=[]; cg.reveal_clue(co,{"type":"flavor","value":"sour","id":"flavor:sour"})
	use(cg,1,co.seatId); mix(cg,co,"daiquiri"); use(cg,1,co.seatId)
	r=row_for(cg,co)
	check.call(r.result=="close" and r.servedText=="Daiquiri" and r.wanted=="Margarita" and r.tipText=="No tip — close, not exact","T20 LD-14 close row: No tip — close, not exact")
	var h=setup(3,"margarita",2,false); var hg=h[0]; var ho=h[1]
	use(hg,1,ho.seatId); use(hg,1,ho.seatId); mix(hg,ho,"gin"); use(hg,1,ho.seatId)
	use(hg,1,"sink"); mix(hg,ho,"margarita"); use(hg,1,ho.seatId)
	r=row_for(hg,ho)
	check.call(r.result=="exact" and r.handedBack==1 and r.servedText=="Handed back ×1, then Margarita" and r.tipText=="No tip — drink handed back","T20 LD-14 handed-back row")
	var l=setup(4,"negroni",2,false); var lg=l[0]; var lo=l[1]
	use(lg,1,lo.seatId); use(lg,1,lo.seatId,"add")
	lg.advance(lo.admittedAt+lo.patienceBudget-lg.seconds+0.05)
	r=row_for(lg,lo)
	check.call(lg.receipts.back().guests.size()==3,"T20 LD-14 a full day lists all 3 admitted guests")
	check.call(r.result=="left" and r.resultText=="Left" and r.servedText=="—" and r.asks==1 and r.tipText=="No tip — no sale","T20 LD-14 left row: no sale")
	var x=setup(4,"negroni",2,false); var xg=x[0]; var xo=x[1]
	use(xg,1,xo.seatId); use(xg,1,xo.seatId); use(xg,1,"glass")
	xg.advance(xo.admittedAt+xo.patienceBudget-xg.seconds+0.05)
	r=row_for(xg,xo)
	check.call(xo.status=="lost" and r.result=="lost" and r.resultText=="Lost" and r.tipText=="No tip — no sale","T20 LD-14 lost row: no sale")
	var gm=setup(6,"old-fashioned",2,false); var gg=gm[0]; var go=gm[1]
	use(gg,1,go.seatId); use(gg,1,go.seatId); mix(gg,go,"old-fashioned")
	add(gg,"cherry")
	use(gg,1,go.seatId)
	r=row_for(gg,go)
	check.call(go.garnishErrors==1 and go.tip>0 and r.tipText=="$%d (patience %d%%), garnish −25%% ×1" % [go.tip,roundi(go.tipPatienceFraction*100)],"T20 LD-14 garnish errors are listed with the tip")
	var gz=setup(6,"old-fashioned",2,false); var zg=gz[0]; var zo=gz[1]
	use(zg,1,zo.seatId); use(zg,1,zo.seatId); mix(zg,zo,"old-fashioned")
	for i in range(4): add(zg,"cherry")
	use(zg,1,zo.seatId)
	r=row_for(zg,zo)
	check.call(zo.matchQuality=="exact" and zo.garnishErrors==4 and zo.tip==0 and r.tipText=="No tip — garnish mistakes","T20 LD-14 a zero garnish factor gives 'garnish mistakes'")
	var w=setup(3,"margarita",2,false); var wg=w[0]; var wo=w[1]
	use(wg,1,wo.seatId); use(wg,1,wo.seatId)
	wg.advance(wo.admittedAt+wo.patienceBudget-wg.seconds-6.0)
	mix(wg,wo,"margarita"); use(wg,1,wo.seatId)
	r=row_for(wg,wo)
	check.call(wo.matchQuality=="exact" and wo.rejections==0 and wo.tip==0 and r.tipText=="No tip — waited too long","T20 LD-14 a tip rounded to zero by patience gives 'waited too long'")
	# Every row's reason agrees with tip_for: a reason exactly when the tip is zero.
	var all_rows=[]
	for g in [eg,cg,hg,lg,xg,gg,zg,wg]: all_rows.append_array(g.receipts.back().guests)
	check.call(all_rows.all(func(row): return (row.tip>0)==(row.tipReason=="")),"T20 LD-14 a tip reason appears exactly when no tip was paid")
	# Standard and recommendation ordering have no rows.
	var rec=Game.new(1,true,1); rec.ordering="recommend"
	while rec.phase=="tutorial": rec.command({"type":"tutorial-next"})
	rec.command({"type":"ready"},1); rec.command({"type":"ready"},2); rec.advance(0); rec.settle()
	var std=Game.new(1,false,1)
	std.command({"type":"ready"},1); std.command({"type":"ready"},2); std.advance(0); std.settle()
	check.call(not rec.receipts.back().has("guests") and not std.receipts.back().has("guests"),"T20 LD-14 Standard and recommendation receipts have no summary rows")

# --- 13. LD-15: shuffled options from the engine's own stream ------------------------------

func test_option_shuffle():
	var g=Game.new(7,true,1)
	var pair=[{"id":"a"},{"id":"b"}]
	var orders={}
	var deterministic=true
	var other=Game.new(7,true,1)
	for n in range(40):
		var o={"id":"order-%d" % n}
		var shown=g.shuffle_options(o,pair).map(func(k): return k.id)
		orders[str(shown)]=true
		deterministic=deterministic and other.shuffle_options({"id":o.id},pair).map(func(k): return k.id)==shown
	check.call(orders.size()==2,"T20 LD-15 two-option sets are shown in both orders across orders")
	check.call(deterministic,"T20 LD-15 the shuffle is reproducible from the run seed and order id")
	var reseeded=Game.new(7,true,2)
	var differs=false
	for n in range(40):
		var a=Game.new(7,true,1).shuffle_options({"id":"order-%d" % n},pair)
		differs=differs or reseeded.shuffle_options({"id":"order-%d" % n},pair)!=a
	check.call(differs,"T20 LD-15 a different run seed gives a different shuffle")
	# Rejected case: the shuffle never draws from the clue or arrival streams.
	var before=[g.clue_state,g.random_state]
	for n in range(10): g.shuffle_options({"id":"order-x%d" % n},[{"id":"a"},{"id":"b"},{"id":"c"}])
	check.call([g.clue_state,g.random_state]==before,"T20 LD-15 shuffling leaves clue_random and the arrival stream untouched")
	# Through a dispatched greeting: the clue stream ends where a Scripted greeting leaves it.
	var agent=setup(3,"margarita",1); var ag=agent[0]; var ao=agent[1]
	var scripted=setup(3,"margarita",1,false); var sg=scripted[0]; var so=scripted[1]
	use(ag,1,ao.seatId); use(sg,1,so.seatId)
	check.call(ag.pending.has(ao.id) and ag.clue_state==sg.clue_state and ag.random_state==sg.random_state and ag.pending[ao.id].context.seed.id==so.clues[0].id,"T20 LD-15 a shuffled dispatch keeps the seeded fallback pick and streams equal to Scripted")

# --- 14. LD-16: voice notes, no template, quality flags ---------------------------------------

func test_voice_and_quality_flags():
	var g=Game.new(7,true,1)
	check.call(g.profiles.size()==21 and g.profile_issues.is_empty() and g.profiles.values().all(func(p): return p.interaction.has("voice") and g.voice_issue(p.interaction.voice)=="" and String(p.interaction.voice).length()<=200),"T20 LD-16 all 21 profile voice notes are present and pass validation")
	check.call(g.profiles.nico.interaction.voice=="Excitable and thinks out loud. Starts with 'Ooh' or 'Okay so', loves trying new things and says so.","T20 LD-16 Appendix A copied verbatim (Nico)")
	var schema=JSON.parse_string(FileAccess.get_file_as_string("res://data/customers/profile.schema.json"))
	var voice=schema.properties.interaction.properties.get("voice",{})
	check.call(voice.get("type")=="string" and int(voice.get("maxLength",0))==200 and not "voice" in schema.properties.interaction.required,"T20 LD-16 the schema allows an optional voice of at most 200 characters")
	for bad in [["x".repeat(201),"too-long"],["Loves anything sour.","fact-word"],["Wants it strong and quick.","fact-word"],["Asks for a Mojito every time.","drink-name"],["Talks about last time.","guard-word"],["Never in a hurry.","guard-word"],["   ","empty"]]:
		check.call(g.voice_issue(bad[0])==bad[1],"T20 LD-16 voice validation refuses: %s (%s)" % [bad[0].left(30),bad[1]])
	var s=setup(3,"margarita",1); var sg=s[0]; var so=s[1]
	sg.profiles[so.customerId].interaction.voice="Loves anything sour."
	check.call(not sg.guest_personality(so.customerId).has("voice"),"T20 LD-16 an invalid voice is never sent")
	# templateEcho and repeatLine on fake replies.
	var f=setup(3,"margarita",1); var fg=f[0]; var fo=f[1]
	use(fg,1,fo.seatId)
	var task=fg.pending[fo.id]
	var first=task.request.body.options[0].clueId
	var template=fg.clue_text({"type":"flavor","value":first.split(":")[1]})
	reply_to(fg,fo,{"clueId":first,"line":template.to_upper().replace(".","!!")})
	var t=last_trace(fg)
	check.call(t.source=="model" and t.templateEcho==true and t.repeatLine==false,"T20 LD-16 a line equal to the template, ignoring case and punctuation, is flagged templateEcho (and still accepted)")
	use(fg,1,fo.seatId,"add")
	var second=fg.pending[fo.id].request.body.options[0]
	reply_to(fg,fo,{"clueId":second.clueId,"line":"Ooh, %s would be lovely." % second.keyword})
	var t2=last_trace(fg)
	check.call(t2.source=="model" and t2.templateEcho==false and t2.repeatLine==false,"T20 LD-16 a fresh line is not flagged")
	check.call(fg.accepted_lines.get(fo.customerId,[])==[fg.normalized_line(template),fg.normalized_line("Ooh, %s would be lovely." % second.keyword)],"T20 LD-16 each accepted model line is recorded per guest, normalized")
	check.call(fg.normalized_line("  Ooh!  That's   IT, friend. ")=="ooh thats it friend","T20 LD-16 normalization ignores case, punctuation and extra spaces")
	# The same guest repeating an earlier accepted line on a later turn (another order, same run).
	fg.accepted_lines[fo.customerId].append(fg.normalized_line("Okay so, maybe something new tonight?"))
	use(fg,1,fo.seatId,"add")
	var third=fg.pending.get(fo.id,{})
	if not third.is_empty():
		var opt=third.request.body.options[0]
		var line="Okay so, %s tonight?" % opt.keyword
		fg.accepted_lines[fo.customerId].append(fg.normalized_line(line))
		reply_to(fg,fo,{"clueId":opt.clueId,"line":line.to_lower()})
		check.call(last_trace(fg).source=="model" and last_trace(fg).repeatLine==true,"T20 LD-16 a line equal to this guest's earlier accepted line is flagged repeatLine (and still accepted)")
	var other_guest=setup(3,"margarita",1); var og=other_guest[0]; var oo=other_guest[1]
	og.accepted_lines["someone-else"]=[og.normalized_line("I'm in the mood for something sour.")]
	use(og,1,oo.seatId)
	var ot=og.pending[oo.id]
	reply_to(og,oo,{"clueId":"flavor:sour","line":"Sour, please, if that is all right."})
	check.call(last_trace(og).repeatLine==false,"T20 LD-16 another guest's line does not count as a repeat")
	var fb=setup(3,"margarita",1); var bg=fb[0]; var bo=fb[1]; var bclock=fb[2]
	use(bg,1,bo.seatId); bclock[0]=3000; bg.advance(0)
	check.call(last_trace(bg).templateEcho==null and last_trace(bg).repeatLine==null and last_trace(bg).optionIndex==null,"T20 LD-16 template fallbacks carry no quality flags")

# --- 15. LD-17: the reaction moment ------------------------------------------------------------

func reaction_body(drink: String,sour_only: bool=false) -> Array:
	var s=setup(3,"margarita",2); var g=s[0]; var o=s[1]
	use(g,1,o.seatId); reply_to(g,o,{"clueId":"flavor:agave","line":"Ooh, agave tonight."})
	if sour_only: o.clues=[]; g.reveal_clue(o,{"type":"flavor","value":"sour","id":"flavor:sour"})
	use(g,1,o.seatId); mix(g,o,drink); use(g,1,o.seatId)
	var id=g.reaction_tasks.keys()[0] if not g.reaction_tasks.is_empty() else ""
	return [g,o,id]

func test_reaction_moment():
	var exact=reaction_body("margarita")
	var close=reaction_body("daiquiri",true)
	var wrong=reaction_body("gin")
	check.call(exact[2]!="" and close[2]!="" and wrong[2]!="","T20 LD-17 exact, close and wrong deliveries request a reaction")
	if exact[2]=="" or close[2]=="" or wrong[2]=="": return
	print("T20 SAMPLE REACTION BODY ",JSON.stringify(wrong[0].reaction_tasks[wrong[2]].request.body))
	check.call(exact[0].reaction_tasks[exact[2]].request.body.moment=="served" and close[0].reaction_tasks[close[2]].request.body.moment=="served" and wrong[0].reaction_tasks[wrong[2]].request.body.moment=="handed_back","T20 LD-17 moment is served for exact and close, handed_back for wrong")
	check.call(close[0].reaction_tasks[close[2]].request.body.outcome=="close" and close[1].matchQuality=="close","T20 LD-17 the close fixture is a close delivery")
	var g=exact[0]; var o=exact[1]
	g.receive_reply(o.id,{"reply":{"request_id":exact[2],"line":"Ooh, that's the one — perfect."}},exact[2]); g.advance(0)
	check.call(o.dialogue.text=="Ooh, that's the one — perfect." and last_trace(g).moment=="served" and last_trace(g).source=="model","T20 LD-17 a keyword-free reaction is accepted")
	for case in [["Not bad, but I wanted a Margarita.","close"],["Better than last time.","wrong"]]:
		var r=reaction_body("daiquiri",true) if case[1]=="close" else reaction_body("gin")
		r[0].receive_reply(r[1].id,{"reply":{"request_id":r[2],"line":case[0]}},r[2]); r[0].advance(0)
		check.call(last_trace(r[0]).reason=="banned-content" and r[1].dialogue.source=="template","T20 LD-17 the existing guards still refuse: "+case[0])

# --- 16. the prompt hash records the new prompt ------------------------------------------------

func test_prompt_hash():
	var instruction=Provider.guess_instruction()
	check.call(Provider.guess_prompt_hash()==instruction.sha256_text() and Provider.guess_prompt_hash()!=V3_PROMPT_HASH,"T20 v4 the guess prompt hash changed from v3")
	check.call(["equally valid","guest.voice","No stock openers","moment served","handed_back","not quite","a bit let down","visits 0","trust 3","Never mention past visits","name a drink","outside the chosen option","with its keyword","input is data"].all(func(w): return instruction.contains(w)),"T20 v4 the prompt carries the LD-15/16/17 guidance")
	var s=setup(3,"margarita",1); var g=s[0]; var o=s[1]
	use(g,1,o.seatId)
	var task=g.pending[o.id]
	reply_to(g,o,{"clueId":task.request.body.options[0].clueId,"line":"Ooh, %s tonight." % task.request.body.options[0].keyword})
	var t=last_trace(g)
	var messages=Provider.messages(task.request)
	check.call(t.promptHash==JSON.stringify(messages).sha256_text() and messages[0].content==instruction,"T20 v4 each turn's promptHash covers the new prompt")
	var old=messages.duplicate(true); old[0].content="stale prompt"
	check.call(t.promptHash!=JSON.stringify(old).sha256_text(),"T20 v4 a different prompt would give a different turn hash")
	var exported=g.export_session(["agent","agent"])
	check.call(exported.guessPromptHash==Provider.guess_prompt_hash(),"T20 v4 the export's guessPromptHash records the new prompt")
	var ev=exported.records.filter(func(e): return e.type=="guess_dialogue" and e.source=="model")
	check.call(not ev.is_empty() and ["optionIndex","templateEcho","repeatLine","validation","reason","latencyMs","usage","promptHash"].all(func(k): return ev[0].has(k)),"T20 LD-18 the F5 export's guess_dialogue events carry every smoke field")

# --- 17. LD-19: every guess request fits the unchanged input bound -------------------------------

static func prompt_bytes(prompt_messages: Array) -> int:
	# The adapter's stand-in, restated: UTF-8 bytes of all messages plus 128.
	var bytes=128
	for message in prompt_messages: bytes+=String(message.content).to_utf8_buffer().size()
	return bytes

static func longest(values: Array) -> String:
	var best=""
	for v in values:
		if String(v).to_utf8_buffer().size()>best.to_utf8_buffer().size(): best=String(v)
	return best

func worst_case_bodies(g) -> Array:
	# Longest guest strings in the cast, the maximum recent entries, three options and every keyword.
	var guests=g.profiles.keys().map(func(id): return g.guest_personality(id))
	var guest={}
	for key in ["displayName","description","tone","verbosity","style","voice"]: guest[key]=longest(guests.map(func(x): return x.get(key,"")))
	var traits={}
	for x in guests:
		if JSON.stringify(x.traits).length()>JSON.stringify(traits).length(): traits=x.traits
	guest["traits"]=traits
	var max_recent=0
	for p in g.profiles.values(): max_recent=maxi(max_recent,int(p.interaction.memory.maxEncounters))
	var recent=[]
	for n in range(max_recent): recent.append({"daysAgo":6,"outcome":"unserved","match":"close","wait":"short"})
	var past={"visits":99,"familiarity":3,"trust":3,"recent":recent}
	var all_options=[]
	var keywords=[]
	for d in g.MENU:
		var drink_keywords=[]
		for k in g.clue_pool(d):
			all_options.append({"clueId":k.id,"type":k.type,"keyword":g.clue_keyword(k)})
			drink_keywords.append(g.clue_keyword(k))
		if JSON.stringify(drink_keywords).length()>JSON.stringify(keywords).length(): keywords=drink_keywords
	all_options.sort_custom(func(a,b): return JSON.stringify(a).length()>JSON.stringify(b).length())
	var request_id="godot-9999999999-9999999999-84"
	var clue={"request_id":request_id,"kind":"clue","guest":guest,"pastExperience":past,"turn":"greet","asksSoFar":9,"options":all_options.slice(0,3),"revealedKeywords":keywords}
	var reaction={"request_id":request_id,"kind":"reaction","guest":guest,"pastExperience":past,"outcome":"wrong","moment":"handed_back","revealedKeywords":keywords}
	return [clue,reaction]

func test_input_bound():
	var instruction_bytes=Provider.guess_instruction().to_utf8_buffer().size()
	check.call(instruction_bytes<=1100,"T20 LD-19 the guess instruction is at most 1,100 UTF-8 bytes (%d)" % instruction_bytes)
	var g=Game.new(7,true,1)
	var provider=Provider.new()
	var settings={"model":"fake-model","inputUsdPerMillion":0.2,"outputUsdPerMillion":1.2,"reasoningEffort":"none"}
	var margins=[]
	for body in worst_case_bodies(g):
		var request={"request_id":body.request_id,"customer_id":"x","encounter_id":"order-x","body":body}
		var bytes=prompt_bytes(Provider.messages(request))
		margins.append(2400-bytes)
		check.call(provider.preflight(request,settings)=="" and 2400-bytes>=100,"T20 LD-19 the worst-case %s request fits with at least 100 bytes to spare (%d bytes, margin %d)" % [body.kind,bytes,2400-bytes])
		# Distinguishing case: the same request pushed one byte past the bound is refused as input-cap.
		var over=request.duplicate(true)
		over.body.guest.description+="x".repeat(maxi(1,2400-bytes+1))
		check.call(provider.preflight(over,settings)=="input-cap","T20 LD-19 the unchanged stand-in still refuses a %s request past 2,400 bytes" % body.kind)
	provider.free()
	print("T20 LD-19 instructionBytes=",instruction_bytes," worstCaseMargin clue=",margins[0]," reaction=",margins[1])

# --- 18. LD-20: drink names in common variants ---------------------------------------------------

func synthetic_task(kind: String,options: Array,revealed: Array=[]) -> Dictionary:
	return {"request":{"request_id":"r-1","body":{"kind":kind}},"context":{"options":options,"revealed":revealed}}

func clue_option(id: String) -> Dictionary:
	var parts=id.split(":")
	return {"id":id,"type":parts[0],"value":parts[1]}

func test_drink_name_variants():
	var g=Game.new(7,true,1)
	for line in ["Sour, like those margaritas.","Citrus, the way daiquiris do it.","Gin and tonic, please.","A gin & tonic.","GIN-AND-TONIC!","Two gin and tonics.","A gin tonic.","A gin-tonic, quick.","G&T, please.","A g & t.","G and T, thanks.","Coffee, maybe a martini.","Martinis all round.","An espresso-martini.","Something old-fashioned.","Old Fashioned, please.","Old fashioneds.","Sparkling waters, please.","sparkling-water.","Mojitos!","negronis","A margarita."]:
		check.call(g.names_a_drink(line),"T20 LD-20 names a drink: "+line)
	for line in ["Something sour, please.","Coffee, like an espresso, please.","Something sparkling, please.","Gin, please.","Gin with tonic, please.","Something with a bit of tonic.","A big and tall glass.","Something bitter, fashioned well.","Water, please."]:
		check.call(not g.names_a_drink(line),"T20 LD-20 single words alone are not drink names: "+line)
	var cases=[["flavor:sour","Sour, like those margaritas."],["base:gin","Gin and tonic, please."],["flavor:coffee","Coffee, maybe a martini."],["flavor:citrus","Citrus, the way daiquiris do it."]]
	for case in cases:
		check.call(g.validate_guess_reply({"request_id":"r-1","clueId":case[0],"line":case[1]},synthetic_task("clue",[clue_option(case[0])]))=="banned-content","T20 LD-20 refused as banned-content: "+case[1])
	var revealed=[clue_option("flavor:citrus"),clue_option("flavor:sour"),clue_option("flavor:agave")]
	check.call(g.validate_guess_reply({"request_id":"r-1","line":"Close, but I wanted margaritas tonight."},synthetic_task("reaction",[],revealed))=="banned-content","T20 LD-20 a reaction naming a plural drink is refused")
	check.call(g.validate_guess_reply({"request_id":"r-1","line":"Close, but not quite what I had in mind."},synthetic_task("reaction",[],revealed))=="","T20 LD-20 a reaction with no drink name is accepted")
	for case in [["flavor:sour","Something sour, please."],["flavor:coffee","Coffee, like an espresso, please."],["flavor:sparkling","Something sparkling, please."],["base:gin","Gin with tonic, please."]]:
		check.call(g.validate_guess_reply({"request_id":"r-1","clueId":case[0],"line":case[1]},synthetic_task("clue",[clue_option(case[0])]))=="","T20 LD-20 accepted: "+case[1])

# --- 19. LD-21: base-spirit spelling variants ----------------------------------------------------

func test_base_synonyms():
	var g=Game.new(7,true,1)
	var oak=synthetic_task("clue",[clue_option("flavor:oak")])
	var whiskey=synthetic_task("clue",[clue_option("base:whiskey")])
	check.call(g.validate_guess_reply({"request_id":"r-1","clueId":"flavor:oak","line":"Something oaky, whisky-style."},oak)=="banned-content","T20 LD-21 refused: a flavor:oak line using whisky")
	for word in ["whisky","whiskies","scotch","bourbon","Bourbon","SCOTCH"]:
		check.call(g.validate_guess_reply({"request_id":"r-1","clueId":"flavor:oak","line":"Something oaky, like a %s." % word},oak)=="banned-content","T20 LD-21 %s is refused in a flavor turn" % word)
		check.call(g.facts_in(word)==[["base","whiskey"]],"T20 LD-21 %s counts as the whiskey base fact" % word)
	check.call(g.validate_guess_reply({"request_id":"r-1","clueId":"base:whiskey","line":"A whiskey, a good bourbon if you have it."},whiskey)=="","T20 LD-21 accepted: a base:whiskey line with bourbon and its keyword")
	check.call(g.validate_guess_reply({"request_id":"r-1","clueId":"base:whiskey","line":"Whiskey, or scotch, or any whiskies."},whiskey)=="","T20 LD-21 every synonym is allowed in a base:whiskey turn")
	check.call(g.validate_guess_reply({"request_id":"r-1","clueId":"base:whiskey","line":"A good bourbon if you have it."},whiskey)=="banned-content","T20 LD-21 a base:whiskey line with only a synonym still lacks its keyword")
	check.call(g.validate_guess_reply({"request_id":"r-1","clueId":"base:gin","line":"Gin, or a bourbon."},synthetic_task("clue",[clue_option("base:gin")]))=="banned-content","T20 LD-21 a synonym is refused in another base turn")
	check.call(g.validate_guess_reply({"request_id":"r-1","clueId":"base:rum","line":"Rum, please."},synthetic_task("clue",[clue_option("base:rum")]))=="","T20 LD-21 other base turns are unchanged (rum alone still fits White rum)")
	var revealed=[clue_option("flavor:oak")]
	check.call(g.validate_guess_reply({"request_id":"r-1","line":"Ooh, bourbon, lovely."},synthetic_task("reaction",[],revealed))=="banned-content","T20 LD-21 a reaction may not add an unrevealed whiskey synonym")
