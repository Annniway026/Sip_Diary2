# Spec: Guess-the-Drink Ordering (T19, v2)

Status: **Godot Pilot uses T19 with scripted dialogue.** Sections 1–7 describe the core loop. LLM expression (section 8) and the expanded customer system (section 9) describe future work. The former recommendation flow remains available as a separate mode.

**Amended December 22, 2026 by [UNIVERSAL-GLASS-SPEC.md](UNIVERSAL-GLASS-SPEC.md) (creator decisions):** glasses, ingredient order, serving, handed-back glasses, tap water and closing (sections 3 to 7 here). That file lists each changed rule in its section 4.

References: *Good Pizza, Great Pizza* (customers describe, the player interprets and makes it, the reaction comes at delivery) and real bar ordering (guests rarely name a drink straight away).

## 0. Goal in one sentence

Each guest has a **hidden target drink** from tonight's menu. The guest gives keyword clues about flavor, strength and base spirit, with an alcohol-free request first when applicable. The player either takes the order (**E - "Got it"**) or **asks for more (R)**, at most 3 times and only until the guest names the drink. Each ask costs patience. The delivery reveals whether the guess was right.

## 1. Target drink

- When a guest is seated, the engine draws `o.targetDrink` from **tonight's menu** (the planned menu, all unlocked) with the seeded RNG, so runs are replayable.
- **Amended December 23, 2026 by [GUEST-ORDER-MIX-SPEC.md](GUEST-ORDER-MIX-SPEC.md) (GO-01 to GO-04):** a 5% chance of an alcohol-free drink; otherwise the alcoholic drinks are weighted by `game.affinity()` (preferred 3, compatible 1, disliked 0). If every one is disliked, they share the chance evenly (GO-03, provisional: the creator has not ruled on it). Guests with the `alcoholFree` restriction always get an alcohol-free drink.
- **Stock is not considered.** If the target's ingredients are short, that is a planning consequence and part of the game.
- The UI, order ticket, Diary and player-Agent use only revealed information. The guest can reveal their target through a name clue, on delivery or on departure.
- **Superseded December 15, 2026 by [LLM-DIALOGUE-SPEC.md](LLM-DIALOGUE-SPEC.md) LD-13 (creator decision):** delivery and departure no longer reveal the target. Targets are shown only on the settlement summary list (LD-14). A name clue spoken by the guest is unchanged.

## 2. Clues

Clues are generated from `godot/data/drinks/menu.json`; nothing is hand-written per drink.

| Type | Source | Example line (template) |
|---|---|---|
| `flavor` | `dialogueTags.flavors` (citrus, sour, bitter, mint, coffee, botanical, oak, sweet …) | "Something sour tonight." |
| `strength` | `dialogueTags.strength` (`light`, `medium`, `strong`) | "Nothing too strong." |
| `base` | `dialogueTags.baseSpirit` | "Tequila, if you have it." |
| `restriction` | `alcoholFree` | "No alcohol for me tonight." |

Rules:

1. **Every clue is true of the target.** Hard constraint; guests never mislead.
2. **Clue order.** For cocktails, reveal at most one flavor clue, then strength, then base. For alcohol-free orders, state the alcohol-free request first, then give a flavor clue on request. The engine chooses specificity within the current category. Mixing method belongs to the recipe reference.
3. **Name fallback.** If the next category is exhausted, or if the final ask would leave multiple candidates, name the drink. A guest who has named the drink accepts no more questions.
4. **Data check (test):** for every day's unlocked menu, every drink can be uniquely identified within opening + 3 asks; a failing menu fails CI.
5. Difficulty grows naturally with the menu: on Day 1 (Sparkling Water, Gin & Tonic) one clue is enough; by Day 7 (eight drinks) players need to reason.
6. Revealed clues are stored on the order (`o.clues`, each `{id, type, value, text}`) in order.

