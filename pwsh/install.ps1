# PowerShell 7 via scoop and ExecutionPolicy so the profile loads. The profile itself is
# linked by the root installer (.\install.ps1 link).
# Runs first on a fresh machine, under Windows PowerShell 5.1 - keep it 5.1-compatible
# and ASCII-only.
#
#   .\pwsh\install.ps1           install (default; idempotent)
#   .\pwsh\install.ps1 update    upgrade pwsh
[CmdletBinding()]
param(
  [string] $Command = 'install',
  [Alias('h')] [switch] $Help
)
if ($Help) { $Command = 'help' }
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\setup\lib.ps1')

function Invoke-Install {
  # Before Ensure-Scoop: scoop's installer refuses to run under a Restricted policy.
  # Under -ExecutionPolicy Bypass (how the root runs units) the setting still lands, but
  # PowerShell reports it "overridden by a more specific scope"; don't abort on that.
  Info "Setting ExecutionPolicy (CurrentUser -> RemoteSigned)..."
  try { Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force }
  catch { Warn "$_" }
  Ensure-Scoop
  Info "Installing pwsh via scoop..."
  Invoke-Scoop install pwsh
}

function Invoke-Update {
  Ensure-Scoop -NoInstall
  if (Get-Process pwsh -ErrorAction SilentlyContinue) {
    Warn "Skipping the pwsh upgrade while pwsh is running. Close it and run this unit from Windows PowerShell."
  } else {
    Info "Upgrading pwsh..."
    Invoke-Scoop update | Out-Null
    Invoke-Scoop update pwsh
  }
}

switch ($Command.ToLower()) {
  'install' { Invoke-Install }
  'update'  { Invoke-Update }
  { $_ -in 'help', '-h', '--help' } { Write-Host "usage: .\pwsh\install.ps1 [install|update]" }
  default   { Write-Host "unknown command: $Command"; Write-Host "usage: .\pwsh\install.ps1 [install|update]"; exit 2 }
}
