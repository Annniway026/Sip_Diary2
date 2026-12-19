# SipDiary 2

A local two-player cooperative bar-management game. You share a menu, stockroom and ledger as you talk to guests, mix and pass drinks, and run the bar for one week.

## Run the game

**Play in the browser:** [annniway026.github.io/Sip_Diary2](https://annniway026.github.io/Sip_Diary2/) (desktop browser with a keyboard; built from `356169f` on December 19, 2026: newer than `gold`, with the first-shift tutorial and updated art). Click the game once so it receives keyboard input.

**Why there are no live model guests in the browser.** The game reads its API key from environment variables, which a web page does not have. Putting the key in a public page would let anyone copy it and use it at the owner's cost. A safe version would need a small server that keeps the key and limits usage; this project does not include one. The browser build therefore uses scripted guests, who follow the same ordering rules. To hear model-voiced guests, run the native build with your own key ([setup](godot/README.md#optional-agent-guests)).

Open [godot/project.godot](godot/project.godot) in **Godot 4.5.2 Standard** and press F5, or run `.\tools\run-godot.ps1` from the repository root. Both players can share a keyboard, or Player 2 can use a gamepad. Select **Scripted** guests for offline play. See the [native run guide](godot/README.md) for controls, setup and packaging. Run `.\tools\test-godot.ps1` for native checks.

## Where things live

- **Game and design.** [Native Godot project](godot/) · [Design specs and art sources](design/)
- **Gate 5 (draft).** [After Action Review](docs/AAR.md) · [Final Playtest Log](evidence/FINAL-PLAYTEST-LOG.md)
- **Gate 4 submission.** [Gold recording](https://drive.google.com/file/d/1WuKEYOU9F1RxsKf9UUcH5A5m0iXb7w5r/view) · [Course repository](https://github.com/columbia-university-ai-games/final-annniway026) · [Release checklist and evidence](docs/status/G4-RELEASE-CHECKLIST.md#required-post-links-and-evidence) · [Final GDD](docs/gdd/FINAL-GDD.md) · [Final Configuration](docs/gdd/FINAL-CONFIGURATION.md) · [Course manifest](agent-config.json)
- **Production.** [Tracker and scope lock](docs/status/PRODUCTION-TRACKER.md) · [Risk register](docs/status/RISK-REGISTER.md)
- **Agent team.** [Roles and handoffs](agent-team/README.md) · [Coverage map](agent-team/coverage-map.md) · [Course tooling](team/README.md)
- **Evidence.** [Playtests and evaluations](evidence/) · [Course and native CI workflow](.github/workflows/final.yml)

## Development history

The [project history index](docs/history/README.md) holds the G1 pitch, G2/G3 submission and recording, and dated build history. The frozen Web implementation (`npm start`, `src/`, `test/`) serves as a rules reference for parity fixtures and [Web CI](.github/workflows/deterministic-tests.yml).

## References and attribution

See the [Final GDD references](docs/gdd/FINAL-GDD.md#20-references-and-attribution) for design influences and the [audio credits](godot/assets/audio/CREDITS.md) for source and licensing details.
