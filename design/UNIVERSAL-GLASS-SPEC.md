# Spec: One kind of glass (UG, v2)

Status: **Rules decided by the creator on December 22, 2026 (section 2) and implemented in the working tree.** Points marked [DESIGN] fill gaps that the creator's words leave open; the creator may still change them.

**Amended December 22, 2026 by [LIFT-MIX-SPEC.md](LIFT-MIX-SPEC.md) (creator decisions):** a built mix of two or more main ingredients needs one lift before it is named or served (UG-02, UG-07, UG-08, UG-16).

## 0. The rule in short

In Pilot guess ordering there is one kind of glass. A player can take one at any time and add ice, tap water or any ingredient in stock, in any order. It is a finished drink only once it has ice. At a seat, E takes the order first; only a guest who has ordered can be given water or a drink. Any glass can go to any guest who has ordered, and a wrong one costs that guest's tip. The bar cannot close until the players have emptied every leftover glass.

## 1. Sources and what the code did before

- **[C-1222-UG]** Creator request, December 22, 2026 (translated from Chinese): "I described that bug wrongly just now. Before an order is taken, the glass a player picks up is always shown as one that can only take water. Change the glass logic so that whenever a player gets a glass, any material can be added to it, for example water or ice. But at the same time, giving the guest water and taking the order are the same key. Have the Design agent design this rule first."
- **[DDS]** [DRINK-DISCOVERY-SPEC.md](DRINK-DISCOVERY-SPEC.md). **[RB]** is its section 6a. **[CP]** [HELD-CUP-PANEL-SPEC.md](HELD-CUP-PANEL-SPEC.md). **[L]** [INGREDIENT-LAYOUT-SPEC.md](INGREDIENT-LAYOUT-SPEC.md). **[UI]** [SERVICE-LABELS-SPEC.md](SERVICE-LABELS-SPEC.md). **[LD]** [LLM-DIALOGUE-SPEC.md](LLM-DIALOGUE-SPEC.md).
- **[C-1222-D1] to [C-1222-D5]** The creator's five decisions, December 22, 2026 (section 2).
- **[DESIGN]** A detail needed to complete the rules. The creator has not asked for it in words.

The facts below describe the code **before** this change, read on December 22, 2026. Line numbers are for `godot/scripts/game.gd` unless another file is named.

| # | Verified fact | Where |
|---|---|---|
| F1 | E at Glasses with no order waiting gives a `courtesy` glass with no order. **R at Glasses gives a courtesy glass even when an order is waiting.** | 742–745 |
| F2 | E at Glasses with orders waiting ties the glass to the first waiting order in the queue. | 657, 762, 1430–1436 |
| F3 | Ice and every ingredient refuse a courtesy glass (`fill_at_water_tap`). Only the Water tap accepts it. | 734–740, 772 |
| F4 | The tap accepts only an empty, un-iced glass. On an order glass it removes the order and makes the glass courtesy water. | 735–739 |
| F5 | E at a seat with any courtesy glass tries to serve water, so an unordered guest cannot be greeted. **The same block exists with an order glass** (`wrong_customer`), the shaker and a dirty cup. | 740, 1460, 699–702, 727–728 |
| F6 | The dialogue card still offers "[E] Greet" in those cases, so the screen promises something the engine refuses. | `main.gd` 1193–1200, 1267–1273 |
| F7 | Water needs a seated guest, 50% patience or less, and no earlier water on this visit. It adds 20 s. The guest does not need to have ordered. The cup later becomes a dirty cup. | 774–783, 403 |
| F8 | Patience is 1 − (waited ÷ budget)². With the 110 s budget, 50% is reached after about 78 s, with about 32 s left. | 420–422 |
| F9 | An iced glass with nothing else in it can be delivered. It is judged wrong and costs the tip. | 1494–1509, 1420 |
| F10 | When a guest leaves, the glass tied to that order disappears, even from a player's hand. | 467–468 |
| F11 | A courtesy glass is not removed at day end. It stays in the hand or on the workbench the next day. | 226–237, 478–510 |
| F12 | After "Got it", a guest's clues are shown only in the hint line of a glass tied to that order. **There is no separate order ticket on screen**, although [DDS] section 4 describes one. | `main.gd` 1198–1199, 1264–1297, 1326 |
| F13 | Tap water is free. Plain Water at the prep table is a bought ingredient ($1), used only in the Old Fashioned. Sparkling Water is one Soda Water. | 738; `menu.json` |
| F14 | An order glass can be served only to its own order's guest. Only a handed-back glass can go to someone else. | 1439, 1460 |

