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

func rounded(canvas,rect:Rect2,fill:Color,edge:Color):
	# A compact squared lip on dialogue cards keeps the full top border clear.
	var radius=4 if rect.size.y<160 else 22
	var backing=panel_style(fill,edge,radius)
	canvas.draw_style_box(backing,rect)
	canvas.harbor.box(canvas,rect.grow(-1),edge.lightened(0.25),edge,radius-1,1)
	canvas.harbor.box(canvas,rect.grow(-2),canvas.CREAM,Color("fffbed"),maxi(2,radius-2),1)
	if rect.size.y>=160:
		canvas.harbor.box(canvas,rect.grow(-7),Color.TRANSPARENT,edge.lightened(0.24),radius-6,1)

# Small resin inlays, rasterized once per silhouette at 3x. Keys never contain game content.
var inlays={}

func inlay(canvas,origin:Vector2,key:String):
	if not inlays.has(key):
		var shape:String
		if key.begins_with("frame"):
			shape=frame_inlay(key.ends_with("2"),key.begins_with("frame-plain"))
		elif key=="lid":
			shape="""<defs><linearGradient id="metal"><stop stop-color="#557271"/><stop offset=".21" stop-color="#fff9e7"/><stop offset=".55" stop-color="#afc8c4"/><stop offset=".82" stop-color="#f4fffc"/><stop offset="1" stop-color="#658588"/></linearGradient></defs>
			<path d="M10 27.6 Q10 24 15 23 V20 Q15 18.6 17 18.6 H21 Q23 18.6 23 20 V23 Q28 24 28 27.6Z" fill="url(#metal)" stroke="#577472" stroke-width=".8"/>
			<path d="M15 22.5H23M11 26.5H27" stroke="#527878" stroke-width=".7"/>"""
		else:
			var parts=key.split("/")
			shape=glass_inlay(parts[0],float(parts[1]))
		var bitmap=Image.new()
		var svg='<svg xmlns="http://www.w3.org/2000/svg" width="96" height="103">'+shape+'</svg>'
		if bitmap.load_svg_from_string(svg,3.0)!=OK: return
		inlays[key]=ImageTexture.create_from_image(bitmap)
	var area=Rect2(origin,Vector2(96,103))
	canvas.draw_texture_rect(inlays[key],area,false)
	if key=="lid": canvas.cup_mark("cap",Rect2(origin+Vector2(9,18),Vector2(20,10)))
	else: canvas.cup_mark("inlay",area)

func frame_inlay(second:bool,plain:bool) -> String:
	return """<defs>
	<linearGradient id="base" x2="0" y2="1"><stop stop-color="#184846"/><stop offset=".15" stop-color="#184544"/><stop offset=".9" stop-color="#153a41"/><stop offset="1" stop-color="#09292c"/></linearGradient>
	<linearGradient id="cream" x2="0" y2="1"><stop stop-color="#fffdf0"/><stop offset=".76" stop-color="#fff1ce"/><stop offset="1" stop-color="#e5b778"/></linearGradient>
	<radialGradient id="well" cy=".66" r=".75"><stop stop-color="#fff2bd"/><stop offset=".6" stop-color="#b2d8c2"/><stop offset="1" stop-color="#558f89"/></radialGradient>
	<linearGradient id="badge" x2="0" y2="1"><stop stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient></defs>
	<rect x="1" y="1" width="94" height="101" rx="7" fill="url(#base)"/>
	<rect x="3.2" y="3" width="21" height="12.8" rx="6.4" fill="url(#badge)" stroke="#ffedb6" stroke-width=".7"/>
	<path d="M7 4.8H20" stroke="#fff" opacity=".38" stroke-linecap="round"/>
	<rect x="3" y="17" width="90" height="71" rx="7" fill="url(#cream)" stroke="#ffe4a7" stroke-width=".7"/>
	<rect x="5" y="19" width="52" height="67" rx="10" fill="url(#well)" stroke="#cca267" stroke-width=".8"/>
	<path d="M7 32Q7 21 17 21H45" fill="none" stroke="#fff9d7" opacity=".55"/>
	<ellipse cx="31" cy="82" rx="21" ry="3" fill="#2f6458" opacity=".28"/>
	<path d="M48 21L49 23L51 24L49 25L48 27L47 25L45 24L47 23Z %s" fill="#ffda84"/>
	<circle cx="43" cy="22" r=".8" fill="white"/>
	<path d="M15 94H40M56 94H81" stroke="#efcb83" opacity=".66" stroke-width=".7"/>
	<path d="M48 90L49.2 93L53 94L49.2 95L48 98L46.8 95L43 94L46.8 93Z" fill="#ffe4a0"/>""" % ((["#b0433d","#93303a"] if second else ["#0f7664","#086152"])+["M86 6L87 9L90 10L87 11L86 14L85 11L82 10L85 9Z" if plain else ""])

func glass_inlay(profile:String,bottom:float) -> String:
	var edge=vessel_edges(Vector2.ZERO,profile,29,2.1)
	var width=edge.y-edge.x
	var path=""
	for point in vessel_band(Vector2.ZERO,profile,29,bottom-1,2.1 if profile=="rectangle" else 1.1):
		path+=("M" if path=="" else "L")+"%.2f %.2f" % [point.x,point.y]
	var svg="""<defs><linearGradient id="wall">
	<stop stop-color="#154153" stop-opacity=".32"/><stop offset=".065" stop-color="#ffffff" stop-opacity=".77"/>
	<stop offset=".18" stop-color="#fffef6" stop-opacity=".18"/><stop offset=".36" stop-color="white" stop-opacity="0"/>
	<stop offset=".62" stop-color="white" stop-opacity="0"/><stop offset=".83" stop-color="#11304b" stop-opacity=".21"/>
	<stop offset=".93" stop-color="#c9ffff" stop-opacity=".59"/><stop offset="1" stop-color="#084760" stop-opacity=".27"/>
	</linearGradient></defs>
	<path d="%sZ" fill="url(#wall)"/>
	<rect x="%.2f" y="29.2" width="%.2f" height="2.6" rx="1.3" fill="#ffffff" opacity=".72"/>
	<path d="M%.2f 33.5l1 7" stroke="white" stroke-width="1.7" stroke-linecap="round" opacity=".84"/>
	<circle cx="%.2f" cy="44" r="1" fill="white" opacity=".76"/>""" % [path,edge.x,width,edge.x+5,edge.x+6.5]
	return svg
