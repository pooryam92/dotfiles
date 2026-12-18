# Links Zed's settings, keymap and agent rules. Config only: install Zed yourself
# (README.md has the pointer); it self-updates.
#
#   .\zed\install.ps1 [install|update]    both just (re)link the config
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
    foreach ($f in 'settings.json', 'keymap.json', 'AGENTS.md') {
      Link-Config (Join-Path $PSScriptRoot $f) (Join-Path $env:APPDATA "Zed\$f")
    }
  }
  { $_ -in 'help', '-h', '--help' } { Write-Host "usage: .\zed\install.ps1 [install|update]   (both link %APPDATA%\Zed\{settings.json,keymap.json,AGENTS.md})" }
  default { Write-Host "unknown command: $Command"; exit 2 }
}