## 2. The creator's decisions

Translated from Chinese, December 22, 2026:

| Id | Decision |
|---|---|
| C-1222-D1 | "There is only one kind of glass: it can be taken at any time, before or after an order. Ice, tap water and any material in stock can be added, in any order. Only with ice does it count as a finished drink." |
| C-1222-D2 | "Pressing E while holding water takes the order first; water cannot be given before the guest orders. The order can be taken while holding water." |
| C-1222-D3 | "When the guest accepts, any glass can be given to any guest who has ordered. Giving the wrong one costs the tip." |
| C-1222-D4 | "Tap water is just Tap water, free; the Old Fashioned does not need bought water." |
| C-1222-D5 | "Drinks can be made before an order and used that day. At closing they must be cleared, or the shop cannot close. What was used counts as waste." |

Correction, December 22, 2026, after the creator played it:

| Id | Decision |
|---|---|
| C-1222-D6 | "I just tried it: with dirty cups left over the shop can still be closed. Check this bug." Dirty cups must therefore be washed before closing. |

## 3. Rules

All rules apply to **Pilot guess ordering only** (UG-20). "Contents" means everything in the glass except ice. "Has ordered" means the order was taken with "Got it" and is not paid.

### Making

**UG-01 One kind of glass.** [C-1222-D1, D3] E or R at Glasses with empty hands always gives the same empty glass, tied to no order. There is no "spare" or "water" glass type. The practice shift still asks for the order first.
- Accepted: before any order, P1 takes a glass. After an order is taken, P2 takes one. The two behave the same.
- Refused: E at Glasses while holding anything → `hands_full` (shaker and dirty cup keep their own misses); no glass is created.

**UG-02 Anything, in any order.** [C-1222-D1] A clean glass that was not handed back accepts ice once, any prep item or cabinet bottle that is in stock, tap water, and a shaken pour. **Ice no longer has to come first.**
- Each press still adds one portion. Out-of-stock is still refused. No ingredient is refused as "wrong".
- A drink is still recognised only when it is iced ([DDS] 5). Adding ice last must therefore check the contents again.
- Accepted: before any order, gin, tonic, then ice → "Gin & Tonic" appears when the ice goes in; gin and tonic stock each fall by 1.
- Refused: a second ice → `already_iced`; an ingredient with stock 0 → `out_of_stock_<id>`, glass unchanged.

**UG-03 Tap water is free.** [C-1222-D1, D4] E or R at Water adds one portion of tap water to any glass that UG-02 allows, iced or not. "Plain water" in a recipe is this tap water: it is never bought, never runs out and costs nothing. Planning does not list it, and a purchase is refused with `tap_water_is_free`. The jug on the prep table stays where it is and gives the same free water [DESIGN]. Tap water is not Soda Water and never makes a Sparkling Water.
- Accepted: an iced glass with whiskey, sugar cube, bitters, orange and cherry, plus one tap press → an Old Fashioned with no water bought.
- Refused: a handed-back glass → `pour_it_out_at_the_sink`; the shaker at the Water tap → its existing miss (the jug works for it).

**UG-04 What counts as a water glass.** [DESIGN] A glass whose contents are **only tap water**, one or more portions, with or without ice, is a water glass. Any other ingredient makes it a mix. Going back requires a new glass.
- Accepted: water then ice, and ice then water, are both water glasses.
- Refused: water plus lime is not water; an ice-only glass is not water.

**UG-05 The guest who accepts it.** [C-1222-D3] A glass has no order while it is held, benched or filled. It gets the guest's order and customer only when that guest accepts it.
- Any glass may go to any guest who has ordered. With two waiting orders, no guest has priority. Either player may serve.
- A guest who has ordered stays "waiting for a drink" until paid. Taking a glass no longer changes the order.
- If a guest leaves, no glass disappears (this replaces F10).
- If both players serve the same guest in one frame, the first resolved delivery counts. The other is refused (`customer_unavailable` once the first is paid, otherwise `step_already_completed`), and that glass is unchanged.
- Accepted: a Daiquiri started before the order goes to the second guest who ordered; it is judged normally, and the sale is posted once under that guest's order.
- Refused: serving a guest who has not ordered. E greets instead, with no sale and no judgement.

