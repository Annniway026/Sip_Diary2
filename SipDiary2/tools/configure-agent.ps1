param([switch]$Console)
$ErrorActionPreference = 'Stop'
$taskLocal = Join-Path $PSScriptRoot '..\.tools'
New-Item -ItemType Directory -Force $taskLocal | Out-Null
$taskSecret = $null
if ($Console) {
    $taskSecret = Read-Host 'OpenAI API key (hidden)' -AsSecureString
} else {
    Add-Type -AssemblyName System.Windows.Forms
    $taskForm = New-Object Windows.Forms.Form
    $taskForm.Text = 'SipDiary - OpenAI API key'
    $taskForm.Width = 520; $taskForm.Height = 205
    $taskForm.StartPosition = 'CenterScreen'; $taskForm.FormBorderStyle = 'FixedDialog'
    $taskForm.MaximizeBox = $false; $taskForm.MinimizeBox = $false
    $taskLabel = New-Object Windows.Forms.Label
    $taskLabel.Text = "Enter your OpenAI API key. Model: gpt-5.6-luna.`r`nSaved encrypted for this Windows user in .tools (Git ignored)."
    $taskLabel.SetBounds(15,15,475,42)
    $taskInput = New-Object Windows.Forms.TextBox
    $taskInput.UseSystemPasswordChar = $true; $taskInput.SetBounds(15,65,475,26)
    $taskSave = New-Object Windows.Forms.Button
    $taskSave.Text = 'Save key'; $taskSave.SetBounds(285,110,95,28)
    $taskSave.DialogResult = [Windows.Forms.DialogResult]::OK
    $taskCancel = New-Object Windows.Forms.Button
    $taskCancel.Text = 'Cancel'; $taskCancel.SetBounds(390,110,95,28)
    $taskCancel.DialogResult = [Windows.Forms.DialogResult]::Cancel
    $taskForm.Controls.AddRange(@($taskLabel,$taskInput,$taskSave,$taskCancel))
    $taskForm.AcceptButton = $taskSave; $taskForm.CancelButton = $taskCancel
    if ($taskForm.ShowDialog() -eq [Windows.Forms.DialogResult]::OK -and $taskInput.Text.Trim()) {
        $taskSecret = ConvertTo-SecureString $taskInput.Text.Trim() -AsPlainText -Force
    }
    $taskInput.Clear(); $taskForm.Dispose()
}
if (-not $taskSecret -or $taskSecret.Length -eq 0) { exit 1 }
$taskSecret | ConvertFrom-SecureString | Set-Content -LiteralPath (Join-Path $taskLocal 'agent-key.dpapi') -Encoding ascii
@{
    SIPDIARY_MODEL = 'gpt-5.6-luna'
    SIPDIARY_INPUT_USD_PER_MILLION = '0.20'
    SIPDIARY_OUTPUT_USD_PER_MILLION = '1.20'
    SIPDIARY_REASONING_EFFORT = 'none'
    SIPDIARY_CHAT_COMPLETIONS_URL = 'https://api.openai.com/v1/chat/completions'
} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $taskLocal 'agent-config.json') -Encoding utf8
Write-Output 'SipDiary credential saved (Windows user encryption). No API call made.'
