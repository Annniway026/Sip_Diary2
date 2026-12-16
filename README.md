# SipDiary 2

**A two-player cooperative bar-management game.** You and a friend run a bar for one week: plan the menu and stock together, talk to returning customers, prepare and pass drinks under clock and patience pressure, and use what regulars remember about your service to decide what to serve next.

## Where things live

- **The game:** [`godot/`](godot/) (native Godot 4.5.2 / GDScript). Run guide: [godot/README.md](godot/README.md).
- **Gate documents:** Final GDD [docs/gdd/FINAL-GDD.md](docs/gdd/FINAL-GDD.md) and Final Configuration [docs/gdd/FINAL-CONFIGURATION.md](docs/gdd/FINAL-CONFIGURATION.md), with the course manifest [agent-config.json](agent-config.json). The G2/G3 Update versions stay as the baseline: [INITIAL-GDD.md](docs/gdd/INITIAL-GDD.md), [INITIAL-CONFIGURATION.md](docs/gdd/INITIAL-CONFIGURATION.md). Design specs: [design/](design/).
- **The tracker:** [docs/status/PRODUCTION-TRACKER.md](docs/status/PRODUCTION-TRACKER.md), risks in [RISK-REGISTER.md](docs/status/RISK-REGISTER.md), Gate 4 checklist in [G4-RELEASE-CHECKLIST.md](docs/status/G4-RELEASE-CHECKLIST.md).
- **Agent team:** [agent-team/](agent-team/README.md) (roles, handoffs, origin note, [coverage map](agent-team/coverage-map.md)).
- **Evidence:** [evidence/](evidence/) (playtest log, live evaluation, history pairs).

Everything for grading lives in this course repository, `columbia-university-ai-games/final-annniway026`.

## Current progress and Gate 4 — December 8, 2026

Committed baseline: **godot-0.5.0 / schema 22**, game commit `0e6fbbc`, HEAD `e077b45`. The working tree also contains uncommitted T19 dialogue-tag/clue-order, recipe-book and preview changes; they are not an identified Gold release. See [current status](docs/status/SUBMISSION-STATUS.md), [tracker](docs/status/PRODUCTION-TRACKER.md) and [Gate 4 requirements/checklist](docs/status/G4-RELEASE-CHECKLIST.md).

Revised assignment schedule (America/New_York): **Alpha December 10; Beta December 12; Gate 4 review December 14; post December 14, 11:59 p.m.; three replies December 17, 12:00 p.m.** Instructor decision is due by December 15 in the repository's "Gate decisions" issue. Gold recording, tagged candidate, release playtest, role-chain/revision evidence, final documents and release acceptance remain incomplete. The checklist indexes all eight required post links and their gaps.

## Historical G2/G3 submission index — November 30, 2026

Current build: **`godot-0.5.0`, schema 22** on `main` (December 1). The G2/G3 recording and evidence used **`godot-0.3.0`, schema 21**, game source checkpoint **`d0cf4f7`**. The review package is incomplete; **[SUBMISSION-STATUS.md](docs/status/SUBMISSION-STATUS.md)** is the single status table (current evidence and what is still missing).

