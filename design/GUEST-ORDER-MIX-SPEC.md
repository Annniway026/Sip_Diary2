# Spec: What guests order (GO, v1)

Status: **Implemented in the working tree at the 5% the creator chose on December 23, 2026 [C-1223-GO2].** The creator has not ruled on decisions 2 to 4 in section 7. They follow option A for now and may still change. On decision 5, the creator wants more difference between guests, developed later; it is not part of this change.

## 0. The rule in short

Each guest first has a **5% chance** of wanting an alcohol-free drink. Otherwise the guest wants one of the alcoholic drinks on tonight's menu, chosen by taste as today. The 5% is the same on every day and every menu: about **one Sparkling Water a week**, instead of about eight. Guests who cannot drink alcohol still always get an alcohol-free drink.

## 1. Sources

- **[C-1223-GO]** Creator request, December 23, 2026, verbatim: "气泡水在游戏里需要被设置成极少被触发的，大部分客人还是想喝带酒精的饮品。请让Design agent帮我看下怎么设置顾客的系统？" In English: Sparkling Water should be set to trigger very rarely; most guests still want alcoholic drinks; please have the Design agent look at how to set up the guest system.
- **[C-1223-GO2]** Creator reply to this proposal, December 23, 2026, verbatim: "先保持5%的气泡水，关于后面顾客的差异化还要再开发". In English: keep Sparkling Water at 5% for now; differences between guests still need further development later.
- **[DDS]** [DRINK-DISCOVERY-SPEC.md](DRINK-DISCOVERY-SPEC.md). **[UG]** [UNIVERSAL-GLASS-SPEC.md](UNIVERSAL-GLASS-SPEC.md). **[LD]** [LLM-DIALOGUE-SPEC.md](LLM-DIALOGUE-SPEC.md).
- **[CODE]** Read in `godot/` on December 23, 2026.
- **[DESIGN]** Design's recommendation. The creator has not asked for it in words.

**Why water is common today** [CODE]. A preferred drink has weight 3, a compatible one 1, a disliked one 0. Nico, Theo and Ava all prefer water, so it always has the top weight. On Day 1 the menu is only Sparkling Water and Gin & Tonic, and Theo dislikes Gin & Tonic, so he always orders water.

Lowering water's weight is not enough. The result would still depend on what else is on the menu, and Theo would still order water every time on Day 1 (section 3).

## 2. Rules

The rules apply to guess ordering only. `legacy/` does not change.

**GO-01 Alcohol-free is a fixed, small chance.** [C-1223-GO; the 5% is C-1223-GO2]
When a guest is seated, the engine first decides whether the guest wants an alcohol-free drink, with chance `alcoholFreeOrderChance` = 0.05. The chance does not depend on the guest's taste, the day or the number of drinks on the menu. "Alcohol-free" means `alcoholFree` in `menu.json`; today that is only Sparkling Water. If more are added later, they share the 5%.
- Accepted: Day 1 and Day 7, full menu → 5% water for each of Nico, Theo and Ava.
- Refused: a chance that rises because the menu was narrowed, or because the guest "prefers" water.

**GO-02 Otherwise, taste chooses among the alcoholic drinks.** [DDS 1, DESIGN]
The existing weights stay: preferred 3, compatible 1, disliked 0. Only alcoholic drinks on tonight's menu take part.
- Accepted: Ava, Day 2 → Daiquiri 71.25%, Gin & Tonic 23.75%, water 5%.
- Refused: Theo ordering a Gin & Tonic on Day 2, when a Daiquiri is on the menu.

**GO-03 If the guest dislikes every alcoholic drink on the menu, they still order one.** [C-1223-GO "most guests", DESIGN, decision 2]
All those drinks then get an equal chance. Water keeps its 5%. This happens to Theo on Day 1, on the "Starter drinks" menu, and on "Negroni + Water".
- Accepted: Theo, Day 1 → Gin & Tonic 95%, water 5%.
- Refused: falling back to the first drink on the menu, which is water.

**GO-04 The hard restriction always wins.** [DDS 1, DDS 2]
A guest with `alcoholFree: true` always gets an alcohol-free drink, whatever the chance is. A menu with no alcoholic drink, such as the practice shift, always gives an alcohol-free one. No restricted guest is in rotation now; the rule protects later use.
- Accepted: Cleo, any menu → Sparkling Water 100%.
- Refused: Cleo ordering a Gin & Tonic, even with the chance set to 0 or through GO-03.

