extends RefCounted
## Service animation only. All distances are logical screen pixels; no writes to game state.
const Room=preload("res://scripts/lounge.gd")
const VIEWS=preload("res://assets/bartender_views.png")
# Profiles contain a body and a reusable boot. Back views have two distinct boots.
const PROFILE=[
	{"origin":Vector2(349,590),"height":536.0,"cuts":[Rect2(175,49,300,457),Rect2(280,502,107,90)]},
	{"origin":Vector2(352,1224),"height":569.0,"cuts":[Rect2(174,650,305,500),Rect2(287,1146,106,81)]},
]
const BACK=[
	{"origin":Vector2(914,585),"height":532.0,"cuts":[Rect2(767,48,293,454),Rect2(827,495,87,92),Rect2(914,495,86,92)]},
	{"origin":Vector2(914,1224),"height":566.0,"cuts":[Rect2(748,650,329,500),Rect2(827,1145,87,82),Rect2(914,1145,88,82)]},
]
const RIG=[
	{
		"origin":Vector2(313,485),"scale":51.0/441,
		"feet":[Vector2(260,447),Vector2(369,447)],
		"shoulders":[Vector2(227,330),Vector2(396,325)],
		"hands":[Vector2(198,393),Vector2(430,389)],
		"cuts":[
			[222,436,235,441,265,449,299,455,296,478,281,489,222,489],
			[330,455,375,448,400,435,411,443,411,489,330,489],
			[165,309,226,304,253,318,243,364,227,389,214,418,165,418],
			[369,294,456,294,458,418,413,415,400,384,383,355],
			[137,50,460,50,460,290,375,294,384,348,400,383,414,428,389,447,354,455,310,458,261,454,232,444,215,422,225,391,245,356,254,310,137,295]
		]
	},{
		"origin":Vector2(754,485),"scale":51.0/481,
		"feet":[Vector2(697,452),Vector2(806,452)],
		"shoulders":[Vector2(678,337),Vector2(832,336)],
		"hands":[Vector2(646,397),Vector2(864,396)],
		"cuts":[
			[659,435,699,452,733,457,731,488,660,488],
			[772,457,811,452,839,438,845,490,772,490],
			[610,317,693,312,706,337,690,374,672,393,657,421,610,425],
			[805,311,896,318,896,426,851,421,836,395,818,370],
			[604,12,914,12,914,311,807,311,816,362,833,391,849,423,828,449,797,460,752,462,697,459,666,444,655,425,671,396,694,367,705,320,660,315,604,313]
		]
	}
]
const TIPS=["shaking","shaken","poured","shaker_emptied","discarded","water_discarded","washed"]
const POUR=["poured","shaker_emptied","discarded","water_discarded","washed"]
var parts=[]
var players=[]
func _init():
	for rig in RIG:
		var model=[]
		for cut in rig.cuts:
			var xy=PackedVector2Array()
			var uv=PackedVector2Array()
			for i in range(0,cut.size(),2):
				var pt=Vector2(cut[i],cut[i+1])
				xy.append((pt-rig.origin)*rig.scale)
				uv.append(pt/Room.CAST.get_size())
			model.append({"xy":xy,"uv":uv})
		parts.append(model)
	reset()

func reset():
	players.clear()
	for i in 2:
		players.append({"phase":i*PI,"pace":0.0,"facing":Vector2.DOWN,"action":"","begin":-10.0,"age":10.0,
			"target":Vector2.ZERO,"recipe":"","source":"","wet":false,"color":Color.WHITE,"side":1.0})

func travel(index:int,delta:Vector2,dt:float,reduced_motion:bool=false):
	var p=players[index]
	var distance=delta.length()*0.5
	var moving=distance>0.001
	if moving:
		var horizontal=absf(delta.x)
		var vertical=absf(delta.y)
		# Keep the current axis on nearly equal diagonals to avoid switching
		# poses from floating-point noise during physics movement.
		var use_horizontal=p.facing.x!=0 if is_equal_approx(horizontal,vertical) else horizontal>vertical
		p.facing=Vector2(signf(delta.x),0) if use_horizontal else Vector2(0,signf(delta.y))
	if reduced_motion:
		p.pace=0.0
		return
	if moving:
		p.phase=fposmod(p.phase+TAU*distance/30.0,TAU)
	p.pace=move_toward(p.pace,1.0 if moving else 0.0,dt*10.0)

