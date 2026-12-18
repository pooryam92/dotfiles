# PowerToys FancyZones config: spotlight / two-up layouts, Win+arrow between zones, and a
# small AutoHotkey helper that snaps new windows into spotlight. Config only: install
# PowerToys yourself; it self-updates. See powertoys/README.md.
#
#   .\powertoys\install.ps1             apply the config, start PowerToys, start the helper
#   .\powertoys\install.ps1 update      nothing to upgrade; re-run install to re-apply the config
#   .\powertoys\install.ps1 export      copy GUI edits back into the repo
#   .\powertoys\install.ps1 uninstall   stop the helper and remove its login shortcut
#Requires -Version 7
[CmdletBinding()]
param(
  [string] $Command = 'install',
  [Alias('h')] [switch] $Help
)
if ($Help) { $Command = 'help' }
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\setup\lib.ps1')

# Per-user install first (winget --scope user), then the machine-wide one.
$EXE  = "$env:LOCALAPPDATA\PowerToys\PowerToys.exe", "$env:ProgramFiles\PowerToys\PowerToys.exe" |
          Where-Object { Test-Path $_ } | Select-Object -First 1
$CFG  = Join-Path $env:LOCALAPPDATA 'Microsoft\PowerToys'
$FZ   = Join-Path $CFG 'FancyZones'
$WANT = Join-Path $PSScriptRoot 'fancyzones-settings.json'

# Repo file -> live file. Copied, not linked: PowerToys saves by replacing the file,
# which would silently turn a symlink back into a plain file.
$FILES = [ordered]@{
  'custom-layouts.json'   = Join-Path $FZ 'custom-layouts.json'
  'layout-hotkeys.json'   = Join-Path $FZ 'layout-hotkeys.json'
  'default-layouts.json'  = Join-Path $FZ 'default-layouts.json'
}

# The helper runs from the repo (not a copy), so an edit takes effect on the next start.
$HELPER = Join-Path $PSScriptRoot 'spotlight-new-windows.ahk'
$LNK    = Join-Path ([Environment]::GetFolderPath('Startup')) 'Spotlight new windows.lnk'

# PowerToys owns applied-layouts.json (the per-monitor assignments).
function Save-FancyZones($path, $data) {
  $json = $data | ConvertTo-Json -Depth 32 -Compress
  if (Test-Path -LiteralPath $path) {
    if ((Get-Item -LiteralPath $path -Force).LinkType) { throw "Refusing to overwrite link: $path" }
    if ((Get-Content -LiteralPath $path -Raw).Trim() -eq $json) { return }
    Copy-Item -LiteralPath $path -Destination "$path.bak.$(Get-Date -Format 'yyyyMMddHHmmssfff')"
  }
  Set-Content -LiteralPath $path -Value $json -Encoding utf8NoBOM
}

function Merge-LayoutFile($file, $id) {
  $path = $FILES[$file]
  $key = [IO.Path]::GetFileNameWithoutExtension($file)
  $wanted = Get-Content -LiteralPath (Join-Path $PSScriptRoot $file) -Raw | ConvertFrom-Json
  if (Test-Path -LiteralPath $path) {
    $live = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    $keep = @($live.$key | Where-Object { $_.$id -notin $wanted.$key.$id })
    $live.$key = $keep + $wanted.$key
    Save-FancyZones $path $live
  } else {
    Save-FancyZones $path $wanted
  }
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
    Where-Object { $_.CommandLine -and $_.CommandLine.EndsWith(('"{0}"' -f $HELPER), [StringComparison]::OrdinalIgnoreCase) } |
    Invoke-CimMethod -MethodName Terminate | Out-Null
}

# A Startup-folder shortcut, not a scheduled task: it needs no admin.
function Install-Helper {
  $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($LNK)
  if ((Test-Path -LiteralPath $LNK) -and $sc.Arguments -ne ('"{0}"' -f $HELPER)) {
    Warn "Leaving existing startup shortcut alone: $LNK"
    return
  }
  $ahk = Find-AutoHotkey
  if (-not $ahk) {
    Warn "AutoHotkey v2 missing. Install the ahk unit and re-run this unit for automatic snapping."
    return
  }
  $sc.TargetPath = $ahk
  $sc.Arguments  = "`"$HELPER`""
  $sc.Save()
  Start-Process $ahk "`"$HELPER`""   # #SingleInstance Force replaces a running copy
  Info "Helper running and starts at login: $LNK"
}

function Invoke-Install {
  # Skipped with a warning, not failed, so the rest of the root install still runs.
  if (-not $EXE) {
    Warn "PowerToys not found; FancyZones config skipped. Install it, then re-run this unit:"
    Warn "    winget install --id Microsoft.PowerToys --scope user   (or https://learn.microsoft.com/windows/powertoys/install)"
    return
  }
  if (Get-Process -Name 'PowerToys','PowerToys.FancyZones' -ErrorAction SilentlyContinue) {
    Warn "PowerToys is running. Quit it from the tray and run .\powertoys\install.ps1 to apply FancyZones."
    return
  }
  New-Item -ItemType Directory -Force -Path $FZ | Out-Null
  Merge-LayoutFile 'custom-layouts.json' 'uuid'
  Merge-LayoutFile 'layout-hotkeys.json' 'key'
  Merge-LayoutFile 'default-layouts.json' 'monitor-configuration'

  # Merge only our keys into settings.json: PowerToys adds keys between versions.
  $path = Join-Path $FZ 'settings.json'
  $live = if (Test-Path $path) { Get-Content $path -Raw | ConvertFrom-Json }
          else { [pscustomobject]@{ properties = [pscustomobject]@{}; name = 'FancyZones'; version = '1.0' } }
  foreach ($p in (Get-Content $WANT -Raw | ConvertFrom-Json).PSObject.Properties) {
    $live.properties | Add-Member -NotePropertyName $p.Name -NotePropertyValue @{ value = $p.Value } -Force
  }
  Save-FancyZones $path $live

  Start-Process $EXE
  Install-Helper
  Info "Done. Choose Spotlight on existing external screens and No layout on the laptop."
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
  Info "Exported. Review with: git diff powertoys"
}

function Invoke-Uninstall {
  if (Test-Path -LiteralPath $LNK) {
    $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($LNK)
    if ($sc.Arguments -eq ('"{0}"' -f $HELPER)) { Remove-Item -LiteralPath $LNK }
  }
  Stop-Helper
  Info "Done. PowerToys and its settings ($CFG) stay; remove PowerToys from Settings -> Apps if you want it gone."
}

switch ($Command.ToLower()) {
  'install'   { Invoke-Install }
  'update'    { Info "PowerToys updates itself; nothing to upgrade. Re-run install to re-apply the FancyZones config." }
  'export'    { Invoke-Export }
  'uninstall' { Invoke-Uninstall }
  { $_ -in 'help', '-h', '--help' } { Write-Host "usage: .\powertoys\install.ps1 [install|update|export|uninstall]" }
  default     { Write-Host "usage: .\powertoys\install.ps1 [install|update|export|uninstall]"; exit 2 }
}
