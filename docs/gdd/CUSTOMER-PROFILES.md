# Customer profile system

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](INITIAL-GDD.md), [configuration](INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Build `p06-0.10.0` · profile format `schemaVersion: 1` · catalog `customer-profiles-v2`.

There are **20 recurring individuals**, all first encountered as strangers with shared team familiarity 0. `regular` is an internal recurring-profile category, not an assertion that the player knows them. The generic `walkin` fallback is a separate archetype and is not a twenty-first individual in the visit rotation.

Each correctly delivered ticket adds **1 familiarity**, regardless of which player serves or whether the accepted drink is preferred/compatible/disliked. Merely preparing a cup does not count. Greeting, recommendations, wrong cups, expired tickets and declined orders give no points. At **2 familiarity**, names appear in figures, bubbles, queue/ticket labels and diary. Scores are per customer, persist across days in the current week and reset with a new week. `FAMILIARITY_RULES` in `src/relationships.js` centralizes the point value and threshold. Trust remains a separate existing recommendation rule; it does not unlock names or award familiarity.

The eight daily arrival opportunities remain. Profiles sharing a slot rotate in pairs of days, allowing follow-up visits; all twenty are eligible during a seven-day run. Admission is still limited by queue capacity and time, so eligibility does not guarantee that every customer enters in a congested run. Arrival numbers identify visits; stable profile IDs preserve familiarity and own verified history between visits. The old trust-based return lottery has been replaced by this cohort rotation.

| Profile | Gin / Highball preference | Alcohol-free | Style | Suggestions per visit |
| --- | --- | --- | --- | --- |
| [Rowan](../../src/data/customers/rowan.json) | disliked / preferred | No | cautious | 3 |
| [Mina](../../src/data/customers/mina.json) | preferred / compatible | No | curious | 3 |
| [Jules](../../src/data/customers/jules.json) | restricted / restricted | Yes | firm | 3 |
| [Nico](../../src/data/customers/nico.json) | preferred / compatible | No | curious | 3 |
| [Ava](../../src/data/customers/ava.json) | compatible / preferred | No | direct | 2 |
| [Theo](../../src/data/customers/theo.json) | disliked / preferred | No | cautious | 1 |
| [Iris](../../src/data/customers/iris.json) | restricted / restricted | Yes | firm | 1 |
| [Leo](../../src/data/customers/leo.json) | preferred / preferred | No | curious | 3 |
| [Sora](../../src/data/customers/sora.json) | preferred / disliked | No | direct | 2 |
| [Milo](../../src/data/customers/milo.json) | disliked / preferred | No | firm | 1 |
| [Eden](../../src/data/customers/eden.json) | restricted / restricted | Yes | firm | 0 |
| [Kai](../../src/data/customers/kai.json) | preferred / compatible | No | curious | 3 |
| [Noor](../../src/data/customers/noor.json) | compatible / preferred | No | cautious | 1 |
| [Remy](../../src/data/customers/remy.json) | preferred / preferred | No | curious | 3 |
| [Lena](../../src/data/customers/lena.json) | restricted / restricted | Yes | firm | 2 |
| [Oscar](../../src/data/customers/oscar.json) | compatible / preferred | No | direct | 1 |
| [Yuna](../../src/data/customers/yuna.json) | preferred / disliked | No | cautious | 1 |
| [Felix](../../src/data/customers/felix.json) | preferred / compatible | No | curious | 3 |
| [Cleo](../../src/data/customers/cleo.json) | restricted / restricted | Yes | firm | 0 |
| [Hugo](../../src/data/customers/hugo.json) | disliked / preferred | No | cautious | 1 |

## JSON structure

Every field below is required. Unknown fields are rejected. [profile.schema.json](../../src/data/customers/profile.schema.json) describes the complete structure for editor tooling; the runtime validator supports the keywords used by that checked-in schema and adds cross-field checks.

| Section / field | Meaning and use |
| --- | --- |
| `schemaVersion` | Format version, currently 1 |
| `id`, `kind`, `displayName`, `description` | Stable profile key, `regular` or `walk_in`, name, fictional character description |
| `preferences.flavorTags.liked/disliked` | Descriptive matching tags; supplied to customer agents. Existing drink outcomes use the explicit affinity table |
| `preferences.drinkAffinity` | One value for each existing drink ID: `preferred`, `compatible`, `disliked`, or `restricted` |
| `preferences.hardRestrictions.alcoholFree` | Binding rule; high trust cannot override it |
| `ordering.style` | `cautious`, `curious`, `firm`, or `direct`; character guidance for a future customer agent, not an extra hidden game penalty |
| `ordering.requestPolicy` | `preferred_menu_choice` selects an accepted preferred option; `random_menu_choice` samples the current menu (Nico, Ava and Theo also use this direct-order style) |
| `ordering.recommendationLimit` | Engine-enforced cap from 0–3 suggestions per encounter |
| `ordering.arrivalSlot` | One-based daily opportunity pool (multiple profiles may share it), or null for the fallback; engine-only configuration, omitted from agent context |
| `interaction.tone`, `verbosity` | Voice guidance; current authored dialogue comes from templates. A future customer-model integration can use this guidance |
| `interaction.publicClue` | Stable preference clue revealed after listening; used in the public diary |
| `interaction.requestTemplate` | Authored request with literal `{memory}`, `{clue}`, `{drink}` slots |
| `interaction.responseTemplates` | Authored `accept`, `decline`, `restricted`, `unavailable` responses; only `{drink}` may be substituted |
| `interaction.memory.maxEncounters` | Retained verified outcomes, 1–3 per regular |
| `interaction.memory.mentionPolicy` | `last_verified_outcome` or `none`; controls authored memory cues and history supplied to a customer agent |
| `interaction.maxReplyCharacters` | Current 220-character provider-response contract, supplied to future customer-agent context. This is not a provider validator or an authored-text truncation mechanism |

For example, Mina's preference section is:

```json
{
  "flavorTags": { "liked": ["botanical", "crisp"], "disliked": [] },
  "drinkAffinity": {
    "gin": "preferred",
    "whiskey": "compatible",
    "water": "preferred"
  },
  "hardRestrictions": { "alcoholFree": false }
}
```

The three drink keys are recipe IDs, not display labels. Matching checks hard restrictions first. Preferred/compatible/disliked acceptance still uses the shared engine trust thresholds of 0/2/3. Trust changes stay in `TRUST_RULES`; paired-day arrival rotation is separate in [relationships.js](../../src/relationships.js); profiles cannot add payments, change stock or declare past service. Water remains preferred for every profile so all current valid menus have a legal request. Adding recipes or new restriction types requires extending the schema and engine rules together.

## Reading and matching

[customer-profiles.js](../../src/customer-profiles.js) validates the catalog at module load and freezes it recursively. Existing profiles can be edited in JSON without editing JavaScript. Templates are literal substitutions; they do not execute expressions or interpret text as instructions.

```js
import { getCustomerProfile, matchCustomerPreference } from './src/customer-profiles.js';
import { legalResponses } from './src/relationships.js';

const mina = getCustomerProfile('mina');
console.log(mina.ordering.style); // 'curious'
console.log(matchCustomerPreference('mina', 'whiskey'));
// { allowed: true, affinity: 'compatible', reason: 'preference' }

// `allowed` above means allowed by restrictions, not accepted at current trust.
// Bind the actual decision to the current engine order and state:
const legal = legalResponses(world.service, world.service.order, 'whiskey');
// ['decline'] at trust 1; ['accept'] at trust 2 or 3 for Mina.
```

## Customer-agent context

Static profiles contain authored preferences and settings. Per-week familiarity, trust, visited encounters and service outcomes remain live engine state in `service.relationships`. They are never written back into the authored JSON. Starting another week resets that state.

Use [customer-context.js](../../src/customer-context.js) to build a detached, JSON-serializable view for a future customer agent:

```js
import { buildCustomerContext } from './src/customer-context.js';

// Arrival, for an admitted and unconfirmed engine order:
const arrival = buildCustomerContext(world.service, world.service.order);

// Recommendation, only after the front customer's request has been heard:
const offer = buildCustomerContext(world.service, world.service.order, {
  stage: 'recommendation', offeredDrink: 'whiskey'
});
const payload = JSON.stringify(offer);
```

The context contains profile identity (player-facing name is null until familiarity 2 and kind is stranger until then), preferences, ordering style, voice/settings, current menu/request/offer, the customer's own verified outcomes and permitted event IDs, and legal response IDs with authored fallback text. It derives the profile from the real active order. Copies, resolved orders, unconfirmed-stage violations and exhausted recommendation limits are rejected. Walk-ins have their unique instance identity and no recurring history.

The projection excludes other customers' histories, trust numbers, reserved/future slots, cash, inventory and arbitrary world fields. Mutating it cannot change the frozen profile or live history. Its engine-approved choices describe the current snapshot; P07 still needs response validation, stale-reply handling, request caps and provider fallback before model output can affect a live encounter. No customer-model request is made by this system.

## Editing and extending

1. Edit the corresponding JSON file, preserving its stable ID. Keep observed facts/history in engine state. Descriptive tags and voice are character data, not new mechanic rules.
2. Run `npm run validate:customers`, then `npm test`. Validation catches missing/unknown fields, invalid enum values, contradictory restrictions, duplicate IDs/slots, unsupported template slots, conflicting taste tags and unsafe memory/recommendation limits.
3. To add a customer, copy a regular file, assign a new ID and an unused arrival slot, then explicitly register its JSON import in `src/customer-profiles.js` and its asset path in `tools/serve.mjs`. The current three regular slots are 4, 5 and 6. Update scenario/acceptance expectations when changing the cast or schedule.
4. Restart an already-running preview server after adding asset routes; refresh the browser after editing data. JSON modules use the same HTTP/module startup path as the game. Bump the catalog/build version when changing the content baseline for evaluation.

## Verification

`npm test`: **74 checks passed**, including the existing P06 week/pressure/history suite, all four JSON profiles against the schema, invalid-data cases, matching, own-customer context isolation, verified-history projection, mutation isolation, and HTTP MIME types for every profile/schema/module. `npm run validate:customers` also checks filename/ID alignment and file-to-registry completeness.

Actual browser smoke at `http://127.0.0.1:4174/` loaded the JSON module graph, started `p06-0.9.1`, recorded `customerProfiles: customer-profiles-v1`, confirmed both human planning votes and reached the first service arrival with no captured console errors. This checks profile loading and startup; human two-day relationship/readability acceptance remains pending as recorded in [P06 acceptance](../acceptance/P06-ACCEPTANCE.md).
