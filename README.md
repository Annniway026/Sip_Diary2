# SipDiary 2

**A two-player cooperative bar-management game.** You and a friend run a bar for one week: plan the menu and stock together, talk to returning customers, prepare and pass drinks under clock and patience pressure, and use what regulars remember about your service to decide what to serve next.

## G2/G3 submission index — November 30, 2026

Native first playable **`godot-0.3.0`, schema 21**, game source checkpoint **`d0cf4f7`**. The review package is incomplete; **[SUBMISSION-STATUS.md](docs/status/SUBMISSION-STATUS.md)** is the single status table (current evidence and what is still missing).

| Submission item | Where it lives |
| --- | --- |
| 3–5 minute played recording | [G2/G3 recording (Google Drive)](https://drive.google.com/file/d/1Oc2fPLxuyWskakBLH9-psWZ0rdyW1R_n/view?usp=sharing) |
| Graded repository | `columbia-university-ai-games/final-annniway026` (private course repo; game under `SipDiary2/`). Each gate grades the last push to `main` before that gate's recording deadline |
| Update GDD / Configuration (dated "Changes since G1" at top) | [GDD](docs/gdd/INITIAL-GDD.md) · [Configuration](docs/gdd/INITIAL-CONFIGURATION.md) |
| Coverage map | [agent-team/coverage-map.md](agent-team/coverage-map.md) |
| Starter agents and origin | [Team guide](agent-team/README.md) · [manifest](agent-team/manifest.json) · [implementation](agent-team/implementation.md) / [reviewer](agent-team/reviewer.md) · [provenance](agent-team/starter-agent-contracts.md) |
| Routed handoff with creator decision | [H001](agent-team/handoffs/H001-pressure-review.md) (creator accept, November 30) · other handoffs in [agent-team/handoffs/](agent-team/handoffs/) |
| Initial playtest log | [PT-01](evidence/INITIAL-PLAYTEST-LOG.md) — outside-course participant, findings F1–F3 → T16–T18 |
| Agent vs scripted evidence | [HPAIR-02 (Ava)](evidence/AVA-HISTORY-PAIR-2026-11-30.md) · [HPAIR-01 (Nico)](evidence/HISTORY-PAIR-2026-11-30.md) |
| Budgeted live evaluation | [evidence/LIVE-EVALUATION.md](evidence/LIVE-EVALUATION.md) |
| Deterministic CI | [Native workflow](.github/workflows/godot-tests.yml) · [Web reference workflow](.github/workflows/deterministic-tests.yml) · passing run links in [H001](agent-team/handoffs/H001-pressure-review.md) |
| Tracker / scope lock / fallbacks | [PRODUCTION-TRACKER.md](docs/status/PRODUCTION-TRACKER.md) |
| Weekly PPP | [production/PPP-2026-11-30.md](production/PPP-2026-11-30.md) |
| Risk register | [RISK-REGISTER.md](docs/status/RISK-REGISTER.md) |
| Decision framing and post checklist | [G2-G3-REVIEW.md](docs/status/G2-G3-REVIEW.md) |
| Planned scope revision (T19, not implemented) | [design/DRINK-DISCOVERY-SPEC.md](design/DRINK-DISCOVERY-SPEC.md) |

Milestones: review November 30; gate decisions December 1; Alpha December 2; Beta December 4; Gold recording December 5. No instructor approval is inferred.

## Run the game

The target is the native Godot build. Two players share one keyboard, or P1 uses the keyboard and P2 a gamepad.

- Open `godot/project.godot` in **Godot 4.5.2** and press F5, or run `.\tools\run-godot.ps1`.
- Native tests: `.\tools\test-godot.ps1`.
- Controls, audio, matched-delay sessions and optional live customer model setup: [godot/README.md](godot/README.md).

The Web build (`npm start`, `src/`, `test/`) is a frozen rules reference used for parity fixtures and the Web CI job; it is not the current game.

## Development history

Each row links to that build's acceptance record. Superseded builds are kept as evidence, not as current behavior.

| Build | Date | What changed | Record |
| --- | --- | --- | --- |
| P02 | Nov 19 | Two simultaneous keyboard input streams | [P02-ACCEPTANCE.md](docs/acceptance/P02-ACCEPTANCE.md) |
| P03 | Nov 19 | Cooperative service: pass/tray/delivery path | [P03-ACCEPTANCE.md](docs/acceptance/P03-ACCEPTANCE.md) |
| P04 | Nov 25 | Seven-day purchasing, menu, stock, ledger; rule-based player Agents | [P04-ACCEPTANCE.md](docs/acceptance/P04-ACCEPTANCE.md) |
| P05 | Nov 25–27 | Shift clock, patience, overtime; eight-step preparation; workbench slots; ordering dialogue | [P05-ACCEPTANCE.md](docs/acceptance/P05-ACCEPTANCE.md) |
| p06-0.9–0.10 | Nov 27 | Regulars, verified history, familiarity, customer profiles | [P06-ACCEPTANCE.md](docs/acceptance/P06-ACCEPTANCE.md) · [CUSTOMER-PROFILES.md](docs/gdd/CUSTOMER-PROFILES.md) |
| p06-0.11 | Nov 27 | Dining room, seated delivery, dirty-cup washing | [P06-DINING-ACCEPTANCE.md](docs/acceptance/P06-DINING-ACCEPTANCE.md) |
| p06-0.12 | Nov 27 | Island layout: dining above, shared work area below | [P06-ISLAND-ACCEPTANCE.md](docs/acceptance/P06-ISLAND-ACCEPTANCE.md) |
| p06-0.13 | Nov 27 | Complimentary water tap | [P06-WATER-ACCEPTANCE.md](docs/acceptance/P06-WATER-ACCEPTANCE.md) |
| p06-0.14 | Nov 27 | Bar grid and POS terminal | [P06-POS-ACCEPTANCE.md](docs/acceptance/P06-POS-ACCEPTANCE.md) |
| p07-0.15.0 | Nov 28 | Bounded customer-agent adapter, validation, fallback, cost caps | [P07-ACCEPTANCE.md](docs/acceptance/P07-ACCEPTANCE.md) |
| p07-0.15.1 | Nov 28 | Full-page planning screen | [evidence](evidence/P07-planning-screen-2026-11-28.md) |
| p07-0.16.0 | Nov 28 | Solid furniture colliders and navigation | [evidence](evidence/P07-solid-map-2026-11-28.md) |
| p07-0.17.0 | Nov 28 | Three-personality dialogue pilot | [P07-DIALOGUE-PILOT.md](docs/acceptance/P07-DIALOGUE-PILOT.md) |
| godot-0.1.0 | Nov 28 | Native Godot migration, pixel UI | [GODOT-MIGRATION.md](docs/gdd/GODOT-MIGRATION.md) · [evidence](evidence/GODOT-NATIVE-2026-11-28.md) |
| godot-0.2.0 | Nov 28 | Six IBA cocktails | [evidence](evidence/GODOT-SIX-COCKTAILS-2026-11-28.md) |
| godot-0.3.0 | Nov 30 | Daily recipe unlocks/cards, hand-drawn art, native audio, P08 matched comparison | [SUBMISSION-STATUS.md](docs/status/SUBMISSION-STATUS.md) · [P08 verification](agent-team/handoffs/P08-latest-2026-11-30.md) |

## Project documents

| Material | Link |
| --- | --- |
| Pitch deck (G1) | [SipDiary2-Pitch.pptx](slides/SipDiary2-Pitch.pptx) |
| Update GDD | [INITIAL-GDD.md](docs/gdd/INITIAL-GDD.md) |
| Update Configuration | [INITIAL-CONFIGURATION.md](docs/gdd/INITIAL-CONFIGURATION.md) |
| G1 project plan (historical; superseded by the tracker) | [INITIAL-PROJECT-PLAN.md](docs/history/INITIAL-PROJECT-PLAN.md) |

## References and attribution

[Good Pizza, Great Pizza](https://www.goodpizzagreatpizza.com/) informs the ordering, preparation, payment, and shop-economy structure. [Overcooked! 2](https://www.team17.com/games/overcooked-2) informs cooperative task division. SipDiary 2 changes the setting and emphasizes shared recommendations and regular-customer relationships in a stable bar.

This repository does not include reference-game media or code. Potential reuse from the earlier SipDiary requires individual compatibility and provenance review. See [GDD Section 18](docs/gdd/INITIAL-GDD.md#18-references-reuse-and-attribution) for the detailed source and terms register.

Audio sources and their outstanding provenance checks are listed in [godot/assets/audio/CREDITS.md](godot/assets/audio/CREDITS.md); fonts carry their licenses in `godot/assets/`.