| Submission item | Where it lives |
| --- | --- |
| 3–5 minute played recording | [G2/G3 recording (Google Drive)](https://drive.google.com/file/d/1Oc2fPLxuyWskakBLH9-psWZ0rdyW1R_n/view?usp=sharing) |
| Graded repository | `columbia-university-ai-games/final-annniway026` (private course repo; the game is at the repository root). For Gate 4, the graded revision is the last push to `main` before December 14, 2026, 11:59 p.m. America/New_York (the post deadline) |
| Update GDD / Configuration (dated "Changes since G1" at top) | [GDD](docs/gdd/INITIAL-GDD.md) · [Configuration](docs/gdd/INITIAL-CONFIGURATION.md) |
| Coverage map | [dev-agent-history/coverage-map.md](dev-agent-history/coverage-map.md) |
| Starter agents and origin | [Team guide](dev-agent-history/README.md) · [manifest](dev-agent-history/manifest.json) · [implementation](dev-agent-history/implementation.md) / [reviewer](dev-agent-history/reviewer.md) · [provenance](dev-agent-history/starter-agent-contracts.md) |
| Course agent team (format read by course tooling and CI) | [agent-team/](agent-team/README.md) — Tech Lead and QA roles, course-format handoffs; see [team/README.md](team/README.md) |
| Routed handoff with creator decision | [H001](dev-agent-history/handoffs/H001-pressure-review.md) (creator accept, November 30) · other handoffs in [dev-agent-history/handoffs/](dev-agent-history/handoffs/) |
| Initial playtest log | [PT-01](evidence/INITIAL-PLAYTEST-LOG.md) — outside-course participant, findings F1–F3 → T16–T18 |
| Agent vs scripted evidence | [HPAIR-02 (Ava)](evidence/AVA-HISTORY-PAIR-2026-11-30.md) · [HPAIR-01 (Nico)](evidence/HISTORY-PAIR-2026-11-30.md) |
| Budgeted live evaluation | [evidence/LIVE-EVALUATION.md](evidence/LIVE-EVALUATION.md) |
| Deterministic CI | [Course Final workflow](.github/workflows/final.yml) (agent team + native Godot) · [Native workflow](.github/workflows/godot-tests.yml) · [Web reference workflow](.github/workflows/deterministic-tests.yml) · course Actions passed on `c9df789` (Final #5, Native Godot checks #1, Deterministic tests #1) · personal run links in [H001](dev-agent-history/handoffs/H001-pressure-review.md) |
| Tracker / scope lock / fallbacks | [PRODUCTION-TRACKER.md](docs/status/PRODUCTION-TRACKER.md) |
| Weekly PPP | [production/PPP-2026-11-30.md](production/PPP-2026-11-30.md) |
| Risk register | [RISK-REGISTER.md](docs/status/RISK-REGISTER.md) |
| Decision framing and post checklist | [G2-G3-REVIEW.md](docs/status/G2-G3-REVIEW.md) |
| T19 design (core implemented; local refinements in progress) | [design/DRINK-DISCOVERY-SPEC.md](design/DRINK-DISCOVERY-SPEC.md) |

Historical milestones above are retained as G2/G3 evidence. The revised Gate 4 schedule is listed at the top; no instructor approval is inferred.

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
| godot-0.3.0 | Nov 30 | Daily recipe unlocks/cards, hand-drawn art, native audio, P08 matched comparison (G2/G3 recording build) | [SUBMISSION-STATUS.md](docs/status/SUBMISSION-STATUS.md) · [P08 verification](dev-agent-history/handoffs/P08-latest-2026-11-30.md) |
| godot-0.4.0 | Dec 1 | T18: E/R/Q controls, one shared cocktail shaker, any held item on the workbench, 24 ingredient shelf spots with their own icons (no selection keys) | [Controls](godot/README.md#controls) · [tracker T18](docs/status/PRODUCTION-TRACKER.md) |
| godot-0.5.0 | Dec 1 | T19: guess-the-drink ordering — hidden target, keyword clues, E "Got it" / R ask (max 3, −10 s), free-form mixing, exact/close/wrong delivery with patience-scaled tips, recipes at the POS; export schema 22. Recommendation flow kept behind `--ordering=recommend` | [Spec](design/DRINK-DISCOVERY-SPEC.md) · [tracker T19](docs/status/PRODUCTION-TRACKER.md) |

## Project documents

| Material | Link |
| --- | --- |
| Pitch deck (G1) | [SipDiary2-Pitch.pptx](slides/SipDiary2-Pitch.pptx) |
| Final GDD (G4 draft) | [FINAL-GDD.md](docs/gdd/FINAL-GDD.md) |
| Final Configuration (G4 draft) and course manifest | [FINAL-CONFIGURATION.md](docs/gdd/FINAL-CONFIGURATION.md) · [agent-config.json](agent-config.json) |
| G2/G3 Update GDD / Configuration (baseline) | [INITIAL-GDD.md](docs/gdd/INITIAL-GDD.md) · [INITIAL-CONFIGURATION.md](docs/gdd/INITIAL-CONFIGURATION.md) |
| G1 project plan (historical; superseded by the tracker) | [INITIAL-PROJECT-PLAN.md](docs/history/INITIAL-PROJECT-PLAN.md) |

## References and attribution

[Good Pizza, Great Pizza](https://www.goodpizzagreatpizza.com/) informs the ordering, preparation, payment, and shop-economy structure. [Overcooked! 2](https://www.team17.com/games/overcooked-2) informs cooperative task division. SipDiary 2 changes the setting and emphasizes shared recommendations and regular-customer relationships in a stable bar.

This repository does not include reference-game media or code. Potential reuse from the earlier SipDiary requires individual compatibility and provenance review. See [GDD Section 18](docs/gdd/INITIAL-GDD.md#18-references-reuse-and-attribution) for the detailed source and terms register.

Audio sources and their outstanding provenance checks are listed in [godot/assets/audio/CREDITS.md](godot/assets/audio/CREDITS.md); fonts carry their licenses in `godot/assets/`.

## Repository layout and course tooling

The graded repository is the course final repository, `columbia-university-ai-games/final-annniway026`; the gate documents link there. The personal repository `Annniway026/Sip_Diary2` mirrors the same `main`. Until December 1 the course repository kept the game under `SipDiary2/`; it now lives at the root, and Git history from both repositories is preserved.

- `godot/` native game · `tools/` run/test scripts · `docs/` GDD, status and acceptance records · `evidence/` dated test and playtest evidence · `production/` weekly PPPs · `design/` art sources and specs · `slides/` decks · `src/`, `test/`, `index.html` frozen Web rules reference.
- `agent-team/` is the course-format production team. Run `python -m team validate` and `python -m team render` from the repository root after editing role files; generated files must be committed. The [course tool guide](team/README.md) defines the format; `tests/` holds its checks.
- `dev-agent-history/` keeps the original development-agent contracts, launcher manifest, tasks, handoffs and run logs (H001, P08 and others).

## Classmates' repositories

Read classmates' repositories on GitHub. Keep their tools and your coding assistant out of any clone of their repository, since its code and agent files would run on your machine.

## Handing in

For Gate 4, the course reviews your last push to `main` before the post deadline: December 14, 2026, 11:59 p.m. America/New_York. Tag the proposed Gold commit `gold`; approval applies to that build. Gate decisions appear in the "Gate decisions" issue.
