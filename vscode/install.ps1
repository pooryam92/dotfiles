# Links keybindings.json, seeds settings.json and installs the extensions in
# extensions.txt. Config only: install VS Code yourself (README.md has the pointer).
#
#   .\vscode\install.ps1           link + copy the config, install extensions (default)
#   .\vscode\install.ps1 update    relink keybindings, re-apply extensions.txt
[CmdletBinding()]
param(
  [string] $Command = 'install',
  [Alias('h')] [switch] $Help
)
if ($Help) { $Command = 'help' }
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\setup\lib.ps1')

$USER_DIR = Join-Path $env:APPDATA 'Code\User'

# One id per line in extensions.txt (trailing `# comments` allowed). --force makes
# --install-extension idempotent, so this runs on install and update alike.
function Install-Extensions {
  $extensions = Get-Content (Join-Path $PSScriptRoot 'extensions.txt') |
    ForEach-Object { ($_ -split '#')[0].Trim() } |
    Where-Object { $_ }
  if (-not (Get-Command code -ErrorAction SilentlyContinue)) {
    Warn "'code' not on PATH; skipping extensions $($extensions -join ', ') (install VS Code, open a NEW shell, re-run)"
    return
  }
  foreach ($ext in $extensions) {
    Info "Installing VS Code extension $ext..."
    code --install-extension $ext --force
    if ($LASTEXITCODE) { Warn "could not install $ext. Install it from the Extensions view." }
  }
}

function Link-Keybindings {
  Link-Config (Join-Path $PSScriptRoot 'keybindings.json') (Join-Path $USER_DIR 'keybindings.json')
}

switch ($Command.ToLower()) {
  'install' {
    Link-Keybindings
    Copy-Config (Join-Path $PSScriptRoot 'settings.json') (Join-Path $USER_DIR 'settings.json')
    Install-Extensions
  }
  'update' {
    Link-Keybindings
    Install-Extensions
  }
  { $_ -in 'help', '-h', '--help' } {
    Write-Host "usage: .\vscode\install.ps1 [install|update]"
    Write-Host "  install   link keybindings.json, seed settings.json only if missing, install extensions"
    Write-Host "  update    relink keybindings.json, re-apply extensions.txt"
  }
  default { Write-Host "unknown command: $Command"; exit 2 }
}