### At a seat

**UG-06 What E does.** [C-1222-D2] The first line that applies decides:

1. **The guest has not ordered:** E greets, then takes the order ("Got it"), whatever you hold. Water is never given here, however low the patience is. The existing refusals and the 10 s interruption cost ([LD] LD-06) stay.
2. **The guest has ordered:** E gives a water glass (UG-09), or serves any other glass (UG-08, UG-10).
3. **The guest is drinking, or the seat is dirty or empty:** see the table.

Exact result of E, by guest state and held item:

| Held | Walking in | Not greeted | Your conversation (clue pending or shown) | Partner's conversation | Has ordered | Drinking | Dirty cup on the seat |
|---|---|---|---|---|---|---|---|
| Nothing | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | `no_dirty_cup` | `no_dirty_cup` | Collect the cup |
| Empty glass | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | `nothing_in_the_glass` | `customer_unavailable` | `hands_full` |
| Ice only | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | `nothing_in_the_glass` | `customer_unavailable` | `hands_full` |
| Water glass, guest would accept | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | **Give water** | `customer_unavailable` | `hands_full` |
| Water glass, guest would not accept | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | `patience_not_low` or `water_already_served` | `customer_unavailable` | `hands_full` |
| Unfinished or unknown mix | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | No ice: `add_ice_first`. Iced: judged wrong, handed back | `customer_unavailable` | `hands_full` |
| Recognised drink | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | Judged: exact, close or wrong | `customer_unavailable` | `hands_full` |
| Handed-back glass | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | Refused it before: `already_handed_back_here`. Otherwise judged | `customer_unavailable` | `hands_full` |
| Shaker | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | Existing shaker result | Existing shaker result | Existing shaker result |
| Dirty cup | `customer_walking` | Greet | Got it | `conversation_owned_by_partner` | `wash_at_sink` | `wash_at_sink` | `wash_at_sink` |

- "Ordered with no glass" and "ordered with their own glass" are the same state.
- An empty or clean seat: nothing held → `no_dirty_cup`; a glass → `serve_at_the_guests_seat`; shaker and dirty cup as in the last three columns.
- Greeting with a shaker or dirty cup goes slightly beyond the request. It is included so that one sentence covers every case: "a guest who has not ordered can always be greeted" [DESIGN].
- A seat in reach keeps its priority over the workbench for greeting and serving.
- Accepted: with an iced gin glass in hand, E greets, E takes the order; the glass and its contents are unchanged, still in hand.
- Refused: with that glass, E never serves a guest who has not ordered. A second player's E during the conversation → `conversation_owned_by_partner`.

**UG-07 What R does at a seat.** [DDS 3, DESIGN] R talks whatever is held. It never adds to the glass at a seat.

| Guest state | R |
|---|---|
| Walking in | `customer_walking` |
| Not greeted | `press_E_to_greet` |
| Your conversation, clue shown | Ask for another clue, with the existing cost and limits |
| Your conversation, clue pending | `guest_is_speaking` |
| Partner's conversation | `conversation_owned_by_partner` |
| Ordered, drinking, dirty or empty seat | Holding a glass: `stand_next_to_an_ingredient`. Nothing held, shaker or dirty cup: as today |

- Q shakes a held shaker anywhere. With a glass it does the one lift that a built mix needs ([LIFT-MIX-SPEC.md](LIFT-MIX-SPEC.md), December 22, 2026).
- Accepted: holding a water glass in your own conversation, R asks for a clue and costs 10 s; the water stays.
- Refused: R at a guest never gives water and never serves.

**UG-08 What can be judged.** [C-1222-D1, DDS 6, DESIGN] Only an iced glass with contents other than plain water is judged, by the unchanged exact/close/wrong rules. An empty or ice-only glass is refused with **no rejection and no tip loss** (this replaces F9). A mix without ice gets `add_ice_first`, also with no penalty.
- Accepted: an iced glass with only gin, served to a guest who ordered, is wrong and handed back, as today.
- Refused: an ice-only glass → `nothing_in_the_glass`; rejections stay 0.

