param(
    [string]$PythonPath = ""
)

$ProjectRoot = $PSScriptRoot

if ([string]::IsNullOrWhiteSpace($PythonPath)) {
    $Candidates = @(
        (Join-Path $ProjectRoot ".venv\Scripts\python.exe"),
        (Join-Path $ProjectRoot ".venv-1\bin\python.exe")
    )
    $PythonPath = $Candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}

if ([string]::IsNullOrWhiteSpace($PythonPath) -or -not (Test-Path $PythonPath)) {
    throw "Python was not found. Pass -PythonPath with the project's Python executable."
}

$TaskName = "Sashakt Naukri Daily Outreach"
$Action = New-ScheduledTaskAction `
    -Execute $PythonPath `
    -Argument "-m app.main --production" `
    -WorkingDirectory $ProjectRoot
$Trigger = New-ScheduledTaskTrigger -Daily -At ([datetime]::Today.AddHours(9).AddMinutes(30))
$Principal = New-ScheduledTaskPrincipal `
    -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) `
    -LogonType Interactive `
    -RunLevel Limited
$Settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew

Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $Action `
    -Trigger $Trigger `
    -Principal $Principal `
    -Settings $Settings `
    -Description "Run Sashakt Naukri outreach daily at 9:30 AM." `
    -Force | Out-Null

Write-Output "Registered '$TaskName' for 9:30 AM daily. It will send real email when the current user is signed in."