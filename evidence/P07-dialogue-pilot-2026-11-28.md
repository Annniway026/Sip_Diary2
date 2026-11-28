# Three-personality dialogue pilot verification

November 28, 2026. Build `p07-0.17.0`, export schema 18. Scope and limitations: [pilot acceptance](../P07-DIALOGUE-PILOT.md).

- Full regression at the initial 120-test revision: 118 passed in the restricted sandbox. Both remaining HTTP tests failed only with loopback `EACCES`; `node --test test/serve.test.js` passed both with loopback permission.
- Final dedicated dialogue suite: 13 passed, covering personality divergence, ask-first persuasion, respectful exit, explicit confirmation and recipe updates, ownership/range/revision/duplicate guards, real delivery and next-day recall, truthful memory wording, keyboard/gamepad input, no preparation/cleanup via reply keys, generated mock reactions, invalid-response fallback, stale/late replies, a three-turn model conversation and private provider visit limits.
- Seven-day pilot with two local service agents: 21 actual deliveries and seven receipts; only Nico, Theo and Ava visit. Agents select explicit replies and use the ordinary service and cleaning path.
- Expanded simulated-browser adapter test passed after final UI changes. It includes two pilot days in Agent mode with unavailable-provider fallback (six deliveries), rendered choices, returning verified memories, export events and schema 18. A separate human-keyboard portion walks P1 to the seat, greets, selects both real DOM reply buttons, checks an agreed-but-unconfirmed order, then confirms with E while P2 movement remains available.
- Relevant dining/economy regressions passed after the final reply-input guard and optional third-turn update. Across the original 109 checks and 13 added dialogue checks, all 122 checks were verified; this total combines the full run and targeted final reruns.
- `npm run validate:customers`: all 21 profiles validated, including the three optional conversation-trait objects. `git diff --check` passed.
- Actual in-app browser loaded the local server, selected the pilot, opened the bar with two local service agents, and displayed the first customer's preference response and two reply buttons inside the canvas surface. The inspected paused screenshot showed legible choice buttons, player ownership, current request and first-visit memory state.

Provider tests use synthetic credentials and mocked completions. No real model request or spending was performed. Human playability, physical gamepad operation and real-model semantic consistency remain unverified. Generated-text guards do not prove factual truth; authoritative memory remains engine-rendered, and prose never changes facts.
