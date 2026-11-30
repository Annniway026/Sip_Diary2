# Unified pre-game settings — November 27, 2026

Build `p06-0.10.1`, export schema 11 (additive run-configuration fields).

The game opens on one setup screen with both player controllers, customer mode, game length and Start game. The gameplay interface is hidden before starting. New game / settings clears the run, restores editable settings and focuses Player 1; chosen form values are retained. Settings are locked at session start.

Customer choices are Scripted and Agent (script fallback preview). P07 is not connected: selecting Agent records `requestedCustomerMode: agent`, actual `customerMode: authored`, and `customerFallbackReason: agent-not-connected`. The preview limitation is shown before start and in the session summary. No customer model calls are implemented or claimed.

Verification:

- 77/77 Node tests pass, including local HTTP resource loading (run with loopback access). Extended adapter coverage checks invalid customer selection, setup/gameplay visibility, locked settings, session/export configuration agreement, Agent preview fallback and full-week regression.
- Actual in-app browser at http://127.0.0.1:4176/: initial screen contains only unified settings beneath the header. Selected P1 Human, P2 Agent, Agent customers and two days. Start showed Day 1/2 planning with the correct controllers and explicit script-fallback summary; session-start data contained the selected and actual modes.
- New game / settings returned to the setup screen with those selections retained, customer mode enabled and gameplay hidden.
- Narrow-screen screenshot inspected: settings use a single column. Physical gamepad and human service usability were not retested by this UI change.
