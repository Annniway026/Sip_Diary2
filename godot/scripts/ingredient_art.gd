extends RefCounted
## Pixel icons for the Pilot ingredient shelves (T18). Every ingredient has its own
## shape and colours so players can find it by sight; drawn at shelf size (~14x16 px).

const SPECS = {
	# Back bar: bottles and cans
	"gin": {"shape":"tall","body":Color("cfe8f0"),"label":Color("3a6fb0"),"cap":Color("9aa5b1")},
	"rum": {"shape":"round","body":Color("b06a2c"),"label":Color("f4e5c6"),"cap":Color("3a2a1a")},
	"tequila": {"shape":"tall","body":Color("e8d27a"),"label":Color("2e8b57"),"cap":Color("3a2a1a")},
	"triple_sec": {"shape":"square","body":Color("f0a040"),"label":Color("f4e5c6"),"cap":Color("c0392b")},
	"campari": {"shape":"tall","body":Color("c0392b"),"label":Color("f4e5c6"),"cap":Color("3a2a1a")},
	"vermouth": {"shape":"round","body":Color("7a2a3a"),"label":Color("e9ae54"),"cap":Color("e9ae54")},
	"vodka": {"shape":"tall","body":Color("eef2f5"),"label":Color("c0392b"),"cap":Color("c0392b")},
	"coffee_liqueur": {"shape":"square","body":Color("3b2416"),"label":Color("e9ae54"),"cap":Color("e9ae54")},
	"whiskey": {"shape":"square","body":Color("c8802a"),"label":Color("2a1f33"),"cap":Color("2a1f33")},
	"bitters": {"shape":"dropper","body":Color("6b3a1e"),"label":Color("f2d16b"),"cap":Color("f4e5c6")},
	"tonic": {"shape":"can","body":Color("e8f4f8"),"label":Color("2c7fb8"),"cap":Color("9aa5b1")},
	"soda": {"shape":"can","body":Color("dff2ea"),"label":Color("2e8b57"),"cap":Color("9aa5b1")},
	# Front shelf: fruit and pantry
	"lime": {"shape":"fruit","body":Color("6cbf3a"),"label":Color("b5e37a")},
	"sugar": {"shape":"bowl","body":Color("f7f3ea"),"label":Color("8e7a63")},
	"salt": {"shape":"shaker","body":Color("f4f4f4"),"label":Color("9aa5b1")},
	"orange": {"shape":"fruit","body":Color("f39c34"),"label":Color("ffd08a")},
	"espresso": {"shape":"cup","body":Color("f4e5c6"),"label":Color("3b2416")},
	"syrup": {"shape":"jar","body":Color("e0a43a"),"label":Color("f4e5c6"),"cap":Color("7a4b2a")},
	"coffee_beans": {"shape":"beans","body":Color("8e7a63"),"label":Color("4a2c18")},
	"sugar_cube": {"shape":"cubes","body":Color("fbfaf6"),"label":Color("d7d0c2")},
	"plain_water": {"shape":"jug","body":Color("8fc9e8"),"label":Color("e8f4f8")},
	"cherry": {"shape":"cherry","body":Color("c8102e"),"label":Color("2e8b57")},
	"mint": {"shape":"sprig","body":Color("3fa34d"),"label":Color("7fd17f")},
	"lime_slice": {"shape":"wedge","body":Color("8fd14f"),"label":Color("e6f5c9")},
}
const OUTLINE = Color("2a1f33")

