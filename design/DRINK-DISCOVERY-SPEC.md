# Spec: Conversational Drink Discovery (replaces the current recommendation system)

Status: original draft 2026-11-28; creator-selected planned scope replacement on 2026-11-30, implementation and G3 approval pending. Target runtime: Godot (`godot/`). The Web build is frozen as a rules reference and does not need to be updated.

## November30 evidence and creator selection

[HPAIR-02](../evidence/AVA-HISTORY-PAIR-2026-11-30.md) shows Agent immediate acceptance versus Scripted hesitation followed by the player recalling a liked previous drink. The creator interprets that automated recall bypass as undermining the intended player memory-use opportunity, and selects/refines this existing draft for [T19 proposed scope lock](../docs/status/PRODUCTION-TRACKER.md#november-30-scope-revision--hpair-02-reflection). The draft predates the run; the finding motivates adoption/refinement, not original authorship. The planned fixed target/legal clue/player guess keeps the inference with the player. This is an intended remedy, not implemented behavior or measured human benefit. Runtime godot-0.3.0 remains the recommendation prototype.

## 0. Goal in one sentence

Every customer has a **hidden target drink**. Players collect clues through **multi-turn dialogue choices**, then **guess and confirm** the drink from the menu. Every extra turn costs the customer's patience, so the player's goal is to **identify the drink in as few turns as possible**. Returning customers hint with references such as "the one you made me last time", so players use memory to guess.

Feel reference: *Good Pizza, Great Pizza* — some orders are direct, some are vague, and the player has to interpret and infer.

## 1. Scope of replacement

- **Remove** the logic in `godot/scripts/conversation.gd` where the engine picks the recommended drink for the player: `suggestion()` and the suggest / explain / clarify / recall persuasion flow.
- **Remove** the "persuade the customer to order something else" mechanic. What the customer wants is fixed on arrival; dialogue is used to **discover** it, never to **change** it.
- **Keep**: conversation ownership (only the greeting player can choose), revision checks against stale input, explicit confirmation before preparation, Scripted/Agent switching, the 3-second timeout fallback, cost caps, and the rule that only the engine writes memory.
- Godot only. Do not port to the Web build.

## 2. Core rules

### 2.1 Target drink (decided by the engine on arrival, never changes)

- When a customer is seated, the engine draws `o.targetDrink` from the **current menu** using the seeded RNG so runs are replayable.
- Weights come from `game.affinity()`: preferred 3, compatible 1, disliked 0, restricted 0. If every weight is 0, fall back to the first allowed drink on the menu.
- `targetDrink` is **hidden information** until it is revealed under the rules in 2.8. Before that it must never appear in UI text, the Diary, or the player-Agent observation. Only the engine and the dialogue validator may read it.

### 2.2 Clues

Each drink has a set of clue attributes, all derived from `godot/data/drinks/menu.json` (do not hand-author per drink):

| `clueType` | Source | Example |
|---|---|---|
| `flavor` | flavor tags in `drinks[x].tags` | citrus, bitter, sweet, mint |
| `strength` | `strong` / `light` tags, or `alcoholFree` | "something light" |
| `base` | the main spirit in the recipe (rum, gin, tequila, whiskey, vodka), or `none` for alcohol-free drinks | "rum-based" / "No spirits at all tonight." |
| `method` | `mixing` (shake / stir / build) | "stirred, not shaken" |
| `memory` | the customer's own **verified** past events (see 2.5) | "the one you made me on day 2" |

- The engine computes `legalClues(o)`: every clue that is true of `targetDrink`. **Every clue must be true of the target drink** — this is a hard constraint.
- For each clue the engine tracks `remainingCandidates`: the drinks on the current menu that satisfy every clue revealed so far. This is used only for engine ranking and tests and is **never shown to the player**.
- A clue's information value = how much it shrinks the candidate set.

**Alcohol-free drinks:**

- Every drink with `alcoholFree: true` has `base: none`. Asking about spirits yields "No spirits at all tonight." — a legal, high-information clue.
- For alcohol-free targets, the `base: none` clue and the `strength: alcohol-free` clue carry the same information. Revealing either one marks **both** as revealed, so the player never spends two turns learning the same fact.
- For customers with `hardRestrictions.alcoholFree: true`, the restriction is already public once their `publicClue` has been heard. From that point the spirit question is **not offered** for that customer, so players are not baited into a wasted turn.

### 2.3 Personality parameters

The customer profile's `conversation` object becomes `{ archetype, directness, flexibility, patienceTolerance }`, replacing `novelty`, `explanationNeed`, `familiarityNeed` and `pressureSensitivity`.

**`directness` (0–3)** — how clearly the customer states the order:

- `3`: names the drink outright ("A Negroni, please."); resolved in 0 turns.
- `2`: opens with one **high-information** clue.
- `1`: opens with one **low-information** clue.
- `0`: opens with mood only ("Long day. Surprise me with something fitting."); no useful clue.

**The opening type is fixed by effective directness, not drawn by probability.** The same customer at the same effective directness always opens the same way, so players can learn each character. Randomness (seeded) is limited to two places:

1. **Which clue** is used: among the legal clues in the tier required by the opening type, pick one at random, so repeat visits do not sound identical.
2. **Mood day**: on each visit, with probability `MOOD_DAY_CHANCE`, effective directness drops by 1 (min 0). A mood day **must** be signalled by an engine-rendered mood cue before the clue (e.g. "Rough day…"), so the player can see why this visit is different. Mood days never apply when the customer would otherwise name the drink because the turn limit was reached.

**Familiarity bonus**: when `familiarity ≥ 2`, effective directness is +1 (max 3). Regulars speak more plainly; this rewards players who remember them.

Effective directness = `clamp(directness + familiarityBonus − moodPenalty, 0, 3)`, computed once on arrival and stored on the order.

`directness = 3` customers rarely need questions. This is intended: they give the team a breather during rushes, and the cast should mix them with less direct customers.

**`flexibility` (0–3)** — willingness to accept a "close enough" drink:

- Probability of accepting a substitute: `P_accept = flexibility / 3`, using the seeded RNG.
- Suggested starting values: curious 2–3, cautious 1, habitual 0–1.
- `flexibility` is used only in the "wrong guess but compatible" branch of 2.4.

**Flavor-tag differentiation**: each customer's `flavorTags` must be **clearly distinct**. Do not let several customers share generic tags such as `light`. At minimum, the three pilot customers (Nico, Theo, Ava) must have different sets of preferred drinks on the full pilot menu.

### 2.4 Player choices each turn

Show at most 4 options per turn, selected with an up/down cursor and submitted with the confirm key (see section 5). Options come in two kinds.

**A. Ask** (costs one turn):

- "What flavor are you in the mood for?" → a `flavor` clue
- "Strong or light tonight?" → a `strength` clue
- "Any spirit you prefer?" → a `base` clue (not offered once an alcohol-free hard restriction is public; see 2.2)
- "Same as last time?" → gives a `memory` clue

Each question type may be asked once per visit. The customer answers with the **highest-information clue of that type that has not been revealed yet**.

**Availability rule**: a question is shown **only if at least one unrevealed legal clue of its type exists** for this visit. Examples: the strength question is hidden when the target has no `strong` / `light` / alcohol-free attribute (e.g. Margarita, Espresso Martini on the current menu); the memory question is hidden when the customer has history but none of it yields a relevant memory clue under 2.5. A question is never shown just to produce an empty or uninformative answer.

**The guess option is always available** on every turn, even when no question remains.

**B. Guess** (choose "I think I know…", then pick a drink from the current menu; costs one turn):

| Guessed drink | Customer reaction | Result |
|---|---|---|
| `== targetDrink` | Confirms | Preparation starts, `matchQuality: "exact"` |
| `!= targetDrink`, affinity **compatible or preferred** | Draw against `P_accept` | See the two cases below |
| `!= targetDrink`, affinity **disliked or restricted** | Refuses | Gives one extra unrevealed legal clue for free (if none remains, the customer names the drink → `told`); the turn still counts; dialogue continues |

**Compatible wrong guess, draw = accept:**

- The order becomes the guessed drink, `matchQuality: "substitute"`, and the order is flagged `zeroTolerance: true`.
- For this order, the **first cup delivered into the customer's hands must be correct**. If it is wrong (wrong drink, wrong recipe or incomplete preparation), the customer **leaves immediately** and the visit is recorded as `lost`: no payment, trust −1, and dirty cups / seat state follow the existing rules.
- Discarding at SINK and remaking before delivery is still allowed, because the customer does not see it. "Wrong" means only the cup that actually reaches the customer.
- If delivered correctly, payment proceeds normally with no tip.

**Compatible wrong guess, draw = refuse:**

- The customer names the drink directly, e.g. "No — I actually want a Margarita." This sentence is rendered from an engine template; the model may only append a tone reaction.
- The order is set to `targetDrink`, `matchQuality: "told"`, the dialogue ends and preparation can start.
- The wrong guess still counts as a turn and costs patience.

**Turn limit**: at most **5 turns** (asks and guesses combined).

**Resolution order for every turn, including turn 5:**

1. Resolve the current turn's action first, using the rules above. A turn-5 guess can still produce `exact`, `substitute` or `told`.
2. If the dialogue is resolved by that action (confirmed, substitute accepted, or drink named), stop. The turn limit does not apply.
3. Only if the dialogue is **still unresolved** after the fifth turn's action (e.g. the fifth turn was a question, or a refused disliked guess) does the fallback fire: the customer names the drink and the result is `matchQuality: "told"`.

Patience is deducted for the turn before step 3; if patience reaches zero during step 1, the customer leaves and the fallback does not fire.

### 2.5 Memory clues

- Memory clues may only come from **verified** events in `relationships[id].encounters`, with the real `eventId` attached.
- A memory clue is generated only when a past event is relevant to this visit's `targetDrink`:
  - Same drink as before: "The same one you served me on day {day}."
  - Shares a flavor tag with a past drink: "Like the one on day {day}, but {differing tag}."
  - Past feedback was `disliked`: "Not like what I had on day {day}." (an exclusion clue)
- Memory clues only reference drinks that were **actually delivered** in a verified event. Never reference a target that was wanted but not served (e.g. a past `substitute` target or a lost visit's target).
- Memory clues state **the day, never the drink name**. Players must remember, or check the Diary, to map day → drink.
- Memory clue text is rendered by the engine from templates. The model may only decide **whether to use** it and add tone; it may not rewrite the fact.

### 2.6 Cost

- Each turn deducts `TURN_PATIENCE_COST` seconds from this customer's patience. The shift clock keeps running.
- While waiting for a model reply, keep the existing rule: only this customer's patience is paused.
- If patience reaches zero, the customer leaves and the visit follows the existing lost / unserved rules.

### 2.7 Outcomes and rewards

Add `turnsUsed` and `matchQuality` (`exact` | `substitute` | `told`) to the order and the relationship event.

| matchQuality | Price | Tip | familiarity | trust |
|---|---|---|---|---|
| `exact`, turns ≤ 2 | full | +`TIP_FAST` | +1 | existing taste rules |
| `exact` | full | none | +1 | existing rules |
| `substitute`, delivered correctly | full | none | +1 | existing rules |
| `substitute`, wrong cup delivered | no payment, customer lost | — | 0 | −1 |
| `told` (corrected by customer, or turn limit reached) | full | none | +1 | existing rules |

Tips must be written to the same ledger with a unique order reference and must never be booked twice.

### 2.8 When the target drink is revealed

| Outcome | Shown on the order ticket | When `targetDrink` is revealed |
|---|---|---|
| `exact` | target drink | at confirmation, to both players at once |
| `told` (corrected, or turn limit) | target drink | when the customer names it |
| `substitute` | the guessed drink | when the customer **leaves after drinking**, in an engine-rendered line, e.g. "Not bad — though I was really after a Margarita." |
| wrong cup on `substitute` → lost | — | when the customer **leaves** |
| patience ran out / left before confirming | — | when the customer **leaves** |

Rules:

- Confirmation is the cooperative handoff point: once confirmed, the ticket is visible to both players, so one player can keep talking while the other starts preparing.
- On reveal, set `o.targetRevealed = true` and record `targetDrink` in the relationship event. The Diary shows the wanted drink **only for revealed visits**, e.g. "Day 3: wanted Margarita, got Daiquiri".
- The engine always stores `targetDrink` internally; the reveal flag only controls what players and the player-Agent may see.
- Reveal lines are engine templates. The model may add a tone reaction but may not name or alter the drink.

## 3. Model responsibilities (Agent mode)

- The engine sends the model only: this customer's tone, effective directness, the player's question this turn, **1–3 legal clues chosen by the engine** (each with an id and template text), and any available memory `eventId`.
- The model returns `{clueId, expression}`: one clue from the legal set, plus a present-tense, in-character reaction of at most 180 characters.
- Validation:
  - `clueId` must be in the legal set.
  - `expression` must not contain any drink name, number or date.
  - Display order: the **engine-rendered clue text first**, then the model's reaction, so facts are always stated by the engine.
- Scripted fallback: pick the deterministic clue by directness and information value, with that archetype's template sentence.
- The model may **not** decide whether a guess is correct, whether a substitute is accepted (the engine draws `P_accept`), change `targetDrink`, or invent memory.

## 4. Data and code changes

- `godot/data/customers/*.json`: `conversation` becomes `{ archetype, directness, flexibility, patienceTolerance }`. Bump `schemaVersion` and update `profile.schema.json` plus load-time validation. Revise `flavorTags` per 2.3.
- `godot/data/drinks/menu.json`: add a `base` field per drink (`none` for alcohol-free). Add tags if needed so every drink has at least 2 flavor tags. The pilot menu must contain **at least 2 alcohol-free drinks** (e.g. a virgin mojito or another mocktail alongside Sparkling Water) that differ in flavor tags, so alcohol-free-only customers still have a real puzzle.
- `godot/scripts/conversation.gd`: add `pick_target()`, `legal_clues()`, `candidates(revealed)`, `choices()`, `apply_turn()`, and the substitute draw.
- `godot/scripts/game.gd`: settlement handles `matchQuality`, `turnsUsed`, tips, and the `zeroTolerance` first-delivery rule.
- `godot/scripts/agent.gd`: the player-Agent policy sees only public information (revealed clues, menu, Diary) and **never reads `targetDrink`**. Default policy: ask the highest-information question; guess once a single candidate remains.
- Relationship events and Diary: add `targetDrink`, `targetRevealed` and `effectiveDirectness`; the Diary filters on `targetRevealed`.
- Session export: bump the schema and record every turn as `{action, clueId, clueType, candidatesRemaining, patienceAfter}`, plus the substitute draw result.

## 5. Input

- Dialogue options grow from 2 to up to 4. P1: W/S to select, E to confirm. P2: arrow keys to select, Enter to confirm. Gamepad: D-pad and A. While the dialogue card is open, that player's movement input is captured by the dialogue; the teammate is unaffected.
- Choosing a drink to guess opens a second-level list of the current menu with the same controls. B / Esc goes back one level and **does not cost a turn**.
- The existing F/G, Numpad 1/2 and LB/RB shortcuts may be kept or removed, but a single key must never trigger both movement and a dialogue option.

## 6. Acceptance tests (Godot headless)

1. Every clue is true of `targetDrink`: 1000 random seeds across all customer and menu combinations, zero violations.
2. Before its reveal point (2.8), `targetDrink` is not visible in UI text, the Diary or the player-Agent observation. It never appears in the model request at any time (the model request carries only clue text).
3. A visit with `effectiveDirectness = 3` resolves in 0 turns; a visit with `effectiveDirectness = 0` has an opening line that does not shrink the candidate set.
4. With `familiarity ≥ 2`, the same customer's average turn count decreases (fixed-seed comparison).
5. Memory clues appear only when a relevant verified event exists, cite the correct `eventId` and day, and are not visible for other customers.
6. A disliked wrong guess is refused and yields a new unrevealed clue, or `told` if none remains. Turn-limit resolution: a correct guess on turn 5 yields `exact`; an accepted compatible guess on turn 5 yields `substitute`; a question or refused guess on turn 5 yields `told`.
7. Patience is deducted correctly per turn; at zero patience the customer leaves and the visit is recorded exactly once.
8. An invalid `clueId`, a reaction containing a drink name, a timeout or a late reply all fall back to Scripted, with the reason logged.
9. Seven-day player-Agent simulation: all 21 customers complete, ledger and tips reconcile, and average turns are written to evidence.
10. All existing tests G01–G15 pass, except G11, which this spec replaces.
11. With fixed seeds, `flexibility = 0` customers never accept a substitute and `flexibility = 3` customers always do; for intermediate values the acceptance rate over 1000 draws is within ±5% of `flexibility / 3`.
12. First wrong delivery on a `substitute` order: the customer is immediately `lost`, no payment, trust −1, recorded once. Discarding and remaking before delivery, then delivering correctly, pays normally.
13. Compatible wrong guess with draw = refuse: the named drink equals `targetDrink`, the order updates, the result is `told`, and one turn is counted.
14. A wrong delivery on a normal (non-substitute) order still follows the existing rules: discard and remake are allowed and the customer is not lost for it.
15. Reveal timing: `targetDrink` appears in UI, Diary and Agent observation only after the reveal point for each outcome in 2.8; for `substitute`, lost and patience-out visits it appears only after departure.
16. Memory clues never reference an unserved target, including revealed `substitute` targets and lost-visit targets.
17. Alcohol-free targets: revealing `base: none` also marks the alcohol-free `strength` clue as revealed, and vice versa. For alcohol-free-restricted customers, the spirit question is absent after their `publicClue` has been heard.
18. With fixed seeds and no mood day, the same customer at the same effective directness always gets the same opening type. Over 1000 visits the mood-day rate is within ±5% of `MOOD_DAY_CHANCE`, and every mood day shows the mood cue.
19. The pilot menu contains at least 2 alcohol-free drinks with different flavor tags, and an alcohol-free-only customer's target can be either of them.
20. Question availability: across all customers, menus and seeds, every displayed question returns an unrevealed legal clue of its type; questions with no such clue are hidden (including strength for drinks without strength attributes, and memory for histories with no relevant clue); the guess option is present on every turn.

## 7. Defaults (tune after playtesting)

| Parameter / question | Default |
|---|---|
| `TURN_PATIENCE_COST` | 8 seconds |
| Turn limit | 5 |
| `TIP_FAST` | $3 (exact match in ≤ 2 turns) |
| Does the Diary show past drink names? | **Yes** — the memory challenge is mapping days to drinks, not rote recall |
| Very small menu (1–2 candidates left) | Normal flow; the player may guess at turn 0 |
| `MOOD_DAY_CHANCE` | 0.2 |

Decided:

- **Compatible wrong guess**: draw against `flexibility / 3`. If accepted, a wrong delivered cup loses the customer. If refused, the customer names the target drink.
- **"Wrong"** means only the cup actually delivered to the customer. Discarding and remaking before delivery is not a failure.
- **Reveal timing**: the target is revealed at confirmation for `exact` / `told`, and on departure for `substitute`, lost and patience-out visits (2.8).
- **Alcohol-free base clue**: `base: none`, deduplicated with the alcohol-free strength clue; the spirit question is hidden once an alcohol-free restriction is public; the menu carries at least 2 alcohol-free drinks.
- **Directness**: fixed opening type per effective directness, with seeded randomness only in clue choice and a signalled mood day.
