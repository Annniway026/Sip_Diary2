extends RefCounted
## Source rectangles are deliberately fitted to each object, including transparent padding.
const PROPS=preload("res://assets/toys.png")
const STOCK=preload("res://assets/inventory.png")
const PROP_NAMES=["ice-glass","bottle","shaker","spritz","book","basket","coins","register","bell","radio","notes","award","soda","martini","coffee","limes"]
const KEYS=["gin","rum","tequila","triple_sec","campari","vermouth","vodka","coffee_liqueur","whiskey","bitters","tonic","soda","lime","sugar","salt","orange","espresso","syrup","coffee_beans","sugar_cube","plain_water","cherry","mint","lime_slice"]
const DRINKS=["daiquiri","margarita","mojito","negroni","old-fashioned","espresso-martini","water","gin"]
const CUTS=[
	[44,6,216,247],[253,15,192,233],[484,4,169,245],[694,7,176,243],[935,4,143,247],[1156,4,141,247],[1371,7,149,243],[1590,7,159,244],
	[30,256,184,218],[276,256,128,219],[477,257,158,217],[695,258,156,216],[894,288,201,174],[1111,300,213,165],[1361,268,158,206],[1562,270,198,204],
	[10,492,215,173],[263,478,155,186],[454,493,210,164],[681,486,191,174],[906,476,201,192],[1127,480,188,180],[1341,494,191,164],[1561,495,197,161],
	[21,673,181,207],[238,665,199,214],[479,661,140,217],[684,679,172,195],[906,671,183,202],[1130,670,184,209],[1361,677,161,199],[1569,660,176,219]]
func region(index:int) -> Rect2:
	var a=CUTS[index]
	return Rect2(a[0],a[1],a[2],a[3])
func prop_region(id:int) -> Rect2:
	return Rect2((id%4)*313.5+1,floori(id/4.0)*313.5+1,311,311)
func fit(app,tex,src:Rect2,p:Vector2,w:float,h:float):
	var size=src.size*minf(w/src.size.x,h/src.size.y)
	app.draw_texture_rect_region(tex,Rect2(p-size*0.5,size),src)
func toy(app,id:int,p:Vector2,size:float):
	fit(app,PROPS,prop_region(id),p,size,size)
func drink(app,key:String,p:Vector2,size:float):
	var id=DRINKS.find(key)
	fit(app,STOCK,region(24+id if id>=0 else 28),p,size,size)
func ingredient(app,key:String,p:Vector2,size:float):
	var id=KEYS.find(key)
	fit(app,STOCK,region(id if id>=0 else 23),p,size,size)
