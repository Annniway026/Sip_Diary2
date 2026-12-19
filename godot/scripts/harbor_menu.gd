extends RefCounted
## Title illustration and controls share a 960 x 540 logical canvas.
const SCENE=preload("res://assets/harbor.png")
const TEAL=Color("214b53")
const JADE=Color("137766")
const MILK=Color("fff5d9")
const GOLD=Color("ffd583")
const INK=Color("234441")
const BOOK=Rect2(92,310,198,150)
const WEEK=Rect2(122,453,132,31)
const OBJECTS={
	0:Rect2(291,145,192,256),
	1:Rect2(519,142,205,259),
	7:Rect2(725,266,187,135)
}
var bold=FontVariation.new()
var pointer: Vector2
var painted_settings=false
var idle=preload("res://scripts/city_idle.gd").new()

func prepare(app):
	bold.base_font=app.font.base_font
	bold.variation_opentype={0x77676874:720.0}
	set_title_scale(app.get_window(),true)

func set_title_scale(window: Window,_active: bool):
	# All phases share one logical coordinate system and native resolution.
	window.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS

func click(app,at: Vector2) -> bool:
	# Do not let a second rapid click reach the previous screen.
	if app.setup_settings!=painted_settings: return false
	if not app.setup_settings:
		if BOOK.has_point(at) or WEEK.has_point(at):
			app.setup_change(7,1)
			app.setup_row=4
			return true
		for row in OBJECTS:
			if OBJECTS[row].has_point(at):
				change(app,row,1)
				return true
	for b in app.buttons:
		if b.rect.has_point(at):
			if b.has("row") and at.x<b.rect.position.x+38:
				change(app,b.row,-1)
			else: b.action.call()
			return true
	return false

func change(app,row: int,delta: int):
	app.setup_row=row
	app.setup_change(row,delta)

# Pre-rendered at 2x. Only the straight centre of each face stretches.
# Keep the live style path for custom sizes, colours and small progress values.
const FACES=preload("res://scripts/control_faces.gd").FACES
const SHEET=preload("res://assets/control_faces.png")
func cached_face(app,r:Rect2,key:Array,radius:int) -> bool:
	if r.size.x<2*radius+5 or r.size.y>100: return false
	var data=FACES.get(hash([key,r.size.y]))
	if data==null: return false
	var src=Rect2(data[0],data[1],data[2],data[3])
	var dst=r.grow(data[4])
	var left=floorf(src.size.x*0.5)-1
	var right=src.size.x-left-2
	var a=src
	var b=dst
	for widths in [[left,left],[2,dst.size.x-left-right],[right,right]]:
		a.size.x=widths[0]
		b.size.x=widths[1]
		app.draw_texture_rect_region(SHEET,b,Rect2(a.position*2,a.size*2))
		a.position.x+=a.size.x
		b.position.x+=b.size.x
	return true

var styles={}
func box(app,r: Rect2,fill: Color,edge: Color,radius: int,stroke: int=1,shadow: int=0):
	var key=[fill,edge,radius,stroke,shadow]
	if cached_face(app,r,key,radius): return
	var cached=styles.get(key)
	if cached!=null:
		app.draw_style_box(cached,r)
		return
	var style=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=edge
	style.set_border_width_all(stroke)
	style.set_corner_radius_all(radius)
	style.corner_detail=14
	if shadow:
		style.shadow_color=Color("20130966")
		style.shadow_size=shadow
		style.shadow_offset=Vector2(0,shadow*0.65)
	if styles.size()>=256: styles.clear()
	styles[key]=style
	app.draw_style_box(style,r)

func caption(app,r: Rect2,s: String,sz: int,c: Color,align: int=HORIZONTAL_ALIGNMENT_CENTER):
	var y=r.get_center().y+(bold.get_ascent(sz)-bold.get_descent(sz))/2
	app.draw_string(bold,Vector2(r.position.x,roundf(y)),s,align,r.size.x,sz,c)

func glint(app,p: Vector2,r: float,c: Color):
	if r<0.3: return
	var points=PackedVector2Array()
	for i in 8:
		points.append(p+Vector2.from_angle(i*PI/4)*r*(1.0 if i%2==0 else 0.36))
	app.draw_colored_polygon(points,c)

