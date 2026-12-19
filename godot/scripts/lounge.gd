extends RefCounted
## Service-only art. Destinations are calculated from the active map by main.gd.
const FLOOR=preload("res://assets/floor.png")
const SET=preload("res://assets/fixtures.png")
const CAST=preload("res://assets/people.png")
const SHAPES=[
	Rect2(34,95,335,229),Rect2(433,75,238,252),Rect2(774,60,266,286),Rect2(1140,48,248,299),
	Rect2(52,406,290,291),Rect2(406,416,277,278),Rect2(735,390,344,307),Rect2(1161,367,213,330),
	Rect2(25,760,349,277),Rect2(394,775,336,246),Rect2(774,740,277,294),Rect2(1181,750,169,283)]
const DOLLS=[
	Rect2(137,50,323,441),Rect2(604,12,310,481),Rect2(1070,49,322,445),
	Rect2(138,538,333,458),Rect2(596,542,316,453),Rect2(1047,539,369,458)]
const DARK=Color("153a41")
const INK=Color("3f3132")
const CREAM=Color("fff5dc")
const GOLD=Color("ffd977")
const TEAL=Color("117066")
const CORAL=Color("ac4040")
const OFFSET=Vector2(158,0)
const ICONS=preload("res://scripts/ingredient_art.gd")

func banner(app,r:Rect2,label:String,sz:int=10,fill:Color=DARK,tint:Color=CREAM):
	if r.size.y>=24: app.harbor.keycap(app,r,fill)
	else: app.harbor.box(app,r,fill,Color("ffebb8"),int(r.size.y/2),1,2)
	app.harbor.caption(app,r,label,sz,tint)

func header(app):
	backdrop(app)
	status(app)

func backdrop(app):
	app.draw_texture_rect(FLOOR,Rect2(0,0,960,540),false)

	# The soft inset is a floor finish, not an additional collision boundary.
	app.harbor.box(app,Rect2(186,300,550,193),Color("417e70"),Color("315d53"),15,2,3)
	app.harbor.box(app,Rect2(192,306,538,181),Color("70a993"),Color("ffe3a7"),11,1)
	for i in 11:
		var x=206+i*48
		for y in [372,426]:
			app.harbor.glint(app,Vector2(x,y),3,Color("faedbd41"))

func prop(app,index:int,target:Rect2,flip:bool=false):
	# Soft contact shadow under each isolated toy.
	var shade=Rect2(target.position+Vector2(1,5),target.size-Vector2(2,5))
	app.harbor.box(app,shade,Color("55332158"),Color.TRANSPARENT,6,0,3)
	var r=target
	if flip: r.size.x=-r.size.x
	app.draw_texture_rect_region(SET,r,SHAPES[index])

# Pixel outlines on the approved sheet. A single scale per sprite keeps the
# countertop corners, tap, jug and register keys in their original proportions.
const ROW=preload("res://assets/service_row.png")
const ROW_OUTLINES={
	"prep":[
		106,218, 998,218, 1020,221, 1038,230, 1050,244, 1055,262, 1057,400,
		1053,418, 1044,430, 1043,494, 1032,514, 1027,531, 1014,539, 996,539,
		982,531, 980,522, 128,522, 121,535, 103,540, 86,534, 78,515, 68,505,
		64,492, 63,429, 53,415, 50,394, 53,262, 58,246, 70,232, 85,223],
	"sink":[
		1151,203, 1451,203, 1475,206, 1493,215, 1507,232, 1512,251, 1514,392,
		1511,410, 1504,423, 1486,434, 1464,438, 1140,438, 1120,434,
		1103,422, 1093,398, 1094,260, 1099,238, 1111,220, 1128,209],
	"tap":[
		1653,155, 1676,158, 1698,169, 1714,185, 1723,206, 1722,248, 1739,255,
		1749,268, 1753,285, 1754,377, 1747,398, 1746,493, 1737,514, 1730,530,
		1713,537, 1697,532, 1690,520, 1616,520, 1607,533, 1592,537, 1576,531,
		1569,515, 1560,498, 1557,398, 1552,378, 1553,282, 1558,266, 1568,255,
		1585,248, 1583,208, 1590,187, 1605,171, 1625,160]
}

