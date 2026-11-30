# Dot-source to load the local Windows-user-encrypted credential into this process.
function Import-SipDiaryAgentEnvironment {
    $taskConfigPath = Join-Path $PSScriptRoot '..\.tools\agent-config.json'
    if (-not (Test-Path -LiteralPath $taskConfigPath)) { return }
    $taskConfig = Get-Content -LiteralPath $taskConfigPath -Raw | ConvertFrom-Json
    $taskKeyPath = Join-Path $PSScriptRoot '..\.tools\agent-key.dpapi'
    if (-not $env:SIPDIARY_API_KEY -and (Test-Path -LiteralPath $taskKeyPath)) {
        $taskSecret = (Get-Content -LiteralPath $taskKeyPath -Raw).Trim() | ConvertTo-SecureString
        $taskCredential = New-Object System.Management.Automation.PSCredential('SipDiary', $taskSecret)
        $env:SIPDIARY_API_KEY = $taskCredential.GetNetworkCredential().Password
    }
    foreach ($taskProperty in $taskConfig.PSObject.Properties) {
        if ($taskProperty.Name -in @('SIPDIARY_MODEL','SIPDIARY_INPUT_USD_PER_MILLION','SIPDIARY_OUTPUT_USD_PER_MILLION','SIPDIARY_REASONING_EFFORT','SIPDIARY_CHAT_COMPLETIONS_URL')) {
            if (-not [Environment]::GetEnvironmentVariable($taskProperty.Name, 'Process')) {
                [Environment]::SetEnvironmentVariable($taskProperty.Name, [string]$taskProperty.Value, 'Process')
            }
        }
    }
}
