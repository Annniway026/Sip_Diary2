# Check record

- Both backgrounds keep their original sizes: 1774×887 and 1671×941.
- The transparent foreground has the same canvas as the ordering area: 1671×941, with transparent pixels at the top.
- Both object atlases have a real RGBA alpha channel; pixels with alpha 0 make up about 62.75% and 57.59% respectively.
- 16 + 12 objects were identified from the main connected outlines at alpha ≥ 64; SpriteFrames are defined by the full outline bounds plus 10 px of padding, without changing PNG pixels.
- The 28 tiles have unique names and their rects lie inside the atlases; both plist XML files parse.
- Checked in a real browser on light and dark backgrounds: objects are complete, no neighbouring bottle bottoms bleed in, and transparent areas show no visible coloured fringes.
- The preview page has no console errors.
- The PNGs and plists have not been imported into the current Creator project for an actual run check; the current game is unchanged.
- Made with AI-assisted cut-out / rebuild / repaint using the built-in image_gen; this pack is not an original PSD or lossless source layers. The full prompts are in prompts.json.
