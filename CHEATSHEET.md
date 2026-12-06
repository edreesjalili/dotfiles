# Cozy Catppuccin Mocha Workstation — Reference & Tips

Quick-reference guide for every terminal, shell helper, TUI, Spotify tool, and desktop bar configured in these dotfiles.

> Tip: View this anytime right in your terminal with `bat ~/dotfiles/CHEATSHEET.md`.

---

## 1. Top Daily Combos

| Goal | Fast Workflow |
| :--- | :--- |
| Jump to a project | `z <partial-name>` (`zoxide`) or `zi` for interactive fuzzy jump |
| Pick a file into your command | `Ctrl+T` (`PSFzf` powered by `fd`) |
| Re-run an old command | Start typing and press `→` (`PSReadLine` inline prediction) or press `Ctrl+R` |
| Browse folders & land in one | `y` (`yazi` wrapper) → navigate → `q` (`cd`s on exit) |
| Search code fast | `rg "pattern"` (automatically respects `.gitignore`) |
| Stage, diff, commit & push | `lg` (`lazygit` + `delta` side-by-side diffs) |
| Control Spotify without leaving terminal | `sp`, `sp toggle`, `sp next`, or `sp tui` (`spotify_player`) |
| Inspect CPU, RAM, GPU, & processes | `btop` (`btop4win`) |

---

## 2. Terminals — WezTerm & Windows Terminal

Both terminals use **Catppuccin Mocha**, **`JetBrainsMono NF`**, frosted **Acrylic** translucency, and animated rainy-window backgrounds (`~/.config/terminal-assets/`).

### WezTerm (`~/.config/wezterm/wezterm.lua`)
- **Smooth 10-minute background morph:** Automatically cross-fades between lofi (`cozy-mocha-bg.gif`) and impasto (`cozy-mocha-impasto.gif`) every 10 minutes.
- `Ctrl+Shift+B` or `bg-toggle` — Trigger an instant 4-second smooth morph between lofi and impasto.
- `Ctrl+Shift+T` — New tab
- `Alt+Shift+D` / `Alt+Shift+-` — Split pane horizontally / vertically
- `Ctrl+Shift+W` — Close current pane
- `F11` — Toggle fullscreen

### Windows Terminal (`%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal*\LocalState\settings.json`)
- **Session background sync:** Automatically aligns to the 10-minute lofi/impasto cycle when a new interactive `pwsh` session starts (`bg-toggle` swaps immediately).
- `Ctrl+Shift+F10` — Toggle the warm-bloom `cozy-glow.hlsl` pixel shader on/off
- `Alt+Shift+D` — Smart split pane
- `Ctrl+Shift+F` — Find in terminal output

---

## 3. PowerShell 7 & Shell Helpers

Configured in `~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1` with **Oh My Posh** (`~/.config/oh-my-posh/easy-term-mocha.omp.json`) and **Fastfetch** (`~/.config/fastfetch/config.jsonc`).

### `PSReadLine` & `PSFzf`
- `→` — Accept inline history prediction (end of line)
- `Up` / `Down` — Prefix-filtered history search (type `git ` then press `↑` to cycle only `git` commands)
- `F2` — Toggle between inline view and list view for predictions
- `Ctrl+R` — Fuzzy command history search (`fzf`)
- `Ctrl+T` — Fuzzy file picker (`fzf` backed by `fd`, ignoring `.git`)

### Modern Replacements & Helpers
- **`eza` (`ls`, `ll`, `lt`):**
  - `ls` — Clean icon listing, directories first
  - `ll` — Detailed table with permissions, sizes, and Git status column
  - `lt` — 2-level Git-aware tree view (pass `-L 3` for deeper trees, e.g. `lt -L 3`)
- **`zoxide` (`z`, `zi`):** Learns directories you visit. Use `z dot` instead of `cd ~/dotfiles`, or `zi` to pick with `fzf`.
- **`bat`:** Syntax-highlighted `cat` replacement themed in Catppuccin Mocha (`%APPDATA%\bat\config`).
  - Tip: Colorize `--help` output cleanly with `rg --help | bat -plhelp`.
