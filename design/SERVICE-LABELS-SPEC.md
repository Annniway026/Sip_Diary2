# Spec: Service labels, guest names and patience bars (v1)

Status: **v1, decided by the student on December 16, 2026 [C-1216-UI] and implemented in the same session.** It records presentation rules only. No engine rule, deadline, price, tip or model input changes. Not yet reviewed by QA.

This spec revises these earlier rules; each one carries a note that points here:
- [HELD-CUP-PANEL-SPEC.md](HELD-CUP-PANEL-SPEC.md): CP-06, CP-12, CP-13, and the "guest bar" in its placement section;
- [LLM-DIALOGUE-SPEC.md](LLM-DIALOGUE-SPEC.md): LD-14 (the Guest column);
- [INGREDIENT-LAYOUT-SPEC.md](INGREDIENT-LAYOUT-SPEC.md): the L-11 checks that refer to the "#NN" tag and the order bar.

## Sources

- **[C-1216-UI]** Student decisions, December 16, 2026, given in the development chat. Student's words (translated from Chinese):
  1. "Remove the name display of every element, for example Bar 01, Bar 02, Glasses, Ice and so on. Show it only when a player comes within interaction distance."
  2. "Remove the customer numbers on both the game screen and the settlement screen; on the final settlement screen use only the customer's name."
  3. "Put each customer's patience bar above that customer's own head."
  4. Asked how players tell guests apart during service once numbers are gone, the student chose **"Nothing in game"**: no number and no name on the service screen; guests are told apart by where they sit.
  5. Later the same day: "Change Customer #01 in the Diary to the name as well."
- **[CODE]** `godot/scripts/geometry.gd` (`nearby()`, `nearby_seat()`, `nearby_pos()`, reach 42), `godot/scripts/main.gd` (`reach_tags()`, `guest_feedback()`, `guest_point()`), `godot/scripts/lounge.gd` (`fixture_tag()`, `patience()`), `godot/scripts/game.gd` (`guess_summary_row()`, `public_diary()`).

## Rules

### UI-01 Fixture names only within reach [C-1216-UI 1]
Fixture name tags (bar seats, tables, Glasses, Ice, Sink, Water, POS, Ingredients in Standard, and workbench slots 1–5) are not drawn by default. A tag is drawn while a player can use that fixture from where it stands, using the engine's own reach tests:
- the nearest station within reach 42 (`map.nearby(p, map.stations)`), except the workbench and the cabinet;
- the nearest workbench slot within reach 42;
- the seat from `map.nearby_seat(p)`;
- the POS when `map.nearby_pos(p)` is true.

No tags are drawn for a player whose cabinet is open. The cabinet "E open" tag (L-17, L-21) and the prep-spot tags (L-09) keep their own rules. The tag's place and look are unchanged from the earlier always-on tag.

Accepted: P1 at the Glasses stand point sees only "Glasses"; P2 at Bar 1 sees "Bar 1".
Refused: any fixture tag while both players are out of reach; a tag for a fixture outside the player's reach.

### UI-02 No guest numbers on the service screen [C-1216-UI 2, 4]
The service screen shows no guest number and no guest name:
- no tag above the guest's head;
- the dialogue card's chip shows only "P1" or "P2";
- the context bar title is "Guest" while a player is talking to a guest;
- a departed guest's notice is labelled "Guest";
- the shaker hint reads "Shaker for <drink>".

The engine still keeps `customerNumber`, and logs and exports still carry it. Only the screen drops it.

Accepted: the dialogue chip reads "P1"; patience labels and reach tags contain no "#".
Refused: "#01", "Guest 01" or "CUSTOMER #01" on the service screen.
Test coverage: the patience-label and reach-tag checks only; the chip, context title, departed notice and shaker hint were checked by code reading and screenshots, with no dedicated test.

### UI-03 Held-cup panel header [C-1216-UI 2, 4; revises CP-06, CP-13]
- An order glass's header after "P1"/"P2" is empty (it was "#NN"). " shaken" is still added when the glass is shaken.
- A handed-back glass shows " back" in red (it was " back #AA"). When more than one guest handed it back, it shows " back ×N".
- The panel reads no order field at all in guess mode (CP-12 previously allowed only `customerNumber`).

Accepted: a glass just taken → "P1" and an empty ice segment; a glass handed back once → "P1 back" with a red outline, its contents and its label.
Refused: any guest number in the header or the flag.

### UI-04 Patience bar above each guest [C-1216-UI 3]
The guest bar across the top of the room (y 80–106) is removed. Each waiting guest's patience is a 40×16 pill: the seconds left, and a bar coloured teal, amber (≤ 50%) or red (≤ 20%).
- Normally it sits centred above the guest's head, ending at least 35 px above the guest's point (`main.gd` `guest_point()`), so it never covers the sprite.
- While that guest's own dialogue card is open, the card covers the guest, so the pill moves into the card's header row, next to the "P1"/"P2" chip.
- While another player's card covers the guest's head, the pill rests 2 px above that card's top edge, over the guest (clamped to the card's width).

Pills are drawn after the dialogue cards. A pill never overlaps another player's card, a button, or another pill.

Accepted: three table guests each show their own pill above their heads, below the header (screen y ≥ 80).
Refused: a single shared bar of patience markers; a pill hidden under a dialogue card.

### UI-05 Settlement names guests by name [C-1216-UI 2; revises LD-14]
The settlement and week-result summary rows show each guest by display name only ("Nico", "Theo", "Ava"), from the first visit on. They never show "#NN". The name is public in Pilot, where the three guests are fixed regulars; no private history is added.

Accepted: a first-visit guest's row reads "Nico"; a familiar guest's row reads the same.
Refused: "#01" or "#01 Nico".

### UI-06 Diary names guests by name [C-1216-UI 5]
Diary rows show each discovered guest's display name from the first visit on (they were "Customer #NN" until familiarity 2). Unfamiliar guests keep the doll portrait of their first visit; familiar guests keep the generic diary portrait. The diary still excludes trust and drink affinity.

Accepted: a diary row after one visit reads the guest's name.
Refused: "Customer #NN" in any diary row.

## Tests (offline, synthetic input)

- `godot/tests/ui_smoke.gd`: `check_reach_tags()` (UI-01, including the refused case); `check_visible_patience()` (UI-04, the pill's place and no "#" in its label); `check_table_layout()` (UI-04 for table guests).
- `godot/tests/held_cup_ui.gd`: `check_cup_kinds()` CP-06/CP-13 checks (UI-03).
- `godot/tests/guess_dialogue.gd`: `test_summary_rows()` (UI-05, first-visit and familiar).
- `godot/tests/run_tests.gd`: the diary check after "public diary excludes hidden preference and trust" (UI-06).

No human playtest has checked whether players can still tell guests apart by seat alone (UI-02).
