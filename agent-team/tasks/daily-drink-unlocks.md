# Daily drink unlocks and recipe cards

Rule source: creator request for seven days of progressively harder drinks and one or two illustrated tutorials before opening each day. This task updates the deferred progression described at the top of INITIAL-GDD.md and uses the native preparation stages in its P05 update.

| Day | New drinks | Preparation focus |
|---|---|---|
| 1 | Sparkling Water, Gin & Tonic | One mixer, then spirit plus mixer |
| 2 | Daiquiri | Three measured ingredients and the shake recipe family |
| 3 | Margarita | Reuse lime and shaking, then finish with rim salt |
| 4 | Negroni | Three equal game portions, stirring and an orange garnish |
| 5 | Espresso Martini | Four measured ingredients and coffee beans to finish |
| 6 | Old Fashioned | Four measured ingredients and two garnishes |
| 7 | Mojito | Five measured ingredients, then separate mint and lime finishes |

- Scope: native Personality Pilot, the default game mode. Standard keeps the frozen Web reference rules. Short sessions use the opening days of the same progression.
- Each day opens on shared recipe cards for that day's new drinks. Cards read game portions and preparation stages from the runtime catalog. The shift cannot start until the last card is acknowledged and both players confirm purchasing. The fully automated teammate mode advances cards without human input.
- A new day starts with all unlocked drinks on the menu. Planning and POS can narrow it to the starter pair or today's new drink plus water. Future recipes are rejected by both commands and never appear in the ordering pool. Current orders keep their recipes when POS changes the menu.
- Write scope: native menu data, game/scene/teammate code, affected existing native checks and probe setup, GDD/configuration update notes, native README and this task. Run the native suite and request independent review.