- **Utilities:**
  - `reload` — Re-source `$PROFILE` after editing it
  - `which <cmd>` — Alias for `Get-Command`

---

## 4. Search & File Navigation — `rg`, `fd`, `yazi`

### `ripgrep` (`rg`) — Content Search
Skips `.git/` and `.gitignore`d directories (`node_modules`, `target`, `dist`) automatically.
- `rg "TODO"` — Search recursively in current directory
- `rg -i "timeout"` — Case-insensitive search
- `rg -S "Error"` — Smart-case (case-insensitive unless uppercase is present)
- `rg -t py "def "` / `rg -g "*.yaml" "widgets"` — Filter by file type or glob
- `rg -l "pattern"` — Print matching file paths only
- `rg -C 2 "pattern"` — Show 2 lines of context above and below each match

### `fd` — File Finder
- `fd config` — Find files/folders matching `config`
- `fd -e lua` — Find all `.lua` files
- `fd -t d` — Directories only (`-t f` for files only)
- `fd -H` — Include hidden/dotfiles (`-I` to ignore `.gitignore`)

### `yazi` (`y`) — Terminal File Manager
Configured in `%APPDATA%\yazi\config\theme.toml`. Always launch with **`y`** (instead of `yazi`) so quitting drops your shell into the folder you ended up in.
- `j` / `k` or `↑` / `↓` — Move up/down
- `h` / `l` or `←` / `→` — Parent directory / enter directory (or preview/open file)
- `Enter` — Open selected file
- `Space` — Select/deselect items (for batch copy/move/delete)
- `y` / `x` / `p` — Yank (copy) / cut / paste
- `a` — Create file (or folder if ending with `/`)
- `r` — Rename
- `d` — Trash selected (`D` for permanent delete)
- `/` — Filter current directory (`f` or `s` for search)
- `z` — Jump to a `zoxide` directory inside Yazi
- `q` — Quit **and `cd`** into current Yazi directory (`Q` quits without changing directory)

---

## 5. Git Workflow — `lazygit` (`lg`) & `delta`

### `delta` (`~/.config/delta/catppuccin.gitconfig`, `~/.gitconfig`)
Wired automatically as `core.pager = delta` with `side-by-side = true` and `line-numbers = true`.
- Run `git diff`, `git show <sha>`, or `git log -p` as normal.
- Press `n` / `N` inside the pager to jump to the next/previous file (`navigate = true`).
- If copying from terminal without line numbers/side-by-side, pass `git --no-pager diff`.

### `lazygit` (`lg`, `%LOCALAPPDATA%\lazygit\config.yml`)
- **Panels:** `1` Status · `2` Files · `3` Branches · `4` Commits · `5` Stash (or `Tab` / `h` / `l`)
- **Files panel:**
  - `Space` — Stage/unstage file
  - `a` — Stage/unstage all files
  - `Enter` — Drill into hunks/lines; press `Space` to stage individual lines or `v` for range selection
  - `d` — Discard changes (with confirmation)
- **Committing & Syncing:**
  - `c` — Commit (type message → `Enter`)
  - `A` — Amend last commit
  - `P` / `p` — Push / Pull
  - `b` — Switch/checkout branch (`n` to create new branch)
  - `s` — Stash changes
  - `z` — Undo last Git action (uses Git reflog safely)
  - `?` — Full keybinding menu · `q` — Quit

---

## 6. System Monitoring — `btop4win` (`btop`)

