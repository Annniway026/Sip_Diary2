extends RefCounted
## Raster regions are calibrated independently of authoritative world/hit rectangles.
const MAP = preload("res://assets/sipdiary/art/handdrawn/map-source.png")
const SETUP = preload("res://assets/sipdiary/art/handdrawn/setup-source.png")
const RECEIPT = preload("res://assets/sipdiary/art/handdrawn/settlement-source.png")
const PEOPLE = preload("res://assets/sipdiary/art/handdrawn/characters.png")
const PLUM = Color("6e3e4b")
var character_regions: Array[Rect2]=[]

func _init():
	var sheet=PEOPLE.get_image()
	var cell=sheet.get_width()/3
	for i in range(3):
		var used=sheet.get_region(Rect2i(i*cell,0,cell,sheet.get_height())).get_used_rect()
		character_regions.append(Rect2(used.position+Vector2i(i*cell,0),used.size))

func region(canvas: CanvasItem, texture: Texture2D, target: Rect2, source: Rect2):
	var scale = texture.get_size()/Vector2(960,540)
	canvas.draw_texture_rect_region(texture,target,Rect2(source.position*scale,source.size*scale))

func rounded(canvas: CanvasItem, rect: Rect2, fill: Color, edge: Color=PLUM, radius: int=6):
	canvas.draw_style_box(panel_style(fill,edge,radius),rect)

func panel_style(fill: Color, edge: Color=PLUM, radius: int=6, shadow: bool=true) -> StyleBoxFlat:
	# The shared rounded plum panel. Every caller keeps the 2 px drop shadow unless it opts out
	# (T22 CP-18: the held-cup panel has no shadow and no expansion, so it stays inside its rect).
	var style=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.anti_aliasing=true
	if shadow:
		style.shadow_color=Color(0.25,0.10,0.16,0.25)
		style.shadow_size=2
		style.shadow_offset=Vector2(0,2)
	else:
		style.shadow_size=0
		style.shadow_offset=Vector2.ZERO
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: style.set_expand_margin(side,0)
	return style

func background(canvas: CanvasItem):
	# A text-free corner of the setup artwork supplies the shared paper/checker field.
	for y in range(0,540,240):
		for x in range(0,960,400):
			var size=Vector2(mini(400,960-x),mini(240,540-y))
			region(canvas,SETUP,Rect2(Vector2(x,y),size),Rect2(Vector2.ZERO,size))

func setup_decor(canvas: CanvasItem):
	region(canvas,SETUP,Rect2(65,268,320,177),Rect2(53,257,318,177))

func receipt(canvas: CanvasItem):
	# Align the empty frame and button separately, avoiding the concept's offsets.
	region(canvas,RECEIPT,Rect2(100,72,760,414),Rect2(94,65,770,415))
	# Cover the source button with a clean panel patch; the real action is drawn at
	# its existing hit rectangle by button(), rather than baked into the receipt.
	region(canvas,RECEIPT,Rect2(268,362,424,80),Rect2(270,270,424,80))

func button_base(canvas: CanvasItem, rect: Rect2, primary: bool):
	if primary:
		region(canvas,RECEIPT,rect,Rect2(292,368,376,38))
	else:
		rounded(canvas,rect,Color("805264"))

func floor_patch(canvas: CanvasItem, rect: Rect2, work: bool=false):
	var patch=Rect2(280,425,32,16) if work else Rect2(550,206,32,24)
	var y=rect.position.y
	while y<rect.end.y:
		var x=rect.position.x
		while x<rect.end.x:
			var size=Vector2(minf(patch.size.x,rect.end.x-x),minf(patch.size.y,rect.end.y-y))
			region(canvas,MAP,Rect2(Vector2(x,y),size),Rect2(patch.position,size))
			x+=patch.size.x
		y+=patch.size.y

func room(canvas: CanvasItem):
	floor_patch(canvas,Rect2(12,56,620,450))
	floor_patch(canvas,Rect2(32,301,500,195),true)
	rounded(canvas,Rect2(20,64,604,42),Color("805264"))
	region(canvas,MAP,Rect2(252,67,217,34),Rect2(402,66,229,31))

