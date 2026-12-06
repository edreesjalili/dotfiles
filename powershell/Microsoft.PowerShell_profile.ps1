# PowerShell 7 Aesthetic Profile (Catppuccin Mocha + Oh My Posh + Fastfetch)

# 1. Startup Banner (only in interactive terminal sessions)
if (-not [Console]::IsOutputRedirected -and (Get-Command fastfetch -ErrorAction SilentlyContinue)) {
    if ($env:TERM_PROGRAM -eq 'WezTerm') {
        $wezLogo = Join-Path $HOME '.config\terminal-assets\fastfetch-lofi-wez.png'
        if (Test-Path $wezLogo) {
            fastfetch --logo-type iterm --logo ($wezLogo.Replace('\', '/'))
        } else {
            fastfetch --logo-type iterm
        }
    } else {
        fastfetch
    }
}

# 2. Oh My Posh Prompt (Catppuccin Mocha easy-term)
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    $ompTheme = Join-Path $HOME '.config\oh-my-posh\easy-term-mocha.omp.json'
    if (-not (Test-Path $ompTheme)) {
        $ompTheme = 'easy-term'
    }
    oh-my-posh init pwsh --config $ompTheme | Invoke-Expression
}

# 3. File & Folder Icons for dir / Get-ChildItem
if (Get-Module -ListAvailable -Name Terminal-Icons) {
    Import-Module Terminal-Icons
}

# 4. PSReadLine: Predictive IntelliSense & Catppuccin Mocha Syntax Highlighting
if (-not [Console]::IsOutputRedirected -and (Get-Module -ListAvailable -Name PSReadLine)) {
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -PredictionViewStyle InlineView
    Set-PSReadLineOption -EditMode Windows
    Set-PSReadLineOption -BellStyle None
    Set-PSReadLineOption -HistorySearchCursorMovesToEnd

    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

    Set-PSReadLineOption -Colors @{
        Command          = '#89B4FA'
        Parameter        = '#F5C2E7'
        String           = '#A6E3A1'
        Operator         = '#94E2D5'
        Variable         = '#F9E2AF'
        Number           = '#FAB387'
        Comment          = '#6C7086'
        Keyword          = '#CBA6F7'
        Type             = '#F9E2AF'
        Error            = '#F38BA8'
        InlinePrediction = '#585B70'
    }
}

# 5. fzf + PSFzf (Catppuccin Mocha, transparent bg for acrylic)
$env:FZF_DEFAULT_OPTS = "--color=bg+:#313244,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc,marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 --height 40% --layout=reverse --border=rounded"
if (Get-Command fd -ErrorAction SilentlyContinue) {
    $env:FZF_DEFAULT_COMMAND = 'fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
    $env:FZF_CTRL_T_COMMAND = $env:FZF_DEFAULT_COMMAND
}
if (-not [Console]::IsOutputRedirected -and (Get-Module -ListAvailable -Name PSFzf) -and (Get-Command fzf -ErrorAction SilentlyContinue)) {
    Import-Module PSFzf
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

# 6. zoxide (smart cd; initialized after Oh My Posh so its prompt hook wraps OMP)
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# 7. eza Helpers (modern ls with Nerd Font icons & git status)
if (Get-Command eza -ErrorAction SilentlyContinue) {
    Remove-Alias -Name ls -Force -ErrorAction SilentlyContinue
    function ls { eza --icons --group-directories-first @args }
    function ll { eza -la --icons --git --group-directories-first @args }
    function lt { eza --tree --level=2 --icons --git @args }
}

# 8. Windows Terminal 10-Minute Background Sync & Manual Toggle
function Get-WindowsTerminalSettingsPath {
    $candidates = @(
        (Get-ChildItem "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal*\LocalState\settings.json" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName),
        (Join-Path $env:LOCALAPPDATA "Microsoft\Windows Terminal\settings.json")
    ) | Where-Object { $_ -and (Test-Path $_) }
    return ($candidates | Select-Object -First 1)
}

function Set-WindowsTerminalBackground {
    param(
        [Parameter(Mandatory)]
        [ValidateSet('cozy-mocha-bg.gif', 'cozy-mocha-impasto.gif')]
        [string]$FileName
    )
    $wtPath = Get-WindowsTerminalSettingsPath
    if (-not $wtPath) { return $false }
    $raw = Get-Content -Path $wtPath -Raw
    if ($raw -match [regex]::Escape($FileName)) { return $false }
    $updated = [regex]::Replace($raw, 'cozy-mocha-(?:bg|impasto)\.gif', $FileName)
    if ($updated -ne $raw) {
        Set-Content -Path $wtPath -Value $updated -Encoding UTF8 -NoNewline
        return $true
    }
    return $false
}

function Sync-WindowsTerminalBackground {
    $slot = [int][Math]::Floor([DateTimeOffset]::Now.ToUnixTimeSeconds() / 600) % 2
    $target = if ($slot -eq 0) { 'cozy-mocha-bg.gif' } else { 'cozy-mocha-impasto.gif' }
    Set-WindowsTerminalBackground -FileName $target | Out-Null
}

function bg-toggle {
    if ($env:TERM_PROGRAM -eq 'WezTerm') {
        $stamp = [DateTimeOffset]::Now.ToUnixTimeMilliseconds().ToString()
        $b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($stamp))
        [Console]::Write("$([char]27)]1337;SetUserVar=BG_TOGGLE=$b64$([char]7)")
        Write-Host "Morphing WezTerm background..." -ForegroundColor Cyan
        return
    }
    $wtPath = Get-WindowsTerminalSettingsPath
    if (-not $wtPath) {
        Write-Warning "Windows Terminal settings.json not found."
        return
    }
    $raw = Get-Content -Path $wtPath -Raw
    $next = if ($raw -match 'cozy-mocha-impasto\.gif') { 'cozy-mocha-bg.gif' } else { 'cozy-mocha-impasto.gif' }
    Set-WindowsTerminalBackground -FileName $next | Out-Null
    Write-Host "Windows Terminal background -> $next" -ForegroundColor Cyan
}

if (-not [Console]::IsOutputRedirected -and $env:WT_SESSION) {
    Sync-WindowsTerminalBackground
}

# 9. Yazi File Manager Wrapper (y — cd into last directory on exit)
if (Get-Command yazi -ErrorAction SilentlyContinue) {
    function y {
        $tmp = [System.IO.Path]::GetTempFileName()
        try {
            yazi @args --cwd-file="$tmp"
            $cwd = Get-Content -Path $tmp -Encoding UTF8 -ErrorAction SilentlyContinue
            if (-not [String]::IsNullOrEmpty($cwd) -and $cwd -ne $PWD.Path) {
                Set-Location -LiteralPath ([System.IO.Path]::GetFullPath($cwd))
            }
        } finally {
            Remove-Item -Path $tmp -ErrorAction SilentlyContinue
        }
    }
}

# 10. Spotify CLI Helper (sp — WinRT SMTC via Windows PowerShell 5.1)
Remove-Alias -Name sp -Force -ErrorAction SilentlyContinue
function sp {
    param(
        [ValidateSet('status', 'play', 'pause', 'toggle', 'next', 'prev', 'tui', 'help')]
        [string]$Action = 'status'
    )

    if ($Action -eq 'help') {
        Write-Host "Usage: sp [status|play|pause|toggle|next|prev|tui|help]" -ForegroundColor Cyan
        return
    }
    if ($Action -eq 'tui') {
        if (Get-Command spotify_player -ErrorAction SilentlyContinue) {
            spotify_player
        } else {
            Write-Warning "spotify_player is not on PATH."
        }
        return
    }

    $ps51Script = @"
`$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager,Windows.Media.Control,ContentType=WindowsRuntime] | Out-Null
[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties,Windows.Media.Control,ContentType=WindowsRuntime] | Out-Null
`$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    `$_.Name -eq 'AsTask' -and `$_.GetParameters().Count -eq 1 -and `$_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation``1'
})[0]
function Await(`$op, `$type) {
    `$t = `$asTaskGeneric.MakeGenericMethod(`$type).Invoke(`$null, @(`$op))
    `$t.Wait(-1) | Out-Null
    return `$t.Result
}
`$mgr = Await ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])
`$sessions = `$mgr.GetSessions()
`$sess = `$sessions | Where-Object { `$_.SourceAppUserModelId -match 'Spotify' } | Select-Object -First 1
if (-not `$sess) { `$sess = `$mgr.GetCurrentSession() }
if (-not `$sess) {
    @{ found = `$false } | ConvertTo-Json -Compress
    exit 0
}
switch ('$Action') {
    'play'   { Await (`$sess.TryPlayAsync()) ([bool]) | Out-Null }
    'pause'  { Await (`$sess.TryPauseAsync()) ([bool]) | Out-Null }
    'toggle' { Await (`$sess.TryTogglePlayPauseAsync()) ([bool]) | Out-Null }
    'next'   { Await (`$sess.TrySkipNextAsync()) ([bool]) | Out-Null; Start-Sleep -Milliseconds 150 }
    'prev'   { Await (`$sess.TrySkipPreviousAsync()) ([bool]) | Out-Null; Start-Sleep -Milliseconds 150 }
}
`$pb = `$sess.GetPlaybackInfo()
`$props = Await (`$sess.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
@{
    found  = `$true
    app    = `$sess.SourceAppUserModelId
    status = `$pb.PlaybackStatus.ToString()
    title  = `$props.Title
    artist = `$props.Artist
    album  = `$props.AlbumTitle
} | ConvertTo-Json -Compress
"@

    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($ps51Script))
    $json = powershell.exe -NoProfile -NonInteractive -EncodedCommand $encoded 2>$null
    if (-not $json) {
        Write-Warning "Failed to query Windows media session."
        return
    }
    $info = $json | ConvertFrom-Json
    if (-not $info.found) {
        Write-Host "No active media session (is Spotify running?)" -ForegroundColor DarkGray
        return
    }

    $e = [char]27
    $icon = if ($info.status -eq 'Playing') { "$e[38;2;166;227;161m▶" } else { "$e[38;2;250;179;135m⏸" }
    $titleCol = "$e[1;38;2;137;180;250m$($info.title)$e[0m"
    $artistCol = if ($info.artist) { " $e[38;2;203;166;247m• $($info.artist)$e[0m" } else { "" }
    $albumCol = if ($info.album) { " $e[38;2;166;173;200m($($info.album))$e[0m" } else { "" }
    Write-Host "$icon$e[0m $titleCol$artistCol$albumCol"
}

# 11. Handy Quality-of-Life Helpers
function reload { . $PROFILE }
Set-Alias -Name which -Value Get-Command -Option AllScope
if (Get-Command lazygit -ErrorAction SilentlyContinue) {
    Set-Alias -Name lg -Value lazygit -Option AllScope
}
