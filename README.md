# SipDiary 2

A two-player cooperative bar-management game, built in Godot/GDScript.

## Project

- [Full project README](SipDiary2/README.md) and [native game instructions](SipDiary2/godot/README.md)
- [GDD](SipDiary2/INITIAL-GDD.md), [configuration](SipDiary2/INITIAL-CONFIGURATION.md), and [G2/G3 review status](SipDiary2/G2-G3-REVIEW.md)
- [Production tracker](SipDiary2/PRODUCTION-TRACKER.md), [weekly PPP](SipDiary2/production/PPP-2026-11-28.md), and [risks](SipDiary2/RISK-REGISTER.md)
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

The root course team tooling remains available below. This import does not initialize a new team, record student decisions, or establish gate acceptance. Project workflows inside `SipDiary2/.github/` are preserved as source and are not active root GitHub workflows. The root course workflow is unchanged.

## Course team tooling

The course starter can initialize its root agent-team structure with `python -m team init`. Its guide is in [team/README.md](team/README.md). The project's existing development team remains in `SipDiary2/agent-team/`.

## Classmates' repositories

Read classmates' repositories on GitHub. Keep their tools and your coding assistant out of any clone of their repository, since its code and agent files would run on your machine.

## Handing in

Your last push to `main` before each recording deadline is what the course reviews. Gate decisions appear in the "Gate decisions" issue.
