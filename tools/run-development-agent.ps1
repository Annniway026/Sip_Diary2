#Requires -Version 7.0
param(
    [Parameter(Mandatory)][ValidateSet('implementation','reviewer')][string]$Role,
    [Parameter(Mandatory)][string]$TaskFile,
    [ValidateRange(1,1800)][int]$TimeoutSeconds = 600,
    [switch]$PrepareOnly
)
$ErrorActionPreference = 'Stop'
$taskRoot = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
function Resolve-ProjectFile([string]$Path) {
    $resolved = [IO.Path]::GetFullPath((Join-Path $taskRoot $Path))
    if (-not $resolved.StartsWith($taskRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) { throw 'Input must be inside this project.' }
    if (-not (Test-Path -LiteralPath $resolved -PathType Leaf)) { throw "Missing input: $Path" }
    if ($resolved -match '[\\/]\.tools[\\/]|[\\/]\.git[\\/]') { throw 'Private/tool-state input is prohibited.' }
    return $resolved
}
$taskManifestPath = Resolve-ProjectFile 'dev-agent-history/manifest.json'
$taskManifest = Get-Content -LiteralPath $taskManifestPath -Raw | ConvertFrom-Json
$taskContract = Resolve-ProjectFile $taskManifest.roles.$Role.contract
$taskInput = Resolve-ProjectFile $TaskFile
$taskInstructions = Resolve-ProjectFile 'AGENTS.md'
$taskRunId = (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '-' + $Role + '-' + [guid]::NewGuid().ToString('N').Substring(0,8)
$taskRunDir = Join-Path $taskRoot "dev-agent-history/runs/$taskRunId"
New-Item -ItemType Directory -Path $taskRunDir -Force | Out-Null
$taskPrompt = @"
Execute the assigned $Role task in this repository. Follow the role and project instructions below. Use no network/apps/credentials or live customer calls. Do not delegate. Model inference by this development invocation is permitted. Never merge or fabricate human decisions. For review, report to stdout only; do not edit any files or run cache-writing tests.

PROJECT:
$(Get-Content -LiteralPath $taskInstructions -Raw)

MANIFEST:
$(Get-Content -LiteralPath $taskManifestPath -Raw)

ROLE:
$(Get-Content -LiteralPath $taskContract -Raw)

TASK:
$(Get-Content -LiteralPath $taskInput -Raw)
"@
$taskPrompt | Set-Content -LiteralPath (Join-Path $taskRunDir 'prompt.txt') -Encoding utf8
$taskRecord = [ordered]@{
    runId=$taskRunId; role=$Role; configVersion=$taskManifest.version
    startedUtc=[DateTime]::UtcNow.ToString('o'); mode=$(if($PrepareOnly){'prepared-only'}else{'running'})
    model='host default; resolved identifier only if exposed in events'; timeoutSeconds=$TimeoutSeconds
    sandbox=$taskManifest.roles.$Role.sandbox; attempts=1
    inputs=@($taskInstructions,$taskManifestPath,$taskContract,$taskInput) | ForEach-Object { @{path=[IO.Path]::GetRelativePath($taskRoot,$_);sha256=(Get-FileHash -LiteralPath $_ -Algorithm SHA256).Hash} }
}
$taskRecord | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $taskRunDir 'run.json') -Encoding utf8
if ($PrepareOnly) { Write-Output "Prepared only (no agent/model call): $taskRunDir"; exit 0 }
$taskProcess = $null
try {
    $taskExecutable = (Get-Command codex -CommandType Application -ErrorAction Stop).Source
    $taskStart = [Diagnostics.ProcessStartInfo]::new()
    $taskStart.FileName=$taskExecutable; $taskStart.WorkingDirectory=$taskRoot
    $taskStart.UseShellExecute=$false; $taskStart.CreateNoWindow=$true
    $taskStart.RedirectStandardInput=$true; $taskStart.RedirectStandardOutput=$true; $taskStart.RedirectStandardError=$true
    foreach ($taskArg in @('exec','--ephemeral','--json','--color','never','--sandbox',$taskManifest.roles.$Role.sandbox,'-c','approval_policy="never"','--output-last-message',(Join-Path $taskRunDir 'final.md'),'-')) { $taskStart.ArgumentList.Add($taskArg) }
    $taskProcess=[Diagnostics.Process]::new(); $taskProcess.StartInfo=$taskStart
    if (-not $taskProcess.Start()) { throw 'Codex did not start.' }
    $taskOut=$taskProcess.StandardOutput.ReadToEndAsync(); $taskErr=$taskProcess.StandardError.ReadToEndAsync()
    $taskProcess.StandardInput.Write($taskPrompt); $taskProcess.StandardInput.Close()
    if (-not $taskProcess.WaitForExit($TimeoutSeconds*1000)) {
        $taskProcess.Kill($true); $taskProcess.WaitForExit(); $taskRecord.mode='timeout'
    } else { $taskRecord.mode=if($taskProcess.ExitCode -eq 0){'completed'}else{'failed'} }
    $taskOut.GetAwaiter().GetResult() | Set-Content -LiteralPath (Join-Path $taskRunDir 'events.jsonl') -Encoding utf8
    $taskErr.GetAwaiter().GetResult() | Set-Content -LiteralPath (Join-Path $taskRunDir 'stderr.txt') -Encoding utf8
    $taskRecord.exitCode=$taskProcess.ExitCode
} catch { $taskRecord.mode='failed'; $taskRecord.error=$_.Exception.Message }
finally {
    $taskRecord.finishedUtc=[DateTime]::UtcNow.ToString('o')
    $taskRecord | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $taskRunDir 'run.json') -Encoding utf8
    if ($taskProcess) { $taskProcess.Dispose() }
}
Write-Output "Development agent $($taskRecord.mode): $taskRunDir"
if ($taskRecord.mode -ne 'completed') { throw "Agent did not complete: $($taskRecord.mode). Inspect run.json and stderr.txt." }
