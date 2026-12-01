# SipDiary 2

A two-player cooperative bar-management game, built in Godot/GDScript.

## Project

[Current submission status](SipDiary2/SUBMISSION-STATUS.md): godot-0.3.0/schema 21, source d0cf4f7; H001 creator acceptance and **12 accepted model replies** are recorded: 10 from the November 28 smoke plus one each from [HPAIR-01](SipDiary2/evidence/HISTORY-PAIR-2026-11-30.md) and [HPAIR-02](SipDiary2/evidence/AVA-HISTORY-PAIR-2026-11-30.md). The course CI patch was pushed to `main` in [62e5f23](https://github.com/columbia-university-ai-games/final-annniway026/commit/62e5f23d185ad4cdb7d040c1523d2f6db97473cb); its remote Actions result has not been checked. G2/G3 instructor decisions remain unrecorded.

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

The root [course production team](agent-team/README.md) now contains SipDiary 2 Tech Lead and QA roles plus course-format indexes of the original H001 evidence. This local adaptation follows the project import; historical nested reports retain their recorded status. It does not establish gate acceptance. Project workflows inside `SipDiary2/.github/` are preserved as source and are not active root GitHub workflows.

## Continuous integration

The root [Final workflow](.github/workflows/final.yml) runs on every pull request, pushes to `main`, and manual dispatch. Its independent `native` job downloads the pinned Godot 4.5.2 Standard engine and runs the project's existing `SipDiary2/tools/test-godot.ps1` entrypoint: import, domain tests, synthetic scene tests with the seeded P08 comparison fixture, and pressure regressions. It uses no model credentials or live customer calls. Import/runtime errors and failed assertions fail the job; logs are uploaded even when checks fail. The course agent-team checks remain in the separate `final` job.

Local verification and review are recorded in [the CI handoff](SipDiary2/agent-team/handoffs/course-ci.md). The CI patch is already on course `main` in [62e5f23](https://github.com/columbia-university-ai-games/final-annniway026/commit/62e5f23d185ad4cdb7d040c1523d2f6db97473cb). Its remote Actions result has not been checked or linked; local verification is not remote CI evidence.

## Course team tooling

Course tooling reads the adapted [root roles and handoffs](agent-team/README.md); run `python -m team validate` and `python -m team render` after source edits. The [course tool guide](team/README.md) defines the format. Original contracts, launcher and run evidence remain in `SipDiary2/agent-team/`. Root generated artifacts are local until committed; the December 5 third-agent/origin-note and actual production-chain requirements remain outstanding.

## Classmates' repositories

Read classmates' repositories on GitHub. Keep their tools and your coding assistant out of any clone of their repository, since its code and agent files would run on your machine.

## Handing in

Your last push to `main` before each recording deadline is what the course reviews. Gate decisions appear in the "Gate decisions" issue.