**GO-05 Getting exactly what you asked for is never "disliked".** [DESIGN, needed by GO-03]
Today a served drink that the guest dislikes gives the feedback `disliked` and trust −1. Under GO-03, Theo would lose trust because the player served his order correctly. For an **exact** delivery, disliked therefore counts as compatible: feedback `neutral`, trust unchanged. Price, tip and familiarity are as usual.
- Accepted: Theo wants a Gin & Tonic and gets one → `neutral`, trust 1 → 1, normal tip.
- Refused: the same relief for a **close** delivery. Theo wants a Daiquiri and accepts a Gin & Tonic → `disliked`, trust −1, as today.

**GO-06 How often is separate from how much they like it.** [DESIGN]
No profile and no `affinity()` value changes. A guest who does get Sparkling Water still likes it.
- Accepted: Nico orders and gets water → `liked`, trust +1.
- Refused: making water rare by editing 21 profiles, which would also change trust, reactions and the earlier modes.

**GO-07 Replay stays deterministic.** [DDS 1]
The choice uses exactly one draw from the existing seeded stream (`random_value()`). Today's rotation also uses one draw here, so the stream does not shift. The clue stream is separate and still is.
- Accepted: the same build, seed and inputs → the same orders.
- Refused: expecting an old seed to give the same **drinks** as before. The draws are the same but their meaning changes, so old and new sessions must not be compared as equals. The export already includes the ordering rules, so the new value is recorded.

**GO-08 The hidden target stays hidden.** [DDS 1, LD-13]
The UI, ticket, Diary and Agent teammate may know the general 5% rule. They never read whether this guest rolled it.
- Accepted: an alcohol-free order still opens with "No alcohol for me tonight."
- Refused: any hint, label or purchase suggestion that changes with the hidden target.

## 3. Numbers

**Calculated from the rules and the current data. Not playtested.** Each figure is the average share of Sparkling Water over Nico, Theo and Ava, one order each per day.

Formulas, with `T` = sum of the 3/1/0 weights of the alcoholic drinks on the menu:

- Weight options: P(water) = w / (w + T), or 100% when T is 0. Today w = 3.
- Recommended: P(water) = c; P(drink) = (1 − c) × weight / T, or (1 − c) / (number of alcoholic drinks) when T is 0.

**Full menu**

| Option | D1 | D2 | D3 | D4 | D5 | D6 | D7 | Per week (of 21) | Theo on D1 |
|---|---|---|---|---|---|---|---|---|---|
| Today, w = 3 | 75.0% | 42.1% | 36.8% | 33.1% | 29.6% | 23.4% | 18.9% | 7.77 | 100% |
| Weight w = 1 | 58.3% | 19.8% | 16.4% | 14.5% | 12.5% | 9.3% | 7.2% | 4.14 | 100% |
| Weight w = 0.5 | 49.2% | 11.0% | 9.0% | 7.9% | 6.7% | 4.9% | 3.8% | 2.77 | 100% |
| Chance 3% | 3% | 3% | 3% | 3% | 3% | 3% | 3% | 0.63 | 3% |
| **Chance 5%** | 5% | 5% | 5% | 5% | 5% | 5% | 5% | **1.05** | 5% |
| Chance 10% | 10% | 10% | 10% | 10% | 10% | 10% | 10% | 2.10 | 10% |
| 5%, but water when GO-03 applies (decision 2 B) | 36.7% | 5% | 5% | 5% | 5% | 5% | 5% | 2.00 | 100% |

**"Starter drinks" menu, Sparkling Water + Gin & Tonic, on every day**

| Option | Each day | Per week |
|---|---|---|
| Today | 75.0% | 15.75 |
| Weight 1 / 0.5 | 58.3% / 49.2% | 12.25 / 10.33 |
| Chance 3% / **5%** / 10% | 3% / **5%** / 10% | 0.63 / **1.05** / 2.10 |
| Decision 2 B | 36.7% | 7.70 |

**"Newest drink + Water" menu** (Day 1 has only the starter menu)

| Option | D1 | D2 | D3 | D4 | D5 | D6 | D7 | Per week |
|---|---|---|---|---|---|---|---|---|
| Today | 75.0% | 50.0% | 75.0% | 75.0% | 75.0% | 58.3% | 50.0% | 13.75 |
| Weight 1 | 58.3% | 25.0% | 50.0% | 58.3% | 50.0% | 33.3% | 25.0% | 9.00 |
| Weight 0.5 | 49.2% | 14.3% | 33.3% | 49.2% | 33.3% | 20.6% | 14.3% | 6.43 |
| Chance 3% / **5%** / 10% | the same on every day | | | | | | | 0.63 / **1.05** / 2.10 |
| Decision 2 B | 36.7% | 5% | 5% | 36.7% | 5% | 5% | 5% | 2.95 |