func tint(parts_used:Dictionary,water:bool)->Color:
	if water: return Color("6fdafa")
	for pair in [["coffee_liqueur","995037"],["espresso","995037"],["campari","fc6352"],["lime","c3ea62"],["mint","74d19e"],["tonic","91ddff"]]:
		if parts_used.has(pair[0]): return Color(pair[1])
	return Color("ffab41")

func react(app,event:Dictionary):
	if app.reduced_motion or event.type!="interaction": return
	var i=int(event.playerId)-1
	var p=players[i]
	var a:String=event.action
	if a not in TIPS and a not in ["glass","shaker_picked_up","picked_up","water_glass_taken","iced","measured","water_filled","garnished","built","lifted"] and not a.begins_with("added_"):
		p.action=""
		return
	if a not in ["shaking","shaken"] or p.action not in ["shaking","shaken"] or app.anim-p.age>0.30:
		p.begin=app.anim
	p.age=app.anim
	p.action=a
	if a not in POUR: return
	var game=app.game
	var item=game.find_item(event.itemId)
	p.source=event.itemId
	p.recipe=item.get("recipe","")
	var liquid=item.get("consumed",{})
	if a=="shaker_emptied" and not game.discards.is_empty(): liquid=game.discards.back().waste
	p.wet=not liquid.is_empty() or a in ["water_discarded","poured","washed"] or p.recipe!=""
	p.color=tint(liquid,a in ["water_discarded","washed"])
	var cup=a=="poured"
	var r=game.map.by_id(event.holder if cup else "sink").rect
	var center=app.world(r.get_center())
	var here=app.world(game.players[i].position)
	p.target=center + (Vector2(7,-12) if cup else Vector2(clampf(here.x-center.x,-21,21),-4))
	p.side=1.0 if p.target.x>=here.x-7 else -1.0

func portion(app,i:int,n:int,pose:Transform2D):
	var data=parts[i][n]
	app.draw_set_transform_matrix(pose)
	app.draw_polygon(data.xy,PackedColorArray([Color.WHITE]),data.uv,Room.CAST)

func joint(pivot:Vector2,pin:Vector2,angle:float)->Transform2D:
	var result=Transform2D(angle,Vector2.ZERO)
	result.origin=pin-result.basis_xform(pivot)
	return result

func view_part(app,source:Rect2,view:Dictionary,pose:Transform2D,tint_color:Color=Color.WHITE):
	var scale_factor=51.0/view.height
	var dest=Rect2((source.position-view.origin)*scale_factor,source.size*scale_factor)
	app.draw_set_transform_matrix(pose)
	app.draw_texture_rect_region(VIEWS,dest,source,tint_color)

func draw_directional_body(app,i:int,anchor:Vector2,facing:Vector2,swing:float,lift:float,breath:float,lean:float):
	var side=facing.x!=0
	var view=PROFILE[i] if side else BACK[i]
	var mirror=-1.0 if facing==Vector2.LEFT else 1.0
	var pose=Transform2D(Vector2(mirror,0),Vector2.DOWN,anchor)
	var cuts=view.cuts
	var hip=Vector2(0,-8)
	var stride_bob=breath-1.4*lift
	if side:
		# The same boot supplies the far leg, with foreshortening and shadow.
		var far_boot=Transform2D(Vector2(0.84,0),Vector2(0,0.94),Vector2.ZERO)
		var far_leg=joint(hip,hip+Vector2(2.4,stride_bob-0.7+2.2*maxf(0,-swing)),0.56*swing)
		var near_leg=joint(hip,hip+Vector2(0,stride_bob+2.2*maxf(0,swing)),-0.56*swing)
		view_part(app,cuts[1],view,pose*far_leg*far_boot,Color("bcad9e"))
		view_part(app,cuts[1],view,pose*near_leg)
	else:
		for j in 2:
			var stride=swing*(-1.0 if j==0 else 1.0)
			var foot=Transform2D(Vector2.RIGHT,Vector2(0,1.0+0.18*lift),Vector2(0.2*stride,1.5*stride))
			view_part(app,cuts[j+1],view,pose*foot)
	var body=pose*joint(hip,hip+Vector2(0,stride_bob),lean*mirror)
	view_part(app,cuts[0],view,body)

