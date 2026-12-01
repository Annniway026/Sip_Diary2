# Course CI — implementation to independent review

Date: November 30, 2026 (America/New_York). Task: [course-ci](../tasks/course-ci.md). Sender: Codex desktop parent, implementation role v1.0.0. Exact serving model/reasoning identifiers unavailable. Course base `f88795f`, initially clean; imported game source `d0cf4f7`.

## Change and acceptance

The active root `.github/workflows/final.yml` now has an independent Ubuntu `native` job for every PR, main push and manual dispatch. It downloads the existing pinned Godot 4.5.2 Standard release and invokes `SipDiary2/tools/test-godot.ps1` with explicit engine path, from `SipDiary2`. The placeholder echo is removed. The existing team job remains. Read-only contents permission and non-persistent checkout credentials apply; no secrets or live customer calls. Native import and suite logs are uploaded with `always()` on failure or success. README documents the active entrypoint and limits.

Game source, tests, runner, team tooling and generated team files are unchanged. An engine-generated `sip-pixel.png.import` change during the fresh import was restored to its clean starting version; it is not part of the patch.

## Sender verification

From course `SipDiary2`, `pwsh -File tools/test-godot.ps1 -Godot C:\Users\anniw\CU\Fall2026\GAME\SipDiary_2\.tools\godot\Godot_v4.5.2-stable_win64_console.exe`: exit 0, Godot `4.5.2.stable.official.6ce3de25a`; import passed; domain **377/0**, synthetic scene **85/0**, pressure **21/0**. Standard week: 16,887 ticks / 21 payments / $140, Successful week. Pilot: 17,067 ticks / 21 payments / $161, Successful week. Ignored raw logs: `SipDiary2/.tools/import-output.txt`, `run_tests.gd.txt`, `ui_smoke.gd.txt`, `pressure_review.gd.txt`.

From course root, `python -m unittest discover -s tests -p test_team_ci.py -v`: exit 0, **4 tests passed** (read-only token, credential-free checkout, no secrets, no privileged PR event). Both checkouts were additionally inspected for `persist-credentials: false`.

Full course tooling attempt: `python -m unittest discover -s tests -p test_team_*.py -q`: **111 tests, 1 failure, 6 errors** under local Windows Python 3.15. The six errors are `WinError 1314` creating symlinks. The failure is `NoTeamTests.test_no_agent_team_exits_zero`, whose subprocess reports no Git repository in its temporary directory. This is a local failing result, not proof of Linux CI status; no tooling/test changes were made to hide it. Linux/Python 3.12 remains to be verified remotely.

`python -m team validate` and `python -m team render --today from-team-json`: exit 0, both report `no agent-team/ yet; run python -m team init`. The root course team is not initialized by this CI task; the imported game's team remained under `SipDiary2/agent-team/` (now `dev-agent-history/`). A green team job does not establish course team configuration completeness.

`git diff --check`: exit 0. No YAML/actionlint parser is installed locally; workflow structure is subject to independent source review and eventual Actions validation. The engine release download, Ubuntu execution, artifact upload and remote GitHub run were not exercised locally. No dependencies installed, credentials read, live models called, push, merge or publication performed.

## Independent review request

Inspect manifest/reviewer contract, task, root workflow/README diff and unchanged runner. Verify path resolution, triggers, failure propagation, all three suites/P08 fixture, artifact paths and permissions. Review only; do not repair the target. Return blockers for sender correction and re-review. Sender's native test result is not an independently reproduced run. Actual GitHub execution remains pending after review.

## Decisions

Independent review completed by fresh-context `/root/course_ci_review` on November 30. No blocking or should-fix findings; reviewer recommends accepting the CI patch. Creator accept/revise/reject: not recorded. Remote CI URL/SHA: not yet produced for this patch.

The reviewer inspected the four scoped files, unchanged runner/nested workflow and course guidance; verified base `f88795f8effd825b6d627fe23cbe0e765e92234c` and the four-file status. Acceptance passed by source inspection for triggers, independent native job, pinned engine/imported path, failure propagation/P08 fixture, permissions and log paths. Independently reproduced `python -B -m unittest discover -s tests -p test_team_ci.py -v` (exit 0, 4 passed) and `git diff --check` (exit 0). No repairs were made by the reviewer. Native results remain sender-run evidence; remote Ubuntu/download/artifact execution and the full tooling suite were not independently reproduced. The reviewer retained the Windows tooling failures and absent root team configuration as disclosed limitations, not hidden successes. This paragraph records the returned review; workflow, README, task and runner were unchanged after it.