func plate(app,r: Rect2,s: String,active: bool,accent: Color=GOLD):
	keycap(app,r,JADE if active else TEAL,active)
	glint(app,r.position+Vector2(16,r.size.y/2),5,accent)
	caption(app,Rect2(r.position+Vector2(9,0),r.size-Vector2(9,0)),s,14,MILK)

func primary(app,r: Rect2):
	var active=app.setup_row==6 or r.has_point(pointer)
	keycap(app,r,Color("208477") if active else Color("106c61"),active)
	for side in [-1,1]:
		glint(app,r.get_center()+Vector2(side*99,0),8,GOLD)
	caption(app,r,"Open the doors",21,MILK)
	app.buttons.append({"rect":r,"label":"Open the doors","action":app.start_game})

func paint(app):
	pointer=app.get_global_mouse_position()
	painted_settings=app.setup_settings
	app.draw_texture_rect(SCENE,Rect2(0,0,960,540),false)
	idle.paint(app,idle.STILL if app.reduced_motion else app.anim)
	if not app.reduced_motion:
		var t=app.anim*TAU/idle.LOOP*2
		for p in [Vector2(224,47),Vector2(616,12),Vector2(837,345),Vector2(207,339),Vector2(508,61)]:
			var k=maxf(0.0,sin(t+p.x))
			if k>0.1: glint(app,p,6*k,Color(1,1,0.85,0.8*k))
	if app.setup_settings:
		settings(app)
	else:
		compact(app)
	if app.comparison_error or not app.comparison.is_empty():
		var r=Rect2(12,506,195,26)
		box(app,r,Color("8c3d32") if app.comparison_error else TEAL,MILK,13)
		caption(app,r,"Invalid comparison file" if app.comparison_error else "Matched response delays",12,MILK)

func compact(app):
	var status="Scripted guests" if app.customer_mode=="authored" else "Agent + fallback"
	var info=Rect2(713,18,228,30)
	box(app,info,MILK,Color("ecc283"),16,1,4)
	caption(app,info,("Pilot" if app.pilot else "Standard")+"   /   "+status,13,INK)
	var days="%d evening%s" % [app.days,"s" if app.days!=1 else ""]
	plate(app,WEEK,days,BOOK.has_point(pointer) or WEEK.has_point(pointer))
	for row in [0,1,7]:
		var r={0:Rect2(325,403,143,32),1:Rect2(537,403,143,32),7:Rect2(760,403,116,32)}[row]
		var label="Settings" if row==7 else "P%d   %s" % [row+1,app.router.modes[row].capitalize()]
		var accent=[Color("8bf8c6"),Color("ffac92")][row] if row<2 else GOLD
		plate(app,r,label,row==app.setup_row or r.has_point(pointer) or OBJECTS[row].has_point(pointer),accent)
		app.buttons.append({"rect":r,"label":label,"action":change.bind(app,row,1)})
	primary(app,Rect2(348,446,264,53))
	var tutorial=Rect2(737,449,162,34)
	plate(app,tutorial,"First shift tutorial",app.setup_row==8 or tutorial.has_point(pointer))
	app.buttons.append({"rect":tutorial,"label":"First shift tutorial","action":app.open_beginner_tutorial})
	var hint="W / S   Select       A / D   Change       Enter   Confirm"
	if app.router.modes[1]=="gamepad":
		hint="P2   /   "+(Input.get_joy_name(app.router.pad_id).left(42) if app.router.pad_id>=0 else "No gamepad connected")
	var help=Rect2(283,511,394,24)
	box(app,help,Color("fff5d9ed"),Color.TRANSPARENT,12,0)
	caption(app,help,hint,12,INK)

