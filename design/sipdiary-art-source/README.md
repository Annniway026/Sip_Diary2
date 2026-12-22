# SipDiary single-player artwork

The creator's earlier seven-day Cocos project (`cocos-last-call-week`) supplied the original Godot artwork. The December 19 cleanup retired the unused artwork from the Godot resource tree. Unique images and original manifests are preserved in [retired-godot](retired-godot/); identical copies were removed after SHA-256 comparison with the design sources below.

| Directory | Contents |
| --- | --- |
| [Retired art](retired-godot/art/) | Hand-drawn scenery and character sheet, three unique raster textures, original manifests and vector definitions. |
| [Retired characters](retired-godot/characters/) | Unique guest images and original cast and expression manifests. |
| [fonts](../../godot/assets/sipdiary/fonts) | Noto Sans SC (SIL Open Font License) and Permanent Marker (Apache License 2.0), with their accompanying license files. |

[Scene and prop sources](art-extraction) contain the original references, clean backgrounds, foreground layer, atlases, six separate bottle illustrations, and frame and prompt records. [Character sources](character-extraction-2026-11-04) contain the original lineups, pixel crops, transparent variants and comparison sheets. The archived manifests preserve the historical cast and resource names.

The original credits describe creator sketches refined with GPT Image, followed by cropping, background removal, alignment and atlas packing. The [scene generation record](raster-art-prompt.json), [bar spoon record](bar-spoon-source.json) and [bottle record](designed-bottles.md) retain their original Cocos paths.

### Identical images in the original source folders

| Former `art/raster/` filename | Retained source |
| --- | --- |
| `extra-props.png` | [extra-props.png](art-extraction/atlases/extra-props.png) |
| `garnish-and-lounge.png` | [garnish-and-lounge.png](art-extraction/atlases/garnish-and-lounge.png) |
| `lounge-background.png` | [lounge-clean.png](art-extraction/backgrounds/lounge-clean.png) |
| `lounge-foreground.png` | [lounge-counter.png](art-extraction/layers/lounge-counter.png) |
| `prep-background.png` | [prep-clean.png](art-extraction/backgrounds/prep-clean.png) |
| `prep-tools.png` | [prep-tools.png](art-extraction/atlases/prep-tools.png) |

The former `characters/guest-06.png` through `guest-10.png` correspond in order to `guest-01.png` through `guest-05.png` in [transparent/normal](character-extraction-2026-11-04/transparent/normal/). The same numbering applies to the former `characters/impatient/` images and [transparent/angry](character-extraction-2026-11-04/transparent/angry/). The original Godot import descriptors are no longer needed for these source images.
