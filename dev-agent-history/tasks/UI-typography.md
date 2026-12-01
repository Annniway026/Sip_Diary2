# Typography and compact dialogue · 2026-11-30

Creator requests: reference SipDiary1 typography; rebuild SipDiary2 text without forced all-uppercase; simplify conversation boxes to core dialogue and key choices; make boxes smaller.

Scope: main.gd presentation, affected UI smoke tests, godot README, task/handoff/run artifacts. Existing Noto Sans SC font is already in godot/assets/sipdiary/fonts. SipDiary1 reference ../Midterm/cocos-last-call-week/assets/scripts/LastCallApp.ts loads fonts/noto-sans-sc for both native font slots (lines131–134), and matching bundled font/license available. Do not change gameplay/providers.

Acceptance:
- Readable mixed-case native typography matching existing SipDiary1 sans-serif; no forced uppercase. Rewrite authored interface labels with sentence/title case; preserve key acronyms, IDs, and literal engine dialogue/memory. Proportional font wrapping and layout based on measured width, no clipping.
- Compact floating boxes show current dialogue content and legal key choices. Remove old decorative title/header, repeated player transcript pane, filler instructions and private/debug details. Ownership remains distinguishable with small P1/P2/key cue only as necessary. Memory still accessible via diary or concise paging without crowding.
- Box dimensions materially smaller than prior340x206; two simultaneous readable exchanges, pending/confirm and pagination usable; guest patience strip remains visible.
- Preserve legal/pending/stale rules and modal click suppression; run native script and render setup/planning/service dual/long dialogue/settlement checks; fresh reviewer edits nothing. No live models, credentials, installations, publishing.

Sources: creator request overrides earlier layout; INITIAL-GDD202/212/236/321–335 and INITIAL-CONFIGURATION current native/pilot (continuous simultaneous service and readable bounded dialogue, authoritative outcomes, essential state); current godot README controls.

Existing tree extensively dirty, including previous UI work. Snapshots under dev-agent-history/runs/ui-type are authoritative task baselines. No creator acceptance invented. Model resolved IDs unavailable.