# Ease the foot ring away from the two tall fixtures without moving the
# interaction point or the pour target. Margins here are in world units.
func counter_clearance(position:Vector2,stations:Array) -> float:
	var clearance=0.0
	for station in stations:
		if station.id not in ["sink","tap"]: continue
		var r:Rect2=station.rect
		var dx=absf(position.x-r.get_center().x)-r.size.x*0.5
		var proximity=1.0-smoothstep(0.0,80.0,dx)
		var approach=smoothstep(-90.0,-14.0,position.y-r.position.y)
		clearance=maxf(clearance,proximity*approach)
	return roundf(16.0*clearance)

# Bar 5, Bar 6 and the register are complete sprites on one transparent sheet.
# All three use the same frame and scale, including the feet and screen.
const RIGHT_COUNTERS=preload("res://assets/right_counters.png")
const RIGHT_FRAMES={
	"seat-8":Rect2(92,126,540,550),
	"seat-9":Rect2(92,803,540,550),
	"pos":Rect2(92,1480,540,550)
}

func right_counter(app,id:String,r:Rect2):
	var frame:Rect2=RIGHT_FRAMES[id]
	var size=frame.size*minf(r.size.x/frame.size.x,(r.size.y-2.0)/frame.size.y)
	var at=Vector2(r.get_center().x-size.x*0.5,r.end.y-5-size.y)
	var shade=Rect2(at+Vector2(2,size.y-10),Vector2(size.x-3,9))
	app.harbor.box(app,shade,Color("25473360"),Color.TRANSPARENT,4,0,2)
	app.draw_texture_rect_region(RIGHT_COUNTERS,Rect2(at,size),frame)

func service_fixture(app,id:String,r:Rect2):
	var key="prep" if id=="materials" else id
	var pixels=PackedVector2Array()
	var coords=ROW_OUTLINES[key]
	for i in range(0,coords.size(),2):
		pixels.append(Vector2(coords[i],coords[i+1]))
	var bounds=Rect2(pixels[0],Vector2.ZERO)
	for point in pixels: bounds=bounds.expand(point)
	var baseline=r.end.y+4.0
	var width=r.size.x
	var center=r.get_center().x
	if id=="sink":
		# Use the original sage cabinet under the sink, including its brass pull.
		width=r.size.x-8
		var front=Rect2(779,260,256,86)
		var height=front.size.y*width/front.size.x
		var base=Rect2(center-width/2,baseline-height,width,height)
		app.harbor.box(app,base,Color("25473365"),Color.TRANSPARENT,6,0,3)
		app.draw_texture_rect_region(SET,base,front)
		baseline-=height-4
	elif id=="tap":
		width=r.size.x-4
	var factor=width/bounds.size.x
	var size=bounds.size*factor
	var at=Vector2(center-size.x*0.5,baseline-size.y)
	var uv=PackedVector2Array()
	for i in pixels.size():
		uv.append(pixels[i]/ROW.get_size())
		pixels[i]=at+(pixels[i]-bounds.position)*factor
	if id!="sink":
		var shadow=Rect2(at+Vector2(3,size.y*0.52),Vector2(size.x-3,size.y*0.46))
		app.harbor.box(app,shadow,Color("25473365"),Color.TRANSPARENT,6,0,3)
	app.draw_colored_polygon(pixels,Color.WHITE,uv,ROW)


func furniture(app,item:Dictionary,r:Rect2):
	# Props only. Name tags are drawn by main.gd only while a player is in reach (reach_tags).
	var id:String=item.id
	if RIGHT_FRAMES.has(id):
		right_counter(app,id,r)
	elif id.begins_with("chair-"):
		prop(app,1,r.grow(3),item.side=="right")
	elif id.begins_with("seat-"):
		if item.kind=="table": prop(app,0,Rect2(r.position-Vector2(2,12),r.size+Vector2(4,13)))
		else: prop(app,2,r.grow(0.4))
	elif id.begins_with("slot-"):
		prop(app,10,Rect2(r.position-Vector2(0,5),r.size+Vector2(0,5)))
	elif id=="return":
		prop(app,8,Rect2(r.position-Vector2(6,11),r.size+Vector2(12,14)))
	elif id in ["prep","materials","sink","tap"]:
		service_fixture(app,id,r)
	elif id in ["glass","ice"]:
		prop(app,4 if id=="glass" else 5,Rect2(r.position-Vector2(0,8),r.size+Vector2(0,8)))

