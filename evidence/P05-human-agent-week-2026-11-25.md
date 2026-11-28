# P05 Human/Agent review — November 25, 2026

Source: creator-supplied `p05-human_vs_agent.json`, session `ccb7a93b-e27c-49ad-b2e4-f3dfae3851f5`, build `p05-0.5.0`, schema 7, arrival seed `329713996`.
SHA-256: `4ad80c7b91bf1391c8d944b57c48a61bf132616584792038b5c425b5436646a9`.
P1 keyboard; P2 `local-service-agent-v2`, deterministic local policy, no model calls.
Recorded November 25, 21:53–22:14 America/New_York; JSON timestamps are UTC November 26. The original file remains in the creator's Downloads; this repository contains the review, not an external-playtest consent record.

## Observed results before interpretation

- 4,490 records. Seven settlements; 38 paid orders, two confirmed losses, one departure before confirmation, and one unadmitted scheduled visit. Final cash $173, net profit $73.
- Ledger reconciles: $100 + $350 sales − $207 purchases − $70 rent = $173. Recorded waste is empty: these failures did not consume ingredients.
- P1 performed all 40 receptions and all 40 glass retrievals, 37 ice steps, 29 measurements, and 40 placements on the tray. P2 performed all 40 tray pickups, three ice steps, nine measurements, and all 38 shakes, pours, garnishes, and deliveries.
- Successful action counts are P1 186 / P2 204. Their apparent balance hides fixed sequential work: P2 never initiated reception or glass retrieval.
- P2 generated **1,366 insufficient-stock rejections**. P1 generated 32 rejections, including four insufficient-stock attempts. The Agent's log cycles through waiting, tray pickup, preparation, and delivery, with no proactive reception.
- On order-1, P1 received at frame 2539 / wait 6.0163s; retrieved a glass at 2824 / 10.7661s; added ice at 3028 / 14.166s; placed it on the tray at 4723 / 42.4818s. P2 picked up at 4724 / 42.4985s. It never completed measurement before departure at frame 5770 / wait 60s. Soda was unavailable for this water order.
- Day 1 contains both confirmed losses, the one unconfirmed departure, and the unadmitted visit. Days 2–7 have no recorded losses. The first-day problem should not be generalized to every day.

## Interpretation supported by code inspection

The v2 expanded-loop policy restricts reception and glass retrieval to the internally designated P1 maker. P2 therefore waits even when nearer the relevant station. After a human handoff, its expanded measurement branch retries without checking stock. These are policy defects, rather than evidence that a model misunderstood the player's intentions: no language model participates in this run.

The run supports accounting, partial-drink tray transfer, deadlines, and mixed controller operation. It does not demonstrate proactive partnership, tested customer memory, external-player enjoyment, or an agent-versus-scripted customer comparison. Consent and outside-course eligibility have not been supplied.

## Resulting implementation: `p05-0.6.0`, schema 8

1. **Initiative:** reception and glass retrieval use distance, with a two-second courtesy window for a closer human. Same-frame fresh human interaction takes priority. Agent/Agent ties use player ID. An unselected Agent positions for the following step; holding a drink remains authoritative, so Agents cannot duplicate or steal it. Missing ingredients produce neutral waiting rather than repeated invalid interactions. A mixed-session Agent maker offers a tray handoff to a nearby human; if unclaimed after three seconds, it reclaims the cup and delivers without offering it again.
2. **Pressure:** planned arrivals rise from six to eight per day (+33%). Planning stays 45s, service 120s, overtime at most 30s, patience 60/50/45s, queue capacity 2/3. Full queues still defer arrivals; eight planned visits do not guarantee eight admissions.
3. **Mistakes and sink:** the human can select a recipe at measurement (default Match ticket). A different recipe consumes its actual ingredients and marks the drink red/incorrect. Delivery rejects it. At SINK, the holder discards it, keeps the same confirmed customer and patience deadline, then restarts at the glass rack. Ingredients are not refunded. Each replacement cup has a new ID. Receipts count discarded ingredients once, including if the eventual order expires.
4. **Test duration:** choose 1–7 days before Start; default seven. Short runs end after the selected day's normal settlement, identify themselves as tests, and do not claim the full-week $30 success target. Export records the selection, policy, and arrival profile.

The bar still processes **one active drink** at a time. Queued customers do not create independent concurrent production jobs. Per-player task, plan, and target displays remain absent; diagnostic Agent intents stay export-only. These changes preserve the existing prototype scope.

## Verification and next human check

`npm test`: 51/51 checks passed locally after the revision, including HTTP resource loading. Deterministic tests cover proactive reception/glass collection for either player slot, simultaneous human priority, bounded idle waiting, zero missing-stock retry storm, Agent discard/restart and unclaimed-handoff recovery, unique replacement cups, no payment for wrong drinks, waste without double counting, deadline preservation, short/full sessions, and a seven-day Agent/Agent fixture with 56 paid orders. This is automated evidence, not a new human playtest or remote CI result.

Browser smoke check: refreshed the actual styled Canvas preview on port 4185 using the current preview server. Setup showed the 1–7-day selector; a P1 Human/P2 Agent one-day session showed the short-test label and visible sink. With P1 idle, P2 received order-1 at frame 205, then retrieved a glass and reached prepared status with seven successful actions while P1 remained at zero. Session `72662dd6-3186-48c7-a58a-b1c8c271bce7`, seed `1397901671`; this was a short tool-operated smoke check, not an exported full-session trace or external human test. The check also exposed draft quantities reverting before blur; purchases now commit on input, and the UI verified an eight-portion draft with $40 total. The old port-4184 process did not serve the newer module routes; a freshly started current server resolved startup. The preview was reset to setup afterward.

Next creator check: choose one day, P1 Human/P2 Agent, stock the selected menu, and observe whether P2 takes an arrival or glass without being prompted. Then deliberately choose the wrong recipe, discard at SINK, return to Match ticket, and remake. Export before reset. Check whether the added arrivals create useful cooperation or merely a longer queue; tune from that observation.
