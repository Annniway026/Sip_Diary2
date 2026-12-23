# Spec: Lift to mix (LM, v2)

Status: **Rules decided by the creator on December 22, 2026 (section 6) and implemented in the working tree.** Points marked [DESIGN] that section 6 does not list fill gaps; the creator may still change them.

## 0. The rule in short

A glass built from two or more different main ingredients needs one lift of the bar spoon before it can be served. The player holds the glass and presses the Shake key (Q) once, anywhere. If the player forgets, the guest does not take the glass yet, and nothing is lost. Shaken drinks are already mixed and need no lift.

## 1. Sources

- **[C-1222-LM]** Creator request, December 22, 2026, verbatim: "还有一个想加的设计：超过两种主要材料的酒需要提拉的交互以混合均匀，而不是直接导进去，提拉一下就可以，让design agent看下怎么设计比较好". In English: drinks with more than two main ingredients need a lift so that they mix evenly, instead of just being poured in; one lift is enough; the Design agent should look at how best to design it.
- **[C-1222-LM2]** Creator correction, December 22, 2026, verbatim: "我表达有误，我想说的其实是超过两种，因为参考正经调酒，金汤力嗨棒也是要提拉的". In English: I put it wrongly; in proper bartending a Gin & Tonic highball is lifted too. Read as **two or more** main ingredients, because Gin & Tonic has exactly two. This replaces "more than two" in [C-1222-LM].
- **[C-1222-LM3]** Creator, December 22, 2026, verbatim: "全按 A 实现". In English: implement option A for all four decisions in section 6.
- **[UG]** [UNIVERSAL-GLASS-SPEC.md](UNIVERSAL-GLASS-SPEC.md). **[DDS]** [DRINK-DISCOVERY-SPEC.md](DRINK-DISCOVERY-SPEC.md). **[CP]** [HELD-CUP-PANEL-SPEC.md](HELD-CUP-PANEL-SPEC.md).
- **[DESIGN]** Design's recommendation. The creator has not asked for it in words.

What each drink needs:

| Drink (first day) | Main ingredients counted | Kinds | Lift |
|---|---|---|---|
| Sparkling Water (1) | soda | 1 | no |
| **Gin & Tonic (1)** | gin, tonic | 2 | **one** |
| Daiquiri (2) | rum, lime, sugar | 3 | no, shaken |
| Margarita (3) | tequila, triple sec, lime | 3 | no, shaken |
| **Negroni (4)** | gin, Campari, vermouth | 3 | **one** |
| Espresso Martini (5) | vodka, coffee liqueur, espresso, syrup | 4 | no, shaken |
| **Old Fashioned (6)** | whiskey, sugar cube, bitters | 3 | **one** |
| **Mojito (7)** | rum, lime, mint, sugar, soda | 5 | **one** |

Every built drink except Sparkling Water needs the lift. For Negroni, Old Fashioned and Mojito the source method in `menu.json` also says to stir; Gin & Tonic has no source method there and follows [C-1222-LM2].

## 2. Rules

The rules apply to guess ordering only. `legacy/` does not change.

**LM-01 What counts.** [C-1222-LM2 for "two or more"; the exclusions are DESIGN]
Count the different kinds of ingredient in the glass. Leave out:
- the garnishes in `garnishIngredients` (salt, lime slice, orange, cherry, coffee beans);
- ice;
- tap water (`plain_water`);
- repeated portions of a kind already counted.

Mint is not in the garnish list, so it counts, once. Sugar, sugar cube and bitters count. A glass with two or more kinds needs a lift. The count reads only the glass. It never reads the target, the clues or a recipe, so a mix that is on no menu needs a lift too.
- Accepted: gin and tonic → needs a lift. Rum and lime, a mix on no menu → also needs one.
- Refused: soda, orange, cherry and tap water → 1 kind, no lift. Two gin → 1 kind, no lift.

**LM-02 Shaken drinks.** [C-1222-LM3, decision 2]
A glass that has received a pour from the shaker (`shaken`) never needs a lift, whatever else is in it.
- Accepted: a shaken Daiquiri is poured, iced and served with no lift.
- Refused: Q on that glass → `already_mixed`; the glass is unchanged.

**LM-03 The action.** [C-1222-LM for one lift; the key and place are C-1222-LM3, decision 3]
One new press of the Shake key lifts the clean glass in the player's hand: Q for P1, Slash for P2, B on the gamepad. It works anywhere, including at a seat, the sink or the register. It does not work with an open cabinet or the POS panel. The glass is mixed at once. The animation never delays the next key.
- Holding the key does not repeat.
- Q already does nothing at a seat, so it cannot greet, ask or serve by accident.
- R and Q in the same frame at Ice or a prep spot: R wins, as today for a glass. The player then presses Q again.
- Accepted: P2 stands at a guest's seat with an iced Negroni mix; Slash lifts it, Enter serves it.
- Refused, with the glass unchanged:

