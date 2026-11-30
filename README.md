# SipDiary 2

A two-player cooperative bar-management game, built in Godot/GDScript.

## Project

[Current submission status](SipDiary2/SUBMISSION-STATUS.md): godot-0.3.0/schema 21, source d0cf4f7; H001 creator acceptance and ten-call model smoke recorded. Course CI repair is local/reviewed; remote main/run and G2/G3 decisions remain unverified.

- [Full project README](SipDiary2/README.md) and [native game instructions](SipDiary2/godot/README.md)
- [GDD](SipDiary2/INITIAL-GDD.md), [configuration](SipDiary2/INITIAL-CONFIGURATION.md), and [G2/G3 review status](SipDiary2/G2-G3-REVIEW.md)
- [Production tracker](SipDiary2/PRODUCTION-TRACKER.md), [weekly PPP](SipDiary2/production/PPP-2026-11-30.md), and [risks](SipDiary2/RISK-REGISTER.md)
- [Existing development-agent contracts and evidence](SipDiary2/agent-team/)

## Run the game

Open `SipDiary2/godot/project.godot` in Godot 4.5.2 and press F5. On Windows, from this repository root:

```powershell
pwsh -File SipDiary2/tools/run-godot.ps1
pwsh -File SipDiary2/tools/test-godot.ps1
```

The current game is native Godot. The Web prototype is historical reference.

## Repository provenance

Imported from [Annniway026/Sip_Diary2](https://github.com/Annniway026/Sip_Diary2), commit `d0cf4f720aad061bf76df8ce2b54ea3167d775f7`, under `SipDiary2/`, preserving its Git history. The course starter remains at the repository root. Uncommitted local files are not included.

The root course team tooling remains available below. This import does not initialize a new team, record student decisions, or establish gate acceptance. Project workflows inside `SipDiary2/.github/` are preserved as source and are not active root GitHub workflows.

## Continuous integration

The root [Final workflow](.github/workflows/final.yml) runs on every pull request, pushes to `main`, and manual dispatch. Its independent `native` job downloads the pinned Godot 4.5.2 Standard engine and runs the project's existing `SipDiary2/tools/test-godot.ps1` entrypoint: import, domain tests, synthetic scene tests with the seeded P08 comparison fixture, and pressure regressions. It uses no model credentials or live customer calls. Import/runtime errors and failed assertions fail the job; logs are uploaded even when checks fail. The course agent-team checks remain in the separate `final` job.

Local verification and review are recorded in [the CI handoff](SipDiary2/agent-team/handoffs/course-ci.md). A passing remote run must be linked after this change reaches GitHub; local verification is not remote CI evidence.

## Course team tooling

The course starter can initialize its root agent-team structure with `python -m team init`. Its guide is in [team/README.md](team/README.md). The project's existing development team remains in `SipDiary2/agent-team/`.

## Classmates' repositories

Read classmates' repositories on GitHub. Keep their tools and your coding assistant out of any clone of their repository, since its code and agent files would run on your machine.

## Handing in

Your last push to `main` before each recording deadline is what the course reviews. Gate decisions appear in the "Gate decisions" issue.