# The register and both right-side seats share a vertical counter edge.
func beside_right_counter(app,i:int) -> bool:
	var pos:Rect2=app.game.map.pos.rect
	var p:Vector2=app.game.players[i].position
	return p.x>=pos.position.x-48 and p.x<pos.position.x and p.y>=pos.position.y-2*pos.size.y

func markers(app,at:Vector2,i:int,s:Dictionary):
	var offset=Vector2(-14,-56)
	if (at.y>306 and at.y<380) or (at.y>419 and at.x>177 and at.x<380): offset=Vector2(-48,-19)
	if beside_right_counter(app,i): offset=Vector2(-61,-21)
	if app.game.players[i].cabinetOpen:
		var other=app.game.players[1-i]
		if other.cabinetOpen and app.game.players[i].position.x>other.position.x:
			offset=Vector2(23 if s.is_empty() else 31,-15)
	var tint_color=Room.TEAL if i==0 else Room.CORAL
	app.lounge.banner(app,Rect2(at+offset,Vector2(28,16)),"P%d"%(i+1),11,tint_color)
	if s.get("kind","")!="shaker" or s.progress==0: return
	var start=at+Vector2(-21,-71 if offset.y<-20 else -54)
	if at.y>419: start=at+Vector2(-63,-35)
	app.harbor.box(app,Rect2(start,Vector2(42,12)),Room.DARK,Room.CREAM,6,1,2)
	for j in app.game.SHAKES_REQUIRED:
		var col=Color("86ffca") if s.shaken else Room.GOLD
		app.draw_circle(start+Vector2(5.25+4.5*j,6),1.85,col if j<s.progress else Color("537171"),true,-1,true)

func filling(id:String,t:float)->bool:
	for p in players:
		if p.action=="poured" and p.source==id and t-p.age<0.43: return true
	return false