func fixture(canvas: CanvasItem, item: Dictionary, rect: Rect2):
	var id: String=item.id
	var source=Rect2()
	var target=rect
	if id=="return": source=Rect2(188,289,192,57)
	elif id=="prep": prep_table(canvas,rect); return
	elif id.begins_with("chair-"): chair(canvas,rect,item.get("side","left")); return
	elif id=="pos": source=Rect2(688,443,58,51)
	elif id.begins_with("slot-"):
		var index=int(id.trim_prefix("slot-"))-1
		source=Rect2(337+index*39.8,378,39.8,41)
	elif id.begins_with("seat-"):
		if item.kind=="table":
			source=Rect2(238,133,82,50)
			target=Rect2(rect.position-Vector2(0,10),rect.size+Vector2(0,10))
		elif rect.position.y<300:
			var index=roundi((rect.position.x-324)/52.0)
			source=Rect2(478+index*53.5,289,53.5,57)
		else:
			var index=roundi((rect.position.y-343)/52.0)
			source=Rect2(689,338+index*53,56,54)
	else:
		source={"glass":Rect2(218,365,58,43),"ice":Rect2(218,421,58,43),"materials":Rect2(327,449,110,45),"sink":Rect2(470,442,76,52),"tap":Rect2(574,441,42,54)}.get(id,Rect2())
	if source.has_area(): region(canvas,MAP,target,source)

const TABLE_TOP = Color("f3dcb5")
const TABLE_FACE = Color("9a8f5a")
const TABLE_SHADE = Color("6f6840")
const CHAIR_SEAT = Color("b07a4f")
const CHAIR_EDGE = Color("4a2c1d")

func prep_table(canvas: CanvasItem, rect: Rect2):
	# T21 L-09: the Prep table is furniture with a cream top (rule y 796-838) and a front face (838-860),
	# drawn into its collider rect so the hit area and the picture agree.
	var top_height=roundf(rect.size.y*42.0/64.0)
	canvas.draw_rect(rect.grow(1),PLUM)
	canvas.draw_rect(Rect2(rect.position+Vector2(0,top_height),Vector2(rect.size.x,rect.size.y-top_height)),TABLE_FACE)
	canvas.draw_rect(Rect2(rect.position+Vector2(0,rect.size.y-3),Vector2(rect.size.x,3)),TABLE_SHADE)
	for x in [rect.position.x+3,rect.end.x-7]:
		canvas.draw_rect(Rect2(Vector2(x,rect.position.y+top_height+2),Vector2(4,rect.size.y-top_height-2)),TABLE_SHADE)
	canvas.draw_rect(Rect2(rect.position,Vector2(rect.size.x,top_height)),TABLE_TOP)
	canvas.draw_rect(Rect2(rect.position+Vector2(0,top_height-1),Vector2(rect.size.x,1)),PLUM)

func chair(canvas: CanvasItem, rect: Rect2, side: String):
	# T21 L-12: a top-down chair seat with its back on the outer side; furniture only.
	rounded(canvas,rect,CHAIR_SEAT,CHAIR_EDGE,3)
	var back=Rect2(rect.position,Vector2(4,rect.size.y)) if side=="left" else Rect2(Vector2(rect.end.x-4,rect.position.y),Vector2(4,rect.size.y))
	canvas.draw_rect(back,CHAIR_EDGE)

const CABINET_WOOD = Color("4a2c1d")
const CABINET_EDGE = Color("2a1a12")
const CABINET_BACK = Color("6b4330")
const CABINET_SHELF = Color("8a5a3c")

func cabinet(canvas: CanvasItem, rect: Rect2, cells: Array):
	# T21 L-20: a dark-wood liquor cabinet in the collider rect, with one compartment per grid cell.
	canvas.draw_rect(rect.grow(1),CABINET_EDGE)
	canvas.draw_rect(rect,CABINET_WOOD)
	canvas.draw_rect(Rect2(rect.position,Vector2(rect.size.x,2)),CABINET_SHELF)
	for cell in cells:
		var inner=Rect2(cell.position+Vector2(1,1),cell.size-Vector2(2,2))
		canvas.draw_rect(inner,CABINET_BACK)
		canvas.draw_rect(Rect2(Vector2(inner.position.x,inner.end.y-2),Vector2(inner.size.x,2)),CABINET_SHELF)
		canvas.draw_rect(inner,CABINET_EDGE,false,1.0)

func person(canvas: CanvasItem, at: Vector2, number: int):
	var index=number-1 if number in [1,2] else 2
	var source=character_regions[index]
	var size=Vector2(32*source.size.x/source.size.y,32)
	canvas.draw_texture_rect_region(PEOPLE,Rect2(at+Vector2(-size.x/2,-23),size),source)