| Situation | Miss |
|---|---|
| Empty hands, dirty cup, empty or ice-only glass, tap water, or only 1 kind | `shaking_needs_the_shaker` (as today) |
| Already lifted, or shaken | `already_mixed` (new) |
| Handed-back glass | `pour_it_out_at_the_sink` |
| Cabinet open / own POS panel open | `cabinet_open` / `pos_panel_open` (as today) |

**LM-04 Order.** [UG-02, C-1222-LM3, decision 4]
The lift may come before or after ice. It lasts until a **new kind** of main ingredient goes in; the glass then needs one more lift. Ice, tap water, garnish and another portion of a kind already inside do not undo it. That lets a Mojito take its finishing mint after the lift.
- Accepted: Mojito mix, lift, ice, second mint, lime slice → still mixed.
- Refused: rum, lime and mint, lift, then sugar → no longer mixed; serving it → `lift_first`.

**LM-05 Changing hands.** [UG-10, UG-12, DESIGN]
The mixed state stays with the glass on the workbench, when the partner takes it, and when a guest hands it back. A glass on the workbench must be picked up to be lifted.
- Accepted: P1 lifts a Negroni and benches it; P2 takes it and serves it. A handed-back Negroni goes to another guest without a new lift.
- Refused: empty hands beside a benched glass, Q → `shaking_needs_the_shaker`.

**LM-06 Serving without the lift.** [C-1222-LM3, decision 1]
E at a guest who has ordered is refused with `lift_first`. There is no judgement, rejection, payment or lost tip, and the player keeps the glass. This is the same treatment as `add_ice_first` (UG-08). Checks run in this order: existing checks, `already_handed_back_here`, `add_ice_first`, `lift_first`.
- Accepted: after `lift_first`, Q then E → judged as usual, with a full tip possible.
- Refused: an unlifted glass handed back or paid. A wrong mix also gets `lift_first`, so the message says nothing about the guess.

**LM-07 The name appears after the lift.** [CP-11b "the preparation must be complete", DDS 5, DESIGN]
A glass that still needs a lift has no recognised drink name in the hint, the panel or the art, just as an unshaken Daiquiri has none. Once it is lifted and iced, the existing naming rules apply. The name still says only what is in the glass.
- Accepted: iced gin, Campari, vermouth and orange, then a lift → "Negroni" and the rocks glass appear.
- Refused: "Negroni" shown before the lift; any text such as "correct" or "wrong guest"; a prompt that changes when only `targetDrink` changes.

**LM-08 Feedback.** [DESIGN]

| Part | What the player gets |
|---|---|
| Hint bar title, while a lift is needed | "Q   Lift to mix", with the player's own key, like the shaker's "Q   Shake". The title stays when long clues shorten the hint. |
| Hint line ending | " / lift (Q) before serving"; without ice, " / add ice and lift (Q) before serving". P2 sees their own key |
| Held-cup panel header | " lifted" after the player tag, like " shaken". Nothing extra while a lift is still needed. |
| Animation | About 0.3 s: the existing hand bob, plus a thin spoon line drawn in code that rises out of the glass. No new image. |
| Sound | The existing `stir` recording (`stir_4s.mp3`), once per lift. If it feels too long, use the existing short `glass` clink. The creator should listen to it. |
| Reduced motion | No bob or spoon. The title, name, panel and sound still change. |

- Accepted: with reduced motion on, the title goes away and " lifted" appears.
- Refused: a progress meter; an animation that blocks movement or serving.

**LM-09 Agent teammate.** [UG-18, DESIGN]
When its glass has every planned portion and still needs a lift, the Agent presses Shake once, then serves. It uses the same public check as the hints.
- Accepted: the Agent makes a Negroni, lifts it once and serves it.
- Refused: the Agent lifting a human's glass, or lifting a Sparkling Water.

**LM-10 Tutorial and recipe text.** [DESIGN]
The practice shift does not change, because Sparkling Water has one ingredient. The lift is first taught by the Gin & Tonic card on Day 1, so the practice shift does not cover it. For recipes that need it:

| Place | Text |
|---|---|
| New-recipe card, step 3 | Title "Build + lift"; "No shaker: straight into the glass", "Press Q once to lift and mix" |
| Recipe book, after the mix ingredients | "Hold the glass and lift once (Shake key) to mix." |
| Key lists on the card, in the book and in the Controls box | "Shake / lift", or "Mix" where the space is too narrow |

- Accepted: the Gin & Tonic, Negroni, Old Fashioned and Mojito pages show the lift.
- Refused: a lift step on the other four drinks.

**LM-11 Time and balance.** [DESIGN]
One lift is one press with no walking. It has no patience, stock, price or tip cost of its own. It applies from Day 1 through Gin & Tonic. The scripted week's end cash may move slightly because the Agent spends extra frames; the test must report the new figure. How the step feels has not been playtested.

## 3. Existing rules this amends

