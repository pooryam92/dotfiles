# The Windows AutoHotkey v2 keymap (ahk\keymap.ahk): CapsLock = Esc/Ctrl, Esc = CapsLock,
# composable one-shot Alt/Shift/Ctrl, and FancyZones Win+r / Win+Shift+r. See ahk\README.md.
# Needs admin; run un-elevated (as the root install.ps1 does) it asks UAC for itself.
#
#   .\ahk\install.ps1             install AHK v2 if missing, register the logon task, start
#   .\ahk\install.ps1 update      upgrade AHK v2, then the same as install
#   .\ahk\install.ps1 uninstall   stop keymap.ahk and remove the logon task
[CmdletBinding()]
param(
  [string] $Command = 'install',
  [Alias('h')] [switch] $Help,
  [switch] $Elevated
)
if ($Help) { $Command = 'help' }
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\setup\lib.ps1')

$SCRIPT = Join-Path $PSScriptRoot 'keymap.ahk'
$TASK   = 'Keymap'
$scriptArgument = '"{0}"' -f $SCRIPT
$USAGE  = "usage: .\ahk\install.ps1 [install|update|uninstall]"

# The task runs elevated so remaps also reach admin windows (Task Manager, sudo shells);
# registering such a task needs admin.
function Test-Admin {
  $me = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
  $me.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Elevate just this unit rather than failing the whole un-elevated install. A declined
# UAC prompt only warns, so the rest of the root install still runs.
function Invoke-Elevated {
  Info "ahk needs admin (it registers an elevated logon task); asking via UAC..."
  $shell   = (Get-Process -Id $PID).Path
  $argList = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" $Command -Elevated"
  try {
    $p = Start-Process $shell -ArgumentList $argList -Verb RunAs -Wait -PassThru
  } catch {
    Warn "Could not elevate ($_); keymap not changed. From an admin shell run:"
    Warn "    sudo pwsh -File `"$PSCommandPath`" $Command"
    return
  }
  if ($p.ExitCode -ne 0) { throw "elevated ahk $Command failed (exit $($p.ExitCode))." }
}

# winget's AutoHotkey installs v2 into Program Files; check the per-user path too.
function Find-AutoHotkey {
  "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe",
  "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe" |
    Where-Object { Test-Path $_ } | Select-Object -First 1
}

# Only operate on the task that launches this checkout for this user.
function Get-KeymapTask {
  $taskInfo = Get-ScheduledTask -TaskPath '\' -TaskName $TASK -ErrorAction SilentlyContinue
  if (!$taskInfo) { return }
  $owner = $taskInfo.Principal.UserId
  $me = [Security.Principal.WindowsIdentity]::GetCurrent()
  if ($taskInfo.Actions.Count -ne 1 -or $taskInfo.Actions[0].Arguments -ne $scriptArgument -or
      $taskInfo.Actions[0].Execute -notlike '*\AutoHotkey64.exe' -or
      $owner -notin @($me.Name, $me.User.Value, ($me.Name -split '\\')[-1])) {
    throw "An unrelated task named '$TASK' exists. Leaving it unchanged."
  }
  return $taskInfo
}

function Invoke-Install {
  $existing = Get-KeymapTask
  $ahk = Find-AutoHotkey
  if (-not $ahk) {
    Info "Installing AutoHotkey v2 via winget..."
    winget install --id AutoHotkey.AutoHotkey --accept-package-agreements --accept-source-agreements
    $ahk = Find-AutoHotkey
    if (-not $ahk) { throw "AutoHotkey v2 not found after install." }
  }

  if (!$existing) {
    Info "Registering the '$TASK' logon task (elevated)..."
    # Full DOMAIN\user name: a bare USERNAME doesn't resolve for Azure AD accounts.
    $user      = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $action    = New-ScheduledTaskAction -Execute $ahk -Argument $scriptArgument
    $trigger   = New-ScheduledTaskTrigger -AtLogOn -User $user
    $principal = New-ScheduledTaskPrincipal -UserId $user -RunLevel Highest -LogonType Interactive
    $settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit 0
    Register-ScheduledTask -TaskPath '\' -TaskName $TASK -Action $action -Trigger $trigger -Principal $principal -Settings $settings | Out-Null
  } elseif ($existing.Actions[0].Execute -ne $ahk) {
    throw "The keymap task uses another AutoHotkey installation. Leaving it unchanged."
  } elseif ($existing.State -eq 'Running') {
    Info "Keymap is already running."
    return
  }

  Info "Starting keymap.ahk..."
  Start-ScheduledTask -TaskPath '\' -TaskName $TASK
  for ($i = 0; $i -lt 50; $i++) {
    $running = Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%'" |
      Where-Object { $_.ExecutablePath -eq $ahk -and $_.CommandLine -and $_.CommandLine.EndsWith($scriptArgument, [StringComparison]::OrdinalIgnoreCase) }
    if ($running) { break }
    Start-Sleep -Milliseconds 100
  }
  if (-not $running) {
    throw "keymap.ahk did not start - run `"$ahk`" `"$SCRIPT`" directly to see the error."
  }
  Info "Done. CapsLock = Esc/Ctrl; Alt/Shift/Ctrl = composable one-shot. Guide: ahk\README.md"
}

function Invoke-Update {
  if (Find-AutoHotkey) {
    Info "Upgrading AutoHotkey v2 via winget..."
    $existing = Get-KeymapTask
    $restart = $existing -and $existing.State -eq 'Running'
    if ($restart) { Stop-ScheduledTask -InputObject $existing }
    try {
      winget upgrade --id AutoHotkey.AutoHotkey --accept-package-agreements --accept-source-agreements
      if ($LASTEXITCODE) { Warn "winget reported no upgrade or a failure (exit $LASTEXITCODE). Keeping the installed version." }
    } finally {
      if ($restart) { Start-ScheduledTask -InputObject $existing }
    }
    if ($restart) { return }
  }
  Invoke-Install
}

function Invoke-Uninstall {
  Info "Stopping keymap.ahk..."
  $existing = Get-KeymapTask
  if (!$existing) { return }
  if ($existing.State -eq 'Running') { Stop-ScheduledTask -InputObject $existing }
  Unregister-ScheduledTask -InputObject $existing -Confirm:$false
  Info "Done. AutoHotkey stays installed (PowerToys' spotlight helper uses it too)."
}

$cmd = $Command.ToLower()
if ($cmd -in 'help', '-h', '--help') { Write-Host $USAGE; exit 0 }
if ($cmd -notin 'install', 'update', 'uninstall') { Write-Host "unknown command: $Command"; Write-Host $USAGE; exit 2 }
if (-not (Test-Admin)) { Invoke-Elevated; exit 0 }

# The elevated window closes on exit, so hold it open on failure to show the error.
try {
  switch ($cmd) {
    'install'   { Invoke-Install }
    'update'    { Invoke-Update }
    'uninstall' { Invoke-Uninstall }
  }
} catch {
  if ($Elevated) { Write-Host "$_" -ForegroundColor Red; Read-Host 'Press Enter to close' | Out-Null }
  throw
}
