# SipDiary 2 — Initial External Playtest Log

Updated November 30, 2026. **Session PT-01 with one consented outside-course participant is recorded below.** P02/P03 creator keyboard acceptance remains technical evidence, not external-participant evidence. PT-01 covered the Standard Human/Agent service loop; it did not exercise the customer-agent or returning-customer memory part of the test question (see limits).

## Supplied mixed-controller run — eligibility and consent unrecorded

The supplied `p04-human_vs_agent.json` identifies P1 keyboard and P2 local rule Agent. [Full review](P04-human-agent-week-2026-11-25.md) records completed shared service and accounting, 43 rejected human attempts, and concrete missing-garnish episodes before interpreting possible feedback problems. Outside-course eligibility, consent and coaching are absent, so this is functional/observational evidence rather than a completed PT-01 external record. A missing-ingredient/craftable-count improvement is only a recommendation pending creator clarification; no change or retest has been fabricated.

## Creator-reported coordination finding — separate from PT-01

The creator supplied a partial player-Agent trace and reported unclear intentions and avatars appearing connected. [Observation, cause, change and regression checks](P04-agent-coordination-2026-11-25.md) record it without inventing participant/consent details. The v1 policy followed the moving holder; v2 uses explicit tasks and fixed tray handoff points. This is actionable design evidence but not the required outside-course playtest. PT-01 should test whether an uncoached player understands the new task/intent feedback and can coordinate without following the Agent.

## Test question and procedure

Question: Can a player outside the course coordinate with a teammate under clock/patience pressure and use a regular's verified previous-service response to inform the next recommendation?

Recruit one adult outside the course at minimum. The creator may be the second player, with that relationship explicitly recorded. Obtain agreement to play and separately to recording/quoting before the relevant activity; do not assume permission from participation. Use an anonymous participant ID and record outside-course eligibility without private identity details. A refusal to recording can use consented anonymous observation, but do not show unconsented footage in the submitted recording.

Let the participant attempt the loop before explaining a difficulty. Note any coaching and its exact timing. Show one returning customer with a verified earlier event. After the attempt ask what changed, why, and what they would do next. Interpret behavior only after recording actions. Retest a meaningful revision if time permits; otherwise preserve the open question.

## Session PT-01 — November 30, 2026

| Field | Record |
| --- | --- |
| Date / anonymous participant / outside-course eligibility | November 30, 2026, 15:00–15:30 America/New_York. Participant **P-EXT-01** (code name "Gloria"; changed from an earlier code name on December 18, 2026, because a different player in the December 17 session uses it), a friend of the creator; not a student in this course |
| Teammate and prior familiarity | Local player **Agent** as P2 (Human/Agent). Creator observed and did not play. Participant had not played SipDiary 2 before this session |
| Consent to play / record / quote, method and timestamp | Verbal consent to play, to be recorded and to be quoted, given to the creator on November 30 before the session (15:00) |
| Build revision and configuration version/hash | Native `godot-0.3.0`, export schema 21, source commit `d0cf4f7`. **Standard** scenario, 7 days, Human (P1 keyboard) / local player Agent (P2) |
| Model/prompt version, mode, seed, response-delay mode | Customers **Scripted**; no model calls. Seed and response-delay mode not recorded |
| Controls / device and task instructions | Keyboard, P1 layout (E interact, R take/place, Q pass, F/G dialogue, C recipe). Task: run the bar for the seven-day week with the Agent teammate |
| Coaching by creator | **Yes.** The creator told the participant the specific keys during play, because the controls are listed in the tutorial/README but the participant could not remember them at the start. Key use in the observations below is therefore guided, not spontaneous |
| Recording/log path and approved excerpt | Session recording held by the creator; repository path and approved excerpt to be added with the G2/G3 capture. Session JSON export was not recorded |

### Observations first

Recorded by the creator from observation and the participant's verbal comments.

| Time / event | What the participant did or said | State/trace reference | Coaching before this action? |
| --- | --- | --- | --- |
| Days 1–3 | Still learning the controls, including how to interact with customers and take orders. Took noticeably long before acting on a waiting customer | Creator observation; no export | Yes — creator named keys |
| Days 1–3 | When the participant did not act promptly, the Agent teammate started the order/preparation itself | Creator observation | Yes |
| Days 4–7 | Mostly idle, watching the Agent complete service | Creator observation | Not recorded |
| Days 1–7 | No customer left because patience ran out. Each in-game day ended in under three minutes | Creator observation | — |
| After play | Said: interacting with customers and making drinks uses keys that are complicated and hard to remember — "sometimes it's E, sometimes it's something else" | Verbal comment | — |
| After play | Said: there was not much service pressure; the Agent finishes everything quickly; playing alone with the Agent does not feel like cooperation | Verbal comment | — |
| After play | Said: the preparation process is not very different between drinks; it feels repetitive and dull | Verbal comment | — |

### Interpretation after observation

| Finding and uncertainty | Change or explicit open question | Task/PR and new build | Verification |
| --- | --- | --- | --- |
| **F1 Controls.** Days 1–3 were spent learning keys despite coaching; the participant named inconsistent keys. Each player currently uses at least five action-key groups (E, R, Q, F/G, C/V). One participant; coaching may have masked or amplified the difficulty | **Change:** use one context-sensitive interact key (E / Enter / gamepad A) for dialogue choices, preparation steps and delivery; keep only take/place separate; show the currently valid key beside the player | T16; target build after `godot-0.3.0` | Not retested. Retest with a new uncoached player and count wrong/unrecognised inputs in the first day |
| **F2 Pressure and Agent dominance.** Participant was idle on Days 4–7 while the Agent served; no patience failures; days under three minutes. Likely causes: the Agent acts whenever the human hesitates, and three customers per day create little load. Single Human/Agent session; says nothing yet about two humans | **Open question:** what role should the player Agent have when one human plays? Candidate responses: cap Agent pace or restrict it to tasks the human has not claimed/assigned, and raise daily customer load. The core claim (two humans coordinating) still needs a two-human session | T17 (tuning) and T13 (two-human Alpha session) | Not retested |
| **F3 Repetitive preparation.** All drinks share one preparation sequence; `menu.json` already records `mixing` (shake / stir / build) but it does not change the steps | **Open question:** make shake / stir / build distinct steps or timing, or explicitly exclude/defer for this production. Decide at scope lock | T18 (decision at scope lock; Beta if kept) | Not retested |

**Limits.** One participant, coached on controls, Standard scenario with Scripted customers. The session did not test the customer agent, returning-customer memory or the recommendation decision in the test question; it is directional evidence about controls, workload and pacing only. Participant behaviour on Days 4–7 is confounded by Agent behaviour.

Record negative results, idle periods, missed patience cues, and failure to connect memory. Do not replace observed behavior with a proposed cause. A small session is directional evidence only; it does not establish general audience demand or that the agent caused higher profit.