| Rule | Change |
|---|---|
| UG-07, "Q … has no use with a glass" | Q lifts a glass that needs it |
| UG-08 | Adds `lift_first` after `add_ice_first` |
| UG-16 | Adds the lift title and the hint endings |
| DDS section 5, "What drink is it?" | A built glass with two or more kinds must also be lifted |
| CP-06, CP-11b | Adds the " lifted" header; the lift is part of complete preparation |

## 4. Code touch points

- `game.gd`
  - Two small helpers: the number of main kinds, and `needs_lift(c)`. Store the kind count at the lift, for example `liftedKinds`; the glass needs a lift when it is not shaken, has 2 or more kinds, and has more kinds than `liftedKinds`.
  - `resolve_guess()`: handle the held glass before the current `shaking_needs_the_shaker` refusal; on success set `liftedKinds`, refresh `recipe`, and record the interaction `lifted`.
  - `identify()` returns no drink while a lift is needed. The base `method_matches()` hook does the same for the panel; `legacy_game.gd` overrides that hook, so the old modes stay as they are.
  - `serve_guess()`: `lift_first`.
- `agent.gd` `guess_glass()`: one Shake press after the last portion, before walking to the seat.
- `main.gd`: `guess_hint()`, `held_cup_view()`, the new-recipe card, `recipe_book_steps()` and the key lists. Write the key as "(Q)"; `service_hud.gd` swaps it for P2.
- `service_hud.gd`: the title and the Controls label, in guess only.
- `service_motion.gd` and `bar_audio.gd`: the `lifted` action and cue.
- `godot/README.md`: the Shake row of the key table.
- No change to `menu.json`, `ordering.json` or `input_router.gd`.

## 5. Tests

1. LM-01: the kind count for all 8 recipes, and for mixes with garnish, tap water and repeated portions.
2. LM-02 to LM-05: each accepted and refused case. Every refusal leaves the glass, stock and orders unchanged.
3. LM-03: P1, P2 keyboard and gamepad; a held key gives one lift; Q at a seat never greets, asks or serves.
4. LM-06: an unlifted exact Negroni and an unlifted wrong mix both give `lift_first` with 0 rejections; after a lift they are judged exact and wrong.
5. LM-07: no name before the lift; two games that differ only in the target give the same hint, panel and Agent input.
6. LM-08: the title for P1 and P2; long clue lists; reduced motion.
7. LM-09: the Agent week still serves every visit; report the end cash.
8. LM-10: the text for all 8 drinks; the tutorial is unchanged.
9. The legacy suites pass with no edits.
10. Existing tests that build a Gin & Tonic, Negroni, Old Fashioned or Mojito, or set the glass contents directly, need a lift added. Their other assertions stay.

## 6. Decisions

The creator chose **A in all four** [C-1222-LM3]. The options are kept for the record.

**Decision 1. What happens when an unlifted glass is served?**

| Option | Cost |
|---|---|
| **A. Refuse with "lift first"; nothing is lost** | A forgotten lift costs only a moment, so the step adds rhythm rather than risk. |
| B. Accept it with a lower tip, like one garnish error (−25% of the tip) | Adds a real consequence, but the player may not notice why the tip fell. A close match has no tip, so forgetting there costs nothing. The name would have to show before the lift. |
| C. The guest hands it back | The player loses the tip and the ingredients, and may think the guess was wrong when it was right. |

Reason for A: a hand-back means "wrong drink" everywhere else in the game, and missing ice is already treated as A. Calling the glass a close match has the same problem as C, because it hides a right guess.

**Decision 2. Do shaken drinks need a lift too?**

| Option | Cost |
|---|---|
| **A. No, shaking already mixes them** | The rule has one exception to explain: "built in the glass". |
| B. Yes, every drink with two or more main ingredients | This follows the request to the letter, but adds a press after 8 shakes to Daiquiri, Margarita and Espresso Martini, starting on Day 2. |

**Decision 3. Where is the lift done?**

| Option | Cost |
|---|---|
| **A. In hand, anywhere, with the Shake key** | The Shake key gets a second meaning, so its label must change. |
| B. With the glass on the workbench | Looks more like bar work, but adds a trip and two E presses, uses one of five shared slots, and needs a rule for Q with empty hands. |

**Decision 4. Does adding a new main ingredient after the lift undo it?**

| Option | Cost |
|---|---|
| **A. Yes, lift once more** | A player who lifts too early presses Q twice. |
| B. No, one lift always counts | Simpler, but a Mojito could be lifted at two ingredients and have three more poured in unmixed, which is what the request wants to avoid. |

## 7. Left out on purpose

- Timing, holding, repeated lifts or a quality score.
- A separate spoon to pick up, wash or put away.
- Muddling the mint or the sugar cube.
- A penalty for too many lifts, or for lifting a shaken drink.
- New guest lines about mixing, or a lift statistic in the summary.
- Any change to the shaker or to how a partly shaken glass is judged.
