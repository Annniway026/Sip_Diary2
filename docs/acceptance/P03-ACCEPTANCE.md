# P03 — Shared order, item ownership, and atomic service

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Build: `p03-0.3.0`. Implemented November 19, 2026. **P03 accepted: creator reported the manual test passed; supplied keyboard-session JSON reviewed. All 16 automated checks pass.** See [session evidence and coverage](../../evidence/P03-keyboard-test.md). Physical gamepad testing remains pending.

Run `npm start`, open `http://127.0.0.1:4173`, select P2's input mode, and click the bar. Run `npm test` for deterministic verification. No packages or network services are required.

If the canvas is blank after updating from P02, stop the old server with Ctrl+C, run `npm start` again, then refresh. The server's asset allowlist must include `/src/service.js`. Clicking the canvas focuses keyboard input and shows a ready message; station actions use the keyboard/gamepad, not mouse clicks. A startup failure now shows a visible restart instruction.

The interface, accessibility labels, automated tests, and P02/P03 manual test instructions are in English. The [interface screenshot](../../evidence/P03-interface-fixed.jpg) was refreshed after translation and browser verification; it illustrates the English build rather than the creator's earlier acceptance session. Historical session JSON and its recorded hashes remain unchanged.

## Bounded service slice

Each round starts with one shared Gin & Tonic order (`order-1`), one Gin and one Tonic, and $0 service cash. Preparation at MIX consumes the complete recipe in one synchronous transaction and creates exactly one identified drink (`drink-1`). This is a P03 test fixture: preparation is one action, and stock purchasing, individual ingredient preparation, multiple orders, rent, and the weekly economy remain later work. The $12 price is a fixture, not a balance decision.

| Action | P1 | P2 keyboard | P2 standard gamepad |
| --- | --- | --- | --- |
| Move | WASD | Arrow keys | Left stick / D-pad |
| Interact at station | E | Enter | South face button (A / Cross) |
| Pass to nearby teammate | Q | / (Slash) | East face button (B / Circle) |

Release an action before pressing it again. Either player can prepare or deliver. Passing is an explicit action by the holder within 96 world pixels of the teammate; the receiver need not press a button. Player overlap remains allowed.

## Ownership and conflict rules

- The open ticket is shared and unclaimed. Preparing claims it and the drink for the maker. Passing or picking up moves both to the current holder. Only that holder can deliver.
- At TRAY, the holder's interaction places the drink; an empty-handed player's interaction picks it up. While on the tray, the order owner is null and the item location is `tray`. A paid item's location is `customer`, with no player owner. IDs persist through transfers and payment.
- Both players move first. Action eligibility uses the resulting positions and the item's holder at the start of action processing. Inputs resolve in ascending player ID (P1 first). Each player gets at most one attempted action per frame; interact takes precedence over pass, including failed interactions.
- A newly prepared, passed, or placed drink cannot be operated by a new holder in the same frame. Release/repress on a later frame. This prevents same-frame action chains and pass-back ambiguity.
- Two preparation attempts create one drink and one recipe deduction. Two tray pickup attempts have one winner. Rejections identify the player, reason, action, frame, and order in visible feedback and logs.
- All ingredients are checked before any deduction. Stock validation, full deduction, object creation, and claiming run synchronously without yielding. Delivery similarly commits terminal order status, item location, cash, and one payment together. Repeat delivery rejects.
- This atomicity applies to the single authoritative local JavaScript simulation. It is not a networking or database concurrency guarantee.
- Pause, focus loss, input-mode change, and reset preserve the P02 suspension rules; pass is also latched to prevent held-button transfer on resume. New round resets state and evidence. Export before resetting.

## Automated evidence

`npm test`: **16/16 passed** on November 19, 2026 (Node.js 22.9.0).

JavaScript syntax checks passed. A local HTTP smoke check outside the network sandbox returned 200 for the page and all four assets, including the new service module; `/.git/config` returned 404.

| Requirement | Verification |
| --- | --- |
| Both players finish one order via passing | Both maker/deliverer permutations; simulated app keyboard movement → prepare → Q pass → teammate delivery → exported result |
| Conflicts cannot duplicate stock/items/payment | Same-frame preparation and tray pickup; pass/delivery conflict; repeated delivery; held buttons; overlapping interact/pass |
| Clear order/item holder | Assert owner matches item holder after transfers, tray placement/pickup, and delivery; live ticket, player markers, holder display, and export |
| Atomic inventory deduction | Last recipe contested; either missing ingredient rejects without partial deduction; 10,000 seeded adversarial action batches check nonnegative stock, unique payment, cash reconciliation, and consistent ownership |
| Input regression | Seven retained P02 core tests; app pause/focus and JSON export checks |

The automated app test uses a simulated DOM. Separately, the creator supplied a real browser keyboard-session capture and reported P03 passed. It confirms P1 preparation and passing, P2 tray placement/pickup and delivery, consistent ownership, zero remaining recipe stock, and exactly one $12 payment. Conflicting-input cases and reverse roles are established by automated tests; this capture contains no rejected actions. Physical gamepad results and a recording were not supplied. See the [reviewed P03 evidence](../../evidence/P03-keyboard-test.md).

## Two-person browser acceptance

1. Reset. P1 presses E at MIX: stock becomes Gin 0 / Tonic 0, holder and order owner become P1. Holding E must not prepare again.
2. Move toward each other (within 96 pixels). P1 presses Q: P2 holds the same `drink-1`, and the ticket owner becomes P2. P2 moves to SERVE and presses interact: `paid`, cash $12, payments 1. Repeat interaction: no additional payment. Export JSON.
3. Reset and reverse roles: P2 prepares, passes with / or B/Circle, and P1 delivers.
4. Reset; both stand at MIX and attempt preparation together. Only one drink exists and each ingredient is deducted once. Adjacent-frame attempts must also reject the second preparation. Exact same-frame conflicts are established by automated tests; human timing may differ.
5. Place the drink at TRAY, release interaction, then both try to pick it up. Only one holder appears. Try passing from too far away and delivering empty-handed: clear rejection, no state change.
6. Pause while holding pass, resume, and confirm no pass until release/repress. Check focus loss, P2 mode switching, and the actual gamepad if available.
7. Record browser/device, both players' contributions, any failures, and exported JSON. Completion requires creator review of this real session; automated checks alone do not establish usability or hardware compatibility.
