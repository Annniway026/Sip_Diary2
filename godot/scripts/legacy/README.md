# The two earlier modes

Players can only choose guess-the-drink. This folder keeps the two modes that came before it:

- **Standard** (`pilot=false`): the Web reference rules, checked against saved Web snapshots.
- **Recommendation flow** (`--ordering=recommend`): used for the P08/HPAIR evidence.

| File | Extends | Holds |
| --- | --- | --- |
| `legacy_game.gd` | `../game.gd` | rules of both modes; overrides the functions marked "mode hook" |
| `legacy_agent.gd` | `../agent.gd` | the local teammate for both modes |
| `legacy_ui.gd` | — | their hints, choice buttons, drawing and capture screens, called by `main.gd` |
| `conversation.gd` | — | recommendation dialogue |

Nothing outside loads these files except `main.gd`, which looks for `legacy_ui.gd` and runs only the guess game when it is missing.

## Deleting the modes

1. Delete `godot/scripts/legacy/` and `godot/tests/legacy/`. The game and the main test suite run at this point.
2. Delete `tools/test-godot-agent.ps1`, `tools/test-godot-history-pair.ps1` and `tools/test-godot-ava-history.ps1`; they run scripts from `tests/legacy`.
3. Then tidy what is unused but harmless:
   - `main.gd`, `service_hud.gd`, `room_art.gd`: reduce each line that mentions `legacy`, `old_mode()` or `standard()` to its guess branch (many hold both), and remove the variables `pilot` and `ordering`, and `--ordering=`;
   - `tests/ui_smoke.gd`: the checks that read `app.pilot`, `app.ordering` or `app.old_mode()`, and the empty `select_mode()`;
   - `game.gd` and `agent.gd`: "mode hook" functions can be folded into their callers;
   - `customer_provider.gd`: `system_instruction` and the parts of `messages` and `read_response` used without `request.body` (`prompt_template_hash` feeds the session export);
   - `input_router.gd`: recipe and ingredient cycling; `bar_audio.gd`: the `pilot` argument;
   - `data/drinks/menu.json`: `standardDrinks`; `tests/fixtures/web-service.json`.
