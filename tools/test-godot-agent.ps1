param([string]$Godot = '', [switch]$Direct)
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'agent-environment.ps1')
Import-SipDiaryAgentEnvironment
if (-not $Godot) { $Godot = Join-Path $taskRoot '.tools\godot\Godot_v4.5.2-stable_win64_console.exe' }
$taskPreviousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $taskRoot '.tools\agent-test-user-data'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    $taskProbeArgs = @()
    if ($Direct) { $taskProbeArgs = @('--', '--direct') }
    $taskOutput = & $Godot --headless --path (Join-Path $taskRoot 'godot') --log-file (Join-Path $taskRoot '.tools\agent-live.log') --script res://tests/legacy/agent_live.gd @taskProbeArgs 2>&1
    $taskOutput
    if ($LASTEXITCODE -ne 0 -or ($taskOutput -match 'SCRIPT ERROR:|^ERROR:|FAIL:')) { throw 'Live guest test failed. See .tools/agent-live-report.json and agent-live.log.' }
} finally { $env:APPDATA = $taskPreviousAppData }
