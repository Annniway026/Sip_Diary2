# P05 ordering dialogue

Build `p05-0.8.2`, November 27, 2026. P06 remains outside this change.

At ORDER / SERVE, each fresh interaction advances one turn:

1. Bartender speech bubble: “Good evening, what can I get for you tonight?” or “What do you feel like drinking tonight?” Alternates by customer arrival number.
2. Customer speech bubble: “I'd like a Gin & Tonic, please.” The drink name comes directly from that customer's selected menu recipe, including Highball and Sparkling Water.
3. Confirm the request, then retrieve a glass and continue the existing preparation flow.

Bubbles show the speaker, customer number and next interaction prompt. Queue, figure and ticket labels show “Waiting to order” until the customer replies. The text beneath the stage also provides the current dialogue line. Either player may continue the conversation. Holding a key or pressing with both players in the same frame cannot skip turns. Agents use the same input path and wait 1.5 active seconds between conversation turns.

Greeting and listening do not confirm the ticket, consume stock, create a cup, pause patience, or grant overtime eligibility. Only the final confirmation starts preparation. Leaving customers remove their bubble; the next customer starts a new conversation. Existing cup/customer/recipe validation remains in force.

Validation: all 61 `npm test` checks passed, including loopback resource delivery, all menu responses, confirmation timing, stock/patience invariants, same-frame contention, held input, teammate continuation, departure cleanup and the Agent/Agent full week. The simulated browser adapter exercises the greeting/reply bubble text and successful delivery. This is not screenshot acceptance; the prior in-app browser connection failure remains unresolved.

Manual acceptance: start a shift, approach ORDER / SERVE and press/release E (P1), Enter (P2), or gamepad A three times. Check the two successive speaker bubbles and that glass retrieval is blocked until confirmation. Repeat with the other player continuing the conversation and with each active menu choice.