Example - Day 3 menu (Sparkling Water, Gin & Tonic, Daiquiri, Margarita), target Margarita: opening "Something sour tonight." (Daiquiri, Margarita) → ask 1 "Something with a little kick, please." (medium strength, Margarita only).

## 3. Conversation and keys

At a seat, Pilot:

| Key (P1 / P2 / pad) | Before greeting | During the conversation |
|---|---|---|
| **E** (E / Enter / A) | Greet — the guest gives the opening clue | **"Got it"** — take the order; conversation ends |
| **R** (R / Right Shift / X) | — | **"Could you tell me more?"** — next clue, costs patience |

- At most **3 asks**. Once the guest names the drink, the ask button disappears and R is refused. E can still take the order.
- F/G dialogue choices are removed from Pilot.
- The guest who is talking belongs to the player who greeted (existing ownership rule); the partner cannot ask or accept for them.
- **Patience:** each ask removes **10 seconds** from that guest's patience budget (default budget 110 s). The shift clock keeps running while talking. While a model reply is pending (Beta), only that guest's patience pauses (existing rule).
- **Directness (personality):** `conversation.directness` 0-3 controls the opening for alcoholic drinks. 3 names the drink, 2 gives the most specific flavor clue, 1 gives the least specific flavor clue, and 0 adds a mood line to the least specific flavor clue. Regulars with familiarity ≥ 2 get +1. Alcohol-free orders always open with the alcohol-free request. `patienceTolerance` and `strictness` are Beta.

## 4. Order ticket

After "Got it", the ticket shown to both players lists the revealed clue keywords (e.g. `[sour] [medium] [tequila]`). A name appears only if the guest has already said it. Either player may make the drink.

## 5. Free-form mixing (required by guessing)

The current flow checks every ingredient against the ordered drink and its hints list missing ingredients; both would reveal the answer. Pilot mixing becomes free-form:

- **Glass:** take a glass at Glasses (E) — it is tied to the order as now — and add ice at Ice (R). Every drink is served on ice (unchanged simplification).
- **Ingredients:** R at any unlocked shelf spot adds one portion of that ingredient (stock −1) to the iced glass in hand, or to the shaker in hand. **No ingredient is refused for being "wrong".** Out of stock is still refused.
- **Shaker:** as in T18 — fill it with R, shake with Q (8 presses), E on an iced glass on the workbench pours it (contents move to the glass; the glass is marked shaken). One shaker; it is no longer tied to an order until poured.
- **What drink is it?** A glass **is** drink X when its contents equal X's full recipe (base and garnish portions together) and it is shaken exactly when X is a shaken drink (stirred and built drinks must not be shaken). A built glass with two or more main ingredients must also be lifted once ([LIFT-MIX-SPEC.md](LIFT-MIX-SPEC.md)). Otherwise it is an unfinished or unknown mix.
- **Hints show only what the player did:** the glass contents, and the drink name once the contents form a menu recipe ("This is a Daiquiri"). The recipe book at the top right provides portions and preparation steps for each unlocked drink during service.
- Sink, workbench place/pick-up and "any held item can go on the workbench" stay as in T18.

## 6. Delivery judgement

Judged against **what the guest has said**: a drink that fits every revealed clue cannot be faulted.

| Result | Condition | Payment | Tip | Reaction / reveal | Relationship |
|---|---|---|---|---|---|
| **Exact** | the glass is the target drink | price | **tip = max(1, 3 − asks)** | "That's exactly it!" | familiarity +1; trust by taste (existing), but never below neutral (GO-05, provisional) |
| **Close** | the glass is another menu drink that fits every revealed clue | that drink's price | none | "Not bad — I was actually after a {target}." (reveal on leaving) | familiarity +1; trust unchanged |
| **Wrong** | the glass is a drink that contradicts a revealed clue, or an unknown / unfinished mix | none (handed back) | — | "I said tequila…" (repeats the most specific clue) | — |

