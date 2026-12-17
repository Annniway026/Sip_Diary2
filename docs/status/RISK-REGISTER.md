# SipDiary 2 — Updated Risk Register

Updated December 17, 2026 (release update added; December 8 and earlier evidence retained), America/New_York. Owner: creator / Producer. Impact/likelihood Low/Medium/High are documentation-audit judgments, not instructor decisions. [Current evidence status](SUBMISSION-STATUS.md).

## December 17 release update

| Risk | Current exposure | Owner / next check |
| --- | --- | --- |
| R14 late submission (new) | The G4 post deadline passed on December 14; the last pre-deadline push to course `main` is `72c05a1` (December 4). The Gold candidate, docs and deployment date from December 16–17. No gate decision is posted. Impact H / likelihood H. | Student / ask the instructor how the late post is graded; reply in the gate issue |
| R05 release playtest | **Reduced.** December 17 session with two external players on `f08266f`, consent recorded, findings R1–R4, R4 fixed and retested. Open: R1–R3 have no decision; prior familiarity not recorded. | Student / decide R1–R3 (fix later, accept or defer) |
| R04 unequal player work | **Still observed.** R1: on Days 1–3 the two players barely coordinated. | Design / post-release; disclose in the recording |
| R07/R08 candidate identity | **Reduced.** `gold` → `f08266f` on both repositories; candidate CI passed. Open: docs after the tag are local and unpushed. | Student / push docs; keep the tag fixed |
| R12 browser/release readiness | **Reduced.** Browser build live (scripted guests only); Windows release package exported from a clean clone and launches. Open: a full played week on either package. | Student / play one week in the browser and on the package |
| R13 release disclosures | **Reduced.** Final GDD and Configuration updated to `f08266f`; accepted defects AD-01, AD-02. Open: student acceptance of both documents, live evaluation on the candidate, forced-fallback recording. | Student / before recording |
| R10 asset release evidence | Unchanged. The soft-vinyl textures were generated from an outside reference whose author must be credited (Final GDD §20). | Student / keep the credit visible in the post and recording |

## December 8 release update

Revised assignment: Alpha December 10, Beta December 12, G4 review December 14, post December 14 at 11:59 p.m., replies December 17 at noon (America/New_York). Source: creator-supplied assignment, December 8. [G4 checklist](G4-RELEASE-CHECKLIST.md). Earlier dated evidence below is historical; no rating is lowered by the extension.

| Risk | Current exposure | Owner / next check |
| --- | --- | --- |
| R05 release playtest | Only PT-01's one external player is recorded; G4 needs two distinct external players across G2–G4 and a release session after Alpha/before recording, with triage and one verified fix. | Creator / recruit second player and record revised-encounter retest and release evidence |
| R06 release role chain | Existing Tech→QA→student handoffs do not by themselves establish the required three-role chain, decisions and agent revision commit from evidence. | Creator / production-release chain, origin notes and revision evidence before capture |
| R07/R08 candidate identity | Historical course CI is on `c9df789`; working tree has uncommitted T19 changes, with no Gold candidate acceptance recorded here. | Creator, QA / candidate SHA, CI, tagged-build recording and release instructions before post |
| R09 capacity | New schedule adds time; remaining hours/estimates still unknown. G4 evidence work remains substantial. | Creator / re-estimate against Dec 10/12/14 milestones |
| R12 browser/release readiness | Only Windows export preset inspected; no playable Gold browser link or verified browser limitation is recorded. Frozen Web reference/preview is not Gold. | Creator, release / determine browser feasibility, then deployment or precise explanation and recording |
| R13 release disclosures | Final GDD/configuration, current live evaluation, forced-fallback recording and creator-accepted defects list incomplete. | Creator / candidate-specific evidence before recording/post |

R12/R13 are open release gaps, not invented runtime defects. Existing risk ratings below retain their dated evidence. No defects have been accepted for shipment by this update.

## Six-dimension profile since G1

| Dimension | G1 / current | Evidence and rationale |
| --- | --- | --- |
| IP / Concept | Medium / Medium | Hand-drawn assets/fonts and audio integrated by d0cf4f7; [credits](../../godot/assets/audio/CREDITS.md) still lack complete external-distribution evidence. Implementation does not resolve licensing/provenance. |
| Business / Audience | Medium / High | PT-01 now records outside-course consent/session; observed idle play and low pressure sustain High audience risk rather than establish fellowship/replay interest. [External log](../../evidence/INITIAL-PLAYTEST-LOG.md). |
| Technology | High / High | P08 recorded independent 377/85/21 checks and current course-copy local run pass; ten real model replies establish integration. Physical input, formal live history/failure suite, course remote CI and distribution remain unverified. |
| Team | High / Medium | Changed November 30: tailored pair, actual independent H001 route and creator acceptance now recorded. Execution uncertainty is reduced, but one creator still integrates, actual hours are unknown, and root course-format integration is open. [H001](../../dev-agent-history/handoffs/H001-pressure-review.md). |
| Genre / Mechanics | High / High | PT-01 observes low pressure/teammate dominance in coached Human/Agent play; two-human cooperation and customer-model value remain unverified. |
| Timeline | High / High | Revised Dec 10 Alpha / Dec 12 Beta / Dec 14 G4 post are known; evidence/capture/main checks remain and actual available hours are unknown. Old 22h + 6h figure needs recalculation. |

## Tracked risks