**How a week looks**

| Chance | No water all week | Exactly one | Two or more |
|---|---|---|---|
| 3% | 52.7% | 34.3% | 13.0% |
| **5%** | **34.1%** | **37.6%** | **28.3%** |
| 10% | 10.9% | 25.5% | 63.5% |

**Another method: exactly one water per week**, on a seeded slot. It gives 4.76% per order and always 1.00 per week, on any menu. It needs extra saved state, and once the water guest has come, players know there will be no other. Design does not recommend it.

## 4. Side effects

- **Day 1 becomes almost all Gin & Tonic.** All three guests want it in 86% of weeks. Players can prepare it before greeting anyone. Day 1 then teaches making and serving, not guessing. Guessing on Day 1 is already light: an alcohol-free order always opens with "No alcohol", so one line settles it.
- **Daiquiri becomes the most common drink.** Over a full-menu week it goes from about 5.5 to 8.1 of 21 orders, because all three guests like light drinks. Gin & Tonic goes from 2.8 to 5.6. Theo orders a Daiquiri 95% of the time on Day 2 (decision 5).
- **A narrowed menu becomes an easy strategy.** With two drinks on the menu, blindly making the alcoholic one is right 95% of the time. Today the best blind guess is right 50–75% of the time (decision 4).
- **More income.** If every order is served exactly, with no tips and no waste, a full-menu week goes from $245 sales and $66 ingredients to $315 and $86: about **+$50**. Water earns $4 a glass, other drinks $9–12. The success target is only $30 profit, so the week gets easier in money. Prices are not changed here.
- **More work per order.** Water needs one ingredient and no lift. Its replacements need a lift or eight shakes. This partly offsets the easier money; how it feels must be playtested.
- **Planning.** Starting cash of $100 is enough: three portions of everything for Day 1 cost $12. One Soda Water costs $1 and covers a rare water guest. A player who buys none will sometimes lose that guest. Mojito also uses soda.
- **The "No alcohol" clue** still means exactly one drink. It becomes a small surprise instead of the usual opening.
- **Theo's Diary note** says "I tend to avoid bitter flavors." If the player offers only Negroni and water, he will usually order a Negroni. This contradiction happens only on that menu.
- **Beginner tutorial: no change.** The practice menu contains only Sparkling Water, so GO-04 always gives it.

## 5. Tech changes (implemented December 23, 2026)

Only two files under `godot/` change, plus tests.

**`godot/data/rules/ordering.json`**: add `"alcoholFreeOrderChance": 0.05`.

**`godot/scripts/game.gd`**

- `rules`: add the default `"alcoholFreeOrderChance":0.05`. The loader reads only keys listed there.
- `pick_target(id)`: replace the body.
  1. Split `menu` into alcohol-free and alcoholic drinks. Leave out any drink that is not `allowed()` or whose affinity is `restricted`.
  2. `chance` = the rule value, clamped to 0–1. It is 1 if no alcoholic drink remains, and 0 if no alcohol-free drink remains.
  3. `roll = random_value()`, once. If `roll < chance`, use the alcohol-free group and rescale `roll / chance`; otherwise use the alcoholic group and rescale `(roll − chance) / (1 − chance)`.
  4. Choose inside the group by weights 3/1/0. If they are all 0, use weight 1 for each.
- New helper `order_taste(o)`: `affinity(o.customerId, o.drink)`, except that `disliked` becomes `compatible` when `o.matchQuality` is `exact`. Use it in `record_encounter()` and `deliver_guess()` in place of their `affinity()` calls. Earlier modes have no `matchQuality`, so they do not change.

No change to `affinity()`, the profiles, `menu.json`, `agent.gd`, the UI or `legacy/`.

**[DDS] section 1, amended.** Superseded:

- the whole bullet "Weights from `game.affinity()`: preferred 3, compatible 1, disliked 0, restricted 0. If every weight is 0, use the first allowed drink." → GO-01 to GO-04.

The other bullets stay: seeded draw from tonight's menu, stock not considered, and hidden information. In the section 6 table, "trust by taste (existing)" on the **Exact** row gains the GO-05 exception.

## 6. Tests

**Existing tests.** Design tried the section 5 change in a throwaway copy outside the repository, to find what breaks. This table is from before the implementation, not a QA result.

