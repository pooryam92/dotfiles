# Dotfiles front door for Windows: runs every Windows unit's install.ps1, in order, with
# the same command. Each unit also works alone (.\nvim\install.ps1).
#
#   .\install.ps1              install everything (default; idempotent)
#   .\install.ps1 update       upgrade every managed tool to its latest release
#
# First run, before pwsh 7 exists, under Windows PowerShell 5.1:
#   powershell -ExecutionPolicy Bypass -File install.ps1
# Kept 5.1-compatible and ASCII-only for that run.
#
# Enable Windows "Developer Mode" once (Settings -> System -> For developers) so file
# symlinks can be created unprivileged; otherwise configs are copied instead.
[CmdletBinding()]
param(
  [string] $Command = 'install',
  [Alias('h')] [switch] $Help
)
if ($Help) { $Command = 'help' }
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'setup\lib.ps1')

# pwsh first: it sets the ExecutionPolicy and brings the pwsh 7 the later units run in.
# The remappers go last, so a failure there can't skip the config links.
$UNITS = @('pwsh', 'cli', 'nvim', 'wezterm', 'zed', 'intellij', 'vscode', 'ahk', 'powertoys')

$USAGE = @"
usage: .\install.ps1 [install|update|help]
  install     install the command-line core + keymap, link every config (default)
  update      upgrade every managed tool to its latest release

Units, in order: $($UNITS -join ' ')
Run one alone with .\<unit>\install.ps1 [install|update|help], from pwsh 7.
"@

# Each unit runs in its own process so its `exit` can't end the whole run. The pwsh unit
# always runs in Windows PowerShell: scoop won't replace pwsh while a pwsh process runs.
# The rest run in pwsh 7 once it exists (powertoys needs it); scoop's shims aren't on
# this session's PATH yet on a first run, hence the explicit path.
function Get-UnitShell([string] $unit) {
  if ($unit -eq 'pwsh') { return 'powershell' }
  if (Get-Command pwsh -ErrorAction SilentlyContinue) { return 'pwsh' }
  $scoopPwsh = Join-Path $SCOOP_DIR 'shims\pwsh.exe'
  if (Test-Path $scoopPwsh) { return $scoopPwsh }
  throw "PowerShell 7 missing after the pwsh unit. Check the Scoop installation."
}

function Invoke-All([string] $cmd) {
  foreach ($unit in $UNITS) {
    Info "[$unit] $cmd"
    & (Get-UnitShell $unit) -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "$unit\install.ps1") $cmd
    if ($LASTEXITCODE -ne 0) { throw "unit '$unit' failed (exit $LASTEXITCODE); fix it and re-run - every unit is idempotent." }
  }
  Info "Done. Open WezTerm to start using the setup (restart your shell to pick up new versions)."
  Warn "If configs were COPIED (not linked), enable Developer Mode and re-run for live edits."
}

switch ($Command.ToLower()) {
  'install' { Invoke-All 'install' }
  'update'  { Invoke-All 'update' }
  { $_ -in 'help', '-h', '--help' } { Write-Host $USAGE }
  default   { Write-Host "unknown command: $Command"; Write-Host $USAGE; exit 2 }
}
