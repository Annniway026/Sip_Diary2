param([switch]$Live)
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
if ($Live) {
    . (Join-Path $PSScriptRoot 'agent-environment.ps1')
    Import-SipDiaryAgentEnvironment
}
$taskEngine = Join-Path $taskRoot '.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
$taskPreviousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $taskRoot '.tools/ava-history-user-data'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    $taskArgs = @('--', '--dry-run')
    if ($Live) { $taskArgs = @() }
    $taskOutput = & $taskEngine --headless --path (Join-Path $taskRoot 'godot') --log-file (Join-Path $taskRoot '.tools/ava-history-pair.log') --script res://tests/legacy/history_pair_ava.gd @taskArgs 2>&1
    $taskOutput
    if ($LASTEXITCODE -ne 0 -or ($taskOutput -match 'SCRIPT ERROR:|^ERROR:|FAIL:')) { throw 'Ava history pair failed; preserve report/log. No automatic retry.' }
} finally { $env:APPDATA = $taskPreviousAppData }
