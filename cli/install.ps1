# The command-line core on Windows: fzf, fd, ripgrep, bat and zoxide, all via scoop.
#
#   .\cli\install.ps1           install (default; idempotent)
#   .\cli\install.ps1 update    upgrade them to the latest
[CmdletBinding()]
param(
  [string] $Command = 'install',
  [Alias('h')] [switch] $Help
)
if ($Help) { $Command = 'help' }
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\setup\lib.ps1')

$APPS = @('fzf', 'fd', 'ripgrep', 'bat', 'zoxide')

function Invoke-Install {
  Ensure-Scoop
  Info "Installing $($APPS -join ', ') via scoop..."
  Invoke-Scoop install @APPS
}

function Invoke-Update {
  Ensure-Scoop -NoInstall
  Info "Upgrading $($APPS -join ', ')..."
  Invoke-Scoop update | Out-Null
  Invoke-Scoop update @APPS
  # The profile caches zoxide's init to disk and never re-checks the binary, so delete the
  # cache or an upgraded zoxide keeps running the old init.
  Remove-Item (Join-Path ([IO.Path]::GetTempPath()) 'zoxide_init.ps1') -Force -ErrorAction SilentlyContinue
}

switch ($Command.ToLower()) {
  'install' { Invoke-Install }
  'update'  { Invoke-Update }
  { $_ -in 'help', '-h', '--help' } { Write-Host "usage: .\cli\install.ps1 [install|update]" }
  default   { Write-Host "unknown command: $Command"; Write-Host "usage: .\cli\install.ps1 [install|update]"; exit 2 }
}