**Wrong → redo:** the guest hands the glass back. That glass is marked `rejected`: it cannot be delivered again or added to; the player must **pour it out at the sink** (waste recorded, the order returns to "needs a glass") and make a new one. Redos are unlimited while patience lasts. If patience runs out the guest leaves unpaid, the target is revealed, trust −1 (existing lost rule).

Ledger: sale and tip are posted once each with unique order references (existing duplicate guard).

### 6a. Change, December 16, 2026: a handed-back glass can go to another guest

**Status:** accepted by the creator on December 16, 2026, with R1 and R2 as recommended ("As recommended; hand it to Tech.", translated from Chinese). Handed to Tech. **Accepted as implemented on December 16, 2026** after an independent QA review with no blocking findings (review). One addition is accepted: every guest who has handed the glass back refuses it again, not only the first (`already_handed_back_here`).

**Source [C-1216-RB].** Creator report in the development chat, December 16, 2026. Creator's words (translated from Chinese):
> "Found a bug: a drink rejected by an earlier guest can only be poured out. Change this rule so it can also be given to other guests; if another guest happens to have ordered exactly this drink, it can be accepted too."

This change replaces the line above, "it cannot be delivered again … the player must pour it out at the sink". Pouring out stays available.

- **RB-01 Who can receive it.**
  - A glass marked `rejected` may be delivered, with E at the seat, to a **different** guest.
  - That guest must have a taken order (after "Got it") that has not been paid yet.
  - Delivering it back to the guest who handed it back stays refused, with the miss `already_handed_back_here`.
  - Adding to the glass or shaking it stays refused.
  - Pouring it out at the sink still works, as today.
- **RB-02 How it is judged.** The receiving guest judges it **exactly like a fresh glass**, against that guest's own target and revealed clues (section 6). Under choice R1 (recommended):
  - **exact:** paid, with that order's normal tip rule. That guest has no rejections, so a tip is possible, and garnish errors count.
  - **close:** paid at the served drink's price, with no tip.
  - **wrong:** handed back again. It counts as a rejection on the receiving order, and the glass stays `rejected`.
- **RB-03 The glass changes order.**
  - On a paid delivery, the glass's `orderId` and `customerId` become the receiving order's.
  - The ingredients move from the first order's `consumed` record to the receiving order's, so they are not counted as waste for either order.
  - The first order goes back to "needs a glass" (prepStep 1, no item), exactly as after pouring out. It keeps its rejection count, so it still gets no tip.
- **RB-04 What happens to the receiving guest's own glass.** Under choice R2 (recommended), a rejected glass can be delivered only to a guest whose order **has no glass yet** (prepStep 1, no item). Otherwise the miss is `guest_has_a_glass`. This means no glass ever becomes ownerless.
- **RB-05 Ledger and history.**
  - The sale and tip are posted once, under the **receiving** order's reference, with the existing duplicate guard.
  - The first order records nothing extra.
  - The settlement summary (T20 LD-14) shows the receiving guest's row normally. The first guest's row still shows "Handed back ×N", then whatever that guest finally got.
- **RB-06 Unchanged.** Standard mode and recommend ordering have no handed-back glasses and are unchanged. The player-Agent teammate keeps pouring out handed-back glasses; it is not taught to redirect them.

**Accepted:**
- Guest A hands back a Daiquiri. Guest B's taken order has target Daiquiri and no glass yet. Delivering the glass to B is **exact**: B pays the Daiquiri price and a tip. A's order returns to "needs a glass", and the Daiquiri's ingredients are not counted as waste.
- Same glass, but B's clues fit a Daiquiri and B's target is something else: **close**, paid with no tip.

**Refused:**
- Delivering the glass back to A → `already_handed_back_here`.
- Delivering it to B when B's order already has a glass → `guest_has_a_glass`.
- Delivering it to C, whose order has not been taken yet → the existing miss.
- A sale posted twice for the same glass.
- The ingredients counted as waste after a paid redirect.

**Choices for the creator**

