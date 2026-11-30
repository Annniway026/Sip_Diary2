# P06 stranger familiarity and twenty individuals

Build `p06-0.10.0`, export schema 11, November 27, 2026.

All twenty individuals begin with team-shared familiarity 0. A verified correct delivery adds exactly 1. At 2, their name becomes visible in the customer figure, queue, ticket, dialogue header and shared diary. Arrival numbers remain attached to individual visits. Conversation and recommendations give no credit. Wrong cups, expiry and decline give no credit or familiarity penalty. Correct delivery of an accepted alternative drink counts, even when that drink is not the customer's favorite. Trust remains separate and still governs recommendation acceptance.

The relationship transition verifies the payment and delivered cup against the customer, order and actual recipe before granting credit, and records familiarity before/after plus a one-time name-reveal marker. Replaying outcome recording cannot grant another point. New week resets familiarity; days in the same week preserve it. Visible logs replace internal customer IDs with anonymous labels until the name is unlocked. Diagnostic JSON retains stable IDs for audit.

Twenty recurring individuals now have authored JSON profiles: Rowan, Mina, Jules, Nico, Ava, Theo, Iris, Leo, Sora, Milo, Eden, Kai, Noor, Remy, Lena, Oscar, Yuna, Felix, Cleo and Hugo. The generic walk-in fallback remains a separate archetype outside the twenty-person rotation. Differences include drink affinities, alcohol-free restrictions, preference clues, dialogue, ordering policy and recommendation caps from 0 to 3. See CUSTOMER-PROFILES.md for the roster.

Arrival pools rotate every two days, preserving opportunities for repeat visits. The complete seven-day opportunity schedule covers all twenty identities while retaining eight visits per day and existing queue capacity. Actual admission still depends on queue space and closing. The in-bar diary limits its preview to three entries to avoid drawing twenty rows beyond the panel; the full discovered roster remains in the diary beneath the bar.

Validation: `npm run validate:customers` passed for all twenty individual profiles plus the fallback. All 76 tests passed, including HTTP delivery of every JSON profile and all runtime modules. Targeted adapter/context tests passed again after the final UI wording and centralized-threshold cleanup. Coverage includes initial anonymity, one delivery still anonymous, two deliveries revealing a name, shared teammate credit, correct alternative drinks, independent scores, rejection/expiry/decline, forged payment rejection, idempotence, new-week reset, cohort coverage, frozen validated data and seven-day Agent service/accounting.

No actual browser screenshot acceptance was performed for this build. Simulated Canvas/DOM checks establish wiring and text, not final visual readability.
