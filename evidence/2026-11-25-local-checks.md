# Local Deterministic Check — November 25, 2026

Performed during the G2/G3 requirements audit. Command: `npm test` (`node --test`). Package: `sip-diary-2-coop-service@0.4.0`. Result: **21 tests, 21 pass, 0 fail, 0 skipped**. These are actual local command results, not a GitHub Actions run.

Build label in `src/app.js`: `p04-0.4.0`; export schema 3. Git base: `90fdd1fcb18d9b033cdf9ac09eb38af715d475dc`. Working tree is dirty, with P04 source/test changes and untracked economy files; this commit alone cannot reproduce the tested P04 state. Pin the complete tested changes before submission. No assertion is made that P04 has passed human acceptance.

Coverage includes browser-adapter wiring in a simulated DOM, simultaneous input and ownership, atomic stock deduction, direct/tray handoff, duplicate-payment protection, seven-day cash reconciliation, invalid/unaffordable drafts, menu/carryover, waste, phase locks, rent idempotence, zero cash and bankruptcy. Example deterministic seven-day result: $100 opening + $210 sales − $56 purchases − $70 rent = $184 cash / $84 profit, 14 payments and seven receipts.

Not established by this run: real-browser visual quality, physical gamepad hardware, outside-course player behavior, pressure/queue timers, customer-agent behavior, current live latency/cost, or PR CI. The current source does not implement the latter game systems. See [P04 acceptance](../docs/acceptance/P04-ACCEPTANCE.md) for the manual test still required.

Workflow prepared locally: [deterministic-tests.yml](../.github/workflows/deterministic-tests.yml). Its trigger behavior and first pass need verification after publication in the designated course repository. Record that workflow run URL and exact commit in the production tracker; do not label this local result CI.
