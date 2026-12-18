# PowerShell 7 via scoop, ExecutionPolicy so the profile loads, and the profile linked.
# Runs first on a fresh machine, under Windows PowerShell 5.1 - keep it 5.1-compatible
# and ASCII-only.
#
#   .\pwsh\install.ps1           install (default; idempotent)
#   .\pwsh\install.ps1 update    upgrade pwsh, relink the profile
[CmdletBinding()]
param(
  [string] $Command = 'install',
  [Alias('h')] [switch] $Help
)
if ($Help) { $Command = 'help' }
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\setup\lib.ps1')

# Ask pwsh itself: OneDrive-redirection-aware and version-correct (PowerShell, not 5.1).
function Resolve-ProfilePath {
  $p = $null
  if (Get-Command pwsh -ErrorAction SilentlyContinue) {
    $p = (& pwsh -NoProfile -Command '$PROFILE.CurrentUserAllHosts').Trim()
  }
  if (-not $p) {
    $p = Join-Path $env:USERPROFILE 'Documents\PowerShell\profile.ps1'
    Warn "could not resolve pwsh profile path; defaulting to $p"
  }
  return $p
}

function Link-Profile { Link-Config (Join-Path $PSScriptRoot 'profile.ps1') (Resolve-ProfilePath) }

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
  Link-Profile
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
  Link-Profile
}

switch ($Command.ToLower()) {
  'install' { Invoke-Install }
  'update'  { Invoke-Update }
  { $_ -in 'help', '-h', '--help' } { Write-Host "usage: .\pwsh\install.ps1 [install|update]" }
  default   { Write-Host "unknown command: $Command"; Write-Host "usage: .\pwsh\install.ps1 [install|update]"; exit 2 }
}