static func draw(canvas: CanvasItem, key: String, area: Rect2):
	var spec: Dictionary = SPECS.get(key, {"shape":"tall","body":Color("ddc3c1"),"label":Color("452b3c"),"cap":Color("452b3c")})
	var c := area.get_center().round()
	var body: Color = spec.body
	var label: Color = spec.label
	var cap: Color = spec.get("cap", OUTLINE)
	match spec.shape:
		"tall":
			_box(canvas, Rect2(c+Vector2(-1,-8),Vector2(3,4)), body)
			_box(canvas, Rect2(c+Vector2(-1,-9),Vector2(3,1)), cap)
			_box(canvas, Rect2(c+Vector2(-3,-4),Vector2(7,11)), body)
			canvas.draw_rect(Rect2(c+Vector2(-3,-1),Vector2(7,4)), label)
		"round":
			_box(canvas, Rect2(c+Vector2(-1,-8),Vector2(3,3)), body)
			_box(canvas, Rect2(c+Vector2(-1,-9),Vector2(3,1)), cap)
			canvas.draw_circle(c+Vector2(0.5,2), 5.0, OUTLINE)
			canvas.draw_circle(c+Vector2(0.5,2), 4.0, body)
			canvas.draw_rect(Rect2(c+Vector2(-2,1),Vector2(5,2)), label)
		"square":
			_box(canvas, Rect2(c+Vector2(-1,-8),Vector2(3,3)), body)
			_box(canvas, Rect2(c+Vector2(-1,-9),Vector2(3,1)), cap)
			_box(canvas, Rect2(c+Vector2(-4,-5),Vector2(9,12)), body)
			canvas.draw_rect(Rect2(c+Vector2(-3,-2),Vector2(7,5)), label)
		"dropper":
			_box(canvas, Rect2(c+Vector2(-1,-7),Vector2(3,4)), cap)
			_box(canvas, Rect2(c+Vector2(-3,-3),Vector2(7,9)), body)
			canvas.draw_rect(Rect2(c+Vector2(-2,0),Vector2(5,3)), label)
		"can":
			_box(canvas, Rect2(c+Vector2(-3,-6),Vector2(7,12)), body)
			canvas.draw_rect(Rect2(c+Vector2(-3,-6),Vector2(7,1)), cap)
			canvas.draw_rect(Rect2(c+Vector2(-3,-1),Vector2(7,3)), label)
		"fruit":
			canvas.draw_circle(c+Vector2(0.5,1), 5.5, OUTLINE)
			canvas.draw_circle(c+Vector2(0.5,1), 4.5, body)
			canvas.draw_rect(Rect2(c+Vector2(-2,-2),Vector2(2,2)), label)
			canvas.draw_rect(Rect2(c+Vector2(0,-6),Vector2(2,2)), Color("2e8b57"))
		"bowl":
			canvas.draw_circle(c+Vector2(0.5,-1), 4.0, body)
			_box(canvas, Rect2(c+Vector2(-5,0),Vector2(11,5)), label)
			canvas.draw_rect(Rect2(c+Vector2(-4,-1),Vector2(9,2)), body)
		"shaker":
			_box(canvas, Rect2(c+Vector2(-3,-4),Vector2(7,10)), body)
			canvas.draw_rect(Rect2(c+Vector2(-3,-6),Vector2(7,3)), label)
			for x in [-2,0,2]: canvas.draw_rect(Rect2(c+Vector2(x,-5),Vector2(1,1)), OUTLINE)
		"cup":
			_box(canvas, Rect2(c+Vector2(-4,-2),Vector2(8,6)), body)
			canvas.draw_rect(Rect2(c+Vector2(-3,-2),Vector2(6,2)), label)
			canvas.draw_rect(Rect2(c+Vector2(4,-1),Vector2(2,3)), body)
			canvas.draw_rect(Rect2(c+Vector2(-5,4),Vector2(11,1)), Color("9aa5b1"))
		"jar":
			_box(canvas, Rect2(c+Vector2(-4,-3),Vector2(9,10)), body)
			canvas.draw_rect(Rect2(c+Vector2(-3,-6),Vector2(7,3)), cap)
			canvas.draw_rect(Rect2(c+Vector2(-2,0),Vector2(5,3)), label)
		"beans":
			_box(canvas, Rect2(c+Vector2(-5,1),Vector2(11,5)), body)
			for at in [Vector2(-3,-1),Vector2(1,-2),Vector2(-1,0),Vector2(3,0)]:
				canvas.draw_rect(Rect2(c+at,Vector2(2,2)), label)
		"cubes":
			for at in [Vector2(-5,0),Vector2(0,0),Vector2(-2,-5)]:
				_box(canvas, Rect2(c+at,Vector2(5,5)), body)
				canvas.draw_rect(Rect2(c+at+Vector2(1,1),Vector2(3,1)), label)
		"jug":
			_box(canvas, Rect2(c+Vector2(-4,-4),Vector2(8,11)), body)
			canvas.draw_rect(Rect2(c+Vector2(4,-2),Vector2(2,5)), body)
			canvas.draw_rect(Rect2(c+Vector2(-5,-5),Vector2(3,2)), body)
			canvas.draw_rect(Rect2(c+Vector2(-3,0),Vector2(6,1)), label)
		"cherry":
			canvas.draw_line(c+Vector2(-2,1), c+Vector2(1,-6), spec.label, 1.0)
			canvas.draw_line(c+Vector2(3,2), c+Vector2(1,-6), spec.label, 1.0)
			canvas.draw_circle(c+Vector2(-2,3), 3.0, body)
			canvas.draw_circle(c+Vector2(3,4), 3.0, body)
			canvas.draw_rect(Rect2(c+Vector2(-3,2),Vector2(1,1)), Color("ffb3b3"))
		"sprig":
			canvas.draw_line(c+Vector2(0,6), c+Vector2(0,-5), Color("2e6b33"), 1.0)
			for at in [Vector2(-4,-4),Vector2(1,-2),Vector2(-4,1),Vector2(1,3)]:
				canvas.draw_rect(Rect2(c+at,Vector2(4,3)), body)
				canvas.draw_rect(Rect2(c+at+Vector2(1,1),Vector2(2,1)), label)
		"wedge":
			var pts := PackedVector2Array([c+Vector2(-6,3),c+Vector2(6,3),c+Vector2(4,-2),c+Vector2(0,-4),c+Vector2(-4,-2)])
			canvas.draw_colored_polygon(pts, body)
			canvas.draw_colored_polygon(PackedVector2Array([c+Vector2(-4,2),c+Vector2(4,2),c+Vector2(0,-2)]), label)
			canvas.draw_rect(Rect2(c+Vector2(-6,3),Vector2(13,1)), Color("2e8b57"))

static func _box(canvas: CanvasItem, r: Rect2, fill: Color):
	# Filled pixel box with a dark outline so icons read on any shelf colour.
	canvas.draw_rect(r.grow(1), OUTLINE)
	canvas.draw_rect(r, fill)
