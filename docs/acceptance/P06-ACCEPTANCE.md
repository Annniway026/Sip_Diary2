# P06 — Regulars, verified history, recommendations and diary

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

**JSON profile revision:** Current build `p06-0.9.1` moves all static profile definitions into validated customer JSON files and adds an isolated customer-agent context builder. Existing P06 behavior is preserved. [Profile design and usage](../gdd/CUSTOMER-PROFILES.md). Profile validation and 74 tests pass; actual browser JSON-module startup passes. The original implementation evidence below refers to `p06-0.9.0`.

Implemented November 27, 2026. Build `p06-0.9.0`, export schema **10**, relationship rules `regular-history-v1`. This extends the current P05 greeting/listening/confirmation, numbered customers, five-slot workbench and unlimited shared planning. Implementation and automated acceptance are complete; creator gameplay acceptance remains pending. Customer-model requests, validators, provider fallback and comparison switching belong to P07.

## Play

Run `npm start` and open the printed local URL. Choose at least two test days to see returning regulars. At ORDER / SERVE, greet, listen, then confirm with E / Enter / gamepad A. After listening and before confirming, optionally suggest **1: Gin & Tonic, 2: Highball, 3: Water**, or use the buttons above the bar. Suggestions must be on tonight's menu. There are at most three suggestions per visit. Rejection keeps the current ticket; acceptance updates its recipe, ingredients and price together. Confirmation locks the choice. Patience continues throughout.

Press **J**, or use **Show diary in bar**, to read observed clues and the latest outcome inside the canvas. The full diary below the bar contains the last three completed encounters and cumulative outcome counts. Reading it does not pause. Names appear in queue/ticket/conversation labels; arrival numbers remain unique and continue to identify cups. New week resets all relationships. The player Agents still use the same ordering and preparation actions; they fulfill the requested ticket and do not optimize optional recommendations.

## Authoritative rules

Trust begins at **1**, clamps to **0–3**, and is internal diagnostic state. Each customer response is authored from engine facts and a legal response ID. No dialogue text is parsed into memory.

| Regular | Preferred (+1 on delivery) | Compatible (0 on delivery) | Disliked (-1 on delivery) | Hard restriction |
| --- | --- | --- | --- | --- |
| Rowan | Highball, Water | — | Gin & Tonic | None |
| Mina | Gin & Tonic, Water | Highball | — | None |
| Jules | Water | — | — | Alcohol-free only; Gin and Highball always rejected |

| Response condition | Rule |
| --- | --- |
| Preferred recommendation | Accept at every trust value |
| Compatible recommendation | Accept at trust 2 or 3; otherwise decline |
| Disliked recommendation | Accept only at trust 3 |
| Restricted drink | Reject at every trust value, before taste/trust lookup |
| Drink absent from menu / invalid drink | Reject action atomically |
| Confirmed ticket lost to patience / overtime | -1 once; delivery at the exact deadline loses |
| Unconfirmed departure / operator decline / rejected suggestion / discarded wrong cup | No trust penalty |

Regulars occupy visits **4, 5 and 6** in the eight-visit schedule, in Rowan/Mina/Jules order. Days 1 and 2 guarantee those identities if the slots are admitted before closing. A full queue still defers admission; this does not guarantee that neglected customers will be reached. From day 3, the same slots contain the regular with probabilities **0 / 0.35 / 0.70 / 1** at trust **0 / 1 / 2 / 3**, otherwise a walk-in. Capacity, pressure and eight visit opportunities remain unchanged. Requests choose a legal preferred menu option when available. All valid menus include Water, which is preferred by all three; this ensures a legal request even on the Gin-only or Highball-only cocktail menus. Walk-ins retain seeded random menu requests. The changed arrival profile is `eight-visits-regulars-v2`; old seeds are not matched P05 scenarios.

Each regular has a stable customer ID; order/arrival IDs are distinct on every visit. Engine-confirmed payment or departure creates one immutable-by-projection outcome snapshot, with offered drinks, legal responses, chosen drink, confirmation flag, wait, reason, day and trust before/after. Only the last three snapshots are retained in relationship memory, plus counts of served, lost and unserved visits. Offers are bounded to the initial request and three suggestions. Full order/event diagnostics remain in the session export. A prose claim, failed preparation, stale recommendation or repeated terminal call cannot create a service outcome. A paid replacement after wrong-cup disposal records one actual service, not the rejected cup as a delivered drink.

Public diary entries require a heard clue. They expose observed clues, factual offers, outcomes and waits; trust numbers, private rule tables and future arrivals are excluded. The on-page event log also strips trust before/after. Exported relationship outcomes retain trust deltas for diagnosis. Returning dialogue cites only that regular's latest retained verified event ID. A previous unserved visit is described as unserved, never as a payment or successful delivery.

## Verification

- **69 local automated checks passed** with `npm test`, including HTTP loading of the new module. Loopback access required running the suite outside sandbox network isolation. No dependency was added.
- The P06 integration case serves Mina Gin on day 1: trust 1 → 2. Highball is declined before that service and accepted on day 2; the later dialogue cites the actual prior outcome. A delivered compatible Highball keeps trust at 2 and records the actual recipe/payment.
- Checks cover every profile/drink/trust combination, Jules's restriction at maximum trust, stale/locked/unavailable recommendations, three-suggestion cap, neutral unconfirmed outcomes, duplicate resolution, upper/lower clamps, exact expiry/delivery ties, wrong-cup disposal/remake, forged prose, customer isolation, bounded history, return probabilities, public-state copies, diary reset and live-clock behavior.
- Existing deterministic Agent/Agent seven-day regression completes **56 payments**, seven receipts, **$534** cash and **$434** profit with fixed random value 0. Each regular is served seven times, reaches trust 3 and retains encounters from days 5–7. Lower alcohol sales change the old P05 $638 expectation; ledger/stock checks still pass. This is automated evidence, not human playtest evidence.
- Actual browser smoke: `http://127.0.0.1:4174/`, P06 title/setup, two-day Agent/Agent start, clock/queue, ordering bubble, bar/workbench and empty diary overlay rendered. Clock advanced from 20:04 to 20:12 while the diary was toggled. Initial sandbox-hosted preview attempts timed out; running the preview outside sandbox isolation resolved connectivity. This smoke did not complete a played two-day browser session or verify populated returning dialogue visually.

## Creator acceptance still to run

1. Play two days with two humans, or one human and one local Agent. Hear the three regulars, inspect the diary without pausing, and coordinate preparation while one player reads.
2. With all three drinks on the menu, serve Mina Gin, then suggest Highball on her next visit. Verify the earlier-service line, acceptance, updated ticket, actual drink and payment. Discuss whether the clue helped the team decide.
3. Offer Jules an alcoholic drink. Verify rejection retains Water without consuming stock, changing cash or resetting patience. Confirm Water and complete her service.
4. Lose a confirmed regular ticket, then meet them again. Check the loss acknowledgment and absence of a fabricated served drink. Compare an unconfirmed departure. Export before reset.
5. Check longer bubbles, populated diary readability, keyboard number shortcuts, physical gamepad flow and human pressure on the target display. Physical gamepad and external-player acceptance remain separate from automated checks.
