# P07 — bounded customer requests

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

**Update: the three-customer dialogue pilot (`p07-0.17.0`, schema 18) adds generated current reactions, bounded persuasion and engine-rendered verified memory. See [pilot rules and acceptance](P07-DIALOGUE-PILOT.md). The original implementation below describes Standard mode; its live preflight remains pending.**

Implemented November 28, 2026. Build `p07-0.15.0`, package 0.15.0, export schema 16. Existing P06 map, profiles, player controllers and service rules continue to apply. Implementation is available; live-provider preflight and creator gameplay acceptance remain pending.

## Behavior and implementation decisions

- Choose **Scripted** or **Agent · Bounded model** before Start. Scripted makes no customer requests. Agent requests run when listening to a customer and on recommendation opportunities. Greetings and subsequent feedback remain authored.
- The engine computes legal outcomes using the existing preference, trust and restriction tables. The model selects between two authored expressions of that outcome: the original line or a polite “Thanks.” variant if it fits the character limit. Free-form generated prose is deliberately excluded: matching an event ID cannot prove a memory claim is true. Both conditions retain identical binding rules. This implements the configuration's constrained-dialogue-slot option (CFG-05); it is a narrow model contribution, not open-ended customer reasoning.
- The client builds only the active customer's detached context. The private provider further minimizes the prompt to tone, hard restrictions and the two verified sentences. Memory facts can appear only inside engine-authored sentences. Other customers, schedules, cash, trust and world objects are never sent to the model.
- Response envelopes require exact request/customer/encounter/state identifiers, one currently legal response ID, exact engine-supplied event references, no extra fields, and an approved sentence of at most 220 characters. Unsupported prose falls back. Only verified engine transitions update relationship memory.
- One outstanding request per visit; confirmation and competing recommendations wait for it. Completion is presented automatically on the next active simulation update. Pause/blur buffers results without presenting them. Already completed on-time replies can be presented after resume if still current. Reset creates a separate runtime. Phase/menu/dialogue/offer/order changes invalidate outstanding results. Expiry and midnight resolve before replies in the same update.
- Only a pending customer's patience is exempted, recorded as `customerWaitBonus`. Other guests, the shift and overtime keep advancing. Water bonuses remain separate. The three-second wall-clock deadline is enforced in both browser and server; late results cannot replace fallback.
- Missing configuration, unavailable service, malformed output, refusal/truncation, invalid usage, caps and deadlines use authored continuation. Technical reasons appear as `customer_agent_fallback` events in Session diagnostics and JSON exports. `customer_agent_reply` identifies a successful model selection; selecting Agent alone is not evidence that a model answered.

## Bounds and credentials

The private service uses the OpenAI Chat Completions API with JSON mode, `store: false`, no tools, and `max_completion_tokens: 160`. The model returns only a numeric sentence choice. Server code converts that choice to the validated engine envelope. API reference: [Create chat completion](https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create).

Limits: two calls per visit, 84 attempts, 1,000 input tokens, 160 output tokens and $0.25 reserved spend. There are **no automatic retries**; the proposed ten retry attempts are unused. Input size uses UTF-8 bytes plus 64 framing tokens as a conservative upper bound; over-limit prompts fall back. Each dispatch reserves the full 1,000/160 token envelope at operator-configured rates. Reservations are never refunded, including failures/timeouts, so unknown usage cannot free spending allowance. Returned usage must be nonnegative integer counts within caps.

Server limits cover the entire preview process across browser resets, weeks and sessions. This is stricter than a per-week cap and prevents new games bypassing a spending ceiling. Restarting the server resets its in-memory allowance. Use a provider-side project spending limit when operating across multiple server instances. Success events record model, actual tokens/cost and cumulative reserved amount. P08's matched delay comparison, prompt hashes and complete evaluation telemetry remain separate work.

Credentials are read only by `tools/customer-provider.mjs`. The static allowlist excludes server code, environment files and repository metadata. The endpoint accepts only same-origin JSON POST requests to a loopback host, caps request bodies at 16 KiB, and never returns provider error bodies, headers or keys.

## Local setup

`npm start` works without credentials. In Agent mode it records `provider-not-configured` and continues with authored dialogue. To enable real calls, set these variables **in the server's terminal**, then restart `npm start`:

```powershell
$env:SIPDIARY_API_KEY = Read-Host 'OpenAI API key' -MaskInput
$env:SIPDIARY_MODEL = '<model supporting Chat Completions JSON mode>'
$env:SIPDIARY_INPUT_USD_PER_MILLION = '<verified model input rate>'
$env:SIPDIARY_OUTPUT_USD_PER_MILLION = '<verified model output rate>'
npm start
```

No dotenv file is loaded. Do not put keys into browser controls, source files or exported sessions. Both pricing variables are required and must be finite nonnegative numbers; choose the model and verify its current rates and JSON/output-cap support before enabling it. Model selection, dated pricing verification, real token accounting, latency and cost remain live preflight work (CFG-06). No live call or expense is claimed by this implementation.

## Verification and remaining acceptance

Automated evidence: 105 tests pass, including the simulated browser adapter completing a seven-day Agent/Agent service run with explicit customer fallback; seven new lifecycle/provider tests; and real loopback HTTP serving and private-adapter tests. All 21 JSON customer profiles validate. Provider calls in tests use deterministic mocks and synthetic credentials. No API key is needed by the test suite.

Covered cases include strict schema/identity/history/text validation, recommendation serialization, personal-only patience exemption, buffered completion, stale menu rejection, timeout followed by late success, midnight precedence, provider absence/error, input/output usage caps, duplicate/visit/total call caps, reservation exhaustion, HTTP body/origin restrictions and secret exclusion.

Creator/live acceptance still required:

1. Start without credentials; complete a scripted order and an Agent-mode fallback order. Check export mode and fallback reason.
2. Configure a verified model/rates, complete an arrival and recommendation, and confirm `customer_agent_reply` plus genuine usage. Export and inspect the session for absence of credentials.
3. Pause during a pending reply, resume, and confirm only a current result is presented. Close at POS while waiting; no old dialogue should reappear.
4. Compare customer readability and order-taking with two human players. No new visual-browser, physical-gamepad, measured live latency or human acceptance result is asserted here.
