# Links .ideavimrc. Config only: the JetBrains IDE and its IdeaVim plugin are yours.
#
#   .\intellij\install.ps1 [install|update]    both just (re)link the config
[CmdletBinding()]
param(
  [string] $Command = 'install',
  [Alias('h')] [switch] $Help
)
if ($Help) { $Command = 'help' }
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\setup\lib.ps1')

switch ($Command.ToLower()) {
  { $_ -in 'install', 'update' } {
    Link-Config (Join-Path $PSScriptRoot '.ideavimrc') (Join-Path $env:USERPROFILE '.ideavimrc')
  }
  { $_ -in 'help', '-h', '--help' } { Write-Host "usage: .\intellij\install.ps1 [install|update]   (both link %USERPROFILE%\.ideavimrc)" }
  default { Write-Host "unknown command: $Command"; exit 2 }
}