**UG-09 Giving water.** [C-1222-D2, F7] Only a guest who has ordered can be given water. The bonus is unchanged: patience above 0% and at or below 50%, once per visit, +20 s. Water never completes an order, changes no money, and is **never judged as a drink**. The cup becomes a dirty cup, as today, and must be washed.
- Accepted: a guest who has ordered at 45%; P1 holds iced water → E gives it, +20 s.
- Refused: a guest who has not ordered at 45% → greeted instead. After ordering, at 80% → `patience_not_low`; the glass stays, rejections stay 0. A second water → `water_already_served`.

**UG-10 Handed-back glasses.** [RB, C-1222-D3] A wrong glass is marked handed back. Nothing can be added and it cannot be poured into. It may be offered to any **other** guest who has ordered, and it is judged like a fresh glass. A new wrong result adds that guest to the refusers. Acceptance clears the mark.
- The first guest is still waiting for a drink, so players may make a new glass at once. Pouring out the old one first is no longer required.
- RB-04 (`guest_has_a_glass`) has no case left, because no guest owns a glass.
- This is the one exception to "any material can be added". It keeps the creator's December 16 decision.
- Accepted: guest A hands back a Daiquiri; guest B ordered one → exact, B pays and may tip.
- Refused: back to A → `already_handed_back_here`; adding lime → `pour_it_out_at_the_sink`.

### Shaker, workbench, stock

**UG-11 Pouring the shaker.** [DDS 5, C-1222-D1] E on a workbench glass pours a shaken shaker into it, with or without an order, ice or earlier contents. The contents move into the glass and it is marked shaken. The one shaker, 8 shakes and "nothing added after shaking" stay.
- Accepted: with no orders, a shaken rum, lime and sugar mix is poured into an un-iced glass; adding ice then names it "Daiquiri".
- Refused: an unshaken shaker → `shake_first_with_Q`; a handed-back or dirty glass → `slot_occupied`; both items unchanged.

**UG-12 Workbench and partners.** [DDS 5, C-1222-D3] Any glass can be put on a free slot and taken by either player with its contents. There is still no direct pass in Pilot. The hand-off count keeps today's test: a pickup by someone other than the player who took the glass at Glasses counts once per pickup.
- Several loose glasses are allowed. With five slots, one used by the shaker, at most four can wait on the workbench, plus one in each hand.
- Accepted: P1 benches gin over ice; P2 takes it, adds tonic and serves it.
- Refused: an occupied slot → `slot_occupied`; if both reach for one glass in the same frame, one gets it.

**UG-13 Sink, waste and stock.** [DDS 5–6, C-1222-D4, D5] E at the Sink pours out any clean glass and removes it.
- Stock falls when an ingredient is added, never later.
- **On acceptance**, bought portions move to that order's `consumed` record once.
- **On pouring out**, bought portions are recorded once as a discard with no order.
- **Tap water** is never counted as stock use or waste.
- A guest leaving creates no waste by itself. The glass can still be used.
- Accepted: gin plus one tap portion poured out → waste is 1 gin only.
- Refused: a glass counted as both sold and wasted; waste recorded for an empty, ice-only or tap-only glass; a sale posted twice.

**UG-14 Closing.** [C-1222-D5, D6] Drinks made before an order can be used the same day. The bar cannot close while a player holds a clean glass, a clean glass stands on the workbench, the shaker has contents, or any dirty cup is unwashed (on a seat, in a hand or on the workbench). The players empty or wash them at the Sink, and the bought contents count as that day's waste.
- An empty glass must be put away too, so "every glass" is one simple rule [DESIGN]. The shaker is included because its contents are also a drink made in advance [DESIGN]. No dirty cup or dirty seat is carried into the next day; that older rule stays in Standard and recommend only.
- Normal closing: after the last guest has gone, service stays open, past 150 s if needed, until everything is cleared; then the day settles at once. No guest arrives and nothing else is charged while it waits. A notice at the top asks the players to empty or wash the glasses.
- **End Shift** at the POS is refused with `clear_glasses_first`. While a guest is drinking or has a glass of water it is refused with `guests_still_have_glasses`, because that glass will need washing [DESIGN]. No guest is sent away.
- Accepted: an unsold Gin & Tonic on slot 2 at closing; a player pours it out → 1 gin and 1 tonic of waste, and the day settles.
- Refused: a settlement, or End Shift, with that glass still on slot 2, or with a dirty cup on a seat, in a hand or on the workbench; a glass carried into the next day.