| # | Choice | Recommended | Alternative and its cost |
|---|---|---|---|
| R1 | What the receiving guest accepts | Judged normally: **exact or close** is accepted and wrong is handed back again. This is the same rule as any delivery. | **Exact only.** That is stricter than a fresh glass: a close redirect would be handed back, even though the same drink freshly made would be accepted. |
| R2 | Receiving guest who already has a glass in progress | **Refused** (`guest_has_a_glass`). The player first pours out or uses the other glass. | Allowed, and the guest's own in-progress glass becomes unassigned and must be poured out or redirected. This is more flexible, but it needs a new "unassigned glass" state. |

**Tests (for Tech):**
- each accepted and refused case above;
- the ledger shows one sale and one tip, under the receiving order;
- `consumed` and waste moved correctly;
- the first order is back at prepStep 1;
- the three WEEK lines are unchanged, because the scripted week and the Agent teammate do not redirect.

 The Diary records revealed visits, e.g. "Day 3: wanted Margarita, served Daiquiri (close)".

## 7. Player-Agent teammate

Uses public information only (revealed clues, tonight's menu, recipes) and never reads `targetDrink`. Default policy: ask while more than one menu drink fits the clues, otherwise take the order; then make the first fitting drink (deterministic). The automated seven-day week must still complete with every visit served.

## 8. LLM customer expression (Beta)

- Engine decides the target, the legal clues for this turn (1–3 of the right specificity), and every outcome.
- The model (a) chooses **which** legal clue to reveal and (b) says it in character; it also voices the delivery reaction. It may not decide correctness, change the target, or invent memory.
- UI: engine-rendered keyword chips carry the fact; the model line is shown beneath as tone, so a vague line never makes the game unfair.
- Validation: chosen clue id is legal; the line contains no drink name, number, price or promise, and no spirit/flavor word outside the chosen clue. Failure, timeout or budget cap → template line. Existing 3-second, call and budget caps stay.
- Evidence: Scripted vs. Agent can be compared on asks per order and exact / close / wrong rates — the agent's choice of clue measurably changes player decisions.

## 9. Rich customer system (post-Gold roadmap)

- Profile v2: background, personality, speech style, taste (liked/disliked flavors and spirits), hard restrictions, visit habits, mood rules, relationships.
- Profiles generated offline by an LLM authoring tool, reviewed by the creator, stored as JSON — runtime never invents a persona.
- Runtime LLM only speaks within the persona: greetings, clue phrasing, reactions, small talk without game facts. Memory only from verified events.
- Expanded menu and ingredient data must keep the section 2 uniqueness check passing.

## 10. Data and code changes (Alpha)

- `menu.json`: `dialogueTags` records flavor IDs, strength and the base spirit for every drink. `alcoholFree` controls hard restrictions.
- Customer profiles: `conversation.directness`. Theo and Ava currently share identical liked tags; differentiate in Beta.
- `conversation.gd`: replace suggestion/persuasion with `pick_target`, `clues_for`, `ask`, `accept`.
- `game.gd`: free-form glass/shaker contents and drink identification; delivery judgement, tip, rejected glass and sink redo; ask patience cost; E/R at seats.
- `agent.gd`: public-clue policy and recipe-driven mixing.
- UI: clue chips on the ticket, contents/identified-drink hints, recipe reference, key line.
- Tests: clues true; uniqueness within 3 asks per day; ask cap and patience cost; exact/close/wrong; tip once; rejected glass only discardable; target never visible to UI or player-Agent; Agent week 21/21.
- Export: per-turn `{action, clueId, clueType, candidatesRemaining, patienceAfter}`, `asks`, `matchQuality`, `targetDrink`/`targetRevealed`.

Unchanged: T18 shaker, shelves and keys; patience/closing rules; ledger; model safety caps.

## 11. Fallback

If the core loop is not integrated by Alpha (Dec 2), apply tracker fallback F11: keep the current recommendation build as a disclosed fallback and re-scope T19.
