# Shared helpers for every unit's install.ps1 - dot-sourced, never run directly: logging,
# the link/copy helpers and the scoop bootstrap. Per-tool steps live in the units.
# Kept ASCII-only: Windows PowerShell 5.1 reads a BOM-less script as ANSI, and some UTF-8
# punctuation decodes to quote characters there.

$LIB = $PSScriptRoot                       # ...\setup
$DOT = Split-Path -Parent $LIB             # repo root - where the config sources live

function Info($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Warn($msg) { Write-Host "!!  $msg" -ForegroundColor Yellow }

# --- config links --------------------------------------------------------------
# Junctions need no privilege, but file symlinks need Developer Mode or admin, so they
# fall back to a plain copy (with a warning) when not permitted.
function Link-Config {
  param(
    [Parameter(Mandatory)] [string] $Src,
    [Parameter(Mandatory)] [string] $Dst,
    [switch] $Directory
  )
  if (-not (Test-Path -LiteralPath $Src)) { Warn "source missing, skipping: $Src"; return }
  $parent = Split-Path -Parent $Dst
  if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }

  $existing = Get-Item -LiteralPath $Dst -Force -ErrorAction SilentlyContinue
  if ($existing) {
    if ($existing.LinkType -and $existing.Target -eq $Src) { return }
    $backup = "$Dst.bak." + (Get-Date -Format 'yyyyMMddHHmmssfff')
    Move-Item -LiteralPath $Dst -Destination $backup
    Warn "backed up existing $Dst -> $backup"
  }

  $type = if ($Directory) { 'Junction' } else { 'SymbolicLink' }
  try {
    New-Item -ItemType $type -Path $Dst -Target $Src -ErrorAction Stop | Out-Null
    Info "linked $Dst -> $Src"
  } catch {
    # Windows PowerShell 5.1 (the pwsh unit) ignores Developer Mode; cmd's mklink doesn't.
    if (-not $Directory -and $PSVersionTable.PSEdition -eq 'Desktop') {
      cmd /c mklink $Dst $Src | Out-Null
      if ($LASTEXITCODE -eq 0) { Info "linked $Dst -> $Src"; return }
    }
    Copy-Item -LiteralPath $Src -Destination $Dst -Recurse:$Directory -Force
    Warn "symlink not permitted; COPIED $Src -> $Dst (edits not live; enable Developer Mode + re-run)"
  }
}

# VS Code owns its settings after the initial copy.
function Copy-Config {
  param(
    [Parameter(Mandatory)] [string] $Src,
    [Parameter(Mandatory)] [string] $Dst
  )
  if (-not (Test-Path -LiteralPath $Src)) { Warn "source missing, skipping: $Src"; return }
  if (Get-Item -LiteralPath $Dst -Force -ErrorAction SilentlyContinue) {
    Info "kept existing $Dst (move it aside and re-run to re-seed)"
    return
  }
  $parent = Split-Path -Parent $Dst
  if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
  Copy-Item -LiteralPath $Src -Destination $Dst
  Info "seeded $Dst <- $Src"
}

# --- scoop -----------------------------------------------------------------------
# Scoop honours $env:SCOOP for a custom install dir.
$SCOOP_DIR = if ($env:SCOOP) { $env:SCOOP } else { Join-Path $env:USERPROFILE 'scoop' }

# Every scoop unit calls this, so each one still works run alone. All the apps live in
# scoop's default main bucket, so no extra buckets are added. -NoInstall is for
# `update`, which must not bootstrap scoop.
function Ensure-Scoop([switch] $NoInstall) {
  $env:Path = (Join-Path $SCOOP_DIR 'shims') + ';' + $env:Path
  if (Get-Command scoop -ErrorAction SilentlyContinue) { return }
  if ($NoInstall) { throw "scoop not found - run install first." }
  Info "Installing scoop..."
  Invoke-RestMethod -Uri 'https://get.scoop.sh' | Invoke-Expression
  $env:Path = (Join-Path $SCOOP_DIR 'shims') + ';' + $env:Path
}

# scoop exits non-zero only on real failures ("already installed" / "latest version"
# exit 0), and a native exit code never trips $ErrorActionPreference, so check it.
function Invoke-Scoop {
  scoop @args
  if ($LASTEXITCODE) { throw "scoop $args failed (exit $LASTEXITCODE)" }
}