### What players see

**UG-15 The guest card says what E will do.** [C-1222-D2, F6] Beside a guest nobody is talking to, the card's button always reads "[E] Greet", and E always greets. An open conversation keeps "Got it" and the ask button.
- Accepted: water in hand at an ungreeted guest at 45% → "Greet", and E greets.
- Refused: a card that offers "Greet" when E would be refused for the held item.

**UG-16 Panel and hint wording.** [CP, UI, F12] The words "Spare glass" and "Water for a waiting guest" are no longer used in guess ordering.

| Held glass | Panel header after "P1" | Picture | Hint, first part |
|---|---|---|---|
| Empty | none | empty body, empty ice band | "Empty glass: add ice or ingredients (R), or tap water at Water (E)" |
| Ice only | none | empty body, filled ice band | "Iced glass: add ingredients (R), or pour from the shaker" |
| Water glass | "Water" | body filled as water; ice band shows whether it is iced | "Tap water: calms a guest who has ordered, once, at 50% patience or less. Or keep mixing (R)" |
| Mix or drink without ice | none | normal layers, empty ice band | contents + "add ice before serving" |
| Iced mix | existing | existing | contents |
| Recognised drink | existing | existing | contents + "= Daiquiri (serve with E)" |
| Handed back | " back" (UI-03) | existing red outline | "Handed back: serve another guest (E), or pour it out at the Sink" |

- **Clues:** the hint also lists every guest who has ordered, in the order taken: "Bar 1 [sour] [medium]  ·  Table 2 [no alcohol]". With empty hands it says to take a glass; at a prep spot with empty hands L-22 keeps its hint. At a seat, only that guest is listed. This replaces the clues of the one tied order. It uses seat names, not guest names or numbers (UI-02).
- If a line does not fit, the first part is shortened before any clue is dropped, because the panel already shows the contents.
- The word "serve" states the action. It never says that the drink is right.
- Accepted: with two guests waiting, both clue lists show, whichever glass is held.
- Refused: a hint that picks one guest for the glass; any mark that a glass fits an order.

**UG-17 Tutorial.** [DESIGN] The order of lessons stays: greet, take the order, take a glass, ice, soda, serve. The lesson follows the glass in a player's hand (P1 first), otherwise one on the workbench, otherwise "Get a glass". If the glass is handed back or has anything other than one Soda Water, the lesson is "Empty the glass", and for water it keeps "Sparkling Water uses Soda Water". Soda before ice is accepted; the lesson then asks for ice.
- Accepted: soda first, then ice → "Serve the drink".
- Refused: tap water served to the practice guest → `patience_not_low`; the lesson sends the player to the Sink; the tutorial is not complete.

### Agent, information, scope

