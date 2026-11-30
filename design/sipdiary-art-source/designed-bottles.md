# Designed bottle assets

Source artwork supplied by the user:

- ../art-extraction/atlases/alcohol/gin.png
- ../art-extraction/atlases/alcohol/whiskey.png

Runtime cutouts are assets/resources/art/raster/gin-designed.png and whiskey-designed.png. The raster manifest frames their visible alpha bounds without resampling. Both shelf sprites and carried/pouring sprites use these same frames. Original source images remain untouched. Redundant text overlays were removed for these two bottles.

Background extraction used the built-in image_gen tool with transparent_background=true, separately for each bottle. Generated cutouts preserve the design as an edited rendition rather than a pixel-identical extraction.

## Final prompts

GIN: Use case: background-extraction. Create a game sprite cutout of exactly this supplied GIN bottle. Remove only the pale cream background outside the bottle silhouette, replacing it with actual transparent alpha. Preserve the original bottle shape, green cap, pale pink glass, botanical berry label artwork, exact GIN text, warm burgundy outlines, colors and texture. Keep bottle upright, entire bottle visible, tightly framed with a small transparent margin. Do not redesign, add shadows, add objects or change the label. Output a single bottle on truly transparent background.

WHISKEY: Use case: background-extraction. Edit target: the provided WHISKEY bottle. Create a game sprite cutout, removing only the pale cream background outside the bottle silhouette and replacing it with true transparent alpha. Preserve the exact existing upright bottle silhouette, brown cap, amber whiskey, mountain and barrel artwork, exact WHISKEY lettering, label, warm burgundy outlines, colors and painted texture. Entire bottle visible, tightly framed with a small transparent margin. No redesign, shadows or extra objects. One bottle only.
