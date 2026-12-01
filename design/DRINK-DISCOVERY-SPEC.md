# Spec: Guess-the-Drink Ordering (T19, v2)

Status: **creator-approved direction, December 1, 2026.** Replaces the November 28 draft (persuasion → discovery) and the current recommendation flow. Implementation not started. Alpha (Dec 2) delivers the core loop in sections 1–7 with template lines; LLM expression (section 8) is Beta (Dec 4); the rich customer system (section 9) is post-Gold roadmap. Target runtime: Godot Pilot mode (`godot/`). Standard mode and the Web build are unchanged.

References: *Good Pizza, Great Pizza* (customers describe, the player interprets and makes it, the reaction comes at delivery) and real bar ordering (guests rarely name a drink straight away).

## 0. Goal in one sentence

Each guest has a **hidden target drink** from tonight's menu. The guest gives **keyword clues** (flavor, base spirit, strength, method). The player either takes the order (**E — "Got it"**) or **asks for more (R)**, at most 3 times, each costing patience. The player then mixes whatever they believe the guest wants; **the delivery reveals whether the guess was right.**

## 1. Target drink

- When a guest is seated, the engine draws `o.targetDrink` from **tonight's menu** (the planned menu, all unlocked) with the seeded RNG, so runs are replayable.
- Weights from `game.affinity()`: preferred 3, compatible 1, disliked 0, restricted 0. If every weight is 0, use the first allowed drink.
- **Stock is not considered.** If the target's ingredients are short, that is a planning consequence and part of the game.
- `targetDrink` is hidden from the UI, the order ticket, the Diary and the player-Agent until it is revealed (section 6).

## 2. Clues

Clues are generated from `godot/data/drinks/menu.json`; nothing is hand-written per drink.

| Type | Source | Example line (template) |
|---|---|---|
| `flavor` | `tags` (citrus, sour, bitter, mint, coffee, botanical, oak, sweet …) | "Something sour tonight." |
| `base` | main spirit in the recipe, or `none` when `alcoholFree` | "Tequila, if you have it." / "No alcohol for me." |
| `strength` | `strong` / `light` tags, or alcohol-free | "Nothing too strong." |
| `method` | `mixing`: shake vs. not shaken (stir counts as built for now) | "Shaken, please." |

Rules:

1. **Every clue is true of the target.** Hard constraint; guests never mislead.
2. **Vague to specific.** The engine ranks the target's clues by how many of tonight's menu drinks they leave possible (fewer remaining = more specific). The opening clue is vague; each ask reveals the next clue that narrows the candidates most among the remaining ones, so that **after the third ask exactly one drink on tonight's menu fits every revealed clue**.
3. **Fallback:** if the data cannot reach one candidate within the third ask, the third answer names the drink ("Actually — a Margarita.").
4. **Data check (test):** for every day's unlocked menu, every drink can be uniquely identified within opening + 3 asks; a failing menu fails CI.
5. Difficulty grows naturally with the menu: on Day 1 (Sparkling Water, Gin & Tonic) one clue is enough; by Day 7 (eight drinks) players need to reason.
6. Revealed clues are stored on the order (`o.clues`, each `{id, type, value, text}`) in order.

Example — Day 3 menu (Sparkling Water, Gin & Tonic, Daiquiri, Margarita), target Margarita: opening "Something sour tonight." (Daiquiri, Margarita) → ask 1 "Tequila, if you have it." (Margarita only).

## 3. Conversation and keys

At a seat, Pilot:

| Key (P1 / P2 / pad) | Before greeting | During the conversation |
|---|---|---|
| **E** (E / Enter / A) | Greet — the guest gives the opening clue | **"Got it"** — take the order; conversation ends |
| **R** (R / Right Shift / X) | — | **"Could you tell me more?"** — next clue, costs patience |

- At most **3 asks**. After the third, R is refused with a hint; only E remains.
- F/G dialogue choices are removed from Pilot.
- The guest who is talking belongs to the player who greeted (existing ownership rule); the partner cannot ask or accept for them.
- **Patience:** each ask removes **10 seconds** from that guest's patience budget (default budget 110 s). The shift clock keeps running while talking. While a model reply is pending (Beta), only that guest's patience pauses (existing rule).
- **Directness (personality):** opening specificity by `conversation.directness` 0–3: 3 = names the drink; 2 = most specific clue; 1 = least specific clue; 0 = a mood line plus the least specific clue. Regulars with familiarity ≥ 2 get +1. Alpha ships this parameter only; `patienceTolerance` and `strictness` are Beta.

## 4. Order ticket

After "Got it", the ticket shown to both players lists **only the revealed clue keywords** (e.g. `[sour] [tequila]`) and the number of asks used — never a drink name. Either player may make the drink.

## 5. Free-form mixing (required by guessing)

The current flow checks every ingredient against the ordered drink and its hints list missing ingredients; both would reveal the answer. Pilot mixing becomes free-form:

- **Glass:** take a glass at Glasses (E) — it is tied to the order as now — and add ice at Ice (R). Every drink is served on ice (unchanged simplification).
- **Ingredients:** R at any unlocked shelf spot adds one portion of that ingredient (stock −1) to the iced glass in hand, or to the shaker in hand. **No ingredient is refused for being "wrong".** Out of stock is still refused.
- **Shaker:** as in T18 — fill it with R, shake with Q (8 presses), E on an iced glass on the workbench pours it (contents move to the glass; the glass is marked shaken). One shaker; it is no longer tied to an order until poured.
- **What drink is it?** A glass **is** drink X when its contents equal X's full recipe (base and garnish portions together) and it is shaken exactly when X is a shaken drink (stirred and built drinks must not be shaken). Otherwise it is an unfinished or unknown mix.
- **Hints show only what the player did:** the glass contents, and the drink name once the contents form a menu recipe ("This is a Daiquiri"). A recipe reference (the tutorial cards, viewable during service) replaces the "Add: …" list.
- Sink, workbench place/pick-up and "any held item can go on the workbench" stay as in T18.

## 6. Delivery judgement

Judged against **what the guest has said**: a drink that fits every revealed clue cannot be faulted.

| Result | Condition | Payment | Tip | Reaction / reveal | Relationship |
|---|---|---|---|---|---|
| **Exact** | the glass is the target drink | price | **tip = max(1, 3 − asks)** | "That's exactly it!" | familiarity +1; trust by taste (existing) |
| **Close** | the glass is another menu drink that fits every revealed clue | that drink's price | none | "Not bad — I was actually after a {target}." (reveal on leaving) | familiarity +1; trust unchanged |
| **Wrong** | the glass is a drink that contradicts a revealed clue, or an unknown / unfinished mix | none (handed back) | — | "I said tequila…" (repeats the most specific clue) | — |

**Wrong → redo:** the guest hands the glass back. That glass is marked `rejected`: it cannot be delivered again or added to; the player must **pour it out at the sink** (waste recorded, the order returns to "needs a glass") and make a new one. Redos are unlimited while patience lasts. If patience runs out the guest leaves unpaid, the target is revealed, trust −1 (existing lost rule).

Ledger: sale and tip are posted once each with unique order references (existing duplicate guard). The Diary records revealed visits, e.g. "Day 3: wanted Margarita, served Daiquiri (close)".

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

- `menu.json`: add `base` per drink (`none` for alcohol-free). Current tags already separate every pair on each day's menu.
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