**UG-18 Agent teammate.** [DDS 7, LD-12, DESIGN] The Agent uses the same inputs and rules, with this policy:
- When the last guest has gone, it empties what is left on the workbench, whoever left it, so the bar can close (UG-14).
- It takes a glass only for an order already taken. It never makes drinks in advance and does not start giving water by itself.
- It remembers which of its own glasses is for which order. During service it never takes, adds to or pours into a glass that a human took. (Today it may finish a partner's benched glass.)
- It works on an order that a **human** partner took only while that partner has no unserved glass and does not hold the shaker. Two Agents share their glasses.
- If its guest leaves or is served, it reuses the glass for another taken order whose plan the contents can still become. Otherwise it pours the glass out.
- It keeps "ice first", pours out its handed-back glasses (RB-06) and finishes its held drink before starting a conversation.
- Accepted: the human takes an order and starts a glass; the Agent serves another guest and leaves that glass alone.
- Refused: an Agent decision that changes when only `targetDrink` changes; an Agent taking the human's benched glass.

**UG-19 Information.** [DDS 1, LD-13, CP-12] The hidden target stays in the engine until settlement. The glass panel reads only the glass. Hints read only the glass, revealed clues, public patience and seat names. The refusals `nothing_in_the_glass`, `add_ice_first`, `patience_not_low` and `water_already_served` depend on public facts only. No glass information is added to model requests.
- Accepted: two states that differ only in a guest's target give the same panel, hints, card and Agent input.
- Refused: "wrong guest" or "right drink" shown before E is pressed.

**UG-20 Scope.** [DESIGN] The rules apply to Pilot **guess** ordering, the default, and its practice shift. **Standard** stays frozen: its behaviour is checked against the saved web snapshots (`godot/tests/legacy/parity.gd`). **Pilot recommend** also stays as it is: its step-by-step checks and hints depend on the named order, and it is kept to reproduce earlier evidence.

**UG-20a Modes.** [C-1222-D7] Creator, December 22, 2026 (translated from Chinese): "Keep only the guess mode and hide Standard from the settings page. To make it easier to delete the two old modes later, first split the guess mode out on its own and make sure it runs by itself." Settings no longer offers Standard. Both old modes live in `godot/scripts/legacy/` and `godot/tests/legacy/`; their rules are unchanged and they are not deleted.
- Accepted: the same glass-before-order test passes in guess and shows the old behaviour in Standard and recommend.
- Refused: any changed Standard parity snapshot.

## 4. Existing rules this amends

Where they differ, this file wins for guess ordering.

| Existing rule | Change |
|---|---|
| [DDS] section 3, key table | E and R apply whatever is held; the order always comes first (UG-06, UG-07) |
| [DDS] section 4 | The clue list in the hint line serves as the shared ticket (UG-16) |
| [DDS] section 5, "Glass", "Ingredients", "Shaker" | Not tied to an order; ice not first; pour into any clean glass (UG-01 to UG-05, UG-11) |
| [DDS] section 6, "Wrong → redo" | Pouring out is not required before a new glass; empty and ice-only glasses are not judged (UG-08, UG-10) |
| [DDS] RB-01 | At a guest who has not ordered, E greets instead of being refused |
| [DDS] RB-03 | Nothing moves back to a first order; `consumed` is recorded only on acceptance |
| [DDS] RB-04 and choice R2 | No longer needed; `guest_has_a_glass` is not used in guess ordering |
| [DDS] RB-05 | One sale under the receiving order stays; the "redirected from" record names the first guest who refused it |
| [DDS] section 7 | Agent glass memory and order choice (UG-18) |
| [CP] CP-02, CP-06, CP-21 and choice R2-A | In guess, no "Spare glass"; a water glass shows the ice band |
| [CP] CP-07 | The ice band may be empty while the body has contents |
| [CP] CP-15 and CP-16 | Hint text and `agent.gd` do change for this feature |
| [L] L-16 | R on a bottle no longer needs an iced glass or an order in guess |
| [LD] LD-14, unwashed-cups note at settlement | In guess it reads "Every glass is washed", because the day cannot settle otherwise (UG-14) |
| [UI] UI-02 | Unchanged in substance; seat names are now used in the clue list |

RB-02, RB-06, LD-06, LD-12, LD-13, CP-12, L-05 and L-13 to L-22 (except L-16) stay as they are. `add_comes_first()` stays valid: E still has no use at Ice or a prep spot.

## 5. Tests

`godot/tests/run_tests.gd` (`test_universal_glass`, `test_universal_seats`, `test_universal_closing`, `test_universal_agent`) and `godot/tests/legacy/run_legacy_tests.gd` (`test_universal_scope`) hold an accepted and a refused case for UG-01 to UG-14, UG-18 and UG-20. `test_rejected_redirect` was rewritten for UG-10. `godot/tests/ui_smoke.gd` (`check_glass_hints_ui`, `check_beginner_tutorial`) and `held_cup_ui.gd` cover UG-14 to UG-17 and UG-19.

`parity.gd`, the Standard and recommend tests, and the LD-06, LD-12 and LD-13 tests keep their assertions. The scripted guess week's end cash changed from 177 to 181, still with 21 of 21 visits paid.

## 6. Notes and open risks

- **Accidental serving (inferred, not observed):** a player who takes an order with a mix in hand and presses E once more serves that mix. A wrong one costs the tip. Holding E does not repeat, and UG-08 protects empty, ice-only, un-iced and water glasses. Ask playtesters about this before adding a delay.
- **Pre-made drinks (inferred):** Day 1 has only two drinks, so guessing ahead is easiest then. Watch waste and tips in playtests.
- **Calming a guest who has not ordered** is no longer possible (C-1222-D2). A guest left ungreeted for long can only be greeted.
- No human playtest and no live-model run has been made for these rules.
