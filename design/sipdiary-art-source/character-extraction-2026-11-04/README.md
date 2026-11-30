# Character extraction — 2026-11-04

Five characters, numbered left to right in both supplied images:

1. Woman with dark updo, black blazer, cream trousers and handbag.
2. Bearded tattooed man with leather vest and boots.
3. Lavender-haired person with glasses, cardigan and art tote.
4. Woman with curly ponytail, headphones and yellow jacket.
5. Elderly man with glasses, tweed jacket and walking cane.

## Files

- `originals/`: exact copies of the two supplied lineups.
- `crops/normal/`, `crops/angry/`: rectangular crops of original pixels with the original pale background; these are source-reference crops and may retain neighboring edge fragments where figures' horizontal bounds overlap.
- `transparent/normal/`, `transparent/angry/`: individual PNG cutouts made with the built-in imagegen tool. AI extraction may introduce small differences from the original pixels; consult the original crops when exact fidelity matters.
- `preview-original-crops.png`: overview of source-reference crops.
- `preview-transparent.png`: overview of final transparent cutouts.
- `manifest.json`: file mapping, dimensions and alpha checks.
- `prompts.json`: extraction prompts and source mapping.

These assets are saved separately. Existing game resources and code are not replaced.