Configured at `~/.config/btop/btop.conf` (and the `btop4win` WinGet package folder) with `theme_background = False` so terminal Acrylic translucency shows through.
- **Launch:** `btop` (or `btop4win`)
- `j` / `k` — Scroll process list (`vim_keys = True`)
- `f` — Filter processes by name (`Esc` or `c` to clear)
- `t` — Toggle process tree view
- `e` — Expand/collapse tree
- `s` / `r` — Change sort column / reverse sort order
- `K` — Kill selected process (prompts confirmation)
- `1` / `2` / `3` / `4` — Show/hide CPU, Memory, Network, Processes boxes
- `p` — Cycle layout presets
- `Esc` or `m` — Open in-app options menu · `q` — Quit

---

## 7. Spotify Suite — `sp`, `spotify_player`, & Spicetify

### `sp` PowerShell CLI Helper
Uses Windows SMTC media controls (no API key needed):
- `sp` / `sp status` — Print current track, artist, album, and play/pause state
- `sp toggle` / `sp play` / `sp pause` — Playback control
- `sp next` / `sp prev` — Skip forward / backward
- `sp tui` — Launch `spotify_player`

### `spotify_player` (`sp tui`, `~/.config/spotify-player/`)
- `Space` — Play / Pause
- `n` / `p` — Next / Previous track
- `+` / `-` / `_` — Volume up / down / mute
- `/` — Search Spotify (tracks, albums, artists, playlists)
- `D` — **Switch Spotify Connect device** (control Spotify Desktop or phone remotely)
- `u p` / `u a` / `u A` — Browse your playlists / followed artists / saved albums
- `g c` / `g  ` — Jump to current track / currently playing context
- `R` — Refresh/restart playback state · `?` — All keybindings · `q` — Quit

### Spicetify (`%APPDATA%\spicetify\config-xpui.ini`)
Applies **Catppuccin Mocha** to the Windows Spotify desktop client:
- **Change accent color:** Open Spotify **Settings** → pick any Catppuccin accent.
- **After Spotify auto-updates:** Whenever Spotify updates itself and resets to stock colors, run:
  ```powershell
  spicetify backup apply
  ```
- **Upgrade Spicetify CLI:** `spicetify upgrade`
- **Revert Spotify back to stock:** `spicetify restore`

---

## 8. Desktop Polish — YASB & TranslucentTB

### YASB (`~/.config/yasb/config.yaml`, `~/.config/yasb/styles.css`)
- **CLI controls (`yasbc`):**
  - `yasbc start` / `yasbc stop` / `yasbc reload`
  - `yasbc enable-autostart` — Launch YASB automatically when you log in
- **Live config editing:** `watch_config: true` and `watch_stylesheet: true` reload changes automatically on save.
- **Widget interactions:**
  - **Active Window (left):** Left-click toggles window title ↔ process name.
  - **Spotify / Media Pill (left, auto-hides when nothing is playing):** Left-click opens album art + controls popup · Middle-click toggles play/pause · Right-click skips to next track.
  - **Clock (center):** Left-click opens calendar · Middle-click toggles date/seconds format.
  - **CPU & Memory (right):** Left-click opens live usage graph · Right-click toggles alternate metric.
  - **Volume (right):** Left-click opens per-app mixer · Right-click toggles mute.
  - **Notifications & Power Menu (far right):** Click for notification drawer or Lock/Sleep/Restart/Shutdown popup.

### TranslucentTB
- **Note for Windows 11 `26H2` (Build `26300.9974`):** TranslucentTB `2026.4.0.0` injects `ExplorerTAP.dll`, which has known open compatibility issues on build `26300.9974` that can interfere with Windows taskbar search/rendering. Right-click its tray icon → **Exit** (or uninstall it via `winget uninstall --id 9PF4KZ2VN4W9`) if taskbar search stops responding.

---

## 9. Maintenance & Dotfiles Sync

- **Update Winget CLI tools:** `winget upgrade --all`
- **Update PowerShell modules:** `Update-Module Terminal-Icons, PSReadLine, PSFzf`
- **Pull & restore dotfiles on a fresh machine:**
  ```powershell
  .\install.ps1 -InstallPackages
  ```
  *(Re-applying config changes only without reinstalling packages: `.\install.ps1`)*
