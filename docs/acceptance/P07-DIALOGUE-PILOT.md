# P07 dialogue pilot — three returning personalities

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Build `p07-0.17.0`, package 0.17.0, export schema 18. This pilot extends P07; the Standard scenario retains its original authored-slot provider behavior. Real model setup and human acceptance are still pending.

## Play

Run `npm start`. Setup defaults to **Dialogue pilot · 3 returning personalities** with Scripted customers. Choose at least two days to see returning memories. Nico (curious), Theo (cautious) and Ava (habitual) arrive every day, in that order. Their names remain hidden until the existing familiarity threshold is reached. All three drinks are on the initial menu; purchases and both planning confirmations still apply.

Approach a seated customer empty-handed and greet with E / Enter / gamepad A. Two reply buttons appear inside the game surface. P1 selects with F / G; P2 uses Numpad 1 / 2 or LB / RB. Buttons support mouse and normal keyboard activation. Each conversation belongs to the player who greeted; only that player selects and confirms. Finish an unfinished conversation before greeting another guest. The partner can move, prepare, deliver and wash normally.

Typical route: ask about preferences → explain a recommendation or keep the original request. Alternatively, suggest a change immediately → accept, hesitate or decline → clarify or respect the original choice if hesitant. At most three selections occur per visit. Rejection is terminal; repeated pressure is unavailable. The agreed order is shown explicitly, and E / Enter / A at the seat confirms it before preparation. The old 1/2/3 recommendation controls are disabled in the pilot, preventing a second path around the dialogue rules.

## Personality and persuasion

The three JSON profiles have optional validated `conversation` traits: archetype, novelty, explanation need, familiarity need and pressure sensitivity. Novelty and explanation need constrain direct acceptance; familiarity need constrains acceptance of a change without first asking or citing a verified positive experience. Pressure sensitivity informs model interpretation; the pilot also prevents repeated pressure for every personality.

Scripted fallback demonstrates stable differences: Nico accepts a direct novel recommendation, Theo asks for flavor detail, and Ava resists a bare novelty pitch. Asking first and explaining a suitable taste can persuade Ava. Honest explanation can persuade Theo; disliked flavors remain a reason to refuse. In Agent mode the model can choose among the allowed decisions, including refusal even when acceptance is allowed, and generate a short reaction. It cannot change a ticket to a drink outside the current turn or bypass a hard restriction. Talking grants no long-term trust or familiarity; verified delivery and taste feedback retain those rules.

## Model and fallback

Use the existing server-only variables documented in P07-ACCEPTANCE.md. Select **Agent · Bounded model** to request actual reactions. Without configuration the exact same choices work through disclosed scripted fallback. No live model request, credential setup, expense or physical gamepad test is claimed by this implementation.

The pilot prompt includes only the current customer's tone, traits, preference clue, proposed drink, restrictions, selected player action, earlier action/decision pairs, legal decisions and whether a verified recall is available. It excludes other customers, schedule, cash, numeric trust and arbitrary history prose. The model returns `{decision, expression}`; the server wraps and validates this against request/customer/encounter/revision identifiers. The engine applies the selected decision and updates recipe, ingredients and price together. Generated prose never updates memory or the world directly.

Pilot limits: three requests per visit, 2,400 input tokens and 160 output tokens per call. Standard keeps two requests and 1,000 input tokens. Both share the existing three-second deadline, 84 process-wide attempts and $0.25 reserved-cost ceiling with no automatic retries. Each call reserves its full input/output allowance at configured rates; restarts reset the process budget. Invalid, unavailable, over-budget or late responses use the personality-specific deterministic continuation. Pending requests suspend only that customer's patience, while service continues. Pause buffers completion, and changed menus, expired orders, close/reset or stale conversations cannot apply old results.

## Truthful memory

Only actual terminal engine transitions create service facts. Delivery records `liked`, `neutral` or `disliked` from the actual delivered drink's affinity, separately from willingness to try. Confirmed loss records non-delivery. Conversation history records the selected action and actual decision as speech events, never as proof that statements in generated text are true.

The engine displays a verified memory beside the conversation. A successful delivery without taste feedback supports “you served me X,” but cannot support “I liked X.” A later hesitation can expose a recall option only when a verified positive delivery matches the proposed drink. That reply records the exact prior outcome ID. Each customer receives only their own memory; max-three-visit history remains in-session and resets with New game. Memory is not persisted across browser restarts.

Memory facts are engine-authored, outside generated prose. The model writes only a present-tense reaction; length, number/markup and obvious past-event/price/promise guards reject unsupported expressions. These guards are **not semantic proof**: subtle invented claims or a mismatch between reaction and structured decision can still slip through. The agreed ticket remains authoritative and is displayed separately. Live-model readability, consistency and hallucination evaluation are required before treating open reactions as production-ready.

## Validation

The dedicated conversation tests cover personality divergence, explanation changing acceptance, respectful exit, explicit confirmation, recipe updates, no trust farming, owner/range/revision checks, held-button and simultaneous input, actual delivery and next-day memory citation, generated mock responses, invalid history/decision fallback, timeout/late/stale replies, provider limits and a full seven-day two-agent pilot (21 deliveries plus cleanup). The browser-adapter regression also runs two pilot days with unavailable-provider fallback, observes both reply buttons and verified returning memories, and checks exported events. Real browser visual inspection confirms the two choices fit inside the game surface.

Creator playtest: compare Nico's direct pitch with Theo's clarification and Ava's ask-first route; deliver a preferred recommendation and return the next day; keep an original order; run two human conversations while the partner serves; then configure a real model and compare valid acceptance/refusal, latency, generated consistency and fallback diagnostics.
