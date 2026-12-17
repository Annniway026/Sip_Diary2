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

func furniture(app,item:Dictionary,r:Rect2):
	# Props only. Name tags are drawn by main.gd only while a player is in reach (reach_tags).
	var id:String=item.id
	if id.begins_with("chair-"):
		prop(app,1,r.grow(3),item.side=="right")
	elif id.begins_with("seat-"):
		if item.kind=="table": prop(app,0,Rect2(r.position-Vector2(2,12),r.size+Vector2(4,13)))
		else: prop(app,2,r.grow(0.4))
	elif id.begins_with("slot-"):
		prop(app,10,Rect2(r.position-Vector2(0,5),r.size+Vector2(0,5)))
	elif id=="return":
		prop(app,8,Rect2(r.position-Vector2(6,11),r.size+Vector2(12,14)))
	elif id=="prep" or id=="materials":
		prop(app,9,Rect2(r.position-Vector2(1,4),r.size+Vector2(2,5)))
	else:
		var index={"glass":4,"ice":5,"sink":6,"tap":7,"pos":3}.get(id,-1)
		if index<0: return
		var extra={"glass":8,"ice":8,"sink":8,"tap":15,"pos":5}[id]
		prop(app,index,Rect2(r.position-Vector2(0,extra),r.size+Vector2(0,extra)))

# The name tag a fixture shows (same place the always-on tag used to sit), or {} if it has none.
func fixture_tag(app,item:Dictionary,r:Rect2) -> Dictionary:
	var id:String=item.id
	if id.begins_with("chair-") or id in ["return","prep","cabinet","work"] or item.get("label","")=="": return {}
	var label=item.label.capitalize() if item.label!="POS" else "POS"
	var tag_at=r.get_center().x
	var tag_y=r.end.y-9
	if id.begins_with("seat-"): tag_y+=2 if item.kind=="table" else -4
	elif id.begins_with("slot-"):
		tag_at=r.position.x+9
		tag_y-=3
	elif id!="materials":
		if not id in ["glass","ice","sink","tap","pos"]: return {}
		tag_y-=1
		if id=="pos": tag_y-=6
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
