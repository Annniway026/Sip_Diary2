extends RefCounted
## Face landmarks in the texture's local coordinates. Eyes follow world-space props.
const HEADS=preload("res://assets/heads.png")
const BROWN=Color("40212a")
const LASH=Color("33252b")
const CREAM=Color("fff9e8")
const BOY=Rect2(0,0,878,887)
const GIRL=Rect2(881,0,893,887)

func pulse(t:float,a:float,b:float,c:float)->float:
	return smoothstep(a,b,t)*(1.0-smoothstep(b,c,t))

func blink(t:float,instant:float)->float:
	return pulse(t,instant-0.063,instant,instant+0.105)

func oval(app,base:Transform2D,p:Vector2,r:Vector2,color:Color):
	app.draw_set_transform_matrix(base.translated_local(p).scaled_local(r/8.0))
	app.draw_circle(Vector2.ZERO,8.0,color,true,-1,true)

func stroke(app,base:Transform2D,a:Vector2,m:Vector2,b:Vector2,width:float,c:Color):
	var pts=PackedVector2Array()
	for j in 15:
		var f=j/14.0
		pts.append(a.lerp(m,f).lerp(m.lerp(b,f),f))
	app.draw_set_transform_matrix(base)
	app.draw_polyline(pts,c,width,true)
	for end in [a,b]:
		app.draw_circle(end,width*0.49,c,true,-1,true)

func eye(app,at:Transform2D,which:int,look:Vector2,closed:float,wide:float,smile:float,girl:bool):
	var opening=1.0-closed
	var h=38+18*wide
	var w=29+17*wide
	var white=clampf(0.27+0.74*wide,0,1)
	# A rounded lid takes over as the eye closes, with a higher arch during a laugh.
	if opening>0.09:
		var eye_frame=at.scaled_local(Vector2(1,opening))
		oval(app,eye_frame,Vector2(0,3),Vector2(w+3,h+3),Color("9d57405e"))
		oval(app,eye_frame,Vector2.ZERO,Vector2(w+1,h+1),Color("623834"))
		oval(app,eye_frame,Vector2.ZERO,Vector2(w,h),CREAM)
		var shift=Vector2(look.x*(w-23),look.y*(h-26))*white
		var rw=w*(1-white)+23*white
		var rh=h*(1-white)+26*white
		oval(app,eye_frame,shift,Vector2(rw,rh),Color("241925"))
		oval(app,eye_frame,shift+Vector2(0,-2),Vector2(rw*0.89,rh*0.83),Color("3f3035"))
		oval(app,eye_frame,shift+Vector2(0,-4),Vector2(rw*0.69,rh*0.78),Color("251b25"))
		oval(app,eye_frame,shift+Vector2(-8,-12),Vector2(7,8),Color("fffaf5"))
		oval(app,eye_frame,shift+Vector2(9,9),Vector2(3.5,4),Color("d4afa3"))
	if closed>0.45:
		var arc=lerpf(6,30,smile)
		stroke(app,at,Vector2(-34,9),Vector2(0,-arc-8),Vector2(34,9),13,LASH)
	if girl:
		var tip=Vector2(which*(w-4),-h*0.51*opening+5*closed)
		stroke(app,at,tip,tip+Vector2(which*9,1),tip+Vector2(which*16,-10),8,LASH)

func mouth(app,face:Transform2D,panic:float,surprise:float,joy:float,girl:bool):
	var base=face.translated_local(Vector2(0,94))
	var laugh=joy if girl else joy*0.7
	var width=lerpf(27+8*panic+9*surprise,59,laugh)
	var height=lerpf(6+16*panic+33*surprise,49,laugh)
	var smile=clampf(laugh*1.9+(0.52 if girl else 0.28)-panic,0,1)
	# Rounded open mouth with a soft tongue highlight and a curved top edge.
	var mouth_frame=base.scaled_local(Vector2(width,height))
	var outline=PackedVector2Array()
	for i in 48:
		var angle=i*TAU/48.0
		var x=cos(angle)
		var y=sin(angle)
		if y<0: y=lerpf(y,0.22*y-0.48-0.22*x*x,smile)
		outline.append(Vector2(x,y+smile*(0.1-0.35*x*x)))
	app.draw_set_transform_matrix(mouth_frame)
	app.draw_colored_polygon(outline,Color("851f1e"))
	app.draw_polyline(outline+PackedVector2Array([outline[0]]),Color("6c2524"),0.07,true)
	oval(app,mouth_frame,Vector2(0,0.58),Vector2(0.62,0.36),Color("fd6a5a"))
	if laugh>0.13:
		stroke(app,base,Vector2(-width*0.56,-height*0.55),Vector2(0,-height*0.33),Vector2(width*0.56,-height*0.55),height*0.30,CREAM)

func paint(app,head:Transform2D,girl:bool,t:float,focus:Vector2):
	var place=Transform2D(0.0,Vector2(-422,501) if girl else Vector2(43,58))
	var pose=head*place.scaled_local(Vector2(0.543,0.52) if girl else Vector2(0.53,0.498))
	var rect=GIRL if girl else BOY
	app.draw_set_transform_matrix(pose)
	app.draw_texture_rect_region(HEADS,rect,rect)
	var face=pose*Transform2D(0.393 if girl else -0.438,Vector2(1140,507) if girl else Vector2(604,453))
	var panic=smoothstep(0.22,1.48,t)*(1-smoothstep(1.67,2.51,t))
	var surprise=smoothstep(1.53,1.68,t)*(1-smoothstep(2.02,2.61,t))
	var laugh=smoothstep(2.44,2.68,t)*(1.0-smoothstep(3.55,4.32,t))
	var joy=0.26+0.74*laugh if girl else 0.12+0.76*pulse(t,2.48,3.0,4.55)
	var closed=maxf(blink(t,0.69),blink(t,4.33)) if girl else maxf(blink(t,0.29),maxf(blink(t,1.17),blink(t,3.43)))
	if girl: closed=maxf(closed,smoothstep(2.49,2.68,t)*(1-smoothstep(3.39,3.71,t)))
	var wide=0.21+0.48*smoothstep(1.34,1.91,t)*(1-smoothstep(2.5,2.66,t)) if girl else 0.08+0.18*panic+0.75*surprise
	var aim=(face.affine_inverse()*focus).normalized()
	var look=aim*0.82
	if girl:
		var tracking=smoothstep(1.49,1.75,t)*(1-smoothstep(2.5,2.7,t))
		look=look.lerp(Vector2(clampf((focus.x-face.origin.x)/118,-0.86,0.3),clampf((focus.y-face.origin.y+10)/49,-0.92,0.72)).rotated(-0.39),tracking).limit_length(1)
	for side in [-1,1]:
		var eye_frame=face.translated_local(Vector2(side*(94 if girl else 86),0))
		eye(app,eye_frame,side,look,closed,wide,joy,girl)
		var brow=eye_frame.translated_local(Vector2(0,-77-17*wide+5*closed))
		var slope=side*(6 if girl else 22*panic-6*joy)
		stroke(app,brow,Vector2(-31,7-slope),Vector2(0,-20),Vector2(31,7+slope),13 if girl else 17,Color("a54b2b") if girl else Color("623926"))
	mouth(app,face,0 if girl else panic,0 if girl else surprise,joy,girl)
	app.draw_set_transform_matrix(Transform2D.IDENTITY)
