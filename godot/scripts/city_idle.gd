extends RefCounted
## Shared clock in seconds. All coordinates use the menu's logical 960 x 540 stage.
const PARTS=preload("res://assets/duo.png")
const LOOP=5.0
const THROW=1.65
const CATCH=2.45
const STILL=2.05
const POP=1.32
const RESEAT=2.56
const SPOUT=Vector2(1390,198)
const COVER_EDGE=Vector2(1316,156)
const COVER_END=Vector2(1466,236)
var expressions=preload("res://scripts/expressions.gd").new()
const RIM=Vector2(1174,637)
const LEFT_SHOULDER=Vector2(1142,345)
const RIGHT_SHOULDER=Vector2(1410,817)
const LEFT_FOOT=Vector2(714,465)
const RIGHT_FEET=Vector2(758,945)
const LEFT_BODY=Rect2(549,100,486,382)
const RIGHT_BODY=Rect2(543,569,487,397)
const GLASS=Rect2(1060,604,440,310)

func pulse(t:float,begin:float,peak:float,finish:float)->float:
	return smoothstep(begin,peak,t)*(1.0-smoothstep(peak,finish,t))

func joint(pivot:Vector2,at:Vector2,angle:float,magnification:float)->Transform2D:
	var pose=Transform2D(angle,Vector2.ZERO).scaled_local(Vector2.ONE*magnification)
	pose.origin=at-pose.basis_xform(pivot)
	return pose

func piece(app,pose:Transform2D,region:Rect2):
	app.draw_set_transform_matrix(pose)
	app.draw_texture_rect_region(PARTS,region,region)
	app.draw_set_transform_matrix(Transform2D.IDENTITY)

func shadow(app,center:Vector2,width:float,height:float):
	for layer in 6:
		var size=1.0-0.12*layer
		app.draw_set_transform(center,0,Vector2(width,height)*size)
		app.draw_circle(Vector2.ZERO,1.0,Color(0.24,0.10,0.10,0.105),true,-1,true)
	app.draw_set_transform_matrix(Transform2D.IDENTITY)

func left_pose(t:float)->Array:
	var breath=sin(TAU*t/LOOP*2)
	var effort=pulse(t,0.08,0.5,1.56)
	var wave=effort*sin(TAU*(3.12*t+0.32*t*t))
	var wind=pulse(t,1.36,1.51,1.65)
	var toss=pulse(t,1.5,THROW,1.96)
	var wobble=pulse(t,1.65,1.94,2.78)
	var recover=pulse(t,2.4,2.85,3.9)
	var lean=0.021*breath+0.04*wave-0.061*wind+0.056*toss-0.075*wobble+0.044*recover
	var body=joint(LEFT_FOOT,Vector2(375,394),lean,0.38)
	var neck=body*Vector2(706,127)+Vector2(0,2.6*breath-4*pulse(t,1.51,1.70,2.14))
	var head=joint(Vector2(312,424),neck,lean-0.048*wave-0.08*toss+0.085*recover,0.366)
	var shoulder=body*Vector2(708,171)+Vector2(5*wave+3*toss,2.4*breath-5*wave+5*wind-4*toss)
	var arms=joint(LEFT_SHOULDER,shoulder,0.064-0.15*wave+0.156*wind-0.183*toss+0.18*wobble+0.082*recover+0.054*pulse(t,2.56,2.65,2.83),0.34)
	return [body,head,arms]

func right_pose(t:float)->Array:
	var breath=sin(TAU*(t/LOOP*2+0.17))
	var reach=pulse(t,1.59,2.31,3.14)
	var dip=pulse(t,CATCH,2.58,2.82)
	var spring=pulse(t,2.58,2.85,3.25)
	var laugh=pulse(t,2.7,3.12,4.32)*sin(TAU*3.1*(t-2.8))
	var tilt=-0.014*breath-0.073*reach+0.048*dip+0.017*laugh
	var body=joint(RIGHT_FEET,Vector2(607,394),tilt,0.354)
	var track=0.08*pulse(t,1.55,2.03,2.42)-0.055*pulse(t,2.15,2.46,2.71)
	var head=joint(Vector2(257,907),body*Vector2(808,577)+Vector2(0,2.6*breath+4*dip+2.7*laugh),tilt+0.065*reach-0.093*spring+0.048*laugh+track,0.354)
	var shoulder=body*Vector2(818,630)+Vector2(-5*reach,2*breath-6*reach+10*dip-4*spring+1.8*laugh)
	var arms=joint(RIGHT_SHOULDER,shoulder,0.02*breath+0.087*reach-0.076*dip+0.044*spring,0.351)
	return [body,head,arms]

