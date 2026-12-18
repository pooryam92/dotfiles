# Neovim + win32yank (its clipboard) via scoop, and the config dir junctioned to
# %LOCALAPPDATA%\nvim.
#
#   .\nvim\install.ps1           install (default; idempotent)
#   .\nvim\install.ps1 update    upgrade them to the latest, relink
[CmdletBinding()]
param(
  [string] $Command = 'install',
  [Alias('h')] [switch] $Help
)
if ($Help) { $Command = 'help' }
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\setup\lib.ps1')

$APPS = @('neovim', 'win32yank')

function Link-Nvim { Link-Config $PSScriptRoot (Join-Path $env:LOCALAPPDATA 'nvim') -Directory }

function Invoke-Install {
  Ensure-Scoop
  Info "Installing $($APPS -join ', ') via scoop..."
  Invoke-Scoop install @APPS
  Link-Nvim
}

function Invoke-Update {
  Ensure-Scoop -NoInstall
  Info "Upgrading $($APPS -join ', ')..."
  Invoke-Scoop update | Out-Null
  Invoke-Scoop update @APPS
  Link-Nvim
}

switch ($Command.ToLower()) {
  'install' { Invoke-Install }
  'update'  { Invoke-Update }
  { $_ -in 'help', '-h', '--help' } { Write-Host "usage: .\nvim\install.ps1 [install|update]" }
  default   { Write-Host "unknown command: $Command"; Write-Host "usage: .\nvim\install.ps1 [install|update]"; exit 2 }
}
