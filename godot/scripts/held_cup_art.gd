extends RefCounted
## Pure presentation. The cup view in main.gd owns visibility and knowledge boundaries.
const INGREDIENT_ART=preload("res://scripts/ingredient_art.gd")
# CP-19 V2-A. These opaque sRGB cores feed both the vessel and its legend.
const PIGMENTS={
	"gin":Color("438e8a"),
	"vodka":Color("f4e8e6"),
	"rum":Color("a25b3b"),
	"tequila":Color("ecd36c"),
	"whiskey":Color("a66a1f"),
	"triple_sec":Color("e97c24"),
	"campari":Color("c7332d"),
	"vermouth":Color("712b3b"),
	"bitters":Color("8b4973"),
	"coffee_liqueur":Color("563726"),
	"espresso":Color("291b16"),
	"tonic":Color("8bb4d7"),
	"soda":Color("a3c49d"),
	"plain_water":Color("428cbe"),
	"lime":Color("a6bc42"),
	"mint":Color("659c46"),
	"sugar":Color("ebc2ae"),
	"sugar_cube":Color("aea19f"),
	"syrup":Color("d9a339"),
	"ice":Color("c1e5f4"),
}

# CP-04a/CP-04b. Left x extents are mirrored around x 31 at panel-local depths.
const PROFILE_DEPTHS=[28.0,33.0,66.0,75.0,85.0]
const PROFILES={
	"rocks":[7.0,7.0,8.0,9.0,12.0],
	"highball":[12.0,12.0,13.0,14.0,16.0],
	"balloon":[8.0,6.0,10.0,15.0,22.0],
	"coupe":[8.0,7.0,14.0,19.0,22.0],
	"martini":[7.0,8.0,17.0,21.0,24.0],
	"shaker":[7.0,7.0,11.0,13.0],
	# CP-04b (v2.4): straight vertical sides, outer pixel columns 10-52 at every depth (see mirror_x),
	# for every order glass without the engine's exact fact and for the courtesy glass (R2-A).
	# No stem or foot.
	"rectangle":[10.0,10.0,10.0,10.0,10.0],
}

func ingredient_colour(key: String,fallback: Color) -> Color:
	return PIGMENTS.get(key,fallback)

func _profile_left(profile: String,y: float) -> float:
	var sides: Array=PROFILES.get(profile,PROFILES.rocks)
	for index in range(1,sides.size()):
		if y<=PROFILE_DEPTHS[index]:
			# Linear between the CP-04a cross-sections: an eased curve bulges past the straight
			# taper near each section's top, so fills could cross the specified extents.
			var progress=clampf(inverse_lerp(PROFILE_DEPTHS[index-1],PROFILE_DEPTHS[index],y),0.0,1.0)
			return lerpf(sides[index-1],sides[index],progress)
	return sides.back()

func vessel_edges(origin: Vector2,profile: String,y: float,inset: float=0.0) -> Vector2:
	# Sample between the same logical pixel rows as vessel_band so neighboring pieces
	# use an identical silhouette even when a portion ends on a fractional row.
	var row=floorf(y)
	var left=lerpf(_profile_left(profile,row),_profile_left(profile,row+1.0),y-row)+inset
	return Vector2(origin.x+left,origin.x+mirror_x(profile)-left)

func mirror_x(profile: String) -> float:
	# CP-04a profiles mirror about x 31 (unchanged). The CP-04b rectangle reads "x 10-52" as whole
	# pixel columns (spec 7.6 item 7): its outer pixel boundary is x 10 to x 53, so it mirrors about
	# 31.5. Fills at inset 1 cover x 11 to 52, i.e. pixel columns 11-51 (QA T22 Finding 2).
	return 63.0 if profile=="rectangle" else 62.0

func vessel_band(origin: Vector2,profile: String,top: float,bottom: float,inset: float=0.0) -> PackedVector2Array:
	var left=PackedVector2Array()
	var right=PackedVector2Array()
	var depths=PackedFloat32Array([top])
	for row in range(floori(top)+1,ceili(bottom)):
		depths.append(float(row))
	depths.append(bottom)
	for y in depths:
		var edges=vessel_edges(origin,profile,y,inset)
		left.append(Vector2(edges.x,origin.y+y))
		right.append(Vector2(edges.y,origin.y+y))
	right.reverse()
	left.append_array(right)
	return left

## Reuse the native StyleBox contract without loading the old scenery textures.
var faces={}
func panel_style(fill:Color,edge:Color,radius:int=6,shadow:bool=true) -> StyleBoxFlat:
	var key=[fill,edge,radius,shadow]
	if faces.has(key): return faces[key]
	var style=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.anti_aliasing=true
	style.shadow_size=2 if shadow else 0
	style.shadow_color=Color(0.25,0.10,0.16,0.25)
	style.shadow_offset=Vector2(0,2) if shadow else Vector2.ZERO
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: style.set_expand_margin(side,0)
	faces[key]=style
	return style

func icon(canvas,kit,key:String,area:Rect2):
	if kit.KEYS.has(key):
		kit.ingredient(canvas,key,area.get_center(),area.size.x)
	else:
		canvas.draw_set_transform(area.get_center(),0,area.size/18.0)
		INGREDIENT_ART.draw(canvas,key,Rect2(-9,-9,18,18))
		canvas.draw_set_transform(Vector2.ZERO)

func text_tint(colour:Color,muted:Color,warning:Color) -> Color:
	if colour==muted: return Color("bfd8d2")
	if colour==warning: return Color("ff9c89")
	return colour

func rounded(canvas,rect:Rect2,fill:Color,edge:Color):
	# A compact squared lip on dialogue cards keeps the full top border clear.
	var radius=4 if rect.size.y<160 else 22
	var backing=panel_style(fill,edge,radius)
	canvas.draw_style_box(backing,rect)
	canvas.harbor.box(canvas,rect.grow(-1),edge.lightened(0.25),edge,radius-1,1)
	canvas.harbor.box(canvas,rect.grow(-2),canvas.CREAM,Color("fffbed"),maxi(2,radius-2),1)
	if rect.size.y>=160:
		canvas.harbor.box(canvas,rect.grow(-7),Color.TRANSPARENT,edge.lightened(0.24),radius-6,1)
