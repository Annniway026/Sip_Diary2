# Layered asset pack for the bar scenes

Open index.html to see all the assets. The page works by double-clicking it and needs no network or build step.

This pack used the built-in image_gen to help cut out, rebuild and repaint the backgrounds of two flat reference images. It is not a recovered PSD and not a lossless pixel-by-pixel extraction: hidden areas, glass transparency, object outlines and colours may differ slightly from the originals. The originals are kept in references for comparison.

Contents:

- backgrounds/prep-clean.png: the prep-station base image, 1774×887. Movable bottles, glasses, tools, garnish boxes and ice were removed and the gaps repainted; the sink, tap, plants and cabinets are kept.
- backgrounds/lounge-clean.png: the ordering-area base image, 1671×941. The three near chair backs, the cash register and the drinks menu were removed; distant fixed furniture and lighting are kept.
- layers/lounge-counter.png: a 1671×941 transparent foreground occlusion layer, on the same canvas as the ordering area.
- atlases/prep-tools.png + .plist: 16 separate SpriteFrames: four bottles, four glasses, a shaker, an ice scoop, a bar spoon, ice tongs, a single ice cube, a lime, a lemon and an empty rack.
- atlases/garnish-and-lounge.png + .plist: 12 SpriteFrames: six garnish boxes, the cash register, the drinks menu, a chair back, an ice pile and two decorative bottles.
- manifest.json: integer pixel rectangles for every atlas slice. The origin is the top left; slices are placed by their alpha outline with 10 px of transparent padding, and the original PNG pixels are not rewritten.
- prompts.json: the full prompts and tool modes of the five processing steps in this pass.

The atlases are transparent PNGs plus slice coordinates, not 28 separately saved PNG files. Each tile can be used on its own as a SpriteFrame; the plist is the generic atlas format 2, so check the atlas detection result first when importing into the target Creator project. This pass did not change the current game or verify an actual Creator import.

Cocos integration notes: copy each PNG and its plist of the same name together into a dedicated art folder and confirm that child SpriteFrames are generated; if SpriteFrames are created by coordinates, use the rects in the manifest. Glasses, spoons and the like still need their own grab points and collision areas. The separate glass images are complete illustrations; drawing liquid in a glass live would need further splitting into back wall / liquid mask / front-wall highlight.

Ordering-area layers: background → chair backs and customers → foreground counter → cash register, drinks menu and finished drinks → HUD. The foreground layer is stacked at the same size as the background; the AI-rebuilt edges must be checked for alignment in the actual scene.

The prep-station original is 2:1 and the ordering area is about 16:9. When integrating, do not stretch both images straight to 1600×900; first decide the crop/camera range of the continuous prep-station canvas.

The extra glass shapes and garnishes in the originals are art assets only; they do not add drinks, recipes or an upgrade system to the game.
