param(
    [switch]$InstallPackages
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

function Copy-WithBackup {
    param(
        [Parameter(Mandatory)] [string]$Source,
        [Parameter(Mandatory)] [string]$Destination
    )
    $destDir = Split-Path -Parent $Destination
    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }
    if (Test-Path $Destination) {
        Copy-Item -Path $Destination -Destination "$Destination.bak" -Force
    }
    Copy-Item -Path $Source -Destination $Destination -Force
}

if ($InstallPackages) {
    Write-Host "Installing packages via winget..." -ForegroundColor Cyan
    $wingetIds = @(
        @{ Id = "Microsoft.PowerShell"; Extra = @() },
        @{ Id = "JanDeDobbeleer.OhMyPosh"; Extra = @() },
        @{ Id = "Fastfetch-cli.Fastfetch"; Extra = @() },
        @{ Id = "junegunn.fzf"; Extra = @("--scope", "user") },
        @{ Id = "ajeetdsouza.zoxide"; Extra = @() },
        @{ Id = "sharkdp.bat"; Extra = @() },
        @{ Id = "eza-community.eza"; Extra = @() },
        @{ Id = "wez.wezterm"; Extra = @() },
        @{ Id = "JesseDuffield.lazygit"; Extra = @() },
        @{ Id = "dandavison.delta"; Extra = @() },
        @{ Id = "sxyazi.yazi"; Extra = @() },
        @{ Id = "aristocratos.btop4win"; Extra = @() },
        @{ Id = "BurntSushi.ripgrep.MSVC"; Extra = @() },
        @{ Id = "sharkdp.fd"; Extra = @() },
        @{ Id = "Spicetify.Spicetify"; Extra = @() },
        @{ Id = "9PF4KZ2VN4W9"; Extra = @("--source", "msstore") },
        @{ Id = "AmN.yasb"; Extra = @() },
        @{ Id = "glzr-io.glazewm"; Extra = @() }
    )
    foreach ($pkg in $wingetIds) {
        winget install --id $pkg.Id @($pkg.Extra) --accept-source-agreements --accept-package-agreements --silent
    }

    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")

    if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
        oh-my-posh font install JetBrainsMono
    }

    if (Get-Command pwsh -ErrorAction SilentlyContinue) {
        pwsh -NoProfile -Command {
            Install-Module -Name Terminal-Icons -Repository PSGallery -Force -Scope CurrentUser
            Install-Module -Name PSReadLine -Repository PSGallery -Force -Scope CurrentUser -AllowClobber
            Install-Module -Name PSFzf -Repository PSGallery -Force -Scope CurrentUser
        }
    }
}

Write-Host "Restoring assets and configs..." -ForegroundColor Cyan

# 1. Terminal assets (shader, PNGs, animated GIF)
$assetsDest = Join-Path $HOME ".config\terminal-assets"
New-Item -ItemType Directory -Path $assetsDest -Force | Out-Null
Copy-Item -Path (Join-Path $RepoRoot "assets\*") -Destination $assetsDest -Force

# 2. WezTerm
$wezDest = Join-Path $HOME ".config\wezterm\wezterm.lua"
Copy-WithBackup -Source (Join-Path $RepoRoot "wezterm\wezterm.lua") -Destination $wezDest

# 3. Oh My Posh theme
$ompDest = Join-Path $HOME ".config\oh-my-posh\easy-term-mocha.omp.json"
Copy-WithBackup -Source (Join-Path $RepoRoot "oh-my-posh\easy-term-mocha.omp.json") -Destination $ompDest