func settings(app,dim:bool=true):
	if dim: app.draw_rect(Rect2(0,0,960,540),Color("12222172"))
	var card=Rect2(468,17,465,506)
	frame(app,card)
	app.toy(9,Vector2(521,51),44)
	caption(app,Rect2(551,32,254,36),"Your evening",24,INK,HORIZONTAL_ALIGNMENT_LEFT)
	var done=Rect2(814,35,86,32)
	plate(app,done,"Done",app.setup_row==7 or done.has_point(pointer))
	app.buttons.append({"rect":done,"label":"Close settings","action":change.bind(app,7,1)})
	var names=["P1","P2","Guests","Dialogue","Week","Reduced motion"]
	var values=[app.router.modes[0].capitalize(),app.router.modes[1].capitalize(),
		"Scripted" if app.customer_mode=="authored" else "Agent + fallback",
		"Personality pilot" if app.pilot else "Standard",
		"%d day%s" % [app.days,"s" if app.days>1 else ""],"On" if app.reduced_motion else "Off"]
	for row in 6:
		var r=Rect2(498,78+row*41,405,36)
		var active=app.setup_row==row or r.has_point(pointer)
		var c=MILK if active else INK
		box(app,r,JADE if active else Color("f5e5c1"),TEAL if active else Color("e5c693"),12)
		caption(app,Rect2(r.position+Vector2(39,0),Vector2(148,36)),names[row],14,c,HORIZONTAL_ALIGNMENT_LEFT)
		caption(app,Rect2(r.position+Vector2(181,0),Vector2(185,36)),values[row],14,c,HORIZONTAL_ALIGNMENT_RIGHT)
		for side in [-1,1]:
			var p=r.get_center()+Vector2(183*side,0)
			app.draw_polyline(PackedVector2Array([p+Vector2(-2*side,-5),p+Vector2(3*side,0),p+Vector2(-2*side,5)]),c,2,true)
		app.buttons.append({"rect":r,"row":row,"label":names[row]+" "+values[row],"action":change.bind(app,row,1)})
	var audio=app.bar_audio
	for i in 2:
		var r=Rect2(498+i*206,329,199,32)
		var enabled=audio.music_enabled if i==0 else audio.effects_enabled
		var s=("F6   Music   " if i==0 else "F7   SFX   ")+("On" if enabled else "Off")
		plate(app,r,s,r.has_point(pointer))
		app.buttons.append({"rect":r,"label":s,"action":audio.toggle_music if i==0 else audio.toggle_effects})
	var note="Scripted guests play offline."
	if app.customer_mode=="agent":
		note="Model ready to connect (unverified)." if app.provider.configured() else "Script fallback: "+app.provider.configuration_issue()
	app.draw_wrapped(Vector2(503,380),note,396,INK,12,2)
	var pad=Input.get_joy_name(app.router.pad_id) if app.router.pad_id>=0 else "No gamepad connected"
	app.draw_wrapped(Vector2(503,415),"P2 device: "+pad,396,INK,12,1)
	primary(app,Rect2(568,439,264,53))

# Shared cast-resin surface with a rounded lip, recessed face and warm edge.
func frame(app,r:Rect2,fill:Color=MILK,edge:Color=Color("e6b275"),radius:int=24):
	var small=r.size.y<160
	var dy=3 if small else 6
	box(app,Rect2(r.position+Vector2(0,dy),r.size),edge.darkened(0.25),Color("783b214d"),radius,1,5 if small else 10)
	box(app,r,edge.lightened(0.22),edge,radius,1)
	box(app,r.grow(-2),fill,Color("fffbed"),radius-2,2)
	if not small: box(app,r.grow(-7),Color.TRANSPARENT,edge.lightened(0.24),radius-6,1)

func keycap(app,r:Rect2,base:Color,selected=false,disabled=false):
	var radius=floori(minf(r.size.x,r.size.y)*0.5)
	var small=r.size.y<=25
	var depth=1 if disabled else 2 if small else 4
	box(app,Rect2(r.position+Vector2(0,depth),r.size),base.darkened(0.32),Color.TRANSPARENT,radius,0,1 if small else 3)
	box(app,r,base,MILK if not selected else GOLD,radius,2 if selected or r.size.y>38 else 1)
	if cached_face(app,r.grow(-2),[base,radius],radius-2): return
	var lip=StyleBoxFlat.new()
	lip.bg_color=base
	lip.set_corner_radius_all(maxi(radius-2,1))
	lip.border_width_top=mini(6,int(r.size.y*0.22))
	lip.border_color=base.lightened(0.18)
	lip.border_blend=true
	lip.corner_detail=12
	app.draw_style_box(lip,r.grow(-2))
