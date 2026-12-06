# Cozy Catppuccin Mocha Windows Dotfiles

A cozy/lofi **Catppuccin Mocha** terminal setup for Windows 11 across **Windows Terminal**, **WezTerm**, **PowerShell 7**, **Oh My Posh**, and **Fastfetch**.

## What's Included

- **Windows Terminal** (`windows-terminal/settings.json`): Catppuccin Mocha color scheme & window theme, Acrylic blur, `JetBrainsMono NF` (`cellHeight: 1.25`), animated rainy-window lofi background (`cozy-mocha-bg.gif`), and a custom warm-bloom HLSL shader (`assets/cozy-glow.hlsl`, toggleable with `Ctrl+Shift+F10`).
- **WezTerm** (`wezterm/wezterm.lua`): Integrated slim top bar (`INTEGRATED_BUTTONS|RESIZE`) with Catppuccin Mocha pill tabs, Windows 11 Acrylic backdrop, animated rainy-window lofi background, and `JetBrainsMono NF`.
- **PowerShell 7** (`powershell/Microsoft.PowerShell_profile.ps1`):
  - **Oh My Posh** (`oh-my-posh/easy-term-mocha.omp.json`) — `easy-term` remapped to Catppuccin Mocha.
  - **Fastfetch** (`fastfetch/config.jsonc`) — rounded card with Nerd Font icons and Sixel desk art (`assets/fastfetch-lofi.png`).
  - **PSReadLine** — Catppuccin Mocha syntax colors, inline history predictions, prefix `Up`/`Down` search.
  - **Terminal-Icons**, **PSFzf** (`Ctrl+R` history / `Ctrl+T` files), **zoxide** (`z`), **eza** (`ls`, `ll`, `lt`), and **bat** (`bat/config` + `Catppuccin Mocha.tmTheme`).

## Restore

Restore configs and assets only (backs up existing files to `*.bak`):

```powershell
.\install.ps1
```

Install all required packages, Nerd Font, PowerShell modules, and restore configs:

```powershell
.\install.ps1 -InstallPackages
```

## Keybindings

### Windows Terminal
- `Ctrl+Shift+F10` — Toggle `cozy-glow.hlsl` shader
- `Alt+Shift+D` — Split pane
- `Ctrl+Shift+F` — Find

### WezTerm
- `Ctrl+Shift+T` — New tab
- `Alt+Shift+D` / `Alt+Shift+-` — Split horizontal / vertical
- `Ctrl+Shift+W` — Close current pane
- `F11` — Toggle fullscreen

### PowerShell (`PSFzf` & `PSReadLine`)
- `Ctrl+R` — Fuzzy command history search
- `Ctrl+T` — Fuzzy file picker
- `→` / `F2` — Accept inline prediction / toggle list view