# The name tag a fixture shows (same place the always-on tag used to sit), or {} if it has none.
func fixture_tag(app,item:Dictionary,r:Rect2) -> Dictionary:
	var id:String=item.id
	if id.begins_with("chair-") or id in ["return","prep","cabinet","work"] or item.get("label","")=="": return {}
	var label=item.label.capitalize() if item.label!="POS" else "POS"
	var tag_at=r.get_center().x
	var tag_y=r.end.y-9
	if RIGHT_FRAMES.has(id):
		var occupied=app.game.seats.any(func(seat): return seat.id==id and seat.state in ["Occupied","Eating"])
		tag_at=r.end.x+(58 if occupied else 22)
		tag_y=r.end.y-18
	elif id.begins_with("seat-"): tag_y+=2 if item.kind=="table" else -4
	elif id.begins_with("slot-"):
		tag_at=r.position.x+9
		tag_y-=3
	elif id!="materials":
		if not id in ["glass","ice","sink","tap"]: return {}
		tag_y-=1
	var w=app.harbor.bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x+10
	return {"id":id,"label":label,"rect":Rect2(round(tag_at-w/2),tag_y,w,13)}

func fixture_banner(app,tag:Dictionary):
	banner(app,tag.rect,tag.label,9,Color("593c32"))

func bottle(app,key:String,r:Rect2):
	app.kit.ingredient(app,key,r.get_center(),18)

func customer(app,at:Vector2,id:int):
	var src=DOLLS[2+posmod(id-1,4)]
	var w=src.size.x*45/src.size.y
	var bob=0.0 if app.reduced_motion else sin(app.anim*3.4+id)*0.65
	var foot=at+Vector2(0,10)
	app.draw_set_transform(OFFSET+foot,0,Vector2(1.0,0.33))
	for j in 3: app.draw_circle(Vector2.ZERO,18-j*3,Color("45233444"),true,-1,true)
	app.draw_set_transform(OFFSET)
	app.draw_texture_rect_region(CAST,Rect2(foot-Vector2(w/2,45+bob),Vector2(w,45)),src)

func patience(app,marker:Dictionary):
	# Small pill above the guest's head: seconds left, then the bar.
	var r:Rect2=marker.rect
	var color=Color("eb6051") if marker.fraction<=0.2 else Color("efa535") if marker.fraction<=0.5 else TEAL
	app.harbor.box(app,r,CREAM,Color("e8b972"),6,1,2)
	app.harbor.caption(app,Rect2(r.position+Vector2(0,0),Vector2(r.size.x,11)),marker.label,9,INK)
	var line=Rect2(r.position+Vector2(5,r.size.y-5),Vector2(r.size.x-10,3))
	app.harbor.box(app,line,Color("e6d7bf"),Color.TRANSPARENT,1,0)
	line.size.x*=marker.fraction
	if line.size.x>1: app.harbor.box(app,line,color,Color.TRANSPARENT,1,0)

var hud=preload("res://scripts/service_hud.gd").new()

func context(app,i:int,here:String,hint:String):
	hud.context(app,i,here,hint)

func status(app):
	var game=app.game
	var time=(1200+mini(240,int(game.seconds*2)))%1440
	app.harbor.box(app,Rect2(12,10,256,34),DARK,CREAM,17,1,3)
	app.harbor.glint(app,Vector2(28,27),6,GOLD)
	app.harbor.caption(app,Rect2(39,10,66,34),"Day %d / %d"%[game.day,game.total_days],12,CREAM)
	app.harbor.caption(app,Rect2(110,10,78,34),"%02d:%02d"%[time/60,time%60],18,CREAM)
	app.harbor.caption(app,Rect2(190,10,70,34),"$%d"%game.cash,15,GOLD)
	for x in [109,190]: app.draw_line(Vector2(x,19),Vector2(x,35),Color("ffd87a77"),1)
	if game.phase in ["settlement","result"]: return
	for action in [[Rect2(728,10,82,30),"F5  Save",app.export_log],[Rect2(816,10,88,30),"Esc  Pause",app.toggle_pause]]:
		var r=action[0]
		banner(app,r,action[1],12,TEAL if r.has_point(app.get_global_mouse_position()) else DARK)
		app.buttons.append({"rect":r,"label":action[1],"action":action[2]})
