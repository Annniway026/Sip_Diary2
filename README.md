# SipDiary 2

**A two-player cooperative bar-management game.**

You and a friend run a bar for one week, feeling achievement and fellowship as you coordinate to get through each rush together.

This repository contains the initial proposal for **SipDiary 2**, a separate cooperative project from the earlier single-player SipDiary. The documents describe the proposed prototype; they do not claim that two-player gameplay or customer-agent integration is already implemented. The earlier single-player build and its development history are not included here.

## Pitch and project documents

| Material | Link | Contents |
| --- | --- | --- |
| Pitch deck | [Download the PowerPoint](SipDiary2-Pitch.pptx) | Twelve editable slides with English speaker notes for a presentation of approximately 4–5 minutes |
| Initial GDD | [Read the Game Design Document](INITIAL-GDD.md) | Cooperative service loop, pressure, economy, customer memory, systems diagram, agent hypothesis, scope, evaluation, and risks |
| Initial Configuration Document | [Read the Configuration Document](INITIAL-CONFIGURATION.md) | Proposed runtime and input configuration, timing parameters, customer context, response contract, validation, fallback, logging, and cost limits |
| Initial Project Plan | [Read the Project Plan](INITIAL-PROJECT-PLAN.md) | Gate checkpoints, first tasks through G2, dependencies, effort estimates, acceptance criteria, risk mitigations, and Asana transition |

**Recording:** Pending. The 3–5 minute recording has not been added. GitHub may require downloading the PowerPoint to view its slides and speaker notes.

## Players and intended experience

The game is for friends who enjoy coordinating under pressure. Its primary motivation is **challenge**, supported by **fellowship**. A useful playtest signal would be teammates starting another week to beat their previous profit and explaining the new strategy they want to try.

The design pillars are shared responsibility, flexible coordination, readable consequences, and relationships through service.

## Core loop

Before each shift, both players plan the menu and purchase supplies together.

1. **Act:** Read a customer request, recommend a drink, and divide conversation and preparation work.
2. **Respond:** The customer reacts. Preparation consumes stock, time advances, and delivery produces payment and service feedback.
3. **Interpret:** Assess preferences, trust, remaining supplies, queue pressure, and time until closing.
4. **Next action:** Change a recommendation, prioritize an urgent order, or redistribute tasks.

At closing, review profit, waste, and customer responses, then adjust the next day's plan. The shared weekly result gives the team a reason to try again.

## Pressure and cooperation

Two visible systems create pressure: the shift clock and each customer's patience. The proposed clock runs from 20:00 to 00:00 over 120 active seconds. Customer patience starts at admission and continues until delivery, with initial budgets of 60 seconds and later budgets of 45 seconds. Waiting lowers tips; expiry loses the order.

Players can respond together by changing responsibilities. One can deliver a finished drink before its customer leaves while the other handles the next recommendation. Pause freezes the simulation. Waiting for an AI response suspends only that customer's patience; the shift and other service continue.

These numbers are initial tuning assumptions, not established difficulty. The GDD and Configuration Document specify the detailed pause, warning, closing, overtime, and comparison rules.

## Customer agents and comparison

A customer agent receives its character, its own verified service history, current permitted observations, and legal response choices. It proposes a short response within those limits. The engine validates the result and controls money, stock, clocks, trust, and persistent memory. Invalid, late, or unavailable responses use authored fallback.

**Hypothesis:** Specific responses to prior service will help teammates recognize regulars, share what they know, and adapt recommendations together.

The comparison uses scripted customers with preset dialogue and branches, including the same underlying memory and trust mechanics. It tests whether generated expression adds useful discovery beyond those authored branches. If the baseline works equally well, the project can retain verified relationships and simplify customer presentation.

## Initial scope and approval request

The proposal includes two simultaneous local players, one bar, a small menu, finite stock, seven shifts, a limited cast of returning customers, and an agent/scripted comparison. Online matchmaking, decoration, staff management, and a branching campaign are excluded. Extra variants and visual polish are the first cuts.

**Approve** would authorize this bounded cooperative prototype and comparison. A **Hold** would require corrective evidence such as an input demonstration, a smaller scope, a validated customer response contract, or a fairer observable test.

## Open questions and planned roles

Open questions are marked in each document. Important unresolved items include the official G2/G3 dates, actual earlier concepts explored, target input hardware, model/provider selection and actual prices, timing balance, and asset provenance. Budget figures are planning estimates, not measured results or vendor quotes.

Planned development-assistance coverage includes design critique, gameplay implementation support, customer-agent integration support, QA/evaluation support, and documentation/attribution support. These are planned roles rather than completed assignments. The human creator owns design decisions, integration, scope, and acceptance. In-game customer agents have no development permissions.

## References and attribution

[Good Pizza, Great Pizza](https://www.goodpizzagreatpizza.com/) informs the ordering, preparation, payment, and shop-economy structure. [Overcooked! 2](https://www.team17.com/games/overcooked-2) informs cooperative task division. SipDiary 2 changes the setting and emphasizes shared recommendations and regular-customer relationships in a stable bar.

This repository does not include reference-game media or code. Potential reuse from the earlier SipDiary requires individual compatibility and provenance review. See [GDD Section 18](INITIAL-GDD.md#18-references-reuse-and-attribution) for the detailed source and terms register.
