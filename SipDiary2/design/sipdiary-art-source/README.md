# SipDiary single-player artwork

The seven-day Cocos project at `Midterm/cocos-last-call-week` is the source for the [Godot asset collection](../../godot/assets/sipdiary). Copied files retain their original names and bytes.

| Godot directory | Contents |
| --- | --- |
| [art](../../godot/assets/sipdiary/art) | Nine textures for the preparation station, lounge background and foreground, props and bottles. The raster manifest records 23 named frames. `source.json` preserves the original vector drawing definitions. |
| [characters](../../godot/assets/sipdiary/characters) | Ten guests with regular and impatient expressions. The cast and manifests retain the original mapping and source records. |
| [fonts](../../godot/assets/sipdiary/fonts) | Noto Sans SC (SIL Open Font License) and Permanent Marker (Apache License 2.0), with their accompanying license files. |

[Scene and prop sources](art-extraction) contain the original references, clean backgrounds, foreground layer, atlases, six separate bottle illustrations, and frame and prompt records. [Character sources](character-extraction-2026-11-04) contain the original lineups, pixel crops, transparent variants and comparison sheets. This five-character source pack uses its own numbering. Use the runtime cast and manifests when mapping in-game guests.

The original credits describe creator sketches refined with GPT Image, followed by cropping, background removal, alignment and atlas packing. The [scene generation record](raster-art-prompt.json), [bar spoon record](bar-spoon-source.json) and [bottle record](designed-bottles.md) retain their original Cocos paths.

Godot imports the textures and fonts in the asset collection. The existing scenes do not reference them yet. The source folders live outside the Godot project and preserve production artwork for later editing.
