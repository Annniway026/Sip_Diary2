param([string]$Godot = "")
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
if (-not $Godot) {
    $taskPortable = Join-Path $taskRoot '.tools\godot\Godot_v4.5.2-stable_win64_console.exe'
    if (Test-Path -LiteralPath $taskPortable) { $Godot = $taskPortable }
    else { $Godot = (Get-Command godot -ErrorAction Stop).Source }
}
$taskLogs = Join-Path $taskRoot '.tools'
New-Item -ItemType Directory -Force $taskLogs | Out-Null
$env:APPDATA = Join-Path $taskLogs 'user-data'
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
$taskImport = & $Godot --headless --path (Join-Path $taskRoot 'godot') --log-file (Join-Path $taskLogs 'import.log') --editor --import --quit 2>&1
$taskImport | Out-File -LiteralPath (Join-Path $taskLogs 'import-output.txt') -Encoding utf8
if ($LASTEXITCODE -ne 0 -or ($taskImport -match 'SCRIPT ERROR:|^ERROR:')) { $taskImport; throw 'Godot import failed.' }
$taskRunners = @('run_tests.gd','ui_smoke.gd','pressure_review.gd')
# The two earlier modes are checked only while their folder exists.
if (Test-Path -LiteralPath (Join-Path $taskRoot 'godot\tests\legacy')) { $taskRunners += 'legacy/run_legacy_tests.gd','legacy/run_legacy_ui.gd','legacy/run_legacy_pressure.gd' }
foreach ($taskRunner in $taskRunners) {
    $taskArguments = @()
    if ($taskRunner -in @('ui_smoke.gd','legacy/run_legacy_ui.gd')) {
        $taskArguments = @('--', '--comparison=res://tests/fixtures/p08-comparison.json')
    }
    $taskOutput = & $Godot --headless --path (Join-Path $taskRoot 'godot') --log-file (Join-Path $taskLogs "$(Split-Path -Leaf $taskRunner).log") --script "res://tests/$taskRunner" @taskArguments 2>&1
    $taskOutput | Out-File -LiteralPath (Join-Path $taskLogs "$(Split-Path -Leaf $taskRunner).txt") -Encoding utf8
    $taskOutput
    if ($LASTEXITCODE -ne 0 -or ($taskOutput -match 'SCRIPT ERROR:|^ERROR:|FAIL:')) { throw "Godot checks failed: $taskRunner" }
}
