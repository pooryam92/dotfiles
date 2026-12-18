# Links wezterm.lua. Config only: install WezTerm yourself (README.md has the pointers).
#
#   .\wezterm\install.ps1 [install|update]    both just (re)link the config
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
    Link-Config (Join-Path $PSScriptRoot 'wezterm.lua') (Join-Path $env:USERPROFILE '.config\wezterm\wezterm.lua')
  }
  { $_ -in 'help', '-h', '--help' } { Write-Host "usage: .\wezterm\install.ps1 [install|update]   (both link %USERPROFILE%\.config\wezterm\wezterm.lua)" }
  default { Write-Host "unknown command: $Command"; exit 2 }
}
