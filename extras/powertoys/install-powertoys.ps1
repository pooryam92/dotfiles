# PowerToys FancyZones: spotlight / two-up layouts, Win+arrow between zones. Windows-only
# and opt-in: the root install.ps1 never touches it. See extras/powertoys/README.md.
#
#   .\extras\powertoys\install-powertoys.ps1             install if missing, apply config, restart
#   .\extras\powertoys\install-powertoys.ps1 export      copy GUI edits back into the repo
#   .\extras\powertoys\install-powertoys.ps1 uninstall   stop and winget-uninstall PowerToys
param(
  [string] $Command = 'install'
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\..\setup\lib.ps1')

$EXE  = Join-Path $env:LOCALAPPDATA 'PowerToys\PowerToys.exe'   # per-user install
$CFG  = Join-Path $env:LOCALAPPDATA 'Microsoft\PowerToys'
$FZ   = Join-Path $CFG 'FancyZones'
$WANT = Join-Path $PSScriptRoot 'fancyzones-settings.json'

# Repo file -> live file. Copied, not linked: PowerToys saves by replacing the file,
# which would silently turn a symlink back into a plain file.
$FILES = [ordered]@{
  'custom-layouts.json'   = Join-Path $FZ 'custom-layouts.json'
  'layout-hotkeys.json'   = Join-Path $FZ 'layout-hotkeys.json'
  'default-layouts.json'  = Join-Path $FZ 'default-layouts.json'
  'keyboard-manager.json' = Join-Path $CFG 'Keyboard Manager\default.json'
}

# Stop every module so none rewrites a file mid-copy.
function Stop-PowerToys {
  Get-Process PowerToys* -ErrorAction SilentlyContinue | Stop-Process -Force
  Start-Sleep -Milliseconds 500
}

function Invoke-Install {
  if (-not (Test-Path $EXE)) {
    winget install --id Microsoft.PowerToys --scope user --accept-package-agreements --accept-source-agreements
  }
  Stop-PowerToys
  foreach ($f in $FILES.GetEnumerator()) { Copy-Config (Join-Path $PSScriptRoot $f.Key) $f.Value }

  # Merge only our keys into settings.json: PowerToys adds keys between versions.
  $path = Join-Path $FZ 'settings.json'
  $live = if (Test-Path $path) { Get-Content $path -Raw | ConvertFrom-Json }
          else { [pscustomobject]@{ properties = [pscustomobject]@{}; name = 'FancyZones'; version = '1.0' } }
  foreach ($p in (Get-Content $WANT -Raw | ConvertFrom-Json).PSObject.Properties) {
    $live.properties | Add-Member -NotePropertyName $p.Name -NotePropertyValue @{ value = $p.Value } -Force
  }
  $live | ConvertTo-Json -Depth 10 -Compress | Set-Content $path -Encoding utf8NoBOM

  Start-Process $EXE
  Info "Done. First run: Win+r on each external monitor, No layout on the laptop (see README)."
}

function Invoke-Export {
  foreach ($f in $FILES.GetEnumerator()) {
    Copy-Item -LiteralPath $f.Value -Destination (Join-Path $PSScriptRoot $f.Key) -Force
  }
  # Only the keys already listed come back, so the repo file stays short.
  $live = (Get-Content (Join-Path $FZ 'settings.json') -Raw | ConvertFrom-Json).properties
  $out  = [ordered]@{}
  foreach ($p in (Get-Content $WANT -Raw | ConvertFrom-Json).PSObject.Properties) { $out[$p.Name] = $live.($p.Name).value }
  $out | ConvertTo-Json | Set-Content $WANT -Encoding utf8NoBOM
  Info "Exported. Review with: git diff extras/powertoys"
}

function Invoke-Uninstall {
  Stop-PowerToys
  winget uninstall --id Microsoft.PowerToys
  Info "Done. Settings stay in $CFG; delete it for a clean slate."
}

switch ($Command.ToLower()) {
  'install'   { Invoke-Install }
  'export'    { Invoke-Export }
  'uninstall' { Invoke-Uninstall }
  default     { Write-Host "usage: .\extras\powertoys\install-powertoys.ps1 [install|export|uninstall]"; exit 2 }
}
