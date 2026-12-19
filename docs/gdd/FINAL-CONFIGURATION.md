# SipDiary 2 — Final Configuration Document

**Status: Final draft for Gate 4, updated December 17, 2026 (America/New_York).** It records the in-game agents and the production agent team for the proposed Gold build `f08266f`. The agents and model boundary are those of feature commit `39f004d`; the December 16 UI update (`a2d7410`) changes presentation only. The student still has to accept it, and the instructor approves Gold. The proposed Gold commit is `f08266f`, tagged `gold` on December 17; see the release identity table in [FINAL-GDD.md](FINAL-GDD.md#release-identity-the-student-fills-this-in-when-tagging). The G2/G3 Update version is kept as the baseline: [INITIAL-CONFIGURATION.md](INITIAL-CONFIGURATION.md).

The course's common manifest is [agent-config.json](../../agent-config.json) (schema `course-1`, every field of the course template). This document explains it.

## Changes since G2/G3 — December 16, 2026

| Change | Where |
| --- | --- |
| The customer model's job changed: in Pilot guess ordering it now picks one of 1–3 legal clues and voices it, and voices delivery reactions. It no longer decides accept/hesitate/decline. | §2, [LLM-DIALOGUE-SPEC.md](../../design/LLM-DIALOGUE-SPEC.md) v4.1 |
| New guess prompt (`guess_instruction()`, ≤ 1,100 bytes) and its own hash `guessPromptHash` in exports | §2.4 |
| Per-visit cap for guess dialogue: **5** calls (recommendation flow keeps 3/2). Process caps unchanged. | §2.6 |
| `pastExperience` and `guest.voice` sent on every guess call | §2.3 |
| New fallback reasons for guess turns: `illegal-clue`, `banned-content`, `input-cap`, `stale` on interruption | §2.5 |
| The local Agent teammate waits while its guest is speaking (LD-12) | §3 |
| Production team: **Design Lead** added with an origin note dated Dec 8 (role committed Dec 15, `fb538e7`); root course-format team now has three agents; Design and Tech revised after handoffs exposed weaknesses | §5 |
| Course manifest `agent-config.json` added at the repository root | top |
| December 15 live smoke of the guess dialogue recorded | §4 |

## 1. Runtime

- Godot 4.5.2 Standard, GDScript, native desktop. No Node or browser runtime. Run: `.\tools\run-godot.ps1` or open `godot/project.godot`.
- Modes: Personality Pilot (default; Nico/Theo/Ava) or Standard; guess ordering (Pilot default) or `--ordering=recommend`; **Scripted** guests (no network, no key) or **Agent** guests (optional model).
- Seats: P1 Keyboard or Agent teammate; P2 Keyboard, Gamepad or Agent teammate.

| File | Owns |
| --- | --- |
| [godot/scripts/game.gd](../../godot/scripts/game.gd) | Build string and schema, phase/day, deadlines, stock, ownership, cash, ledger, orders, target drinks, legal clue options, validation of every model reply, relationships |
| [godot/scripts/customer_provider.gd](../../godot/scripts/customer_provider.gd) | Prompts, HTTP request, caps, reservation, usage |
| [godot/scripts/conversation.gd](../../godot/scripts/conversation.gd) | Recommendation-flow turns and context (not the release mode) |
| [godot/scripts/agent.gd](../../godot/scripts/agent.gd) | Local Agent teammate policy |
| [godot/scripts/comparison.gd](../../godot/scripts/comparison.gd) | Seeded matched-delay schedule |
| [godot/data/drinks/menu.json](../../godot/data/drinks/menu.json) | Recipes, prices, unlock days, dialogue tags |
| [godot/data/rules/ordering.json](../../godot/data/rules/ordering.json) | Asks 3, ask cost 10 s, patience 110 s, tip rate 0.2, garnish penalty 0.25 |
| [godot/data/customers/](../../godot/data/customers/) | 21 guest profiles and `profile.schema.json` (personality, voice, memory limit) |

## 2. In-game agent: the customer voice

### 2.1 Purpose

Voice a guest in Pilot guess ordering: choose which of the engine's legal clues to reveal, say it in character, and react to the delivery. It has no tools and cannot change game state.

### 2.2 World state versus what the agent knows

| The world (game.gd) knows | The agent is given |
| --- | --- |
| The hidden target drink and tonight's menu | 1–3 offered clue options `{clueId, type, keyword}`, shuffled |
| Every guest's preferences and relationship record | This guest's personality, voice note and `pastExperience` (counts and banded recent outcomes) |
| Stock, cash, prices, tips, patience, the clock | Nothing |
| Earlier dialogue lines | Nothing (only the keywords already revealed on this order) |
| The outcome of a delivery | For a reaction: the engine's outcome (exact/close/wrong) and the moment (served/handed back) |

Never sent: the target or any drink name, the menu or candidate count, preferences, other guests, stock, prices, cash, tips, patience numbers, earlier lines, player identity, credentials. A test fails if any request body in a fake-provider Agent week contains them (LD-02).

### 2.3 Memory policy

No model memory. Each call is stateless. The engine builds `pastExperience` from `relationships[guest]` as it stood before this visit: `visits`, `familiarity`, `trust` (0–3) and up to `memory.maxEncounters` recent entries `{daysAgo, outcome, match, wait}`. It may shape tone and clue choice; it may not be narrated (memory words are rejected). Model lines are stored only as display text and never become history. No cross-week memory.

### 2.4 Model and prompt

- **Model:** chosen by the operator in the environment, never in code. The student's decision (Dec 15): requested `gpt-5.6-luna`, reasoning `none`. From the code (`customer_provider.gd:113`): JSON mode, `max_completion_tokens` 160, `store: false`. The resolved identifier is recorded only if the provider returns it (Dec 15 smoke: returned `gpt-5.6-luna`).
- **Endpoint:** OpenAI-compatible Chat Completions; optional `SIPDIARY_CHAT_COMPLETIONS_URL`.
- **System instruction:** `guess_instruction()` in `customer_provider.gd` (≤ 1,100 UTF-8 bytes, LD-19). Its sha256 is exported as `guessPromptHash`; each turn records `promptHash`. The recommendation flow uses `system_instruction()` and `prompt_template_hash()`.
- **Environment variables:** `SIPDIARY_API_KEY`, `SIPDIARY_MODEL`, `SIPDIARY_INPUT_USD_PER_MILLION`, `SIPDIARY_OUTPUT_USD_PER_MILLION`, optional `SIPDIARY_REASONING_EFFORT`, optional `SIPDIARY_CHAT_COMPLETIONS_URL`. The Windows helper `tools/configure-agent.ps1` stores the key encrypted locally. No key ships in the repository; development agents never read it.

### 2.5 Validation, failure modes and fallback

A reply is accepted only if: the `request_id` matches and the order has not changed; the keys are exactly `{request_id, clueId, line}` (clue) or `{request_id, line}` (reaction); the `clueId` was offered; the line is 1–120 characters on one line; it passes the guard (no digits, `$`, brackets, memory/promise/price words); it names no catalog drink in any common variant (LD-20); and it uses only the fact words of the chosen clue (LD-04 rule 6, LD-21).

| Named failure mode | Reason recorded | What the player sees |
| --- | --- | --- |
| No key or model configured | `missing-config` | Template line with the seeded clue |
| Attempt or money cap reached | `call-cap`, `reservation-cap` | Same |
| Request over the input bound | `input-cap` | Same |
| No reply within 3 s | `timeout` | Same |
| Network failure | `network-error` | Same |
| Bad JSON, wrong keys or types | `invalid-json` | Same |
| Clue not offered | `illegal-clue` | Same |
| Drink name, extra fact word, memory/price/promise word, too long | `banned-content` | Same |
| Reply for an order that moved on, or interrupted with E | `stale` | Same; on interruption the guest loses 10 s of patience |

There are no retries. For a reaction, the existing feedback text stays. Payment, tips and departure never wait for a reaction. With no key, an Agent week equals Scripted exactly (**verified** offline).

### 2.6 Limits

| Limit | Value | Source |
| --- | --- | --- |
| Deadline per call | 3 s (provider and engine) | `customer_provider.gd:116`, `Comparison.MAX_DELAY_MS` |
| Attempts per process | 84 | `customer_provider.gd:94` |
| Reserved spend per process | $0.25 (worst case 2,400 input + 160 output tokens per call at the configured rates) | `customer_provider.gd:90-94` |
| Tokens per call | 2,400 input (UTF-8 bytes of all messages + 128), 160 output | `customer_provider.gd:87`, `:113` |
| Guess calls per visit | 5 (greet, 3 asks, reaction) | `game.gd:77` |
| Recommendation calls per visit | 3 Pilot, 2 Standard | `game.gd:905` |
| Line length | 120 characters | `game.gd:78` |
| Automatic retries | 0 | — |
| Budget for a student-run live evaluation | stop before $2.00 billed in total | [LIVE-EVALUATION.md](../../evidence/LIVE-EVALUATION.md#bounded-initial-suite) |

Reservations are not refunded on errors and survive Back to Setup.

### 2.7 Logging

Each guess turn emits `guess_dialogue` with `turnKind`, offered `options` (shown order), `optionIndex`, `clueId`, `seededClueId`, `source` (model/template), `reason`, `validation`, `interrupted`, `templateEcho`, `repeatLine`, `latencyMs`, `usage`, `promptHash`; reactions add `moment`. Exports (F5/Save, schema 22) add build identity, configuration hash, `promptHash`, `guessPromptHash`, seeds, controllers and the ledger. No credentials. Unknown usage or model stays `null`. Exports go to Godot `user://`, outside Git.

### 2.8 Human override

The player can: choose Scripted guests (no model at all); press E during "…" to take the order now (costs that guest 10 s); pause; play on with the template line after any failure. The operator can remove the key or model to force fallback. The student sets the model, rates and when a live run happens.

### 2.9 Executable artifact

The extension artifact is the native **function-calling-style interface** in `godot/scripts/customer_provider.gd` (`messages()`, `guess_instruction()`, `preflight`) with engine validation in `game.gd` (`validate_guess_reply()`, `guess_reason()`). The common manifest is [agent-config.json](../../agent-config.json).

## 3. The local Agent teammate (not a model)

`godot/scripts/agent.gd` is a deterministic policy that sends the same inputs a player would. It reads public state only: revealed clue records, tonight's menu, recipes, positions. It never reads `targetDrink` or model lines. It asks while more than one drink fits, then takes the order and makes the first fitting drink; it waits while its guest's reply is pending (LD-12); it pours out handed-back glasses. It makes no network calls.

## 4. Evaluation

| Suite | Command or record | Last result |
| --- | --- | --- |
| Native domain, UI (synthetic input), pressure | `pwsh -File tools/test-godot.ps1` | Recorded on the working tree just before `39f004d` (Tech handoff, re-run by the coordinator): 877/0, 243/0, 21/0; WEEK cash 140/161/177, 21 payments each |
| Guess dialogue rules with fake replies | `godot/tests/guess_dialogue.gd` (inside the suite above) | Included above; fake-provider week 39/39 accepted, delayed 2.5 s: 0 interruptions |
| Team format | `python -m unittest discover -s tests -p "test_team_*.py"`, `python -m team validate` | Run in CI |
| CI | [.github/workflows/final.yml](../../.github/workflows/final.yml) (team + native Godot on Ubuntu; sole native workflow after December 19), [deterministic-tests.yml](../../.github/workflows/deterministic-tests.yml) (frozen Web reference) | Gold candidate `f08266f`: [Final](https://github.com/columbia-university-ai-games/final-annniway026/actions/runs/49982296489), [Native Godot checks](https://github.com/columbia-university-ai-games/final-annniway026/actions/runs/49982296460) and [Deterministic tests](https://github.com/columbia-university-ai-games/final-annniway026/actions/runs/49982296521) passed |
| Live smoke (student only) | Dec 15, v3 prompt: 21 turns, 21 accepted, 0 fallbacks, 1,103–2,257 ms, $0.0026 estimated; no close/wrong/fallback exercised | v4.1 live smoke **open** |
| Forced fallback | Offline tests cover timeout, caps, input cap, missing key | Live forced timeout for the recording **open** |
| Scripted vs Agent with players | Plan in LLM-DIALOGUE-SPEC §2 | **open** |

Limits: valid JSON and an offered clue id do not prove the line is good or in character; offline tests do not establish live-model, hardware or player acceptance.

## 5. Production agent team

The course tool reads `agent-team/`. Generated files (`agent-team/team.json`, `coverage-map.md`, `board.html`, `.claude/agents/team-*.md`, `.agents/skills/team-*/SKILL.md`) come from `python -m team render`. The original development-agent contracts and run evidence (H001, P08) stay in [dev-agent-history/](../../dev-agent-history/).

### 5.1 Role records

| Role | Executable artifact | Purpose | Context | Tools and permissions | Outputs | Recipient and handoff | Evaluation | Human approval boundary |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Design Lead** (origin note dated Dec 8; committed Dec 15) | [roles/design.md](../../agent-team/roles/design.md) → `.claude/agents/team-design.md`, `.agents/skills/team-design/SKILL.md` | Turn creator decisions and findings into testable rules before Tech builds | AGENTS.md, Final GDD/configuration, `design/` specs, tracker, playtest logs, `menu.json`, `ordering.json` (read only) | Read, search, write; writes `design/`, `docs/gdd/`, design handoffs; never `godot/` | Specs with rule IDs, sources, accepted and refused cases; GDD | Tech (design-to-tech note), student | QA checks the build against the spec; student accepts each spec | Student accepts or revises each spec before Tech starts |
| **Tech Lead** | [roles/tech.md](../../agent-team/roles/tech.md) → `.claude/agents/team-tech.md`, `.agents/skills/team-tech/SKILL.md` | Implement native systems; keep engine-owned state | AGENTS.md, task, spec, configuration, `godot/scripts`, `godot/tests` | Read, search, edit, write, shell; task-listed files only; no credentials, live calls, installs, push or merge | Code, tests, exact results and file hashes | QA (tech-to-qa note) | `tools/test-godot.ps1`; fresh-context QA review | Student accepts, revises or rejects; agents never merge |
| **QA** | [roles/qa.md](../../agent-team/roles/qa.md) → `.claude/agents/team-qa.md`, `.agents/skills/team-qa/SKILL.md` | Independent check of rules, refusals, accounting and the knowledge boundary | The spec, Tech's handoff and hashes, code and tests (read only) | Read, search, shell; no writes during review; never repairs its target | Review with blocking and minor findings, probes | Student (qa review note) | Findings reproducible from the cited evidence | Student decides what is fixed or accepted |
| Producer, Art, Narrative, BI, Release | student ([other-roles.md](../../agent-team/other-roles.md)) | — | — | — | — | — | — | Student |

Coverage map: [agent-team/coverage-map.md](../../agent-team/coverage-map.md). Shared model: the coding assistant's host model; resolved identifiers are recorded only when exposed.

### 5.2 Three-role chains with the student's decision on each handoff

| Chain | Design → Tech | Tech → QA | QA → student |
| --- | --- | --- | --- |
| T20 live guess dialogue | [2026-12-15-design-to-tech-t20.md](../../agent-team/handoffs/2026-12-15-design-to-tech-t20.md) ("Hand it to Tech.") | [2026-12-15-tech-to-qa-t20.md](../../agent-team/handoffs/2026-12-15-tech-to-qa-t20.md) ("Hand it to QA first.") | [2026-12-16-qa-t20-review.md](../../agent-team/handoffs/2026-12-16-qa-t20-review.md) ("Fix them all.") |
| Rule 6a handed-back glasses | [2026-12-16-design-to-tech-rb.md](../../agent-team/handoffs/2026-12-16-design-to-tech-rb.md) ("As recommended; hand it to Tech.") | [2026-12-16-tech-to-qa-rb.md](../../agent-team/handoffs/2026-12-16-tech-to-qa-rb.md) ("Hand it to QA.") | [2026-12-16-qa-rb-review.md](../../agent-team/handoffs/2026-12-16-qa-rb-review.md) ("Accept.") |
| T22 held-cup panels | [2026-12-16-design-to-tech-cup.md](../../agent-team/handoffs/2026-12-16-design-to-tech-cup.md) ("As recommended; hand it to Tech.") | [2026-12-16-tech-to-qa-cup.md](../../agent-team/handoffs/2026-12-16-tech-to-qa-cup.md) ("Hand it to QA first.") | [2026-12-16-qa-cup-review.md](../../agent-team/handoffs/2026-12-16-qa-cup-review.md) ("Fix the shadow and the legibility together.") |

The student's words are quoted from each note's Student decision section (translated from Chinese where marked there).

### 5.3 Agents revised because a handoff exposed a weakness

| Agent | Weakness, and the handoff that exposed it | Revision |
| --- | --- | --- |
| Design Lead | The specs cited the 2,400 input-token cap but never sized a request against the adapter's byte stand-in (UTF-8 bytes + 128). v4 grew the instruction to 1,412 bytes and added `guest.voice` on top of the v2 `pastExperience` entries. QA found 7 of 39 requests over the bound from Day 4 on ([QA T20 review, F1](../../agent-team/handoffs/2026-12-16-qa-t20-review.md)). | A rule that adds or enlarges anything sent to a model must state the worst-case request size against the bound and include an accepted worst case and a refused over-bound case; if it cannot fit, Design offers the student options instead of changing a cap itself. |
| Tech Lead | T22 tests checked layout rects only; the panel's drop shadow was painted outside its rect and tinted a dialogue card. Only QA's pixel check found it ([QA T22 review, Finding 1](../../agent-team/handoffs/2026-12-16-qa-cup-review.md)). Separately, the T20 review (F1 above) found Tech's fake-provider week never called the real `preflight`, so request size was never measured. | UI placement tests must check painted bounds, including style-box shadows and expand margins; tests for a new or changed model request must pass every request of a fake-provider week through the real `preflight`. |

The same edits also update the roles' document paths to the Final docs, so the coverage map's `revised` status is mechanical and is not by itself evidence; the instructions above are the evidence-based change. **Student decision, December 16, 2026, in the development chat:** "I accept two roles and commit everything locally first". Recorded as: both revisions accepted; committed locally (not yet pushed).

## 6. Preflight and reproducing the build

1. Install Godot 4.5.2 Standard.
2. From the repository root: `pwsh -File tools/test-godot.ps1` (add `-Godot <path>` if Godot is not on PATH). Expect zero failures.
3. Play: `.\tools\run-godot.ps1` or open `godot/project.godot` and press F5. Scripted guests need no key.
4. Optional Agent guests: set the environment variables in §2.4 (see [godot/README.md](../../godot/README.md#optional-agent-guests)). Each run may cost money.
5. Package: `godot --headless --path godot --export-pack "Windows Desktop" build/SipDiary2.pck` (an optimized executable needs export templates).

Browser build: deployed December 17 at <https://annniway026.github.io/Sip_Diary2/> (scripted guests); replaced December 19 by a build of `356169f`, which is newer than `gold`. A Windows release export from a clean clone at `gold` launches without errors (development agent, December 17). A clean-checkout run by someone else is **open**.

## 7. Open configuration items

| ID | Item | Needed |
| --- | --- | --- |
| FC-01 | Gold commit, tag and build string | Student |
| FC-02 | v4.1 live smoke with the LD-18 targets, including one close, one wrong and one interruption | Student-run, budgeted |
| FC-03 | Forced live timeout shown in the Gold recording | Student |
| FC-04 | Candidate CI run link | After the Gold push |
| FC-05 | Clean-checkout run by another person; browser build or a stated reason | Release check |
| FC-06 | Done: agent revisions accepted December 16; origin note accepted December 8 | — |