# Project a spinning wheel of citrus with a thick rind and eight translucent segments.
func lime(app,center:Vector2,u:float,scale_factor:float):
	var yaw=2.0*TAU*u+0.35
	var depth=sin(yaw)
	var facing=absf(cos(yaw))
	var roll=TAU*0.85*u-0.6
	var radius=15.7*scale_factor
	var side=Vector2(3.7*depth*scale_factor,0)
	var axis=Transform2D(roll,center)
	var face=Vector2(maxf(0.055,facing),1)
	for layer in 8:
		var f=float(layer)/7
		app.draw_set_transform(axis*(side*(2*f-1)),roll,face)
		app.draw_circle(Vector2.ZERO,radius,Color("558427").lerp(Color("b3d944"),f),true,-1,true)
	app.draw_set_transform(axis*side,roll,face)
	app.draw_circle(Vector2.ZERO,radius*0.895,Color("fff8c3"),true,-1,true)
	for i in 8:
		var points=PackedVector2Array([Vector2.from_angle(PI*(i+0.5)/4.0)*radius*0.126])
		for j in 9:
			points.append(Vector2.from_angle(PI*(i+0.046+j*0.1135)/4.0)*radius*0.794)
		app.draw_colored_polygon(points,Color("cde953") if i%2 else Color("dcf272"))
	app.draw_arc(Vector2.ZERO,radius*0.86,2.94,4.85,14,Color("ffffe9"),1.1,true)
	app.draw_set_transform_matrix(Transform2D.IDENTITY)

func bead(app,center:Vector2,velocity:Vector2,radius:float,color:Color):
	app.draw_set_transform(center,velocity.angle(),Vector2(1.36,1))
	app.draw_circle(Vector2.ZERO,radius,color,true,-1,true)
	app.draw_circle(Vector2(-0.18,-0.39)*radius,radius*0.31,Color("fff9e6"),true,-1,true)
	app.draw_set_transform_matrix(Transform2D.IDENTITY)

func spray(app,t:float,source:Vector2,count:int,impact:bool):
	for i in count:
		var time=t-0.024*i
		var duration=0.29+0.045*(i%3)
		if time<=0 or time>=duration: continue
		var u=time/duration
		var dx=(1 if i%2 else -1)*(24+5*i) if impact else (28+13*i)
		var height=16+9*(i%3) if impact else (24+6*(i%3))
		var dy=7 if impact else 14
		var p=source+Vector2(dx*u,dy*u-4*height*u*(1-u))
		bead(app,p,Vector2(dx,dy-4*height*(1-2*u)),(2.2+i%3)*sin(PI*u),Color("ffad59") if i%2 else Color("ffd078"))

func cut(app,pose:Transform2D,pts:PackedVector2Array):
	var uv=PackedVector2Array()
	for point in pts: uv.append(point/PARTS.get_size())
	app.draw_set_transform_matrix(pose)
	app.draw_polygon(pts,PackedColorArray([Color.WHITE]),uv,PARTS)
	app.draw_set_transform_matrix(Transform2D.IDENTITY)

func cap_pose(t:float,hand:Transform2D)->Transform2D:
	if t<=POP or t>=RESEAT: return hand
	var u=(t-POP)/(RESEAT-POP)
	var start:Transform2D=left_pose(POP)[2]
	var end:Transform2D=left_pose(RESEAT)[2]
	var at=(start*SPOUT).lerp(end*SPOUT,u)
	at+=Vector2(-34,-146)*(4*u*(1-u))
	var spin=lerpf(start.get_rotation(),end.get_rotation(),u)-TAU*u
	return joint(SPOUT,at,spin,0.34)

func shaker(app,hand:Transform2D,t:float):
	# Split along the inclined silver seam. No duplicate lid remains on the vessel.
	cut(app,hand,PackedVector2Array([Vector2(1052,154),COVER_EDGE,COVER_END,Vector2(1493,236),Vector2(1493,438),Vector2(1052,438)]))
	if t>POP and t<RESEAT:
		var opening=hand*Transform2D(0.489,SPOUT)
		for ring in [[80,18,"dccac0"],[73,14,"614e50"],[65,10,"362931"]]:
			app.draw_set_transform_matrix(opening.scaled_local(Vector2(ring[0],ring[1])/24.0))
			app.draw_circle(Vector2.ZERO,24,Color(ring[2]),true,-1,true)
	var lid=cap_pose(t,hand)
	cut(app,lid,PackedVector2Array([COVER_EDGE,Vector2(1316,84),Vector2(1493,84),Vector2(1493,236),COVER_END]))
	app.draw_set_transform_matrix(lid)
	app.draw_line(COVER_EDGE+Vector2(5,3),COVER_END-Vector2(6,3),Color("f3dfd0"),4,true)
	app.draw_set_transform_matrix(Transform2D.IDENTITY)

