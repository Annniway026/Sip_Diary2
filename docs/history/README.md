# SipDiary 2 — Project history

## G1 pitch and plan

- [Pitch deck](../../slides/SipDiary2-Pitch.pptx)
- [Initial project plan](INITIAL-PROJECT-PLAN.md)
- Weekly production notes for [November 25](../../production/PPP-2026-11-25.md), [November 28](../../production/PPP-2026-11-28.md) and [November 30](../../production/PPP-2026-11-30.md).

## G2/G3 submission

The November 30 recording used `godot-0.3.0`, export schema 21, at source checkpoint `d0cf4f7`. The [G2/G3 evidence matrix](../status/SUBMISSION-STATUS.md#g2g3-evidence-matrix) records what was available and which items remained open.

| Submission item | Where it lives |
| --- | --- |
| 3–5 minute played recording | [G2/G3 recording (Google Drive)](https://drive.google.com/file/d/1Oc2fPLxuyWskakBLH9-psWZ0rdyW1R_n/view?usp=sharing) |
| Graded repository | `columbia-university-ai-games/final-annniway026` (private course repo; the game is at the repository root). [Gate 4 release checklist](../status/G4-RELEASE-CHECKLIST.md) |
| Update GDD / Configuration (dated "Changes since G1" at top) | [GDD](../gdd/INITIAL-GDD.md) · [Configuration](../gdd/INITIAL-CONFIGURATION.md) |
| Coverage map | [dev-agent-history/coverage-map.md](../../dev-agent-history/coverage-map.md) |
| Starter agents and origin | [Team guide](../../dev-agent-history/README.md) · [manifest](../../dev-agent-history/manifest.json) · [implementation](../../dev-agent-history/implementation.md) / [reviewer](../../dev-agent-history/reviewer.md) · [provenance](../../dev-agent-history/starter-agent-contracts.md) |
| Course agent team (format read by course tooling and CI) | [agent-team/](../../agent-team/README.md) — Tech Lead and QA roles, course-format handoffs; see [team/README.md](../../team/README.md) |
| Routed handoff with creator decision | [H001](../../dev-agent-history/handoffs/H001-pressure-review.md) (creator accept, November 30) · other handoffs in [dev-agent-history/handoffs/](../../dev-agent-history/handoffs/) |
| Initial playtest log | [PT-01](../../evidence/INITIAL-PLAYTEST-LOG.md) — outside-course participant, findings F1–F3 → T16–T18 |
| Agent vs scripted evidence | [HPAIR-02 (Ava)](../../evidence/AVA-HISTORY-PAIR-2026-11-30.md) · [HPAIR-01 (Nico)](../../evidence/HISTORY-PAIR-2026-11-30.md) |
| Budgeted live evaluation | [evidence/LIVE-EVALUATION.md](../../evidence/LIVE-EVALUATION.md) |
| Deterministic CI | [Course Final workflow](../../.github/workflows/final.yml) (agent team + native Godot) · [Native workflow](../../.github/workflows/godot-tests.yml) · [Web reference workflow](../../.github/workflows/deterministic-tests.yml) · course Actions passed on `c9df789` (Final #5, Native Godot checks #1, Deterministic tests #1) · personal run links in [H001](../../dev-agent-history/handoffs/H001-pressure-review.md) |
| Tracker / scope lock / fallbacks | [PRODUCTION-TRACKER.md](../status/PRODUCTION-TRACKER.md) |
| Weekly PPP | [production/PPP-2026-11-30.md](../../production/PPP-2026-11-30.md) |
| Risk register | [RISK-REGISTER.md](../status/RISK-REGISTER.md) |
| Decision framing and post checklist | [G2-G3-REVIEW.md](../status/G2-G3-REVIEW.md) |
| T19 design (December follow-up) | [design/DRINK-DISCOVERY-SPEC.md](../../design/DRINK-DISCOVERY-SPEC.md) |

## Build history

These dated checkpoints link to their acceptance records, design specs or test evidence.

| Build | Date | What changed | Record |
| --- | --- | --- | --- |
| P02 | Nov 19 | Two simultaneous keyboard input streams | [P02-ACCEPTANCE.md](../acceptance/P02-ACCEPTANCE.md) |
| P03 | Nov 19 | Cooperative service: pass/tray/delivery path | [P03-ACCEPTANCE.md](../acceptance/P03-ACCEPTANCE.md) |
| P04 | Nov 25 | Seven-day purchasing, menu, stock, ledger; rule-based player Agents | [P04-ACCEPTANCE.md](../acceptance/P04-ACCEPTANCE.md) |
| P05 | Nov 25–27 | Shift clock, patience, overtime; eight-step preparation; workbench slots; ordering dialogue | [P05-ACCEPTANCE.md](../acceptance/P05-ACCEPTANCE.md) |
| p06-0.9–0.10 | Nov 27 | Regulars, verified history, familiarity, customer profiles | [P06-ACCEPTANCE.md](../acceptance/P06-ACCEPTANCE.md) · [CUSTOMER-PROFILES.md](../gdd/CUSTOMER-PROFILES.md) |
| p06-0.11 | Nov 27 | Dining room, seated delivery, dirty-cup washing | [P06-DINING-ACCEPTANCE.md](../acceptance/P06-DINING-ACCEPTANCE.md) |
| p06-0.12 | Nov 27 | Island layout: dining above, shared work area below | [P06-ISLAND-ACCEPTANCE.md](../acceptance/P06-ISLAND-ACCEPTANCE.md) |
| p06-0.13 | Nov 27 | Complimentary water tap | [P06-WATER-ACCEPTANCE.md](../acceptance/P06-WATER-ACCEPTANCE.md) |
| p06-0.14 | Nov 27 | Bar grid and POS terminal | [P06-POS-ACCEPTANCE.md](../acceptance/P06-POS-ACCEPTANCE.md) |
| p07-0.15.0 | Nov 28 | Bounded customer-agent adapter, validation, fallback, cost caps | [P07-ACCEPTANCE.md](../acceptance/P07-ACCEPTANCE.md) |
| p07-0.15.1 | Nov 28 | Full-page planning screen | [evidence](../../evidence/P07-planning-screen-2026-11-28.md) |
| p07-0.16.0 | Nov 28 | Solid furniture colliders and navigation | [evidence](../../evidence/P07-solid-map-2026-11-28.md) |
| p07-0.17.0 | Nov 28 | Three-personality dialogue pilot | [P07-DIALOGUE-PILOT.md](../acceptance/P07-DIALOGUE-PILOT.md) |
| godot-0.1.0 | Nov 28 | Native Godot migration, pixel UI | [GODOT-MIGRATION.md](../gdd/GODOT-MIGRATION.md) · [evidence](../../evidence/GODOT-NATIVE-2026-11-28.md) |
| godot-0.2.0 | Nov 28 | Six IBA cocktails | [evidence](../../evidence/GODOT-SIX-COCKTAILS-2026-11-28.md) |
| godot-0.3.0 | Nov 30 | Daily recipe unlocks/cards, hand-drawn art, native audio, P08 matched comparison (G2/G3 recording build) | [SUBMISSION-STATUS.md](../status/SUBMISSION-STATUS.md) · [P08 verification](../../dev-agent-history/handoffs/P08-latest-2026-11-30.md) |
| godot-0.4.0 | Dec 1 | T18: E/R/Q controls, one shared cocktail shaker, any held item on the workbench, 24 ingredient shelf spots with their own icons (no selection keys) | [Controls](../../godot/README.md#controls) · [tracker T18](../status/PRODUCTION-TRACKER.md) |
| godot-0.5.0 | Dec 1 | T19: guess-the-drink ordering — hidden target, keyword clues, E "Got it" / R ask (max 3, −10 s), free-form mixing, exact/close/wrong delivery with patience-scaled tips, recipes at the POS; export schema 22. Recommendation flow kept behind `--ordering=recommend` | [Spec](../../design/DRINK-DISCOVERY-SPEC.md) · [tracker T19](../status/PRODUCTION-TRACKER.md) |

The [development-agent archive](../../dev-agent-history/README.md) holds the original launcher contracts and run evidence. The [native run guide](../../godot/README.md) and [Gate 4 checklist](../status/G4-RELEASE-CHECKLIST.md) cover the release work.
