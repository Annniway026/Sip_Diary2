# Native Godot implementation checks

Date: November 28, 2026 (America/New_York). Native build `godot-0.1.0`, export schema 19. These results apply to the current modified working tree, not an asserted clean committed release.

The creator confirmed **pure Godot/GDScript**, with two humans sharing one keyboard and keyboard + one P2 gamepad as the primary acceptance combinations. The native game does not launch Node.js, a browser, a JavaScript engine or a gameplay sidecar. The original Web implementation is preserved as a development reference.

## Local automated checks

Godot `4.5.2.stable.official.6ce3de25a`, Windows x86_64, Standard/Compatibility. The official portable engine was downloaded into ignored `.tools/godot`. No system installation or live model configuration was required.

Command: `tools/test-godot.ps1`. The wrapper imports resources, checks script errors as well as exit codes, runs the native suite and the actual scene's synthetic keyboard tests. It redirects test user data into `.tools/`.

| Check | Observed result |
| --- | --- |
| Native domain / parity suite | 157 assertions, 0 failures |
| Included Web comparison corpus | 29 snapshots, 0 differences in normalized phase, cash, stock, menu, confirmation, order/cup/seat, payment and ledger state |
| Native scene input smoke | 20 assertions, 0 failures; actual Godot key events, not a simulated DOM |
| Standard seven-day local Agent/Agent | 16,887 ticks; 21 paid visits, 7 receipts; $140 final cash; successful week; all used seats cleaned |
| Pilot seven-day local Agent/Agent | 16,941 ticks; 21 paid visits, 7 receipts; $207 final cash; successful week; all used seats cleaned |
| Resource loading | All 21 bundled customer profiles loaded; native bitmap font loaded |

The week runs use the same movement, navigation, collision, preparation, collection, delivery, cleaning and purchasing actions exposed to people, at 0.05 seconds/tick. They do not teleport cups to served state or directly assign sales. Separate narrow rule tests do place players at fixtures to isolate contention, wrong delivery, expiry and water cases; those are not represented as full gameplay runs.

The 29 reference snapshots were generated from the existing `p07-0.17.0` Web rules using `tools/generate-godot-fixtures.mjs`. Node is a **development-only fixture generator**, not a dependency of the native test runner or game. This corpus covers a Standard order through preparation, cross-player workstation processing, wrong/correct/duplicate delivery, washing, POS menu/close and next-day planning. It is not a claim of exhaustive differential equivalence for every possible input sequence.

Native checks additionally cover double confirmation and stale revisions, budget atomicity, simultaneous movement, diagonal normalization, independent action edges, missing gamepad neutral input, standard-pad decoding and combined keyboard/pad tick, same-frame cup contention, pass chaining rejection, correct customer/payment binding, deadline-before-delivery, multiple dirty cups, cross-day dirt, courtesy water, conversation owner/revision, verified history, bounded replies, pause buffering, timeouts/late results, usage validation, visit caps and credential exclusion. UI checks cover both planning cursors, typed quantities, approvals, movement, pause/held-control suppression, focus, laptop P2 aliases, right/left Shift isolation, POS priority, diary continuation, readable long-text paging and reset.

## Native rendering

Actual Godot Compatibility rendering used `OpenGL 3.3`, Intel Graphics driver `32.0.101.8801`. Setup, planning, service, POS, diary, day receipt and result were captured and visually inspected. These are real engine renders from deliberately prepared **UI fixtures**, not human playtest screenshots and not evidence of a successfully played week.

- [Setup](godot/setup.png)
- [Planning](godot/planning.png)
- [Service / pixel scene and owned dialogue](godot/service.png)
- [POS](godot/pos.png)
- [Diary](godot/diary.png)
- [Daily receipt](godot/settlement.png)
- [Result](godot/result.png)

Window requests of **960×540, 1366×768 and 1920×1080** produced those actual window sizes, a stable 960×540 logical viewport, and integer stretch mode. The 2560×1440 request was **clamped by the desktop to 1924×1175**; true 2560×1440 display acceptance remains pending. Captures are logical viewport images and do not establish the appearance of the external operating-system window border/letterbox area.

The initial art uses project-owned bitmap glyphs, palette, hard-edged panels, numbered/shape-coded player markers, simple discrete character animation and pixel-drawn fixtures. Final creator approval of art quality and real two-person readability remains pending.

## Packaging

The checked-in Windows export preset successfully produced an ignored native PCK excluding tests/captures and including all customer JSON and font resources. The local development package pairs it with the official portable Godot executable renamed `godot/build/SipDiary2.exe`.

The executable was started hidden in headless mode with `--verify-pack`, using its adjacent PCK rather than a source-project argument. It printed **`PACK BOOT: 21 profiles, native font=true`** and exited 0. This verifies package/resource startup. It is a native development package using the editor-capable Godot binary; an optimized production-template release and a complete seven-day run inside that distribution package are not claimed.

An additional ad hoc boot command using a relative log path crashed inside the restricted environment. Repeating the final package check with an absolute workspace log path and isolated APPDATA succeeded (exit 0). The run/test helpers use workspace log paths; the play helper also isolates user data. This observed engine/environment issue is not a passed test of writing outside the workspace.

The source project opens in Godot with F5, or `tools/run-godot.ps1`. The PCK can also be run with `godot --main-pack godot/build/SipDiary2.pck`. Binaries/build outputs are local artifacts and are ignored by Git.

## Remaining acceptance

- Two actual humans using one keyboard; simultaneous actions, keyboard ghosting, planning clarity and a complete week.
- Actual keyboard + gamepad mapping, device exclusivity, deadzone/drift, disconnect/reconnect and held buttons during focus/pause transitions. The automated pad snapshot is not hardware evidence.
- Real model success, genuine token/cost accounting and latency. The native optional HTTP adapter is implemented; no paid calls were made. Missing configuration and mock lifecycle behavior are covered.
- Creator visual/readability approval, actual 2560×1440 display, optimized template-based release and remote CI run.

No instructor approval, external-participant playtest or physical-device pass is inferred from automated results. See [native run/control instructions](../godot/README.md) and [migration matrix](../docs/gdd/GODOT-MIGRATION.md).
