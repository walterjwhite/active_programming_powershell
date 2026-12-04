<#
.SYNOPSIS
Signs the interactive Windows session off. Run by the ScreenTime-Logoff task.

.DESCRIPTION
The screen-time daemon on the Linux host triggers this over ssh with
`schtasks /run /tn ScreenTime-Logoff`. The task runs as SYSTEM, in session 0, so
the logoff survives the ssh connection that started it; a bare `logoff` over
ssh would end the ssh session, not the console session.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

# explorer.exe runs once per signed-in interactive session. Session 0 (the
# services session) never runs it, which is why the task's own session is not
# found here.
$session = Get-Process -Name explorer -ErrorAction SilentlyContinue |
    Sort-Object -Property SessionId |
    Select-Object -First 1
if (-not $session) { exit 0 }        # nobody signed in: nothing to do

& "$env:SystemRoot\System32\logoff.exe" $session.SessionId
exit $LASTEXITCODE
