# SipDiary 2

**An AI-assisted cooperative game built with Godot and GDScript**

SipDiary 2 is a local two-player bar-management game. Players share a menu, stockroom, and ledger, communicate with guests, discover their preferences, prepare drinks, and manage the bar over a seven-day shift cycle.

[Play the browser demo](https://annniway026.github.io/Sip_Diary2/) · [Native setup](godot/README.md) · [Design specifications](design/)

## LLM integration and evaluation

The optional native AI guest mode uses an HTTP model provider to generate customer dialogue within a rule-based game environment.

- Game-engine state determines legal dialogue options and outcomes; model responses are validated against allowed choices.
- Requests are bounded by a timeout, with authored dialogue available as a fallback.
- Paired scripted and model-driven sessions can use matched scenario and delay schedules for controlled comparisons.
- Session exports capture request IDs, prompt hashes, validation and fallback events, response latency, reported token usage, and estimated cost.

See [optional Agent guests](godot/README.md#optional-agent-guests), [live guess dialogue](godot/README.md#live-guess-dialogue-t20), and [matched response-delay sessions](godot/README.md#matched-response-delay-sessions) for implementation and evaluation details.

The browser demo uses scripted guests. The native build supports optional model-driven dialogue with a locally configured API key.

## Run the game

**Play in the browser:** [annniway026.github.io/Sip_Diary2](https://annniway026.github.io/Sip_Diary2/) (desktop browser with a keyboard; built from `356169f` on December 19, 2026). Click the game once so it receives keyboard input.

**Why there are no live model guests in the browser.** The game reads its API key from environment variables, which a web page does not have. Putting the key in a public page would let anyone copy it and use it at the owner's cost. A safe version would need a small server that keeps the key and limits usage; this project does not include one. The browser build therefore uses scripted guests, who follow the same ordering rules. To hear model-voiced guests, run the native build with your own key ([setup](godot/README.md#optional-agent-guests)).

Open [godot/project.godot](godot/project.godot) in **Godot 4.5.2 Standard** and press F5, or run `.\tools\run-godot.ps1` from the repository root. Both players can share a keyboard, or Player 2 can use a gamepad. Select **Scripted** guests for offline play. See the [native run guide](godot/README.md) for controls, setup and packaging. Run `.\tools\test-godot.ps1` for native checks.

## Where things live

- [godot/](godot/): the game, its data, assets and tests
- [design/](design/): rule and interface specs, and art sources
- [tools/](tools/): run, test and setup scripts
- `src/`, `test/`, `index.html`: the frozen Web version (`npm start`, `npm test`), kept as a rules reference for the native parity fixtures

## References and attribution

- [Good Pizza, Great Pizza](https://www.goodpizzagreatpizza.com/) and [Overcooked! 2](https://www.team17.com/games/overcooked-2) are design references only; no code or media from them is used.
- Drink recipes follow IBA cocktail specifications, with sources recorded in [menu.json](godot/data/drinks/menu.json).
- The title screen follows the composition of a start screen by 竹子 (Zhuzi), seen in [this post](https://xhslink.com/o/9HNc0zBI9x). See the [art credits](godot/assets/ART-CREDITS.md).
- Music and sound effects: [audio credits](godot/assets/audio/CREDITS.md). Font licenses are in [godot/assets/sipdiary/fonts](godot/assets/sipdiary/fonts).
