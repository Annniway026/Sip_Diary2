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
	for cell in game.map.cabinet_cells(): lounge.bottle(canvas,cell.ingredient,host.shelf_icon_rect(cell))
	for cell in game.map.shelves: host.kit.ingredient(canvas,cell.ingredient,host.shelf_icon_rect(cell).get_center(),12)
	if host.standard(): host.legacy.paint_display_bottles(host,canvas)
	canvas.draw_set_transform(Vector2.ZERO)
