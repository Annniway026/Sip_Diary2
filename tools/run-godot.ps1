param([string]$Godot = "")
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
if (-not $Godot) {
    $taskPortable = Join-Path $taskRoot '.tools\godot\Godot_v4.5.2-stable_win64.exe'
    if (Test-Path -LiteralPath $taskPortable) { $Godot = $taskPortable }
    else { $Godot = (Get-Command godot -ErrorAction Stop).Source }
}
$taskPreviousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $taskRoot '.tools\play-user-data'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    & $Godot --path (Join-Path $taskRoot 'godot') --log-file (Join-Path $taskRoot '.tools\play.log')
}
finally {
    $env:APPDATA = $taskPreviousAppData
}
