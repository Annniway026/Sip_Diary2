extends Node2D
## Retained scenery, shared by live service and single-frame captures.
var harbor
var kit
var layout
func _draw():
	var host=get_parent()
	if host.game!=null and host.game.map==layout: paint(host,self)

static func paint(host,canvas):
	var lounge=host.lounge
	var game=host.game
	lounge.backdrop(canvas)
	canvas.draw_set_transform(Vector2(158,0))
	for fixture in game.map.colliders:
		var r=Rect2(host.world(fixture.rect.position),fixture.rect.size*0.5)
		lounge.furniture(canvas,fixture,r)
	if game.pilot:
		for cell in game.map.cabinet_cells(): lounge.bottle(canvas,cell.ingredient,host.shelf_icon_rect(cell))
		for cell in game.map.shelves: host.kit.ingredient(canvas,cell.ingredient,host.shelf_icon_rect(cell).get_center(),12)
	else:
		# Standard has no cabinet (INGREDIENT-LAYOUT-SPEC L-10); the same furniture shows display bottles only.
		for cell in display_bottles(game.map): lounge.bottle(canvas,cell.ingredient,host.screen_rect(cell.icon))
	canvas.draw_set_transform(Vector2.ZERO)

# Decoration for Standard: the twelve back-bar bottles at the Pilot cabinet's cell positions (L-14 order).
# Pure; it reads only map constants and never creates cabinet cells, reach or any interaction.
static func display_bottles(map) -> Array:
	var cells=[]
	for r in range(map.CABINET_ROWS):
		for c in range(map.CABINET_COLS):
			cells.append({"ingredient":map.BACK_BAR[r*map.CABINET_COLS+c],"rect":Rect2(48+60*c,476+48*r,60,46),"icon":Rect2(63+60*c,482+48*r,30,34)})
	return cells