# 4. Fastfetch config (expand user profile forward-slash token)
$ffDest = Join-Path $HOME ".config\fastfetch\config.jsonc"
$ffDir = Split-Path -Parent $ffDest
if (-not (Test-Path $ffDir)) { New-Item -ItemType Directory -Path $ffDir -Force | Out-Null }
if (Test-Path $ffDest) { Copy-Item -Path $ffDest -Destination "$ffDest.bak" -Force }
$userFwd = $HOME.Replace('\', '/')
$ffContent = (Get-Content (Join-Path $RepoRoot "fastfetch\config.jsonc") -Raw).Replace("{{USERPROFILE_FWD}}", $userFwd)
Set-Content -Path $ffDest -Value $ffContent -Encoding UTF8 -NoNewline

# 5. PowerShell 7 profile
$psDest = Join-Path $HOME "Documents\PowerShell\Microsoft.PowerShell_profile.ps1"
Copy-WithBackup -Source (Join-Path $RepoRoot "powershell\Microsoft.PowerShell_profile.ps1") -Destination $psDest

# 6. bat config & Catppuccin Mocha theme
$batDir = $null
if (Get-Command bat -ErrorAction SilentlyContinue) {
    $batDir = (bat --config-dir).Trim()
}
if (-not $batDir) {
    $batDir = Join-Path $env:APPDATA "bat"
}
Copy-WithBackup -Source (Join-Path $RepoRoot "bat\config") -Destination (Join-Path $batDir "config")
Copy-WithBackup -Source (Join-Path $RepoRoot "bat\themes\Catppuccin Mocha.tmTheme") -Destination (Join-Path $batDir "themes\Catppuccin Mocha.tmTheme")
if (Get-Command bat -ErrorAction SilentlyContinue) {
    bat cache --build
}

# 7. Windows Terminal settings.json (expand user profile escaped-backslash token)
$wtCandidates = @(
    (Get-ChildItem "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal*\LocalState\settings.json" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName),
    (Join-Path $env:LOCALAPPDATA "Microsoft\Windows Terminal\settings.json")
) | Where-Object { $_ }
$wtDest = $wtCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $wtDest) {
    $wtPkgDir = Get-ChildItem "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal*" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
    if ($wtPkgDir) {
        $wtDest = Join-Path $wtPkgDir "LocalState\settings.json"
    }
}
if ($wtDest) {
    $wtDir = Split-Path -Parent $wtDest
    if (-not (Test-Path $wtDir)) { New-Item -ItemType Directory -Path $wtDir -Force | Out-Null }
    if (Test-Path $wtDest) { Copy-Item -Path $wtDest -Destination "$wtDest.bak" -Force }
    $userEsc = $env:USERPROFILE.Replace('\', '\\')
    $wtContent = (Get-Content (Join-Path $RepoRoot "windows-terminal\settings.json") -Raw).Replace("{{USERPROFILE_ESC}}", $userEsc)
    Set-Content -Path $wtDest -Value $wtContent -Encoding UTF8 -NoNewline
} else {
    Write-Warning "Windows Terminal directory not found; skipped settings.json."
}

# 8. Delta + Git integration
$deltaDest = Join-Path $HOME ".config\delta\catppuccin.gitconfig"
Copy-WithBackup -Source (Join-Path $RepoRoot "delta\catppuccin.gitconfig") -Destination $deltaDest
if (Get-Command git -ErrorAction SilentlyContinue) {
    $deltaFwd = $deltaDest.Replace('\', '/')
    git config --global include.path $deltaFwd
    git config --global core.pager delta
    git config --global interactive.diffFilter "delta --color-only"
    git config --global delta.navigate true
    git config --global delta.side-by-side true
    git config --global delta.line-numbers true
    git config --global delta.features catppuccin-mocha
    git config --global merge.conflictstyle diff3
}

# 9. Lazygit
$lgDir = if (Get-Command lazygit -ErrorAction SilentlyContinue) { (lazygit --print-config-dir).Trim() } else { Join-Path $env:LOCALAPPDATA "lazygit" }
Copy-WithBackup -Source (Join-Path $RepoRoot "lazygit\config.yml") -Destination (Join-Path $lgDir "config.yml")

# 10. Yazi theme
Copy-WithBackup -Source (Join-Path $RepoRoot "yazi\theme.toml") -Destination (Join-Path $env:APPDATA "yazi\config\theme.toml")

# 11. btop4win config & Catppuccin Mocha theme
Copy-WithBackup -Source (Join-Path $RepoRoot "btop\btop.conf") -Destination (Join-Path $HOME ".config\btop\btop.conf")
Copy-WithBackup -Source (Join-Path $RepoRoot "btop\themes\catppuccin_mocha.theme") -Destination (Join-Path $HOME ".config\btop\themes\catppuccin_mocha.theme")
$btopCmd = Get-Command btop4win -ErrorAction SilentlyContinue
if ($btopCmd) {
    $btopBinDir = Split-Path -Parent $btopCmd.Source
    Copy-WithBackup -Source (Join-Path $RepoRoot "btop\btop.conf") -Destination (Join-Path $btopBinDir "btop.conf")
    Copy-WithBackup -Source (Join-Path $RepoRoot "btop\themes\catppuccin_mocha.theme") -Destination (Join-Path $btopBinDir "themes\catppuccin_mocha.theme")
}

# 12. spotify_player
Copy-WithBackup -Source (Join-Path $RepoRoot "spotify-player\app.toml") -Destination (Join-Path $HOME ".config\spotify-player\app.toml")
Copy-WithBackup -Source (Join-Path $RepoRoot "spotify-player\theme.toml") -Destination (Join-Path $HOME ".config\spotify-player\theme.toml")

# 13. YASB (Catppuccin Mocha top status bar)
Copy-WithBackup -Source (Join-Path $RepoRoot "yasb\config.yaml") -Destination (Join-Path $HOME ".config\yasb\config.yaml")
Copy-WithBackup -Source (Join-Path $RepoRoot "yasb\styles.css") -Destination (Join-Path $HOME ".config\yasb\styles.css")

# 14. GlazeWM (tiling window manager)
Copy-WithBackup -Source (Join-Path $RepoRoot "glazewm\config.yaml") -Destination (Join-Path $HOME ".glzr\glazewm\config.yaml")

Write-Host "Dotfiles restored cleanly!" -ForegroundColor Green