| Suite | Unchanged copy | Copy with the change |
|---|---|---|
| `run_tests.gd` | 897 checks, 0 failures | 897 checks, **1 failure** |
| `ui_smoke.gd` | 325, 0 failures | 325, 0 failures |
| `pressure_review.gd` | 21, 0 failures | 21, 0 failures |
| The three `legacy/` suites | 597 + 276 + 21, 0 failures | 597 + 276 + 21, 0 failures |

- The failure is in `guess_dialogue.gd`, `test_scripted_and_no_key_weeks()`: it expects the seed 1 week to end with $181. The copy ended with **$253**, still 21 payments. The implementation run gave the same $253, and the test now expects it.
- Agent-only weeks for seeds 1–6 ended with $170–207 before and $240–253 after, with 5–8 and 0–1 water orders. These are simulated, not played by people.
- The earlier modes do not use `pick_target()`, so their results are the same.

**New tests**

1. GO-01, GO-02: with fixed seeds and many draws, the shares match section 3 within a set tolerance, for the full menu on Days 1–7 and both narrowed menus. Distinguishing case: Day 1 Theo is about 5% water, not 100%.
2. GO-01: with the chance at 0, no unrestricted guest orders water when an alcoholic drink is on the menu; at 1, everyone does.
3. GO-03: Theo on [water, gin] and [water, negroni]. On the full Day 2 menu he never orders Gin & Tonic.
4. GO-04: every `alcoholFree` profile, on every menu, never gets an alcoholic target, also with the chance at 0. The practice shift always gives water.
5. GO-05: exact disliked → `neutral`, trust unchanged. Close disliked → `disliked`, trust −1.
6. GO-06: exact water → `liked`, trust +1.
7. GO-07: the same seed gives the same 21 targets twice, and each choice moves `random_state` by exactly one draw.
8. Rejected action: a menu without water is still refused with `invalid_menu`; menu, revision and random state do not change.
9. GO-08: the existing hidden-target checks still pass.

## 7. Decisions for the creator

**Decision 1. How rare is "very rarely"?**

| Option | Cost |
|---|---|
| A. 3%, about 0.6 a week | Half of all weeks have no water guest, so the "No alcohol" clue is often never seen. |
| **B. 5%, about 1 a week (recommended)** | 28% of weeks still have two or more. |
| C. 10%, about 2 a week | Safer for variety, but probably more than "very rarely". |

Reason for B: it cuts water by about 87% and still keeps it as an occasional surprise. It is one number in a data file, so it is easy to change after a playtest.

**Decision 2. What does a guest order when they dislike every alcoholic drink on the menu?**

| Option | Cost |
|---|---|
| **A. One of those drinks anyway (GO-03, GO-05, recommended)** | Theo sometimes orders something his profile dislikes. Needs the small GO-05 exception. |
| B. Water | True to his taste, but Theo orders water every Day 1. The week rises to 2.00, and to 7.70 on the starter menu. |
| C. Change Theo's profile so Gin & Tonic is compatible | Also changes the earlier modes, adds Gin & Tonic to his orders all week, and does not solve "Negroni + Water". |

**Decision 3. Is a Day 1 of almost only Gin & Tonic acceptable?**

| Option | Cost |
|---|---|
| **A. Yes, Day 1 is for learning (recommended)** | Almost no guessing on Day 1. |
| B. A higher chance on Day 1 only, for example 20% | Adds a special case. Day 1 averages 0.6 water orders, and the week 1.5. |
| C. Unlock Daiquiri on Day 1 | Real guessing from the start, but new players must learn the shaker at once. Unlock days, recipe cards and tests change. |

**Decision 4. Should narrowed menus stay as they are?**

| Option | Cost |
|---|---|
| **A. Yes, and watch them in playtests (recommended)** | A two-drink menu makes guessing trivial. |
| B. From Day 2, require at least two alcoholic drinks | Closes the easy strategy, but changes the menu command, both presets, the POS and their tests. |

**Decision 5. Is it fine that Daiquiri becomes the favourite?**

| Option | Cost |
|---|---|
| **A. Yes for now, and watch it (recommended)** | About 8 of 21 orders are Daiquiris, mostly on Days 2–5. |
| B. Lower the preferred weight from 3 to 2 | Only down to about 7.2, and guests' tastes become less distinct. |
| C. Bring more guests into rotation, or give the three regulars more different tastes | The strongest fix for variety, but it is new content with its own review. |

## 8. Left out on purpose

- Changing prices, rent, the success target or starting stock.
- New guests, new drinks or new unlock days.
- Moods, streaks or memory that change what a guest wants.
- Removing Sparkling Water from the menu, or no longer requiring it there.
