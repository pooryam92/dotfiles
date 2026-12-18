# Dotfiles front door for Windows: links every config and runs the units that install
# software, in order, with the same command. Each unit also works alone (.\nvim\install.ps1).
#
#   .\install.ps1              link configs + install everything (default; idempotent)
#   .\install.ps1 update       relink + upgrade every managed tool to its latest release
#   .\install.ps1 link         only (re)link the configs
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

# pwsh first: it sets the ExecutionPolicy and brings the pwsh 7 the later units run in
# (and that the profile link asks for its path). The configs are linked right after it,
# so a failure in a later unit can't skip them.
$UNITS = @('pwsh', 'cli', 'nvim', 'vscode', 'ahk', 'powertoys')

$USAGE = @"
usage: .\install.ps1 [install|update|link|help]
  install     install the command-line core + keymap, link every config (default)
  update      upgrade every managed tool to its latest release, relink
  link        only (re)link the configs

Units, in order: $($UNITS -join ' ')  (configs linked after pwsh)
Run one alone with .\<unit>\install.ps1 [install|update|help], from pwsh 7.
"@

# Each unit runs in its own process so its `exit` can't end the whole run. The pwsh unit
# always runs in Windows PowerShell: scoop won't replace pwsh while a pwsh process runs.
# The rest run in pwsh 7 once it exists (powertoys needs it); scoop's shims aren't on
# this session's PATH yet on a first run, hence the explicit path.
function Get-Pwsh7 {
  if (Get-Command pwsh -ErrorAction SilentlyContinue) { return 'pwsh' }
  $scoopPwsh = Join-Path $SCOOP_DIR 'shims\pwsh.exe'
  if (Test-Path $scoopPwsh) { return $scoopPwsh }
  throw "PowerShell 7 missing after the pwsh unit. Check the Scoop installation."
}

function Get-UnitShell([string] $unit) {
  if ($unit -eq 'pwsh') { return 'powershell' }
  return Get-Pwsh7
}

# Ask pwsh 7 itself: OneDrive-redirection-aware and version-correct (not 5.1's path).
function Resolve-ProfilePath {
  $p = $null
  try { $p = (& (Get-Pwsh7) -NoProfile -Command '$PROFILE.CurrentUserAllHosts').Trim() } catch { }
  if (-not $p) {
    $p = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'PowerShell\profile.ps1'
    Warn "could not ask pwsh for its profile path; defaulting to $p"
  }
  return $p
}

# Every plain config link: repo path, then target. Configs that need more than a link
# stay with their unit: vscode seeds settings.json once, powertoys merges its JSON.
function Link-All {
  Info "Linking configs..."
  Link-Config (Join-Path $DOT 'pwsh\profile.ps1')        (Resolve-ProfilePath)
  Link-Config (Join-Path $DOT 'nvim')                     (Join-Path $env:LOCALAPPDATA 'nvim') -Directory
  Link-Config (Join-Path $DOT 'wezterm\wezterm.lua')      (Join-Path $env:USERPROFILE '.config\wezterm\wezterm.lua')
  foreach ($f in 'settings.json', 'keymap.json') {
    Link-Config (Join-Path $DOT "zed\$f")                 (Join-Path $env:APPDATA "Zed\$f")
  }
  Link-Config (Join-Path $DOT 'intellij\.ideavimrc')      (Join-Path $env:USERPROFILE '.ideavimrc')
  Link-Config (Join-Path $DOT 'vscode\keybindings.json')  (Join-Path $env:APPDATA 'Code\User\keybindings.json')
}

function Invoke-All([string] $cmd) {
  foreach ($unit in $UNITS) {
    Info "[$unit] $cmd"
    & (Get-UnitShell $unit) -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "$unit\install.ps1") $cmd
    if ($LASTEXITCODE -ne 0) { throw "unit '$unit' failed (exit $LASTEXITCODE); fix it and re-run - every unit is idempotent." }
    if ($unit -eq 'pwsh') { Link-All }
  }
  Info "Done. Open WezTerm to start using the setup (restart your shell to pick up new versions)."
  Warn "If configs were COPIED (not linked), enable Developer Mode and re-run for live edits."
}

switch ($Command.ToLower()) {
  'install' { Invoke-All 'install' }
  'update'  { Invoke-All 'update' }
  'link'    { Link-All }
  { $_ -in 'help', '-h', '--help' } { Write-Host $USAGE }
  default   { Write-Host "unknown command: $Command"; Write-Host $USAGE; exit 2 }
}