func draw_player(app,at:Vector2,i:int,s:Dictionary):
	var p=players[i]
	var rig=RIG[i]
	var t:float=app.anim
	var elapsed:float=t-p.age
	var action:String="" if app.reduced_motion else p.action
	var pace:float=0.0 if app.reduced_motion else p.pace
	var cycle=sin(p.phase)
	var swing=cycle*pace
	var lift=absf(cycle)*pace
	var breath=0.0 if app.reduced_motion else sin(t*3.4+i)*0.55
	var anchor=Room.OFFSET+at+Vector2(0,12)
	var shaker=s.get("kind","")=="shaker"
	var shaking=action in ["shaking","shaken"] and shaker
	var power=smoothstep(0.0,0.05,t-p.begin)*(1.0-smoothstep(0.11,0.32,elapsed)) if shaking else 0.0
	var beat=sin((t-p.begin)*TAU*4.6)*power
	var pouring=action in POUR and elapsed<0.82
	var tilt=smoothstep(0.0,0.22,elapsed)*(1.0-smoothstep(0.55,0.79,elapsed)) if pouring else 0.0
	var vanish=pouring and action in ["discarded","water_discarded","washed"] and s.is_empty()
	var holding=not s.is_empty() or vanish
	var facing:Vector2=p.facing
	var arm_side=p.side if pouring else (-1.0 if facing==Vector2.LEFT else 1.0)
	# Carry the glass on the aisle side when facing along the right counter.
	if holding and not pouring and facing.x==0 and beside_right_counter(app,i):
		arm_side=-1.0
	var lean=0.055*swing+0.055*pace*facing.x-0.095*beat+arm_side*0.14*tilt
	var hips=Vector2(0,-5)
	var center=anchor+Vector2(swing*0.8,breath-1.7*lift+tilt*1.5)
	var upper=joint(hips,center+hips,lean)
	app.draw_set_transform(Room.OFFSET+at+Vector2(0,12),0,Vector2(1,0.34))
	for j in 3: app.draw_circle(Vector2.ZERO,17-j*3-lift,Color("45233444"),true,-1,true)
	app.draw_arc(Vector2.ZERO,19,0,TAU,48,Color("8cffe7") if i==0 else Color("ff947f"),3,true)
	var hand:Vector2
	if facing==Vector2.DOWN:
		hand=draw_front_body(app,i,rig,anchor,upper,swing,lift,arm_side,holding,power,beat,tilt)
	else:
		draw_directional_body(app,i,anchor,facing,swing,lift,breath,lean)
		var grip_offset=Vector2(arm_side*3.0,-14) if facing.x!=0 else Vector2(arm_side*13.0,-15)
		hand=anchor-Room.OFFSET+grip_offset+Vector2(0,breath-lift)
	app.draw_set_transform(Room.OFFSET)
	if holding:
		var bop=sin(clampf(elapsed/0.29,0.0,1.0)*PI) if action!="" and not shaking and not pouring else 0.0
		var pos=hand+Vector2(arm_side*(2+beat*2),-2-beat*1.5-bop*4)
		var angle=arm_side*0.08+0.06*swing+power*0.36+beat*0.64
		var amount=1.0
		if pouring:
			var near_side=p.target.y>=at.y-10
			var direction=-arm_side if near_side and absf(p.target.x-at.x)<21 else arm_side
			var height=12.0 if shaker else 9.0
			var high=Vector2(at.x+arm_side*19,minf(at.y-6.0,p.target.y-height-6))
			high.y=maxf(high.y,at.y-33)
			pos=pos.lerp(high,tilt)
			angle=lerpf(angle,direction*(2.12 if shaker else 2.28),tilt)
			if vanish: amount=1.0-smoothstep(0.59,0.8,elapsed)
			if p.wet:
				var tip=pos+Vector2(0,-8.2 if shaker else -6.5).rotated(angle)
				stream(app,tip,p.target,elapsed,p.color,action=="poured")
		app.draw_set_transform(Room.OFFSET+pos,angle,Vector2.ONE*maxf(amount,0.001))
		if shaker:
			var source:Rect2=Room.SHAPES[11]
			if tilt>0.42:
				source.position.y+=51
				source.size.y-=51
				app.draw_texture_rect_region(Room.SET,Rect2(-7.5,-8,15,20),source)
				app.draw_set_transform(Room.OFFSET+pos+Vector2(0,-8).rotated(angle),angle,Vector2(1,0.43))
				app.draw_circle(Vector2.ZERO,3.8,Color("c7bdb4"),true,-1,true)
				app.draw_circle(Vector2.ZERO,2.8,Color("573b36"),true,-1,true)
			else: app.draw_texture_rect_region(Room.SET,Rect2(-7.5,-12,15,24),source)
		else:
			var key=p.recipe if vanish else s.get("recipe","")
			if key in app.kit.DRINKS: app.kit.drink(app,key,Vector2.ZERO,18)
			else: app.toy(14 if s.get("dirty",false) else 0 if key in ["tap-water",""] else 3,Vector2.ZERO,20)
		app.draw_set_transform(Room.OFFSET)
		if shaker and not pouring:
			# The thumb wraps over the near edge of the tin.
			var grip=pos+Vector2(-arm_side*5.6,2.4).rotated(angle)
			app.draw_circle(grip,2.45,Color("d88d60"),true,-1,true)
			app.draw_circle(grip+Vector2(-0.25,-0.45),2.2,Color("ffbf91"),true,-1,true)
		if power>0.05:
			for j in 2:
				var point=pos+Vector2(10+3*j,4*beat)
				app.draw_line(point,point+Vector2(1,-5-2*j),Color(1,0.99,0.84,power*0.9),1.6,true)
		if action=="shaken" and elapsed<0.48:
			for j in 3:
				app.harbor.glint(app,pos+Vector2.from_angle(-1.64+j*0.88)*(16+15*elapsed),4*sin(PI*elapsed/0.48),Room.GOLD)
		if action=="lifted" and elapsed<0.32:
			# LM-08: a bar spoon rises through the drink once.
			var rise=pos+Vector2(2,-5-13*smoothstep(0.0,0.24,elapsed))
			var fade=1.0-smoothstep(0.24,0.32,elapsed)
			app.draw_line(rise,rise+Vector2(3,-15),Color(Room.DARK,fade),2.6,true)
			app.draw_line(rise,rise+Vector2(3,-15),Color(Room.CREAM,fade),1.3,true)
			app.draw_circle(rise,2.3,Color(Room.CREAM,fade),true,-1,true)
		if action.begins_with("added_") and elapsed<0.32:
			var f=elapsed/0.32
			app.kit.ingredient(app,action.trim_prefix("added_"),pos+Vector2(0,-9-19*(1-f*f)),13*(1-smoothstep(0.65,1,f)))
	markers(app,at,i,s)

