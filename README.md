# Cozy Catppuccin Mocha Windows Dotfiles

A cozy/lofi **Catppuccin Mocha** workstation setup for Windows 11 across **Windows Terminal**, **WezTerm**, **PowerShell 7**, **Spotify**, terminal TUIs, and desktop bars.

> Looking for shortcuts and day-to-day workflows? See **[CHEATSHEET.md](CHEATSHEET.md)** for a full tips & keybindings reference.

## What's Included

- **Windows Terminal** (`windows-terminal/settings.json`): Catppuccin Mocha color scheme & window theme, Acrylic blur, `JetBrainsMono NF` (`cellHeight: 1.25`), animated rainy-window lofi background (`cozy-mocha-bg.gif` / `cozy-mocha-impasto.gif`), and a warm-bloom HLSL shader (`assets/cozy-glow.hlsl`, toggleable with `Ctrl+Shift+F10`).
- **WezTerm** (`wezterm/wezterm.lua`): Integrated slim top bar (`INTEGRATED_BUTTONS|RESIZE`) with Catppuccin Mocha pill tabs, Windows 11 Acrylic backdrop, 10-minute smooth morphing between lofi & impasto backgrounds (`Ctrl+Shift+B` / `bg-toggle`), and `JetBrainsMono NF`.
- **PowerShell 7** (`powershell/Microsoft.PowerShell_profile.ps1`):
  - **Oh My Posh** (`oh-my-posh/easy-term-mocha.omp.json`) — `easy-term` remapped to Catppuccin Mocha.
  - **Fastfetch** (`fastfetch/config.jsonc`) — rounded card with Nerd Font icons and Sixel / iTerm2 desk art (`assets/fastfetch-lofi.png`, `assets/fastfetch-lofi-wez.png`).
  - **PSReadLine**, **Terminal-Icons**, **PSFzf** (`fd`-backed `Ctrl+T` / `Ctrl+R`), **zoxide** (`z`), **eza** (`ls`, `ll`, `lt`), **bat** (`bat/config` + `Catppuccin Mocha.tmTheme`).
  - **`sp`** — WinRT media status & playback control for Spotify (`sp`, `sp play|pause|toggle|next|prev|tui`).
  - **`y`** — Yazi wrapper that `cd`s into the selected folder on exit.
  - **`lg`** — Alias for `lazygit`.
- **Spotify Integration**:
  - **Spicetify** (`catppuccin` / `mocha` theme applied to the Spotify desktop app).
  - **`spotify_player`** (`spotify-player/app.toml`, `spotify-player/theme.toml`) — Catppuccin Mocha terminal music player with album art.
- **Terminal TUIs & CLI Power-Ups**:
  - **delta** (`delta/catppuccin.gitconfig`) — side-by-side Catppuccin Mocha Git diffs.
  - **lazygit** (`lazygit/config.yml`) — Catppuccin Mocha Mauve theme with `delta` paging.
  - **yazi** (`yazi/theme.toml`) — Catppuccin Mocha Mauve terminal file manager.
  - **btop4win** (`btop/btop.conf`, `btop/themes/catppuccin_mocha.theme`) — transparent Catppuccin Mocha system monitor.
  - **ripgrep (`rg`)** & **fd (`fd`)** — fast search and `PSFzf` backend.
- **Desktop Polish**:
  - **YASB** (`yasb/config.yaml`, `yasb/styles.css`) — translucent Catppuccin Mocha top status bar with live Spotify media pill, clock/calendar, CPU/RAM graphs, volume, notifications, and power menu.
  - **TranslucentTB** — frosted translucent Windows taskbar.

## Restore

Restore configs and assets only (backs up existing files to `*.bak`):

```powershell
.\install.ps1
```

Install all required packages, Nerd Font, PowerShell modules, and restore configs:

```powershell
.\install.ps1 -InstallPackages
```

> Note: `spotify_player` (`v0.25.2`) portable zip and `Spicetify` Catppuccin theme can be installed separately; `AmN.yasb` MSI requires a standard UAC prompt.

## Keybindings & Commands

### Windows Terminal & WezTerm
- `Ctrl+Shift+F10` — Toggle `cozy-glow.hlsl` shader (Windows Terminal)
- `Ctrl+Shift+B` / `bg-toggle` — Smooth morph / toggle lofi ↔ impasto background
- `Alt+Shift+D` / `Alt+Shift+-` — Split pane
- `Ctrl+Shift+T` / `Ctrl+Shift+W` — New tab / close pane

### PowerShell & TUIs
- `Ctrl+R` / `Ctrl+T` — Fuzzy command history / `fd`-powered file picker (`PSFzf`)
- `→` / `F2` — Accept inline prediction / toggle list view
- `sp` / `sp toggle` / `sp next` / `sp prev` / `sp tui` — Spotify status, playback control, or `spotify_player` TUI
- `y` — Launch `yazi` and `cd` on exit
- `lg` — Launch `lazygit`
- `btop` — Launch `btop4win`