| ID / risk | Dated evidence / current exposure | Impact / likelihood | Owner role | Mitigation / contingency | Status / next check |
| --- | --- | --- | --- | --- | --- |
| R01: deadline/settlement races | H001 fresh review 333/0; creator accept Nov 30; latest recorded native checks also pass. Human edge-case readability pending. | H / M | Tech Lead, QA | Preserve strict before/equal/after cases; F02 reduce queue if regression fails | Open; capture / Alpha |
| R02: invented history/outcomes | Nov 28 ten replies accepted in fresh encounters; no formal prior-history/adversarial result. Semantic checks remain necessary. | H / H | Tech Lead, Narrative, QA | Filtered own events/legal choices; F06 restrict expression if unsupported claims occur | Open; formal suite / Beta |
| R03: provider latency/cost | Nov 28 accepted latency 1,038–2,331 ms, estimated $0.001131; earlier network-error billing unknown. Small smoke does not establish p95/billing reliability. | H / M | Tech Lead, BI | Existing 3s/cost/attempt caps and matched timing; F04/F05 authored continuation with reason | Open; formal paired trials |
| R04: unequal player work | **Changed Nov 30 — now observed.** PT-01 (outside-course, Human/Agent, `godot-0.3.0`): participant mostly idle Days 4–7 while the local Agent served; Agent started work whenever the human hesitated; no patience failures, days under 3 min. Likelihood stays High, now evidenced rather than assumed | H / H | Design, BI | T17: cap Agent pace or restrict it to unclaimed/assigned tasks; raise daily load; verify in a two-human session (T13). F03 if tuning fails | Open; T17 / Alpha |
| R05: missing external session | **Reduced Nov 30.** PT-01 recorded: one outside-course participant, verbal consent to play/record/quote, build/config, observations and findings. Remaining gap: coached session, Scripted customers only, no memory/recommendation test, no retest | H / L | Producer, Design | Retest F1 change with an uncoached player; include a returning customer in Agent mode when possible | Mitigated for G2 minimum; retest before Beta |
| R06: incomplete agent-team evidence | Pair/provenance/execution/fresh review and creator accept now recorded; root course format/reader extension acceptance and recording still unverified | H / M | Producer, QA | Preserve H001 decisions/logs; finish course-format evidence without inventing new agents or acceptance | Reduced H→M likelihood Nov 30; before capture |
| R07: local/personal CI mistaken for course CI | **Reduced Dec 1.** Course repository Actions passed on `c9df789`: Final #5, Native Godot checks #1, Deterministic tests #1; earlier failed runs (Final #1, #3) retained. Course team tests pass 111/0 on Linux; the Windows-only 1 failure/6 errors are local tooling issues. | H / L | Publishing, QA | Keep every gate push to course `main` green; retain failures and logs | Open; recheck each gate push |
| R08: wrong graded revision | **Reduced Dec 1.** Creator confirmed `columbia-university-ai-games/final-annniway026`; each gate grades the last push to `main` before its recording deadline. On December 1 the course repository was restructured so the game is at the root and both repositories share the same `main`. Remaining exposure: each gate candidate must be pushed to course `main` before its deadline | H / M | Producer, Publishing | Push each gate candidate to course `main` and record its SHA; F09 if access fails | Open; before each gate push |
| R09: capacity insufficient | Earlier plan estimated 22h + 6h reserve; completed work makes it stale; actual human hours unknown | H / H | Producer | Re-estimate remaining tasks; freeze systems, retain completed unlocks; F01–F03/F10 when triggered | Open; scope lock / Dec 1 |
| R10: asset release evidence incomplete | Hand-drawn art, fonts, Suno music and five Pixabay recordings integrated; exact permitted-use records still incomplete | M / M | Art, Audio, Publishing | Review retained files/licenses; replace unresolved external media by Beta | Open; Dec 12 (revised Beta) |
| R11: currency/accounting drift | Whole-dollar engine ledger and duplicate payment/rent regressions pass; archived cents proposal not used | H / L | Tech Lead, QA | Keep one unit and invariants; reopen before a currency/tip rule change | Low likelihood retained; any rule change |

## November 30 interpretation

Team dimension High→Medium and R06 likelihood High→Medium are justified by the dated H001 execution/review and recorded creator acceptance; they do not close capacity/course-format gaps. R01 stays Medium and R11 Low because existing regression evidence remains supportive. R02 remains High: ten fresh-visit replies do not test invented history. R03 remains Medium: measured smoke reduces uncertainty but leaves failure billing/tail latency unknown. R07 likelihood lowered to Low on December 1 after passing course Actions on `c9df789`; R08 is Medium after repository confirmation. No risk is closed merely by this update or a written fallback.

Original November 28 G1-risk narrative was superseded by this evidence-based update. Every later rating change must cite a dated observation/trace/test/access result and preserve the remaining exposure. See tracker F01–F10 for concrete fallback triggers/actions.

## November30 dialogue-scope reflection

[HPAIR-02](../../evidence/AVA-HISTORY-PAIR-2026-11-30.md) provides a new mechanism risk: immediate model acceptance skips the scripted explicit recall interaction. Creator selects/refines discovery replacement T19 to preserve player inference, but it adds unestimated implementation/retest work before the revised Dec 14 post. Genre/Mechanics and Timeline remain High for these concrete reasons; no rating lowered for the planned fix. [Scope/fallback F11](PRODUCTION-TRACKER.md#november-30-scope-revision--hpair-02-reflection). No proven human harm/benefit or completed redesign is inferred.