func draw_front_body(app,i:int,rig:Dictionary,anchor:Vector2,upper:Transform2D,swing:float,lift:float,arm_side:float,holding:bool,power:float,beat:float,tilt:float)->Vector2:
	for j in 2:
		var stride=swing*(-1.0 if j==0 else 1.0)
		var foot=(rig.feet[j]-rig.origin)*rig.scale
		var step=Vector2(0.5*stride,2.3*stride)
		var heel=anchor+foot+step
		app.draw_set_transform(Vector2.ZERO)
		app.draw_line(heel+Vector2(0,1.6),heel+Vector2(-step.x,-3.4-lift),Color("663f32"),5.1,true)
		portion(app,i,j,joint(foot,heel,stride*0.12))
	var hand=Vector2.ZERO
	var chosen=1 if arm_side>0 else 0
	for j in 2:
		var joint_at=(rig.shoulders[j]-rig.origin)*rig.scale
		var palm=(rig.hands[j]-rig.origin)*rig.scale
		var theta=swing*(-0.60 if j==0 else 0.60)
		if j==chosen and holding:
			theta=-arm_side*(0.83+power*0.47+beat*0.68+0.52*tilt)+swing*0.1
		elif holding: theta+=arm_side*(0.15+0.35*power+0.25*tilt)
		var arm=upper*joint(joint_at,joint_at,theta)
		portion(app,i,2+j,arm)
		if j==chosen: hand=arm*palm-Room.OFFSET
	portion(app,i,4,upper)
	return hand

func stream(app,tip:Vector2,target:Vector2,time:float,c:Color,glass:bool):
	var start=smoothstep(0.45,0.56,time)
	var end=smoothstep(0.20,0.32,time)
	if end>start:
		var line=PackedVector2Array()
		for j in 13:
			var u=lerpf(start,end,j/12.0)
			var point=tip.lerp(target,u)
			point.y-=4*u*(1-u)*clampf(absf(target.y-tip.y)*0.22,2,8)
			line.append(point)
		app.draw_polyline(line,c.darkened(0.22),3.8,true)
		app.draw_polyline(line,c.lightened(0.17),2.6,true)
		app.draw_polyline(line,Color("fffada"),0.8,true)
	for j in 9:
		var u=(time-0.31-j*0.029)/0.245
		if u<0 or u>=1: continue
		var dx=(3+j%4*2)*(1 if j%2 else -1)*u*(0.7 if glass else 1.3)
		var point=target+Vector2(dx,-4.0*u*(1-u)*(3+j%3*2))
		app.draw_circle(point,1.7*(1-u*0.65),c if j%3 else Room.CREAM,true,-1,true)
	if time>0.31 and time<0.73:
		var u=(time-0.31)/0.42
		app.draw_set_transform(Room.OFFSET+target,0,Vector2(1,0.4))
		app.draw_arc(Vector2.ZERO,3+u*(6 if glass else 12),0,TAU,32,Color(1,1,0.96,1-u),1.9,true)
		app.draw_set_transform(Room.OFFSET)
