<#
.SYNOPSIS
Registers the SYSTEM task the host runs to sign the desktop off.

.DESCRIPTION
Run once, in an elevated PowerShell, from the directory holding
Invoke-ScreenTimeLogoff.ps1. Re-run after changing that script: this copies the
current copy into ProgramData and replaces the task.

There is no schedule: the task only ever starts on request, from
`screentime.service` on the Linux host.
#>
[CmdletBinding()]
param([string]$TaskName = 'ScreenTime-Logoff')

$ErrorActionPreference = 'Stop'

$target = Join-Path $env:ProgramData 'ScreenTime'
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item -Path (Join-Path $PSScriptRoot 'Invoke-ScreenTimeLogoff.ps1') -Destination $target -Force

$script = Join-Path $target 'Invoke-ScreenTimeLogoff.ps1'
$action = New-ScheduledTaskAction `
    -Execute (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe') `
    -Argument ('-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "{0}"' -f $script)
$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 5)

Register-ScheduledTask -TaskName $TaskName -Action $action -Principal $principal `
    -Settings $settings -Force | Out-Null

Write-Host "registered '$TaskName' (SYSTEM, on request only): $script"
