param(
    [string]$Godot = "",
    [string]$ComparisonFile = ""
)
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskGameArgs = @()
if ($ComparisonFile) {
    $taskComparisonPath = (Resolve-Path -LiteralPath $ComparisonFile).ProviderPath
    if (-not (Test-Path -LiteralPath $taskComparisonPath -PathType Leaf)) {
        throw 'ComparisonFile must point to a comparison JSON file.'
    }
    $taskGameArgs = @('--', "--comparison=$taskComparisonPath")
}
. (Join-Path $PSScriptRoot 'agent-environment.ps1')
Import-SipDiaryAgentEnvironment
if (-not $Godot) {
    $taskPortable = Join-Path $taskRoot '.tools\godot\Godot_v4.5.2-stable_win64.exe'
    if (Test-Path -LiteralPath $taskPortable) { $Godot = $taskPortable }
    else { $Godot = (Get-Command godot -ErrorAction Stop).Source }
}
$taskPreviousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $taskRoot '.tools\play-user-data'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    & $Godot --path (Join-Path $taskRoot 'godot') --log-file (Join-Path $taskRoot '.tools\play.log') @taskGameArgs
}
finally {
    $env:APPDATA = $taskPreviousAppData
}
