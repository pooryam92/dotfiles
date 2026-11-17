# PowerToys FancyZones: spotlight / two-up layouts, Win+arrow between zones, and a small
# AutoHotkey helper that snaps new windows into spotlight. Windows-only and opt-in: the
# root install.ps1 never touches it. See extras/powertoys/README.md.
#
#   .\extras\powertoys\install-powertoys.ps1             install if missing, apply config, restart
#   .\extras\powertoys\install-powertoys.ps1 export      copy GUI edits back into the repo
#   .\extras\powertoys\install-powertoys.ps1 uninstall   stop the helper, winget-uninstall PowerToys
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

# The helper runs from the repo (not a copy), so an edit takes effect on the next start.
$HELPER = Join-Path $PSScriptRoot 'spotlight-new-windows.ahk'
$LNK    = Join-Path ([Environment]::GetFolderPath('Startup')) 'Spotlight new windows.lnk'

# Stop every module so none rewrites a file mid-copy.
function Stop-PowerToys {
  Get-Process PowerToys* -ErrorAction SilentlyContinue | Stop-Process -Force
  Start-Sleep -Milliseconds 500
}

# Monitors first seen before default-layouts.json existed keep PowerToys' 3-zone grid.
# Drop every saved layout that isn't ours or "No layout", so those screens fall back to
# the default: spotlight. Run while PowerToys is stopped, or it writes the file back.
function Reset-StaleLayouts {
  $path = Join-Path $FZ 'applied-layouts.json'
  if (-not (Test-Path $path)) { return }
  $ours = (Get-Content (Join-Path $PSScriptRoot 'custom-layouts.json') -Raw | ConvertFrom-Json).'custom-layouts'.uuid
  $json = Get-Content $path -Raw | ConvertFrom-Json
  $keep = @($json.'applied-layouts' | Where-Object {
    $_.'applied-layout'.type -eq 'blank' -or $_.'applied-layout'.uuid -in $ours })
  $gone = $json.'applied-layouts'.Count - $keep.Count
  if ($gone -eq 0) { return }
  Copy-Item -LiteralPath $path -Destination "$path.bak.$(Get-Date -Format 'yyyyMMddHHmmss')"
  $json.'applied-layouts' = $keep
  $json | ConvertTo-Json -Depth 10 -Compress | Set-Content $path -Encoding utf8NoBOM
  Info "Reset $gone stale monitor layout(s) to the default (spotlight)."
}

# winget's AutoHotkey installs v2 into Program Files (one UAC prompt); check the
# per-user location too, for a hand install.
function Find-AutoHotkey {
  "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe",
  "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe" |
    Where-Object { Test-Path $_ } | Select-Object -First 1
}

# Only our script: other AutoHotkey scripts share the same exe.
function Stop-Helper {
  Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%'" |
    Where-Object CommandLine -like '*spotlight-new-windows.ahk*' |
    Invoke-CimMethod -MethodName Terminate | Out-Null
}

# A Startup-folder shortcut, not a scheduled task: it needs no admin.
function Install-Helper {
  $ahk = Find-AutoHotkey
  if (-not $ahk) {
    winget install --id AutoHotkey.AutoHotkey --accept-package-agreements --accept-source-agreements
    $ahk = Find-AutoHotkey
    if (-not $ahk) { Warn "AutoHotkey v2 not found; new windows won't snap on their own."; return }
  }
  $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($LNK)
  $sc.TargetPath = $ahk
  $sc.Arguments  = "`"$HELPER`""
  $sc.Save()
  Start-Process $ahk "`"$HELPER`""   # #SingleInstance Force replaces a running copy
  Info "Helper running and starts at login: $LNK"
}

function Invoke-Install {
  if (-not (Test-Path $EXE)) {
    winget install --id Microsoft.PowerToys --scope user --accept-package-agreements --accept-source-agreements
  }
  Stop-PowerToys
  foreach ($f in $FILES.GetEnumerator()) { Copy-Config (Join-Path $PSScriptRoot $f.Key) $f.Value }
  Reset-StaleLayouts

  # Merge only our keys into settings.json: PowerToys adds keys between versions.
  $path = Join-Path $FZ 'settings.json'
  $live = if (Test-Path $path) { Get-Content $path -Raw | ConvertFrom-Json }
          else { [pscustomobject]@{ properties = [pscustomobject]@{}; name = 'FancyZones'; version = '1.0' } }
  foreach ($p in (Get-Content $WANT -Raw | ConvertFrom-Json).PSObject.Properties) {
    $live.properties | Add-Member -NotePropertyName $p.Name -NotePropertyValue @{ value = $p.Value } -Force
  }
  $live | ConvertTo-Json -Depth 10 -Compress | Set-Content $path -Encoding utf8NoBOM

  Start-Process $EXE
  Install-Helper
  Info "Done. First run: pick No layout on the laptop screen (see README)."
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
  Stop-Helper
  Remove-Item -LiteralPath $LNK -ErrorAction SilentlyContinue
  Stop-PowerToys
  winget uninstall --id Microsoft.PowerToys
  Info "Done. Settings stay in $CFG; delete it for a clean slate. AutoHotkey stays installed."
}

switch ($Command.ToLower()) {
  'install'   { Invoke-Install }
  'export'    { Invoke-Export }
  'uninstall' { Invoke-Uninstall }
  default     { Write-Host "usage: .\extras\powertoys\install-powertoys.ps1 [install|export|uninstall]"; exit 2 }
}
