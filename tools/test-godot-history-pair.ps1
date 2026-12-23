param([switch]$Live, [switch]$NetworkRerun)
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
if ($Live) {
    . (Join-Path $PSScriptRoot 'agent-environment.ps1')
    Import-SipDiaryAgentEnvironment
}
$taskEngine = Join-Path $taskRoot '.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
$taskPreviousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $taskRoot '.tools/history-pair-user-data'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    $taskArgs = @('--', '--dry-run')
    if ($Live) { $taskArgs = @() }
    if ($NetworkRerun) {
        if (-not $Live) { throw 'NetworkRerun requires explicit Live.' }
        $taskArgs = @('--', '--network-rerun')
    }
    $taskOutput = & $taskEngine --headless --path (Join-Path $taskRoot 'godot') --log-file (Join-Path $taskRoot '.tools/history-pair.log') --script res://tests/legacy/history_pair.gd @taskArgs 2>&1
    $taskOutput
    if ($LASTEXITCODE -ne 0 -or ($taskOutput -match 'SCRIPT ERROR:|^ERROR:|FAIL:')) { throw 'History pair failed; preserve .tools/history-pair-*.json and log. Do not automatically rerun live.' }
} finally { $env:APPDATA = $taskPreviousAppData }