func lime_position(t:float)->Vector2:
	var origin:Vector2=left_pose(THROW)[2]*SPOUT
	var target:Vector2=right_pose(CATCH)[2]*RIM
	var u=clampf((t-THROW)/(CATCH-THROW),0,1)
	return origin.lerp(target,u)-Vector2(0,4*85*u*(1-u))

func paint(app,clock:float):
	var t=fposmod(clock,LOOP)
	var a=left_pose(t)
	var b=right_pose(t)
	shadow(app,Vector2(376,394),37,7)
	shadow(app,Vector2(448,392),26,4)
	for x in [560,655]: shadow(app,Vector2(x,394),35,6)
	var rim:Vector2=b[2]*RIM
	var watch=lime_position(t)
	var thrown=smoothstep(THROW-0.08,THROW+0.02,t)
	var focus:Vector2=(a[2]*SPOUT).lerp(watch,thrown)
	focus=focus.lerp(b[1]*Vector2(180,777),smoothstep(CATCH,2.9,t)*(1-smoothstep(4.05,4.79,t)))
	focus=focus.lerp(a[2]*SPOUT,smoothstep(4.05,4.79,t))
	piece(app,a[0],LEFT_BODY)
	expressions.paint(app,a[1],false,t,focus)
	shaker(app,a[2],t)
	piece(app,b[0],RIGHT_BODY)
	var glance:Vector2=(a[2]*SPOUT).lerp(watch,thrown)
	glance=glance.lerp(rim,smoothstep(CATCH,2.62,t)).lerp(a[2]*SPOUT,smoothstep(3.6,4.45,t))
	expressions.paint(app,b[1],true,t,glance)
	piece(app,b[2],GLASS)
	# Fix the ballistic endpoints to the release and intercept poses, independent of FPS.
	if t>=THROW and t<CATCH+1.83:
		var origin:Vector2=left_pose(THROW)[2]*SPOUT
		var u=clampf((t-THROW)/(CATCH-THROW),0,1)
		var p=watch
		var sink=smoothstep(CATCH+1.19,CATCH+1.8,t)
		if t>CATCH:
			var bounce=pulse(t,CATCH,CATCH+0.09,CATCH+0.27)
			var land=smoothstep(CATCH,CATCH+0.19,t)
			p=b[2]*(RIM+Vector2(21*land,20*land+21*bounce+57*sink))
		var size=smoothstep(THROW,THROW+0.07,t)*(1-0.15*sink)
		if size>0.01: lime(app,p,u,size)
		if t>CATCH:
			# Let the front of the glass and its juice cover the submerged fruit.
			app.draw_set_transform_matrix(b[2])
			var clear=Rect2(1117,637,116,46)
			var juice=Rect2(1117,683,116,81)
			app.draw_texture_rect_region(PARTS,clear,clear,Color(1,1,1,0.26))
			app.draw_texture_rect_region(PARTS,juice,juice)
			app.draw_set_transform_matrix(Transform2D.IDENTITY)
		spray(app,t-THROW,origin,4,false)
	if t>=CATCH and t<CATCH+0.6:
		spray(app,t-CATCH,rim,7,true)
		var k=pulse(t,CATCH,2.56,2.93)
		for dir in [-1,1]: app.harbor.glint(app,rim+Vector2(dir*34,-21),7*k,Color("fff6ae"))
	# Two nervous beads and a little kick on the last shake.
	var effort=pulse(t,0.73,1.41,1.90)
	if effort>0.01:
		for i in 2:
			var v=Vector2(6+16*i,-24+7*i)
			bead(app,a[1]*Vector2(374,132)+v*effort,v,(5-i)*effort,Color("a0e7fa"))
		var foot:Vector2=a[0]*Vector2(1001,325)
		for i in 2:
			app.draw_arc(foot,13.0+i*6,-1.14,-0.09,12,Color(1,0.98,0.85,effort),2.4,true)
